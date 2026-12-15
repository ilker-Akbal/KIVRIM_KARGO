extends RefCounted
## Decode JSON once, so all consumers see the same integer grid and restrictions.

const Geometry = preload("res://scripts/core/geometry.gd")
const Rules = preload("res://scripts/core/rules.gd")
const COUNT := 108


static func load_level(id: int) -> Dictionary:
	var path := "res://data/levels/%02d.json" % id
	if not FileAccess.file_exists(path):
		push_error("Missing level: " + path)
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_error("%s:%d %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	var level := decode(json.data, id)
	if level.is_empty():
		push_error("Invalid level definition: " + path)
	return level


static func decode(data: Variant, expected_id: int) -> Dictionary:
	if not data is Dictionary or data.get("id") != expected_id:
		return {}
	var level := {"id": expected_id}
	for key in ["title_tr", "title_en", "tip_tr", "tip_en"]:
		if not data.get(key) is String or data[key].strip_edges().is_empty():
			return {}
		level[key] = data[key]
	if not _pair(data.get("size")):
		return {}
	level.size = _vector(data.size)
	var bounds := Rect2i(Vector2i.ZERO, level.size)
	for key in ["start", "target", "blocked"]:
		if not data.get(key) is Array:
			return {}
		var cells := []
		for pair in data[key]:
			if not _pair(pair):
				return {}
			var cell := _vector(pair)
			if not bounds.has_point(cell) or cell in cells:
				return {}
			cells.append(cell)
		level[key] = cells

	var count: int = level.start.size()
	if count < 3 or count > 8 or not Geometry.connected(level.start):
		return {}
	if level.target.size() < count or level.start[0] not in level.target:
		return {}
	for cell in level.blocked:
		if cell in level.start or cell in level.target:
			return {}

	level.socket = Rules.NO_SOCKET
	if data.get("socket") != null:
		if not _pair(data.socket):
			return {}
		level.socket = _vector(data.socket)
		if level.socket not in level.target:
			return {}
	# entry points from the socket to the required penultimate parcel.
	level.entry = Vector2i.ZERO
	if data.get("entry") != null:
		if level.socket == Rules.NO_SOCKET or not _pair(data.entry, -1, 1):
			return {}
		level.entry = _vector(data.entry)
		if level.entry.length_squared() != 1 or level.socket + level.entry not in level.target:
			return {}
	level.limits = {}
	if not data.get("limits") is Dictionary:
		return {}
	for index in data.limits:
		if not index is String or not index.is_valid_int() or index != str(int(index)):
			return {}
		var direction: Variant = data.limits[index]
		if int(index) < 0 or int(index) >= count - 1 or (direction != -1 and direction != 1):
			return {}
		level.limits[index] = int(direction)
	return level


static func _pair(value: Variant, minimum := 0, maximum := 2147483647) -> bool:
	if not value is Array or value.size() != 2:
		return false
	for coordinate in value:
		if typeof(coordinate) not in [TYPE_INT, TYPE_FLOAT] or int(coordinate) != coordinate:
			return false
		if coordinate < minimum or coordinate > maximum:
			return false
	return true


static func _vector(pair: Array) -> Vector2i:
	return Vector2i(int(pair[0]), int(pair[1]))
