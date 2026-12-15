extends SceneTree
## Run with --headless --path . -s res://tests/ui_tests.gd after asset import.
## Input goes through the viewport. Only the animation clock is driven manually.
const Main = preload("res://scenes/main.tscn")
const Solver = preload("res://scripts/core/solver.gd")
const Levels = preload("res://scripts/core/levels.gd")
const Rules = preload("res://scripts/core/rules.gd")
const Copy = preload("res://scripts/ui/strings.gd")
const SIZES := [Vector2(360, 640), Vector2(720, 1280), Vector2(1080, 1920), Vector2(1080, 2400)]
const MOUSE := -1

var _save := "user://ui-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
var main
var ui
var checks := 0
var failures := 0
var wins := 0
var turns := 0
var layouts := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var probe := Main.instantiate()
	var attached := probe.get_script() != null
	probe.free()
	if not attached:
		printerr("FAIL: Main scene has no controller. Check the exported scene cache.")
		quit(1)
		return
	await _launch()
	await _controls()
	if failures == 0:
		await _preferences()
	if failures == 0:
		await _campaign()
	_check(wins == Levels.COUNT, "campaign complete")
	main.free()
	for suffix in ["", ".tmp", ".bak"]:
		var path := ProjectSettings.globalize_path(_save + suffix)
		if FileAccess.file_exists(path):
			_check(DirAccess.remove_absolute(path) == OK, "remove scratch profile")
	print("UI: %d checks, %d failures. %d/%d levels, %d solution moves, %d layouts." % [
		checks, failures, wins, Levels.COUNT, turns, layouts])
	quit(0 if failures == 0 else 1)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _launch() -> void:
	if is_instance_valid(main):
		main.free()
	main = Main.instantiate()
	main.profile_path = _save
	root.add_child(main)
	ui = main.screen
	ui.set_process(false)
	await process_frame
	await process_frame
	_check(ui.page == "home" and "play" in ui.ink.hits, "home drew")


func _send(at: Vector2, down: bool, finger := 0) -> void:
	var event
	if finger == MOUSE:
		event = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
	else:
		event = InputEventScreenTouch.new()
		event.index = finger
	event.position = ui.get_global_transform_with_canvas() * at
	event.pressed = down
	root.push_input(event, true)


func _point(key: Variant) -> Vector2:
	if key is int:
		return ui.play_view.board.joint_centers[key]
	if key not in ui.ink.hits:
		_check(false, "%s missing on %s" % [key, ui.page])
		return Vector2.ZERO
	return ui.ink.hits[key].get_center()


func _tap(key: Variant, finger := 0) -> void:
	var at := _point(key)
	_send(at, true, finger)
	_send(at, false, finger)
	await process_frame


func _controls() -> void:
	await _tap("levels", MOUSE)
	_check(ui.profile.unlocked == 1 and "level_02" not in ui.ink.hits, "locked choices")
	if failures:
		return
	var locked := _point("level_01") + Vector2(218, 0)
	_send(locked, true)
	_send(locked, false)
	_check(ui.page == "levels", "locked tile ignores taps")
	await _tap("next_levels")
	_check(ui.menus.level_page == 1 and "level_19" not in ui.ink.hits, "second page locked")
	await _tap("prev_levels")
	await _tap("level_01")
	_check(ui.page == "play" and "left" not in ui.ink.hits, "choose before turning")
	if failures:
		return
	_send(_point(0), true)
	await _tap(1, 1)
	_check(ui.selected == -1, "second finger ignored")
	_send(_point(0), false)
	await process_frame
	_check(ui.selected == 0, "first finger owns gesture")
	await _tap("left")
	var start: Array = ui.game.level.start
	_check(ui.motion.invalid.get("reason") == "bounds" and ui.motion.invalid.bad == [Vector2i(1, -1)],
		"invalid destination")
	_check(ui.game.cells == start and ui.game.moves == 0, "invalid unchanged")
	ui._process(2.0)
	for action in ["undo", "restart"]:
		await _tap(0, MOUSE)
		await _tap("right")
		ui._process(0.15)
		await _tap("right", MOUSE)
		await _tap("hint")
		_check(ui.game.moves == 1 and ui.motion.old == start and ui.motion.lift() > 0,
			"duplicate input while lifting")
		_check(ui.suggestion.is_empty(), "hint ignored during turn")
		await _tap(action)
		_check(ui.game.cells == start and ui.game.moves == 0 and ui.selected == -1
			and not ui.motion.busy() and ui.motion.old.is_empty(), action + " mid-turn")
	await _tap("help")
	await _tap("back_ok")
	_check(ui.page == "play", "return from game help")
	await _tap("hint")
	_check(ui.selected == 1 and ui.suggestion.move == Vector2i(1, 1) and ui.game.moves == 0,
		"free suggestion never rotates on its own")
	ui._hint(1)
	await process_frame
	_check(ui.selected == -1 and not ui.suggestion.has("move") and ui.suggestion.status == "limit"
		and ui.play_view.tip_text == ui.words.t("no_hint"), "no stale advice on search limit")
	await _tap("back")


func _preferences() -> void:
	for key in Copy.COPY:
		var pair: Array = Copy.COPY[key]
		_check(pair.size() == 2 and not pair[0].is_empty() and not pair[1].is_empty()
			and pair[0].count("%") == pair[1].count("%"), "two languages " + key)
	for key in ["settings", "en", "sound", "animations", "help", "back"]:
		await _tap(key, MOUSE)
	_check(ui.page == "settings", "return from settings help")
	await _launch()
	_check(ui.words.t("play") == "Play" and not ui.sound.enabled and not ui.motion.enabled,
		"preferences reloaded")
	await _tap("play")
	await _tap(0)
	await _tap("right")
	ui._process(0.1)
	await _tap("right")
	await _tap("left", MOUSE) # Otherwise valid reversal inside the repeat guard.
	_check(ui.game.moves == 1 and ui.motion.old.is_empty() and ui.motion.busy() and ui.motion.invalid.is_empty(),
		"rapid repeat blocked without animation")
	ui._process(0.3)
	await _tap("hint")
	_check(ui.game.moves == 1 and ui.suggestion.has("move")
		and ui.game.preview(ui.selected, ui.suggestion.move.y).valid, "hint after non-optimal move")
	_check(ui.play_view.tip_text.begins_with("Turn joint "), "English hint")
	await _tap(0)
	await _tap("left", MOUSE)
	_check(ui.game.moves == 2 and ui.game.cells == ui.game.level.start, "guard expires")
	for key in ["back", "settings", "animations", "tr", "back", "play"]:
		await _tap(key)


func _campaign() -> void:
	for id in range(1, Levels.COUNT + 1):
		await _tap(0)
		for viewport_size in SIZES:
			main.size = viewport_size
			await process_frame
			_check_layout(viewport_size, id)
		main.size = [Vector2(360, 800), Vector2(720, 1280), Vector2(600, 800), Vector2(360, 640)][id % 4]
		await process_frame
		_check(ui.page == "play" and ui.game.level.id == id and ui.game.moves == 0, "level %d" % id)
		if id == 6:
			await _tap(1)
			_check(ui.play_view.tip_text == ui.words.t("lift_path"), "swept obstacle tip")
		if id == 14:
			_check(ui.play_view.tip_text == ui.words.t("make_room"), "explain temporary exit")
		if id == 37:
			await _wrong_entry()
		var solution := Solver.solve(ui.game.level)
		var original: Array = ui.game.cells.duplicate()
		await _tap("hint")
		_check(ui.suggestion.move == solution.path[0] and ui.selected == solution.path[0].x
			and ui.game.moves == 0 and original == ui.game.cells, "hint from start %d" % id)
		if ui.game.cells.size() >= 6:
			var idx: int = ui.game.cells.size() - 2
			await _tap("joint_%d" % idx)
			_check(ui.selected == idx and ui.suggestion.is_empty(), "number selector overrides hint")
		for step in solution.path:
			var board = ui.play_view.board
			var cells: Array = ui.game.cells
			var center: Vector2 = (board.at(cells[step.x]) + board.at(cells[step.x + 1])) / 2
			_check(_point(step.x).is_equal_approx(center), "joint matches game state")
			await _tap(step.x, MOUSE if turns % 2 else 0)
			_check(ui.selected == step.x, "joint selected")
			var expected: Dictionary = ui.game.preview(step.x, step.y)
			await _tap("left" if step.y == -1 else "right", 0 if turns % 2 else MOUSE)
			turns += 1
			_check(expected.valid and ui.game.cells == expected.cells, "UI matches preview")
			_check(ui.suggestion.is_empty(), "turn clears hint")
			if ui.game.won:
				ui._process(0.85)
				await process_frame
				_check(ui.page == "play" and ui.motion.lid() > 0, "delivery before panel")
			ui._process(1.0)
			await process_frame
			if failures:
				return
		_check(ui.page == "win" and ui.profile.best.get(str(id)) == solution.path.size(), "result")
		_check(id in ui.profile.completed and ui.profile.unlocked == mini(id + 1, Levels.COUNT), "unlock")
		if failures:
			return
		wins += 1
		await _tap("next" if id < Levels.COUNT else "replay")
	_check(ui.page == "play" and ui.game.moves == 0 and not ui.game.won, "replay")
	await _launch()
	await _tap("levels")
	_check(ui.profile.completed.size() == Levels.COUNT and ui.profile.best.size() == Levels.COUNT, "progress reloaded")
	_check(ui.menus.level_page == 2 and "next_levels" not in ui.ink.hits, "final page")
	await _tap("level_54")
	_check(ui.game.level.id == 54 and ui.selected == -1, "final level accessible")
	await _tap("back")
	await _tap("levels")
	await _tap("prev_levels")
	_check("level_19" in ui.ink.hits and "level_36" in ui.ink.hits, "middle page")
	await _tap("prev_levels")
	await _tap("level_16")
	_check(ui.game.level.id == 16 and ui.selected == -1, "legacy finale accessible")


func _wrong_entry() -> void:
	# In the teaching level this move reaches the star from the wrong side.
	await _tap(1)
	await _tap("left")
	ui._process(1.8)
	await process_frame
	var game = ui.game
	_check(game.cells.all(func(p): return p in game.level.target) and game.cells.back() == game.level.socket,
		"directed example reaches frame and star")
	_check(not game.won and not Rules.delivery_ok(game.level, game.cells) and ui.page == "play"
		and ui.profile.unlocked == 37, "incorrect approach never unlocks next")
	_check(ui.play_view.tip_text == ui.words.t("above"), "wrong side explained")
	await _tap("hint")
	_check(ui.suggestion.has("move") and game.preview(ui.selected, ui.suggestion.move.y).valid
		and game.moves == 1, "recovery hint for wrong side")
	await _tap("undo")
	_check(game.moves == 0 and ui.suggestion.is_empty(), "undo clears hint")


func _check_layout(viewport_size: Vector2, id: int) -> void:
	var tag := "%d @ %s " % [id, viewport_size]
	var board = ui.play_view.board
	var bounds := Rect2(Vector2.ZERO, viewport_size).grow(1)
	var frame := Rect2(ui.position, ui.size * ui.scale)
	_check(bounds.encloses(frame), tag + "safe region")
	var area := Rect2(Vector2.ZERO, ui.size)
	var grid: Rect2 = board.field.grow(26)
	_check(area.encloses(grid) and not grid.intersects(ui.play_view.tip_rect), tag + "grid within play area")
	var zones: Array = ui.ink.hits.values()
	_check("left" in ui.ink.hits and "right" in ui.ink.hits and "hint" in ui.ink.hits,
		tag + "all moves and hint available")
	for j in zones.size():
		var zone: Rect2 = zones[j]
		_check(area.encloses(zone) and not grid.intersects(zone) and not ui.play_view.tip_rect.intersects(zone),
			tag + "button bounds")
		for other in range(j):
			_check(not zone.intersects(zones[other]), tag + "independent touch areas")
	for j in board.joint_centers.size():
		var center: Vector2 = board.joint_centers[j]
		_check(ui._hit(center) == "joint_%d" % j and board.field.has_point(center), tag + "joint reachable")
	if ui.game.level.entry != Vector2i.ZERO:
		var loc: Vector2 = board.at(ui.game.level.socket + ui.game.level.entry)
		_check(board.field.grow(-board.step * 0.3).has_point(loc), tag + "entry arrow visible")
	layouts += 1
