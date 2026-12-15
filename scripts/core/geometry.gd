extends RefCounted
## Integer grid coordinates. Positive Y points down the screen.


static func connected(cells: Array) -> bool:
	for i in range(1, cells.size()):
		var delta: Vector2i = cells[i] - cells[i - 1]
		if abs(delta.x) + abs(delta.y) != 1:
			return false
	return true


## The pivot and its prefix stay in place. Never mutate the input state.
static func rotated(cells: Array, joint: int, dir: int) -> Array:
	var result := cells.duplicate()
	var pivot: Vector2i = cells[joint]
	for i in range(joint + 1, cells.size()):
		var offset: Vector2i = cells[i] - pivot
		result[i] = pivot + Vector2i(-offset.y, offset.x) * dir
	return result
