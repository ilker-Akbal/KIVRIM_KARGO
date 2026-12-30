extends SceneTree
## Godot --headless --path . -s res://tests/core_tests.gd

const Game = preload("res://scripts/core/game.gd")
const Geometry = preload("res://scripts/core/geometry.gd")
const Rules = preload("res://scripts/core/rules.gd")
const Levels = preload("res://scripts/core/levels.gd")
const Solver = preload("res://scripts/core/solver.gd")
const Quality = preload("res://tests/quality.gd")
const REPORT := "res://docs/COZUM_RAPORU.md"
const BASELINE := "res://tests/fixtures/levels_v2.tsv"
const V3_EXTENSION := "res://tests/fixtures/levels_v3.tsv"
const V5_EXTENSION := "res://tests/fixtures/levels_v5.tsv"
# v0.1.0 reference values for minimum moves, visited states, shortest paths and finals.
const LEGACY := [
	[1,10,1,2], [2,10,2,1], [2,27,2,4], [3,33,4,1], [3,51,2,4], [3,47,1,4],
	[4,47,2,4], [3,30,4,2], [4,34,1,2], [5,13,2,1], [4,106,5,2], [5,62,2,3],
	[6,23,1,4], [7,49,1,1], [7,50,6,3], [8,38,3,1]
]

var _checks := 0
var _failures := 0
var _verified := 0
var _states := 0
var _turns := 0
var _previews := 0
var _hints := 0
var _quality := Quality.new()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var expected := Levels.COUNT
	if "--legacy" in args:
		expected = LEGACY.size()
	elif "--v2" in args:
		expected = Quality.V2_COUNT
	elif "--v4" in args:
		expected = Quality.BASE
	_test_geometry()
	_test_game()
	_test_data()
	_test_search()
	_test_delivery()
	_test_retreats()
	if "--unit" not in args:
		_test_campaign(expected)
		_check(_verified == expected, "all expected levels completed")
	print("Core: %d checks, %d failures. Replays: %d/%d, %d moves, %d states, %d previews." % [
		_checks, _failures, _verified, expected, _turns, _states, _previews
	])
	print("Validated hints in campaign: ", _hints)
	quit(0 if _failures == 0 else 1)


func _check(ok: bool, label: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		printerr("FAIL: " + label)


func _fixture() -> Dictionary:
	return {
		"size": Vector2i(5, 5),
		"start": [Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3)],
		"target": [Vector2i(2, 2), Vector2i(2, 1), Vector2i(2, 0), Vector2i(3, 0)],
		"socket": Rules.NO_SOCKET, "blocked": [], "limits": {}
	}


func _test_geometry() -> void:
	var level := _fixture()
	var cells: Array = level.start.duplicate()
	var right := Rules.preview(level, cells, 0, 1)
	_check(right.valid and right.cells == [
		Vector2i(2, 2), Vector2i(2, 3), Vector2i(1, 3), Vector2i(1, 4)
	], "clockwise tail coordinates")
	var left := Rules.preview(level, cells, 1, -1)
	_check(left.valid and left.cells == [
		Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 1)
	], "counterclockwise suffix and fixed prefix")
	_check(Geometry.connected(left.cells) and Geometry.connected(right.cells), "connected")
	_check(cells == level.start, "pure preview")
	_check(Rules.preview(level, right.cells, 0, -1).cells == cells, "inverse")
	_check(Rules.preview(level, cells, 1, 1).bad == [Vector2i(2, 2)], "overlap cell")
	_check(Rules.preview(level, cells, 1, 1).reason == "overlap", "overlap")
	_check(Rules.preview(level, cells, -1, 1).reason == "joint", "negative joint")
	_check(Rules.preview(level, cells, 3, 1).reason == "joint", "nonexistent joint")
	_check(Rules.preview(level, cells, 0, 0).reason == "direction", "invalid turn")
	var broken := cells.duplicate()
	broken[2] = Vector2i(4, 1)
	_check(Rules.preview(level, broken, 0, 1).reason == "chain", "disconnected")
	level.size = Vector2i(5, 4)
	var outside := Rules.preview(level, cells, 0, 1)
	_check(outside.reason == "bounds" and outside.bad == [Vector2i(1, 4)], "bounds")
	level.size = Vector2i(5, 5)
	level.blocked = [Vector2i(1, 3), Vector2i(1, 4)]
	var blocked := Rules.preview(level, cells, 0, 1)
	_check(blocked.reason == "blocked" and blocked.bad == level.blocked, "blocked cells")
	level.blocked = [Vector2i(3, 4)]
	_check(Rules.preview(level, cells, 0, 1).valid, "lift clears swept obstacle")
	level.limits = {"0": -1, "1": 1}
	_check(Rules.preview(level, cells, 0, 1).reason == "direction", "left only")
	_check(Rules.preview(level, cells, 1, -1).reason == "direction", "right only")
	_check(Rules.preview(level, cells, 0, -1).valid, "allowed direction")


func _test_game() -> void:
	var level := _fixture()
	var game := Game.new(level)
	_check(not game.won and not game.undo(), "fresh game")
	_check(game.turn(0, 1) and game.moves == 1, "turn")
	var after := game.cells.duplicate()
	_check(not game.turn(1, 1), "reject overlapping suffix")
	_check(game.cells == after and game.moves == 1 and not game.won, "atomic rejection")
	_check(game.turn(0, -1) and game.turn(1, -1) and game.moves == 3, "three turns")
	_check(game.undo() and game.cells == level.start and game.moves == 2, "undo")
	_check(game.undo() and game.cells == after and game.moves == 1, "undo twice")
	_check(game.undo() and not game.undo() and game.moves == 0, "history boundary")
	game.turn(0, 1)
	game.restart()
	_check(game.cells == level.start and not game.won and not game.undo(), "restart")
	_check(not Rules.won(level, level.start), "outside frame")
	level.target = level.start.duplicate()
	level.target.append(Vector2i(4, 4))
	_check(Rules.won(level, level.start), "spare target cells")
	level.socket = Vector2i(4, 4)
	_check(not Rules.won(level, level.start), "missing socket")
	level.socket = level.start[1]
	_check(not Rules.won(level, level.start), "wrong parcel on socket")
	level.socket = level.start.back()
	_check(Rules.won(level, level.start), "last on socket")


func _test_data() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/01.json"))
	raw.limits = {"0": -1.0, "1": 1.0}
	var decoded := Levels.decode(raw, 1)
	_check(not decoded.is_empty() and decoded.limits == {"0": -1, "1": 1}, "JSON limits")
	raw.limits = {"-1": 1}
	_check(Levels.decode(raw, 1).is_empty(), "reject unknown limit index")
	raw.limits = {}
	raw.blocked = [raw.start[0]]
	_check(Levels.decode(raw, 1).is_empty(), "reject starting on obstacle")
	raw.blocked = []
	raw.start[1][0] = 1.5
	_check(Levels.decode(raw, 1).is_empty(), "reject fractional coordinates")
	var a := _fixture()
	a.limits = {"0": 1}
	a.socket = Vector2i(3, 0)
	a.entry = Vector2i.LEFT
	a.blocked = [Vector2i(0, 1)]
	var b := _fixture()
	b.start = [Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 3), Vector2i(0, 3)]
	b.target = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2)]
	b.blocked = [Vector2i(4, 1)]
	b.socket = Vector2i(1, 0)
	b.entry = Vector2i.RIGHT
	b.limits = {"0": -1}
	_check(_layout_key(a) == _layout_key(b), "detect mirrored board")
	var rotated := _fixture()
	rotated.start = [Vector2i(2, 2), Vector2i(2, 3), Vector2i(1, 3), Vector2i(1, 4)]
	rotated.target = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 3)]
	rotated.blocked = [Vector2i(3, 0)]
	rotated.socket = Vector2i(4, 3)
	rotated.entry = Vector2i.UP
	rotated.limits = {"0": 1}
	_check(_layout_key(a) == _layout_key(rotated), "detect rotated board including entry")
	var signature := Quality._graph_key(Solver.solve(a, 10000, true).graph, 1)
	_check(signature == Quality._graph_key(Solver.solve(b, 10000, true).graph, -1),
		"match the full reflected decision graph after exchanging clockwise and counterclockwise")
	_check(signature == Quality._graph_key(Solver.solve(rotated, 10000, true).graph, 1),
		"match the full rotated decision graph without reversing turns")
	b.limits = {"0": 1}
	_check(_layout_key(a) != _layout_key(b), "distinguish directional constraints")


func _test_search() -> void:
	var level := Levels.load_level(1)
	_check(not level.is_empty(), "load first level")
	if level.is_empty():
		return
	var limit := Solver.solve(level, 1)
	_check(limit.status == "limit" and not limit.complete, "budget is inconclusive")
	_check(Solver.hint(level, level.start, 1) == {"status": "limit"}, "no unproven hint")
	var found := Solver.solve(level)
	_check(found.status == "solved" and found.complete and found.verified and found.path.size() == 1, "BFS")
	_check(not Solver.replay(level, [Vector2i(0, -1)]), "reject invalid route")
	_check(not Solver.replay(level, [Vector2i(0, 1)]), "reject unfinished route")
	_check(found.explored <= 12 and found.dead_ends == 0, "deduplicate and reverse search")
	level.limits = {"0": -1, "1": -1}
	level.blocked = [Vector2i(2, 0)]
	var impossible := Solver.solve(level)
	_check(impossible.status == "unsolvable" and impossible.complete, "exhaustion")
	_check(impossible.explored == 1 and impossible.dead_ends == 1, "blocked start")
	_check(Solver.hint(level, level.start) == {"status": "unsolvable"}, "no impossible hint")

	# A free two-link chain has 4 first directions and 3 second directions.
	# Turning it back on itself takes two quarter-turns either way.
	var free := _fixture()
	free.start = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)]
	free.target = [Vector2i(2, 2), Vector2i(1, 2), Vector2i(0, 2)]
	var reversal := Solver.solve(free)
	_check(reversal.explored == 12 and reversal.dead_ends == 0, "all 4 × 3 states")
	_check(reversal.path.size() == 2 and reversal.shortest_paths == 2, "two optimal paths")
	_check(reversal.shortest_finals == 1 and reversal.finals == 1, "one final placement")
	var simple := Solver.solve(Levels.load_level(2), 10000, true)
	var longer := Solver.solve(Levels.load_level(3), 10000, true)
	_check(Quality._paths_key(simple.graph, 1) == Quality._paths_key(longer.graph, -1),
		"mirrored optimal sequences in 02 and 03")
	_check(Quality._graph_key(simple.graph, 1) != Quality._graph_key(longer.graph, -1),
		"distinguish other legal choices")
	var a := Quality._optimal_edges(simple.graph)
	var b := Quality._optimal_edges(longer.graph)
	_check(Quality._intersects(a, b, -1), "match common route by reflection")
	_check(not Quality._intersects(a, b, 1), "distinguish unreflected routes")


func _test_retreats() -> void:
	# The short branch loses coverage, the next swaps two parcels, and
	# only the longest branch keeps the original occupants inside.
	var graph := [
		{"cells": [0,1,3], "distance": 2, "next": {"lose": 1, "swap": 2, "stay": 4}},
		{"cells": [0,3,4], "distance": 1, "next": {"finish": 7}},
		{"cells": [0,4,1], "distance": 2, "next": {"bend": 3}},
		{"cells": [0,3,2], "distance": 1, "next": {"finish": 7}},
		{"cells": [0,1,4], "distance": 3, "next": {"bend": 5}},
		{"cells": [0,2,4], "distance": 2, "next": {"turn": 6}},
		{"cells": [0,2,3], "distance": 1, "next": {"finish": 7}},
		{"cells": [0,1,2], "distance": 0, "next": {}}
	]
	var target := [0,1,2]
	_check(Quality.no_exit_path(target, graph, false) == ["swap", "bend", "finish"],
		"count can stay level while parcels swap")
	_check(Quality.no_exit_path(target, graph, true) == ["stay", "bend", "turn", "finish"],
		"keeping each parcel can take longer")
	graph[0].next.erase("stay")
	_check(Quality.no_exit_path(target, graph, true).is_empty(), "cannot preserve every parcel")
	graph[0].next.erase("swap")
	_check(Quality.no_exit_path(target, graph, false).is_empty(), "count must drop")


func _test_delivery() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/01.json"))
	raw.entry = [0, -1]
	_check(Levels.decode(raw, 1).is_empty(), "entry requires socket")
	raw.socket = [2, 2]
	var level := Levels.decode(raw, 1)
	_check(level.entry == Vector2i.UP, "north entry")
	var north := [Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)]
	var west := [Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2)]
	_check(Rules.delivery_ok(level, north) and Rules.won(level, north), "correct incoming link")
	_check(not Rules.delivery_ok(level, west) and not Rules.won(level, west), "wrong incoming link")
	_check(Solver.hint(level, north) == {"status": "won"}, "no hint after delivery")
	_check(Solver.hint(level, west).status == "solved", "wrong incoming link can be corrected")
	for entry in [[0, 0], [-1, -1], [0.5, 0], [0, 1], [0, -2]]:
		raw.entry = entry
		_check(Levels.decode(raw, 1).is_empty(), "entry must identify adjacent goal cell")
	for direction in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		level.entry = direction
		_check(Rules.delivery_ok(level, [level.socket + direction, level.socket]), "cardinal entry")
		_check(not Rules.delivery_ok(level, [level.socket - direction, level.socket]), "reverse link")


## v0.5.0 (2a2ef08) reproduced the v0.2 and v0.3 rows exactly.
## Its third fixture completes the baseline without duplicating those rows.
## All cover metrics, a route, normalized JSON, the action graph with
## board coordinates, and live hints from every sampled position.
func _baseline(path: String) -> Dictionary:
	var reference := {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return reference
	file.get_line()
	while file.get_position() < file.get_length():
		var row := file.get_csv_line("\t")
		if row.size() == 11:
			reference[int(row[0])] = row
	file.close()
	return reference


func _regression(level: Dictionary, result: Dictionary, hints: String, reference: Dictionary) -> void:
	var label := "2a2ef08 %03d " % level.id
	var row: PackedStringArray = reference.get(level.id, PackedStringArray())
	_check(row.size() == 11, label + "baseline present")
	if row.size() != 11:
		return
	var source := FileAccess.get_file_as_string("res://data/levels/%02d.json" % level.id)
	_check(source.replace("\r\n", "\n").sha256_text() == row[8], label + "level JSON")
	var metrics := [result.path.size(), result.explored, result.shortest_paths,
		result.shortest_finals, result.finals, result.silhouettes]
	for j in metrics.size():
		_check(metrics[j] == int(row[j + 1]), label + "BFS column %d" % (j + 1))
	_check(_route_text(result.path) == row[7], label + "recorded optimal route")
	var cells := PackedStringArray()
	for node in result.graph:
		cells.append(str(node.cells))
	var graph := Quality._graph_key(result.graph, 1) + "\n".join(cells)
	_check(graph.sha256_text() == row[9], label + "identical transitions, states and goals")
	_check(hints == row[10], label + "identical hints including ties")


func _test_campaign(count: int) -> void:
	var rows := PackedStringArray()
	var layouts := {}
	# A lossy text conversion can replace Turkish letters with question marks
	# inside words. Ordinary punctuation such as "Sağ mı, sol mu?" is fine.
	var corrupt := RegEx.create_from_string(r"\?(?=\S)|\x{FFFD}")
	var baseline := _baseline(BASELINE)
	_check(baseline.size() == Quality.V2_COUNT, "complete v0.2.0 baseline")
	baseline.merge(_baseline(V3_EXTENSION))
	_check(baseline.size() == Quality.BASE and Quality.BASE == 108, "complete v0.4.0 reference")
	baseline.merge(_baseline(V5_EXTENSION))
	_check(baseline.size() == 162, "complete v0.5.0 reference")
	if count == Levels.COUNT:
		_check(Levels.COUNT == 162 and Array(DirAccess.get_files_at("res://data/levels")).filter(
			func(path: String) -> bool: return path.ends_with(".json")).size() == 162, "162 JSON assets")
	for id in range(1, count + 1):
		var before := _failures
		var level := Levels.load_level(id)
		var name := "%03d" % id
		_check(not level.is_empty(), name + " definition")
		if level.is_empty():
			continue
		_check(corrupt.search(" ".join([level.title_tr, level.tip_tr, level.title_en, level.tip_en])) == null,
			name + " intact localized titles and tips")
		var signature := _layout_key(level)
		_check(not layouts.has(signature), name + " distinct including mirror and rotation")
		layouts[signature] = true
		var game := Game.new(level)
		_check(not game.won, name + " starts unsolved")
		var result := Solver.solve(level, 10000, true)
		_check(result.status == "solved" and result.complete and result.verified, name + " complete BFS")
		if result.status != "solved" or not result.complete:
			continue
		if id <= LEGACY.size():
			var metrics := [result.path.size(), result.explored, result.shortest_paths, result.finals]
			_check(level.entry == Vector2i.ZERO and metrics == LEGACY[id - 1], name + " v0.1.0 regression")
		_check(result.graph[0].distance == result.path.size(), name + " exact reverse distance")
		_check(_exact_costs(level, result.graph), name + " costs at every reachable state")
		var hints := _test_hints(level, result)
		_regression(level, result, hints, baseline)
		if id > Quality.BASE:
			_test_family(level, result)
		var seen := {}
		_walk(game, seen)
		_check(result.explored == seen.size(), name + " DFS/BFS state count")
		_check(game.moves == 0 and game.cells == level.start, name + " DFS rewind")
		_check(result.dead_ends == 0, name + " no irreversible traps")
		_replay(game, result.path)
		_test_shapes(level, result)
		var no_loss := Quality.no_exit_path(level.target, result.graph, false)
		var no_exit := Quality.no_exit_path(level.target, result.graph, true)
		if not no_loss.is_empty():
			_check(_replay_restricted(level, no_loss, false), name + " replay preserving count")
		if not no_exit.is_empty():
			_check(_replay_restricted(level, no_exit, true), name + " replay preserving individual parcels")
			_check(not no_loss.is_empty() and no_loss.size() <= no_exit.size(),
				name + " preserving parcels implies preserving count")
		if before != _failures:
			continue
		var geometry := level.duplicate()
		geometry.socket = Rules.NO_SOCKET
		geometry.entry = Vector2i.ZERO
		geometry.limits = {}
		var pure := _layout_key(geometry)
		geometry.blocked = []
		var frame := _layout_key(geometry)
		geometry.start = []
		geometry.socket = level.socket
		geometry.entry = level.entry
		_quality.record(level, result, pure, frame, _layout_key(geometry), no_loss, no_exit)
		if id in [108, 162]:
			_check(_quality.final_path.size() == result.path.size()
				and _quality.final_path[0].x != result.path[0].x
				and Solver.replay(level, _quality.final_path), name + " alternative final delivery")
			if before != _failures:
				continue
		_verified += 1
		_turns += result.path.size()
		_states += result.explored
		if id == Quality.BASE:
			_check([_turns, _states, _previews, _hints] == [908, 21443, 286208, 1179],
				"b9c0c2e replay, reachable states, preview and suggestion totals")
			_test_previous_routes()
		var row := "| %s · %s | %d | %d | %d | %d | %d | %d | %s |" % [
			name, level.title_tr, result.path.size(), result.explored,
			result.shortest_paths, result.shortest_finals, result.finals,
			result.silhouettes, _route_text(result.path)
		]
		print(row)
		rows.append(row)
	print("Distinct graphs: %d, optimal sets: %d. New choices: %d, independent: %d, first: %d, dependencies: %d." % [
		_quality.graphs.size(), _quality.optimal.size(), _quality.choice_count,
		_quality.independent_count, _quality.first_count, _quality.order_count])
	print("New deceptive openings: %d, multiple shapes: %d, mandatory drops: %d, nondecreasing: %d, preserved: %d. Directed goals: %d." % [
		_quality.temptations.size(), _quality.multiple_shapes.size(), _quality.retreats.size(),
		_quality.monotone.size(), _quality.keep_inside.size(), _quality.directed])
	if _verified == count and count >= Quality.V2_COUNT and _failures == 0:
		_check(_quality.graphs.size() == count, "distinct labelled action graphs")
		_check(Quality.unique_since(_quality.chains, 16), "distinct new bend patterns under rotation and reflection")
		_check(_quality.v2_first == 38 and _quality.v2_order == 38, "v2 opening and order decisions")
		_check(_quality.directed_shorter == _quality.directed and _quality.directed > 0, "entry changes the optimum")
		_check(_quality.v2_choices >= 15, "v2 different-joint counterfactuals")
		_check(_quality.v2_misleading == 23, "v2 misleading openings")
		_check(_quality.risk_ok and _quality.risks.size() == 3, "risk measurements")
	if _verified == Levels.COUNT and _failures == 0:
		_check([_turns, _states, _previews, _hints] == [1440, 34204, 458644, 1829],
			"2a2ef08 replay, reachable states, preview and suggestion totals")
		_test_new_routes()
	if _verified == Levels.COUNT and _failures == 0:
		_write_report(rows)


func _test_previous_routes() -> void:
	var misleading := 0
	for number in range(7, 13):
		if not _quality.routes.has(number):
			_check(false, "missing v0.4.0 route")
			continue
		var row: Dictionary = _quality.routes[number]
		_check(row.choices == 9 and row.order == 9 and row.retreats == 9,
			"v0.4.0 route %d cost, order and mandatory drop" % number)
		misleading += row.misleading
	_check(misleading == 36, "v0.4.0 misleading openings on 055–108")


func _test_family(level: Dictionary, result: Dictionary) -> void:
	var id: int = level.id
	_check(_quality.constraint_effects(level, result),
		"%03d obstacles, one-way joints and star change optimal cost where present" % id)
	if id >= 127 and id <= 135:
		_check(level.entry != Vector2i.ZERO and result.silhouettes > 1,
			"%03d directional delivery with alternative shapes" % id)
	elif id >= 136 and id <= 144:
		var root_node: Dictionary = result.graph[0]
		var expensive := false
		for next in root_node.next.values():
			if result.graph[next].distance + 1 > root_node.distance:
				expensive = true
		_check(root_node.next.size() >= 3 and expensive, "%03d opening costs differ" % id)
	elif id >= 145 and id <= 153:
		_check(level.start.size() == 8 and level.entry != Vector2i.ZERO and not level.blocked.is_empty(),
			"%03d maximum chain with obstacle and direction" % id)


func _test_new_routes() -> void:
	_check(Quality.unique_since(_quality.openings, Quality.BASE), "distinct opening cost sets")
	_check(_quality.independent_count >= 30, "30 different-joint detours without revisiting the prefix")
	_check(_quality.temptations.size() >= 15, "15 new misleading openings")
	_check(_quality.multiple_shapes.size() >= 12, "12 new levels with multiple occupied cell sets")
	_check(not _quality.retreats.is_empty() and not _quality.keep_inside.is_empty(),
		"both mandatory retreats and solutions preserving individual parcels")
	_check(not _quality.tip_first.is_empty() and not _quality.middle_first.is_empty(),
		"tip-first and centre-first optimal openings")
	_check(_quality.routes.size() == 18, "all route metrics")
	for number in _quality.routes:
		_check(_quality.routes[number].count == 9, "route %02d has nine verified puzzles" % number)


## Independently reconstruct the occupancy of every winning state. Play a
## representative route per shape through Game, including nonoptimal endings.
func _test_shapes(level: Dictionary, result: Dictionary) -> void:
	var shapes := {}
	for state in result.graph:
		if state.distance != 0:
			continue
		var shape: Array = state.cells.duplicate()
		shape.sort()
		if shapes.has(shape):
			continue
		shapes[shape] = true
		var game := Game.new(level)
		for move in state.path:
			if not game.turn(move.x, move.y):
				break
		_check(game.won and game.cells == state.cells and game.moves == state.path.size(),
			"%03d reachable winning shape %s" % [level.id, shape])
	_check(shapes.size() == result.silhouettes, "%03d distinct occupied sets" % level.id)


## Verify the search witness against Game using a bit per parcel. An exchange
## can preserve the count while dropping a previously set bit.
func _replay_restricted(level: Dictionary, path: Array, by_parcel: bool) -> bool:
	var game := Game.new(level)
	var mask := 0
	var total := 0
	for turn in range(-1, path.size()):
		if turn >= 0 and not game.turn(path[turn].x, path[turn].y):
			return false
		var next_mask := 0
		var next_total := 0
		for i in game.cells.size():
			if game.cells[i] in level.target:
				next_mask |= 1 << i
				next_total += 1
		if next_total < total or (by_parcel and (next_mask & mask) != mask):
			return false
		total = next_total
		mask = next_mask
	return game.won


## The minimum over successor costs is exactly one less than the current
## cost. Test this for the entire graph, with only true goals at zero.
func _exact_costs(level: Dictionary, graph: Array) -> bool:
	for state in graph:
		if Rules.won(level, state.cells):
			if state.distance != 0 or not state.next.is_empty():
				return false
			continue
		var best := graph.size()
		for id in state.next.values():
			best = mini(best, graph[id].distance)
		if best < 0 or best + 1 != state.distance:
			return false
	return true


## Canonical board under the eight axis-aligned rotations and reflections.
## Reflection also reverses the meaning of a clockwise-only restriction.
func _layout_key(level: Dictionary) -> String:
	var images := PackedStringArray()
	for x in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		for sign in [-1, 1]:
			var y := Vector2i(-x.y, x.x) * int(sign)
			var corner: Vector2i = x * (level.size.x - 1) + y * (level.size.y - 1)
			var origin := Vector2i(-mini(corner.x, 0), -mini(corner.y, 0))
			var image := [corner.abs()]
			for key in ["start", "target", "blocked"]:
				var transformed := []
				for cell in level[key]:
					transformed.append(origin + x * cell.x + y * cell.y)
				if key != "start":
					transformed.sort()
				image.append(transformed)
			var socket: Vector2i = level.socket
			image.append(null if socket == Rules.NO_SOCKET else origin + x * socket.x + y * socket.y)
			var entry: Vector2i = level.get("entry", Vector2i.ZERO)
			image.append(x * entry.x + y * entry.y)
			for joint in range(level.start.size() - 1):
				image.append(sign * level.limits.get(str(joint), 0))
			images.append(str(image))
	images.sort()
	return images[0]


## Sample every first choice, including detours, plus every step of the replay.
## Compare each forward hint to an independent reverse distance from all goals.
func _test_hints(level: Dictionary, result: Dictionary) -> String:
	var graph: Array = result.graph
	var outputs := PackedStringArray()
	var index := 0
	var sample: Array = graph[0].next.values()
	sample.append(index)
	for step in result.path:
		index = graph[index].next[step]
		if index not in sample:
			sample.append(index)
	for id in sample:
		var state: Dictionary = graph[id]
		var original: Array = state.cells.duplicate()
		var hint := Solver.hint(level, state.cells)
		_check(state.cells == original, "hint never moves parcels")
		if state.distance == 0:
			_check(hint == {"status": "won"}, "no automatic win move")
			outputs.append("0")
			continue
		_check(hint.status == "solved" and state.next.has(hint.get("move")), "valid live hint")
		if hint.status == "solved" and state.next.has(hint.move):
			var next: int = state.next[hint.move]
			_check(graph[next].distance == state.distance - 1, "hint reduces exact distance")
			outputs.append(str((hint.move.x + 1) * hint.move.y))
			_hints += 1
	# One-based positive joints turn right, negative joints turn left.
	return ",".join(outputs)


## Enumerate independently through Game, including invalid requests and undo.
## This catches divergences between the in-game API and the BFS transition graph.
func _walk(game: Game, seen: Dictionary) -> void:
	var original := game.cells.duplicate()
	seen[original] = true
	if game.won:
		return
	var moves := game.moves
	for joint in range(original.size() - 1):
		for dir in [-1, 1]:
			_previews += 1
			var preview := game.preview(joint, dir)
			_check(game.cells == original and game.moves == moves, "preview is read-only")
			var accepted := game.turn(joint, dir)
			_check(preview.valid == accepted, "prediction matches acceptance")
			if accepted:
				_check(game.moves == moves + 1 and game.cells == preview.cells, "destination")
				_check(game.cells[0] == game.level.start[0] and Geometry.connected(game.cells),
					"fixed anchor and Manhattan adjacency")
				if not seen.has(game.cells):
					_walk(game, seen)
				_check(game.undo(), "undo branch")
			else:
				_check(not preview.bad.is_empty() and not preview.reason.is_empty(), "explain")
			_check(game.moves == moves and game.cells == original and not game.won,
				"unchanged after rejection or undo")


func _replay(game: Game, path: Array) -> void:
	for move in path:
		_check(not game.won, "no early win")
		var preview := game.preview(move.x, move.y)
		_check(preview.valid and game.turn(move.x, move.y), "replay turn accepted")
		_check(game.cells == preview.cells, "replay matches preview")
	_check(game.moves == path.size() and game.won and Rules.won(game.level, game.cells),
		"real game confirms solution")
	_check(not game.turn(0, 1), "winning state is terminal")
	_check(game.undo() and not game.won, "undo winning move")
	game.restart()
	_check(game.cells == game.level.start and game.moves == 0 and not game.won,
		"restart after replay")


func _route_text(path: Array) -> String:
	var steps := PackedStringArray()
	for move in path:
		steps.append("%d%s" % [move.x + 1, "↻" if move.y == 1 else "↺"])
	return " ".join(steps)


func _write_report(rows: PackedStringArray) -> void:
	var body := """# KIVRIM KARGO · v0.7.0-rc2 · Çözüm ve karar analizi

Godot %s ile %d/%d bölüm doğrulandı. BFS toplam %d ayrı durum inceledi.
Her bölümden bir en kısa çözüm seçildi ve bu çözümler gerçek oyun kodunda
toplam %d hamlede yeniden oynandı. Başlangıçtan
erişilen tüm durumlarda %d yön ve eklem seçiminin önizlemesi, hamle sonucu
ve geri alma davranışı denetlendi. Dönüş ve yansımalar hesaba katıldığında
aynı düzeni tekrarlayan bölüm bulunmadı.

**162 bölümün tamamı korundu.** Her bölüm için v0.5.0 (`2a2ef08`) ile
karşılaştırılan JSON özeti, altı BFS ölçümü, örnek çözüm, tüm erişilebilir
konumlar, geçerli hamleler ve kazanma durumları aynı kaldı. JSON özetinde
satır sonları eşitlendi. v0.5.0 kaynaklarından yeniden hesaplanan ilk
108 satır önceki referanslarla bire bir eşleşti. 001–054 için
[`levels_v2.tsv`](../tests/fixtures/levels_v2.tsv), 055–108 için
[`levels_v3.tsv`](../tests/fixtures/levels_v3.tsv), 109–162 için
[`levels_v5.tsv`](../tests/fixtures/levels_v5.tsv) kullanıldı.

İpuçları başlangıçta, her geçerli ilk hamleden sonra ve örnek yolların
devamında sınandı. Önerilen %d hamlenin her biri kalan en az hamle sayısını
bir azalttı. Her örnekte eklem ve dönüş yönü v0.5.0 ile aynı kaldı.

Eklemler sabit paketten başlayarak oyunda ve bu raporda 1'den, kodda 0'dan
sayılır. ↻ sağa, ↺ sola 90° dönüşü gösterir.

%s

## Bölümlere göre çözümler

| Bölüm | En az hamle | Durum | En kısa yol sayısı | En az hamlede son düzen | Tüm son düzenler | Şekil | Örnek çözüm |
|---|---:|---:|---:|---:|---:|---:|---|
%s

Örneklerin her biri en az hamlede kazanır. Aynı son düzene farklı yollardan
ulaşılabilir. Tabloda en az hamlede ulaşılan
düzen sayısı ile hamle sınırı olmadan ulaşılan toplam düzen sayısı ayrı verildi.
**Şekil** sütunu paket sırasını göz ardı ederek farklı dolu hücre kümelerini sayar.
Çözücü hedefe ulaştığı dalda yeni hamle aramaz. Kazanılan durumlardan geriye doğru
yapılan taramada geri alma ya da yeniden başlatma gerektiren çıkmaz bulunmadı.

%s

Otomatik doğrulama çözülebilirliği gösterir. İnsanlar için zorluk dengesi,
ipuçları ve dokunmatik kullanım ayrıca oyun testinde değerlendirilmelidir.

Raporu yeniden üretmek için proje kökünde şu komutu çalıştırın.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . -s res://tests/core_tests.gd
```
""" % [Engine.get_version_info().string, _verified, Levels.COUNT, _states, _turns,
		_previews, _hints, _quality.summary(), "\n".join(rows), _quality.report()]
	var file := FileAccess.open(REPORT, FileAccess.WRITE)
	_check(file != null, "open report")
	if file == null:
		return
	file.store_string(body)
	file.close()
	_check(FileAccess.get_file_as_string(REPORT) == body, "complete report")
