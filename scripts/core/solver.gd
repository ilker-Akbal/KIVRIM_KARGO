extends RefCounted
## Breadth-first search over the exact same transitions as Game.turn.

const Rules = preload("res://scripts/core/rules.gd")
const Game = preload("res://scripts/core/game.gd")


static func solve(level: Dictionary, max_states: int = 10000, inspect := false) -> Dictionary:
	return _search(level, max_states, false, inspect)


## Search from the live chain without mutating gameplay or its history. A move
## is exposed only if the entire route was confirmed by a fresh Game instance.
static func hint(level: Dictionary, cells: Array, max_states := 10000) -> Dictionary:
	if Rules.won(level, cells):
		return {"status": "won"}
	var current := level.duplicate()
	current.start = cells
	var result := _search(current, max_states, true, false)
	if result.status == "solved":
		if not result.verified:
			return {"status": "limit"}
		return {"status": "solved", "move": result.path[0]}
	return {"status": result.status}


static func _search(level: Dictionary, max_states: int, first_only: bool, inspect: bool) -> Dictionary:
	# For one level all limits are static. The ordered cell array is the full
	# dynamic state. Never modify it after using it as a dictionary key.
	var queue := [_node(level.start, [], 1)]
	var indices := {}
	indices[level.start] = 0
	var head := 0
	var finals := []
	var silhouettes := {}
	var path := []
	var shortest_paths := 0
	var shortest_finals := 0
	while head < queue.size() and head < max_states:
		var source := head
		var node: Dictionary = queue[head]
		head += 1
		if Rules.won(level, node.cells):
			if first_only:
				return {"status": "solved", "path": node.path, "verified": replay(level, node.path)}
			# Gameplay stops here too. Keep exploring other nodes for the
			# alternative routes and placements in the design report.
			if finals.is_empty():
				path = node.path
			if node.path.size() == path.size():
				shortest_paths += node.ways
				shortest_finals += 1
			finals.append(source)
			var shape: Array = node.cells.duplicate()
			shape.sort()
			silhouettes[shape] = true
			continue
		for joint in range(node.cells.size() - 1):
			for dir in [-1, 1]:
				var move := Rules.preview(level, node.cells, joint, dir)
				if not move.valid:
					continue
				var index: int = indices.get(move.cells, -1)
				if index == -1:
					index = queue.size()
					indices[move.cells] = index
					var route: Array = node.path + [Vector2i(joint, dir)]
					queue.append(_node(move.cells, route, node.ways))
				elif queue[index].path.size() == node.path.size() + 1:
					# BFS finishes each layer before exploring the next one.
					queue[index].ways += node.ways
				if not first_only:
					queue[index].previous.append(source)
				if inspect:
					node.next[Vector2i(joint, dir)] = index
	var complete := head == queue.size()
	var status := "solved"
	if finals.is_empty():
		status = "unsolvable" if complete else "limit"
	var result := {
		"status": status, "complete": complete, "path": path, "explored": head,
		"verified": status == "solved" and replay(level, path),
		"shortest_paths": shortest_paths, "shortest_finals": shortest_finals,
		"finals": finals.size(), "silhouettes": silhouettes.size(),
		"dead_ends": _reverse_distances(queue, finals) if complete else -1
	}
	if inspect and complete:
		result.graph = queue
	return result


## Confirm the selected route from a fresh game, outside the search queue.
static func replay(level: Dictionary, path: Array) -> bool:
	var game := Game.new(level)
	for step in path:
		if not game.turn(step.x, step.y):
			return false
	return game.won


static func _node(cells: Array, path: Array, ways: int) -> Dictionary:
	return {"cells": cells, "path": path, "ways": ways, "previous": [], "next": {}, "distance": -1}


## Directed restrictions can make the inverse turn illegal. Walk real incoming
## edges, treating every winning state as a zero-distance source.
static func _reverse_distances(queue: Array, finals: Array) -> int:
	var pending := finals.duplicate()
	for index in finals:
		queue[index].distance = 0
	var head := 0
	while head < pending.size():
		var node: Dictionary = queue[pending[head]]
		head += 1
		for index in node.previous:
			if queue[index].distance == -1:
				queue[index].distance = node.distance + 1
				pending.append(index)
	return queue.size() - pending.size()
