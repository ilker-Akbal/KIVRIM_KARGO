extends SceneTree
## Drive the real board draw callback, plus the visual clock independently of
## frame rate. The Ink probe records actual glyphs and contours, not screenshots.
const Board = preload("res://scripts/ui/board.gd")
const Motion = preload("res://scripts/ui/motion.gd")
const Game = preload("res://scripts/core/game.gd")
const Levels = preload("res://scripts/core/levels.gd")
const Rules = preload("res://scripts/core/rules.gd")
const Ink = preload("res://scripts/ui/ink.gd")

const AREA := Rect2(50, 260, 620, 492)
var checks := 0
var failures := 0
var canvas := Control.new()
var ink: ProbeInk
var board: Board
var motion := Motion.new()
var game: Game
var selected := -1


class ProbeInk extends Ink:
	var icons: Array[String] = []
	var arrows: Array[Vector2] = []
	var highlights := 0
	var seal_visible := false

	func _init(target: Control) -> void:
		super(target)

	func reset() -> void:
		icons.clear()
		arrows.clear()
		highlights = 0
		seal_visible = false

	func box(r: Rect2, color: Color, radius: float, border := Color.TRANSPARENT, width := 0) -> void:
		if color == Ink.HONEY or color == Color("#ffcf00"):
			highlights += 1
		super.box(r, color, radius, border, width)

	func icon(name: String, p: Vector2, s: float, col: Color) -> void:
		icons.append(name)
		if name == "check":
			seal_visible = true
		super.icon(name, p, s, col)

	func arrow(p: Vector2, direction: Vector2, length: float, color: Color, width: float) -> void:
		arrows.append(direction)
		super.arrow(p, direction, length, color, width)


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, context: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + context)


func _run() -> void:
	canvas.size = Vector2(720, 1280)
	root.add_child(canvas)
	ink = ProbeInk.new(canvas)
	board = Board.new(ink)
	_clock()
	_geometry()
	canvas.draw.connect(_draw_board)
	await _visuals()
	canvas.free()
	print("Board & motion: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _clock() -> void:
	_check(Motion.TURN >= 0.18 and Motion.TURN <= 0.28, "normal fold duration")
	var m := Motion.new()
	var snapshot := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]
	for dir in [-1, 1]:
		m.begin(snapshot, 0, dir, false)
		_check(m.busy() and m.angle() == 0 and m.lift() == 0, "preparation starts on the ground")
		m.tick(0.028)
		_check(m.accent() > 0 and m.lift() > 0 and m.angle() == 0, "highlight and lift before rotation")
		m.tick(0.122)
		_check(m.busy() and m.lift() > 0.9 and m.angle() * dir > 0 and absf(m.angle()) < PI / 2, "rotating above board")
		m.tick(Motion.LAND_AT - m.elapsed)
		_check(is_zero_approx(m.lift()) and is_equal_approx(m.angle(), dir * PI / 2), "quarter turn on contact")
		m.tick(0.02)
		_check(m.seat() > 0.8 and m.busy(), "short landing compression")
		m.tick(Motion.TURN - m.elapsed)
		_check(m.old.is_empty() and is_zero_approx(m.seat()) and m.busy(), "settled during repeat guard")
		m.tick(0.02)
		_check(not m.busy(), "repeat guard expires")
	m.begin(snapshot, 1, 1, true)
	_check(not m.tick(0.85) and m.lid() > 0.0, "winning turn closes lid before results")
	_check(m.tick(0.5) and not m.tick(0.5), "one result even after long frames")
	m.begin(snapshot, 1, 1, true)
	m.tick(0.1)
	m.clear()
	_check(not m.tick(2) and not m.busy() and m.lid() == 0, "skip cancels pending result")
	m.enabled = false
	m.begin(snapshot, 0, -1, false)
	_check(m.busy() and m.old.is_empty() and m.lift() == 0, "immediate pose, guarded input")
	m.tick(0.15)
	_check(m.busy(), "no accidental double turn with animation off")
	m.begin(snapshot, 1, 1, true)
	_check(m.tick(0.0) and not m.tick(0.0) and m.lid() == 0, "instant one-shot result")


func _geometry() -> void:
	var seen := {}
	var valid := 0
	for id in range(1, Levels.COUNT + 1):
		game = Game.new(Levels.load_level(id))
		board.layout(AREA, game)
		var tag := "level %d " % id
		var start := game.cells
		var area := 0.0
		for run in board._runs:
			area += run.get_area()
		_check(is_equal_approx(area, board.step * board.step * game.level.target.size()), tag + "lid respects frame area")
		for joint in range(start.size() - 1):
			_check(board.nearest(board.joint_centers[joint]) == joint, tag + "joint hit at rendered centre")
			for dir in [-1, 1]:
				var result := game.preview(joint, dir)
				var context := tag + "joint %d dir %d " % [joint, dir]
				_check(board.preview(game, joint, dir) == result, context + "display cache matches game")
				if result.reason == "direction":
					_check(board.marker_kind(result, start[joint]) == "direction", context + "direction marker")
					seen.direction = true
					continue
				for idx in range(joint + 1, start.size()):
					var cell: Vector2i = result.cells[idx]
					var kind := board.marker_kind(result, cell)
					if not kind.is_empty():
						seen[kind] = true
					if cell in result.bad:
						var expected := "overlap"
						if not Rect2i(Vector2i.ZERO, game.level.size).has_point(cell):
							expected = "bounds"
						elif cell in game.level.blocked:
							expected = "blocked"
						_check(kind == expected, context + "individual failure classification")
					elif result.valid:
						var mark := board.marker_position(cell, dir)
						_check(kind == "landing" and mark.distance_to(board.at(cell)) < board.step * 0.4, context + "preview in exact landing tile")
					else:
						_check(kind.is_empty(), context + "no false landing for rejected turns")
				if not result.valid:
					continue
				valid += 1
				_check(game.turn(joint, dir) and game.cells == result.cells, context + "preview agrees with committed cells")
				_check(board.preview(game, joint, dir) == game.preview(joint, dir), context + "new state invalidates preview")
				motion.begin(start, joint, dir, game.won)
				_check(_matches(board.positions(game, motion), start), context + "first frame uses old pose")
				motion.tick(0.125)
				var mid := board.positions(game, motion)
				var rigid := true
				for idx in mid.size():
					if idx <= joint:
						rigid = rigid and mid[idx].is_equal_approx(board.at(start[idx]))
					elif idx > joint + 1:
						rigid = rigid and is_equal_approx(mid[idx].distance_to(mid[idx - 1]), board.step)
				var flex := absf(mid[joint + 1].distance_to(mid[joint]) - board.step)
				_check(rigid and flex <= board.step * 0.11, context + "fixed prefix, rigid group, flexible pivot")
				_check(_arc_fits(), context + "moving parcels fit without stretching or clipping")
				motion.tick(Motion.GUARD)
				_check(_matches(board.positions(game, motion), result.cells), context + "final pose agrees with preview")
				_check(game.undo() and game.cells == start, context + "restore snapshot")
				_check(board.preview(game, joint, dir) == result, context + "undo invalidates preview")
				motion.clear()
	_check(valid > Levels.COUNT, "both directions exercised across campaign")
	for kind in ["direction", "overlap", "bounds", "blocked", "landing"]:
		_check(kind in seen, "campaign contains " + kind)


func _arc_fits() -> bool:
	var safe := AREA.grow(33)
	for t in [0.0, 0.062, 0.094, 0.125, 0.156, 0.188, Motion.LAND_AT]:
		motion.elapsed = t
		var points := board.positions(game, motion)
		var view := board._motion_view(points, motion)
		if view != Transform2D.IDENTITY and (t == 0.0 or t == Motion.LAND_AT or game.level.id == 1):
			return false
		if view.x.x != view.y.y or view.x.y != 0.0 or view.y.x != 0.0 or view.x.x <= 0.0:
			return false
		# Check the four rounded case corners separately from the fit calculation.
		var side := board.step * (0.778 + motion.lift() * 0.042)
		var margin := side * 0.293 * view.x.x
		var inset := safe.grow(-margin)
		for j in range(motion.pivot + 1, points.size()):
			for corner in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				var p: Vector2 = points[j] + corner.rotated(motion.angle()) * side * 0.318
				if not inset.has_point(view * p):
					return false
	return true


func _matches(points: PackedVector2Array, cells: Array) -> bool:
	for idx in cells.size():
		if not points[idx].is_equal_approx(board.at(cells[idx])):
			return false
	return true


func _draw_board() -> void:
	ink.reset()
	board.layout(AREA, game)
	board.render(game, selected, motion, 0.1)


func _frame() -> void:
	canvas.queue_redraw()
	await process_frame
	await process_frame


func _visuals() -> void:
	game = Game.new(Levels.load_level(1))
	selected = 1
	for hc in [false, true]:
		ink.high_contrast = hc
		await _frame()
		_check("lock" in ink.icons, "fixed parcel lock drawn")
		_check("left" in ink.icons and "right" in ink.icons, "both preview glyphs drawn")
		_check(ink.highlights == 1, "only moving suffix outlined")
		var cell: Vector2i = game.cells[1]
		var left := board.marker_position(cell, -1)
		var right := board.marker_position(cell, 1)
		_check(left.x < right.x and left.y < right.y, "opposite corners at a shared landing")
	ink.high_contrast = false
	selected = 0
	motion.reject(game.preview(0, -1), 0, -1)
	motion.tick(0.05)
	await _frame()
	_check("close" in ink.icons and "left" in ink.icons and motion.shift() != 0, "edge stop and attempted direction")
	_check(game.moves == 0 and game.cells == game.level.start, "nudge does not enter history")
	motion.tick(Motion.INVALID)
	_check(motion.invalid.is_empty() and motion.shift() == 0, "temporary warning cleared")
	motion.enabled = false
	var instant := game.cells
	game.turn(0, 1)
	motion.begin(instant, 0, 1, false)
	await _frame()
	_check(_matches(board.positions(game, motion), game.cells) and motion.busy(),
		"without motion the first draw immediately shows final cells")
	game.restart()
	motion.clear()
	motion.enabled = true
	for action in ["undo", "restart"]:
		var old := game.cells
		game.turn(0, 1)
		motion.begin(old, 0, 1, false)
		motion.tick(0.125)
		await _frame()
		_check(ink.highlights == 2 and "lock" in ink.icons, "lifted parcels and grounded anchor drawn")
		if action == "undo":
			game.undo()
		else:
			game.restart()
		motion.clear()
		_check(_matches(board.positions(game, motion), old) and not motion.busy(), action + " cancels airborne pose")
	selected = 1
	var snapshot := game.cells
	game.turn(1, 1)
	motion.begin(snapshot, 1, 1, game.won)
	motion.tick(Motion.TURN + 0.24)
	await _frame()
	_check(not ink.seal_visible and motion.lid() > 0, "lid closes before seal")
	motion.tick(Motion.STAMP_AT - motion.elapsed + 0.01)
	await _frame()
	_check(ink.seal_visible, "stamp coincides with delivery cue")
	motion.clear()
	game = Game.new(Levels.load_level(6))
	selected = 3
	var blocked := game.preview(selected, 1)
	motion.reject(blocked, selected, 1)
	motion.tick(0.045)
	await _frame()
	_check(ink.icons.count("blocked") == 2 and "right" in ink.icons,
		"blocked landing preserves the obstacle and adds the attempted direction")
	var nudged := board.positions(game, motion)
	_check(nudged[0] == board.at(game.cells[0]) and nudged[-1] != board.at(game.cells[-1]),
		"only the offending parcel is nudged")
	motion.clear()
	selected = -1
	game = Game.new(Levels.load_level(12))
	var before := game.cells
	game.turn(1, -1)
	board.layout(AREA, game)
	var normal := board.step
	var anchors := board.joint_centers.duplicate()
	motion.begin(before, 1, -1, game.won)
	motion.tick(0.125)
	await _frame()
	var fit := board._motion_view(board.positions(game, motion), motion)
	_check(fit.x.x < 1.0 and board.step == normal and board.joint_centers == anchors,
		"long arc fits the display without changing the grid or input geometry")
	motion.clear()
	for id in [37, 54, 73, 84, 108]:
		game = Game.new(Levels.load_level(id))
		ink.high_contrast = id == 108
		await _frame()
		_check(ink.arrows == [-Vector2(game.level.entry)], "entry arrow points toward star %d" % id)
		if id == 37:
			game.turn(1, -1)
			await _frame()
			_check(not game.won and game.cells.back() == game.level.socket and ink.arrows.size() == 1,
				"wrong final link retains arrow")
