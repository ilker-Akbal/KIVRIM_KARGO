extends RefCounted
## One level attempt. History entries are immutable snapshots.

const Rules = preload("res://scripts/core/rules.gd")

var level: Dictionary
var cells: Array
var moves: int:
	get:
		return _history.size()
var won: bool
var _history: Array[Array] = []


func _init(definition: Dictionary) -> void:
	level = definition
	restart()


func preview(joint: int, dir: int) -> Dictionary:
	return Rules.preview(level, cells, joint, dir)


func turn(joint: int, dir: int) -> bool:
	if won:
		return false
	var result := preview(joint, dir)
	if not result.valid:
		return false
	_history.append(cells)
	_apply(result.cells)
	return true


func undo() -> bool:
	if _history.is_empty():
		return false
	_apply(_history.pop_back())
	return true


func restart() -> void:
	_history.clear()
	_apply(level.start.duplicate())


func _apply(next: Array) -> void:
	cells = next
	won = Rules.won(level, cells)
