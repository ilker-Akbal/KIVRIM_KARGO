extends SceneTree
## Run with --headless --path . -s res://tests/ui_tests.gd after asset import.
## Input goes through the viewport. Only the animation clock is driven manually.
const Main = preload("res://scenes/main.tscn")
const Solver = preload("res://scripts/core/solver.gd")
const MOUSE := -1

var _save := "user://ui-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
var main
var ui
var checks := 0
var failures := 0
var wins := 0
var turns := 0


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
	_check(wins == 16, "campaign complete")
	main.free()
	for suffix in ["", ".tmp", ".bak"]:
		var path := ProjectSettings.globalize_path(_save + suffix)
		if FileAccess.file_exists(path):
			_check(DirAccess.remove_absolute(path) == OK, "remove scratch profile")
	print("UI: %d checks, %d failures. %d/16 levels, %d solution moves." % [
		checks, failures, wins, turns])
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
	var locked := _point("level_01") + Vector2(162, 0)
	_send(locked, true)
	_send(locked, false)
	_check(ui.page == "levels", "locked tile ignores taps")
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
		_check(ui.game.moves == 1 and ui.motion.old == start and ui.motion.lift() > 0,
			"duplicate input while lifting")
		await _tap(action)
		_check(ui.game.cells == start and ui.game.moves == 0 and ui.selected == -1
			and not ui.motion.busy() and ui.motion.old.is_empty(), action + " mid-turn")
	await _tap("help")
	await _tap("back_ok")
	_check(ui.page == "play", "return from game help")
	await _tap("back")


func _preferences() -> void:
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
	await _tap("left", MOUSE)
	_check(ui.game.moves == 2 and ui.game.cells == ui.game.level.start, "guard expires")
	for key in ["back", "settings", "animations", "tr", "back", "play"]:
		await _tap(key)


func _campaign() -> void:
	for id in range(1, 17):
		main.size = [Vector2(360, 800), Vector2(720, 1280), Vector2(600, 800)][id % 3]
		await process_frame
		_check(ui.page == "play" and ui.game.level.id == id and ui.game.moves == 0, "level %d" % id)
		var solution := Solver.solve(ui.game.level)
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
			if ui.game.won:
				ui._process(0.85)
				await process_frame
				_check(ui.page == "play" and ui.motion.lid() > 0, "delivery before panel")
			ui._process(1.0)
			await process_frame
			if failures:
				return
		_check(ui.page == "win" and ui.profile.best.get(str(id)) == solution.path.size(), "result")
		_check(id in ui.profile.completed and ui.profile.unlocked == mini(id + 1, 16), "unlock")
		if failures:
			return
		wins += 1
		await _tap("next" if id < 16 else "replay")
	_check(ui.page == "play" and ui.game.moves == 0 and not ui.game.won, "replay")
	await _launch()
	await _tap("levels")
	_check(ui.profile.completed.size() == 16 and ui.profile.best.size() == 16, "progress reloaded")
	await _tap("level_16")
	_check(ui.game.level.id == 16 and ui.selected == -1, "final level accessible")
