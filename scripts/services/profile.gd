extends RefCounted
## Local settings and sequential campaign progress. No scene or autoload dependency.

const Levels = preload("res://scripts/core/levels.gd")
const VERSION := 2
const LEGACY_LEVEL_COUNT := 16
const LEVEL_COUNT := Levels.COUNT
const MAX_BYTES := 16384

var language := "tr"
var sound := true
var animations := true
var unlocked := 1
var completed: Array[int] = []
var best: Dictionary = {}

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
	unlocked = data.get("unlocked", 1)
	completed.assign(data.get("completed", []))
	best = data.get("best", {})


func complete(id: int, moves: int) -> bool:
	if id < 1 or id > unlocked or moves < 1:
		return false
	if not completed.has(id):
		completed.append(id)
	best[str(id)] = mini(moves, best.get(str(id), moves))
	unlocked = mini(LEVEL_COUNT, completed.size() + 1)
	# Keep the new progress in memory even if this device cannot write right now.
	return save()


func save() -> bool:
	var data := _normalize({
		"version": VERSION, "language": language, "sound": sound,
		"animations": animations, "unlocked": unlocked,
		"completed": completed, "best": best,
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
	# Verify the original v1 record before lifting the campaign cap. Both a
	# pending and a completed level 16 had unlocked=16. Only the latter gets 17.
	# Migrate in memory, leaving the file intact until the next explicit save.
	if data.version == 1:
		data.unlocked = mini(LEVEL_COUNT, data.completed.size() + 1)
		data.version = VERSION
	return data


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
	var cap := LEGACY_LEVEL_COUNT if version == 1 else LEVEL_COUNT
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
	return {
		"version": version, "language": raw.language, "sound": raw.sound,
		"animations": raw.animations, "unlocked": next,
		"completed": wins, "best": scores,
	}
