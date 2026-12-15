extends RefCounted
## Local settings and sequential campaign progress. No scene or autoload dependency.

const Levels = preload("res://scripts/core/levels.gd")
const VERSION := 5
const OLD_CAPS := {1: 16, 2: 54, 3: 108, 4: 108}
const LEVEL_COUNT := Levels.COUNT
const MAX_BYTES := 16384
const ROUTE_SIZE := 9
const ROUTE_COUNT := floori(float(LEVEL_COUNT) / ROUTE_SIZE)
const STATION_COUNT := 6
const COSTS := [3, 6, 9]
const EMPTY_STAGES := [0, 0, 0, 0, 0, 0]
const FIRST_PLATE_ROUTE := STATION_COUNT * 2 + 1
const PLATE_COUNT := ROUTE_COUNT - FIRST_PLATE_ROUTE + 1
const PLATE_COST := 9

var language := "tr"
var sound := true
var animations := true
var text_size := 0
var high_contrast := false
var master_volume := 100
var effects_volume := 100
var unlocked := 1
var last_route := 0
var completed: Array[int] = []
var best: Dictionary = {}
var stages: Array[int] = [0, 0, 0, 0, 0, 0]
var plates: Array[int] = [] # Purchased route IDs, sorted and unique.

# The campaign is a validated consecutive list of unique wins. Stamps, routes
# and cards never need separate claim flags, even when loading older records.
var earned: int:
	get: return completed.size()
var spent: int:
	get: return _cost(stages) + plates.size() * PLATE_COST
var balance: int:
	get: return maxi(0, earned - spent)

var _path: String


func _init(path: String = "user://profile.json") -> void:
	_path = ProjectSettings.globalize_path(path)


func load_data() -> void:
	var data := _read(_path)
	if data.is_empty():
		data = _read(_path + ".bak")
	language = data.get("language", "tr")
	sound = data.get("sound", true)
	animations = data.get("animations", true)
	text_size = data.get("text_size", 0)
	high_contrast = data.get("high_contrast", false)
	master_volume = data.get("master_volume", 100)
	effects_volume = data.get("effects_volume", 100)
	unlocked = data.get("unlocked", 1)
	completed.assign(data.get("completed", []))
	last_route = data.get("last_route", ceili(completed.size() / float(ROUTE_SIZE)))
	best = data.get("best", {})
	stages.assign(data.get("stages", EMPTY_STAGES))
	plates.assign(data.get("plates", []))


func route_unlocked(route: int) -> bool:
	return route >= 1 and route <= ROUTE_COUNT and unlocked > (route - 1) * ROUTE_SIZE


func route_progress(route: int) -> int:
	if route < 1 or route > ROUTE_COUNT:
		return 0
	return clampi(earned - (route - 1) * ROUTE_SIZE, 0, ROUTE_SIZE)


func card_unlocked(route: int) -> bool:
	return route_progress(route) == ROUTE_SIZE


func station_unlocked(station: int) -> bool:
	return station >= 1 and station <= STATION_COUNT and card_unlocked(station * 2)


func plate_unlocked(route: int) -> bool:
	return route >= FIRST_PLATE_ROUTE and card_unlocked(route)


func plate_owned(route: int) -> bool:
	return route in plates


func buy_plate(route: int) -> bool:
	if balance < PLATE_COST or not plate_unlocked(route) or plate_owned(route):
		return false
	# Publish ownership and its derived cost only after the entire record commits.
	var pending := plates.duplicate()
	pending.append(route)
	pending.sort()
	if not _save_with(stages, pending):
		return false
	plates = pending
	return true


func upgrade(station: int, expected_stage: int) -> bool:
	# A repeated tap specifies the same target stage and cannot buy the next one.
	if expected_stage < 1 or expected_stage > COSTS.size() or balance < COSTS[expected_stage - 1]:
		return false
	if not station_unlocked(station) or stages[station - 1] + 1 != expected_stage:
		return false
	var pending := stages.duplicate()
	pending[station - 1] = expected_stage
	if not _save_with(pending, plates):
		return false
	stages = pending
	return true


func complete(id: int, moves: int) -> bool:
	if id < 1 or id > unlocked or moves < 1 or moves > 2147483647:
		return false
	last_route = ceili(id / float(ROUTE_SIZE))
	if not completed.has(id):
		completed.append(id)
	best[str(id)] = mini(moves, best.get(str(id), moves))
	unlocked = mini(LEVEL_COUNT, completed.size() + 1)
	# Keep the new progress in memory even if this device cannot write right now.
	return save()


func save() -> bool:
	return _save_with(stages, plates)


func _save_with(station_stages: Array[int], plate_ids: Array[int]) -> bool:
	var data := _normalize({
		"version": VERSION, "language": language, "sound": sound,
		"animations": animations, "unlocked": unlocked,
		"completed": completed, "best": best, "stages": station_stages, "plates": plate_ids, "last_route": last_route,
		"text_size": text_size, "high_contrast": high_contrast,
		"master_volume": master_volume, "effects_volume": effects_volume,
	})
	if data.is_empty():
		return false
	data["checksum"] = JSON.stringify(data).sha256_text()
	var text := JSON.stringify(data, "  ")
	if not _commit(_path, text):
		return false
	# Replace the redundant copy only after committing the primary. A damaged
	# primary must never be copied over the last healthy backup during recovery.
	if not _commit(_path + ".bak", text):
		push_warning("Could not refresh the KIVRIM KARGO save backup.")
	return true


static func _commit(path: String, text: String) -> bool:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(text)
	file.flush()
	file.close()
	if FileAccess.get_file_as_string(temp) == text and DirAccess.rename_absolute(temp, path) == OK:
		return true
	DirAccess.remove_absolute(temp)
	return false


static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {}
	var data := _normalize(parser.data)
	if data.is_empty() or parser.data.get("checksum") is not String:
		return {}
	if JSON.stringify(data).sha256_text() != parser.data.checksum:
		return {}
	# Verify the old checksum and cap first. Pending and completed campaigns
	# used the same final unlocked ID. Only winners gain the next level.
	# Migrate in memory, leaving the file intact until the next explicit save.
	if data.version < VERSION:
		data.unlocked = mini(LEVEL_COUNT, data.completed.size() + 1)
	# load_data supplies defaults only for fields absent from that version.
	data.version = VERSION
	return data


static func _cost(purchases: Array[int]) -> int:
	var total := 0
	for stage in purchases:
		for step in mini(stage, COSTS.size()):
			total += COSTS[step]
	return total


static func _integer(value: Variant, low: int, high: int) -> bool:
	# JSON numbers can be floats. Check type and bounds before any conversion.
	return (value is int or value is float) and value >= low and value <= high and int(value) == value


static func _normalize(raw: Variant) -> Dictionary:
	if raw is not Dictionary or not _integer(raw.get("version"), 1, VERSION):
		return {}
	if raw.get("language") is not String or raw.language not in ["tr", "en"]:
		return {}
	if raw.get("sound") is not bool or raw.get("animations") is not bool:
		return {}
	if raw.get("completed") is not Array or raw.get("best") is not Dictionary:
		return {}
	var version := int(raw.version)
	var cap: int = OLD_CAPS.get(version, LEVEL_COUNT)
	var count: int = raw.completed.size()
	if count > cap or count != raw.best.size():
		return {}
	var next := mini(cap, count + 1)
	if not _integer(raw.get("unlocked"), next, next):
		return {}
	var wins: Array[int] = []
	var scores := {}
	for id in range(1, count + 1):
		var score: Variant = raw.best.get(str(id))
		if not _integer(raw.completed[id - 1], id, id) or not _integer(score, 1, 2147483647):
			return {}
		wins.append(id)
		scores[str(id)] = int(score)
	var data := {
		"version": version, "language": raw.language, "sound": raw.sound,
		"animations": raw.animations, "unlocked": next,
		"completed": wins, "best": scores,
	}
	if version >= 3:
		if raw.get("stages") is not Array or raw.stages.size() != STATION_COUNT:
			return {}
		var purchases: Array[int] = []
		for index in STATION_COUNT:
			var stage: Variant = raw.stages[index]
			if not _integer(stage, 0, COSTS.size()):
				return {}
			if stage > 0 and count < (index + 1) * 2 * ROUTE_SIZE:
				return {}
			purchases.append(int(stage))
		if _cost(purchases) > count:
			return {}
		data.stages = purchases
	if version >= 4:
		if not _integer(raw.get("text_size"), 0, 2) or raw.get("high_contrast") is not bool:
			return {}
		if not _integer(raw.get("master_volume"), 0, 100) or not _integer(raw.get("effects_volume"), 0, 100):
			return {}
		data.text_size = int(raw.text_size)
		data.high_contrast = raw.high_contrast
		data.master_volume = int(raw.master_volume)
		data.effects_volume = int(raw.effects_volume)
	if version >= 5:
		if not _integer(raw.get("last_route"), 0, ceili(next / float(ROUTE_SIZE))):
			return {}
		data.last_route = int(raw.last_route)
		if raw.get("plates") is not Array or raw.plates.size() > PLATE_COUNT:
			return {}
		var ids: Array[int] = []
		var previous := FIRST_PLATE_ROUTE - 1
		for route in raw.plates:
			if not _integer(route, previous + 1, ROUTE_COUNT) or route * ROUTE_SIZE > count:
				return {}
			previous = int(route)
			ids.append(previous)
		if _cost(data.stages) + ids.size() * PLATE_COST > count:
			return {}
		data.plates = ids
	return data
