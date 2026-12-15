extends RefCounted
## Pure transitions shared by previews, gameplay and the solver.

const Geometry = preload("res://scripts/core/geometry.gd")
const NO_SOCKET := Vector2i(-1, -1)


static func delivery_ok(level: Dictionary, cells: Array) -> bool:
	if level.socket == NO_SOCKET:
		return true
	if cells.size() < 2 or cells.back() != level.socket:
		return false
	var entry: Vector2i = level.get("entry", Vector2i.ZERO)
	return entry == Vector2i.ZERO or cells[-2] == level.socket + entry


static func won(level: Dictionary, cells: Array) -> bool:
	if cells.is_empty() or cells.size() != level.start.size() or not delivery_ok(level, cells):
		return false
	for cell in cells:
		if cell not in level.target:
			return false
	return true


static func preview(level: Dictionary, cells: Array, joint: int, dir: int) -> Dictionary:
	if joint < 0 or joint >= cells.size() - 1:
		return _result(cells.duplicate(), [], "joint")
	if dir != 1 and dir != -1:
		return _result(cells.duplicate(), [cells[joint]], "direction")
	if cells.size() != level.start.size() or cells[0] != level.start[0]:
		return _result(cells.duplicate(), [cells[0]], "chain")

	var next := Geometry.rotated(cells, joint, dir)
	if level.limits.get(str(joint), dir) != dir:
		return _result(next, [cells[joint]], "direction")
	if not Geometry.connected(next):
		return _result(next, [], "chain")

	# The tail is lifted while turning. Only the landing cells can collide.
	var bounds := Rect2i(Vector2i.ZERO, level.size)
	var bad := []
	var occupied := {}
	var reason := ""
	for cell in next:
		var issue := ""
		if not bounds.has_point(cell):
			issue = "bounds"
		elif cell in level.blocked:
			issue = "blocked"
		elif occupied.has(cell):
			issue = "overlap"
		occupied[cell] = true
		if not issue.is_empty() and cell not in bad:
			bad.append(cell)
			if reason.is_empty():
				reason = issue
	return _result(next, bad, reason)


static func _result(cells: Array, bad: Array, reason: String) -> Dictionary:
	return {"valid": reason.is_empty(), "cells": cells, "bad": bad, "reason": reason}
