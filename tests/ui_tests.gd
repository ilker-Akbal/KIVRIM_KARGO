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
	await _locked_menus()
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
	await _tap("routes", MOUSE)
	_check("route_1" in ui.ink.hits and "route_2" not in ui.ink.hits, "future routes locked")
	await _tap("route_1")
	_check(ui.profile.unlocked == 1 and "level_02" not in ui.ink.hits, "locked choices")
	if failures:
		return
	var locked := _point("level_01") + Vector2(218, 0)
	_send(locked, true)
	_send(locked, false)
	_check(ui.page == "levels", "locked tile ignores taps")
	await _tap("next_levels")
	_check(ui.menus.route == 2 and "level_10" not in ui.ink.hits, "second page locked")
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
	_check(ui.page == "levels", "back returns to selected route")
	await _tap("back")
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
	_check(ui.words.t("play") == "Continue" and not ui.sound.enabled and not ui.motion.enabled,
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
				_check(ui.profile.earned == id and ui.profile.balance == id, "stamp before result")
				_check(ui.first_delivery and ui.new_card == (id%9 == 0), "card only on ninth delivery")
				var cold := preload("res://scripts/services/profile.gd").new(_save)
				cold.load_data()
				_check(cold.earned == id and cold.card_unlocked(ceili(id/9.0)) == (id%9 == 0),
					"cold load during closing animation")
				if id == 1:
					await _tap("skip")
					_check(ui.page == "win" and "skip" not in ui.ink.hits, "skip entire delivery")
			ui._process(1.0)
			await process_frame
			if failures:
				return
		_check(ui.page == "win" and ui.profile.best.get(str(id)) == solution.path.size(), "result")
		_check(id in ui.profile.completed and ui.profile.unlocked == mini(id + 1, Levels.COUNT), "unlock")
		if failures:
			return
		wins += 1
		_menu_bounds()
		if id == 9:
			await _tap("skip")
			_check("skip" not in ui.ink.hits and ui.new_card, "card appears even when skipped")
		if id in [9, 54, 108, 117, 162]:
			await _replay_route(id)
		if id == 18:
			await _launch()
			_check(ui.profile.station_unlocked(1), "close during award retains station")
			await _tap("play")
		elif id < Levels.COUNT:
			var next := _point("next")
			await _tap("next")
			_send(next, true)
			_send(next, false)
			_check(ui.page == "play" and ui.game.level.id == id+1 and ui.profile.earned == id,
				"second result touch cannot skip a level or award again")
		else:
			await _tap("replay")
	_check(ui.page == "play" and ui.game.moves == 0 and not ui.game.won, "replay")
	await _world()


func _swipe(start: Vector2, delta: Vector2, finish_at_start := false) -> void:
	_send(start, true)
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = ui.get_global_transform_with_canvas() * (start + delta)
	root.push_input(drag, true)
	_send(start if finish_at_start else start + delta, false)
	await process_frame


func _menu_bounds() -> void:
	var screen := Rect2(Vector2.ZERO, ui.size)
	var ids: Array = ui.ink.hits.keys()
	for j in ids.size():
		var r: Rect2 = ui.ink.hits[ids[j]]
		var key: String = ui.page + "/" + ids[j]
		_check(screen.encloses(r) and minf(r.size.x, r.size.y) >= 80, key + " fits, target >=40 at 360")
		for k in j:
			_check(not r.intersects(ui.ink.hits[ids[k]]), key + " separate from " + ids[k])


func _locked_menus() -> void:
	await _swipe(_point("play"), Vector2(0, 85), true)
	_check(ui.page == "home", "dragging back to button still cancels")
	await _tap("stations")
	_check(ui.menus.station == 1 and "upgrade_1_1" not in ui.ink.hits, "station initially locked")
	await _swipe(Vector2(460, 388), Vector2(-210, 41))
	_check(ui.menus.station == 2, "swipe to second station")
	ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	_check(ui.page == "home", "mobile back from stations")
	await _tap("album")
	await _tap("card_12")
	_check(ui.menus.card == 12 and not ui.profile.card_unlocked(12), "locked card selectable")
	await _swipe(Vector2(211, 388), Vector2(265, -20))
	_check(ui.menus.card == 11, "backward album swipe")
	await _tap("plates")
	for id in range(13, 19):
		await _tap("plate_%d" % id)
		_check(ui.menus.plate == id and "buy_%d" % id not in ui.ink.hits, "locked plate %d" % id)
	await _tap("back")
	_check(ui.page == "album" and ui.menus.card == 11 and ui.profile.spent == 0, "album selection preserved")
	await _tap("back")


func _replay_route(id: int) -> void:
	await _tap("replay")
	var solution := Solver.solve(ui.game.level)
	for step in solution.path:
		await _tap(step.x)
		await _tap("left" if step.y == -1 else "right")
		ui._process(2)
		await process_frame
	_check(ui.page == "win" and not ui.first_delivery and not ui.new_card, "no repeat stamp or card")
	_check(ui.profile.earned == id and ui.profile.balance == id, "replay kept balance")
	_check("skip" not in ui.ink.hits, "no repeat award animation")


func _world() -> void:
	await _launch()
	_check(ui.profile.completed.size() == Levels.COUNT and ui.profile.best.size() == Levels.COUNT, "progress reloaded")
	await _tap("routes")
	_check(ui.menus.sheet == 2 and "route_18" in ui.ink.hits, "routes opens on current sheet")
	await _tap("route_18")
	_check(ui.menus.route == 18 and "next_levels" not in ui.ink.hits, "final page")
	await _tap("level_162")
	_check(ui.game.level.id == 162 and ui.selected == -1, "final level accessible")
	await _tap("back")
	await _tap("back")
	await _tap("route_12")
	_check(ui.menus.route == 12 and "next_levels" in ui.ink.hits, "old final page has a successor")
	await _tap("level_108")
	_check(ui.game.level.id == 108 and ui.selected == -1, "final level accessible")
	await _tap("back")
	_check(ui.page == "levels" and ui.menus.route == 12, "play remembers its page")
	await _tap("back")
	await _swipe(_point("route_12"), Vector2(170, 10))
	_check(ui.page == "routes" and ui.menus.sheet == 1, "sheet swipe cancels route press")
	await _tap("route_6")
	await _tap("level_54")
	_check(ui.game.level.id == 54 and ui.selected == -1, "v2 finale accessible")
	await _tap("back")
	await _tap("prev_levels")
	_check("level_37" in ui.ink.hits and "level_45" in ui.ink.hits, "middle page")
	await _swipe(_point("level_37"), Vector2(-121, 0))
	_check(ui.menus.route == 6 and ui.page == "levels", "swipe instead of level selection")
	await _tap("back")
	await _tap("route_2")
	await _tap("level_16")
	_check(ui.game.level.id == 16 and ui.selected == -1, "legacy finale accessible")
	await _tap("back")
	await _tap("back")
	await _tap("back")
	await _launch()
	await _tap("routes")
	await _tap("recent")
	_check(ui.menus.route == 2 and "level_16" in ui.ink.hits and ui.profile.unlocked == 162,
		"last route survives relaunch without changing next delivery")
	await _tap("back")
	await _tap("back")
	for lang in ["tr", "en"]:
		await _tap("settings")
		await _tap(lang)
		if lang == "en":
			await _tap("animations")
		await _tap("back")
		for dimensions in SIZES:
			main.size = dimensions
			await process_frame
			_menu_bounds()
			await _tap("routes")
			_menu_bounds()
			await _tap("prev_routes")
			_menu_bounds()
			for route in range(1, 19):
				if route == 10:
					await _tap("next_routes")
				await _tap("route_%d" % route)
				_menu_bounds()
				for j in 9:
					_check("level_%02d" % ((route-1)*9+j+1) in ui.ink.hits, "nine levels per route")
				await _tap("back")
			await _tap("album")
			_check(ui.menus.card == 18, "show most recent card")
			for card in range(1, 19):
				await _tap("card_%d" % card)
				_check(ui.menus.card == card and ui.profile.card_unlocked(card), "revisit album")
				_menu_bounds()
			await _tap("prev_album")
			await _tap("next_album")
			await _tap("back")
			_check(ui.page == "routes" and ui.menus.sheet == 2, "album returns to same sheet")
			await _tap("back")
			await _tap("stations")
			for station in range(1, 7):
				_check(ui.menus.station == station, "station navigation")
				_menu_bounds()
				if station < 6:
					await _tap("next_stations")
			await _tap("prev_stations")
			await _tap("back")
	await _purchases()


func _purchases() -> void:
	# First station without motion. Remaining stations with motion and guarded input.
	var total := 162
	var old_scores: Dictionary = ui.profile.best.duplicate()
	for station in range(1, 7):
		if station == 2:
			await _tap("settings")
			await _tap("animations")
			await _tap("back")
		await _tap("stations")
		_check(ui.menus.station == station, "open first unfinished station")
		for stage in range(1, 4):
			var key := "upgrade_%d_%d" % [station, stage]
			var at := _point(key)
			await _swipe(at, Vector2(0, -175))
			_check(ui.profile.balance == total, "no upgrade on drag")
			await _tap(key)
			total -= stage*3
			_send(at, true)
			_send(at, false)
			ui._activate(key)
			_check(ui.profile.stages[station-1] == stage and ui.profile.balance == total,
				"charged exactly once despite rapid taps")
			ui._process(0.25)
			await process_frame
			_send(at, true)
			_send(at, false)
			_check(ui.profile.balance == total, "upgrade still guarded at 250 ms")
			ui._process(0.6)
			await process_frame
			ui._activate(key)
			_check(ui.profile.balance == total, "stale upgrade ignored")
			_menu_bounds()
		await _launch()
		_check(ui.profile.balance == total and ui.profile.stages[station-1] == 3, "stage persisted")
	_check(total == 54 and ui.profile.spent == 108 and ui.profile.earned == 162, "legacy costs unchanged")
	await _tap("album")
	await _tap("plates")
	_check(ui.menus.plate == 18, "selected route carries into plaque display")
	for id in [14, 13, 17, 16, 18, 15]:
		await _tap("plate_%d" % id)
		var key := "buy_%d" % id
		_menu_bounds()
		var at := _point(key)
		await _swipe(at, Vector2(-140, 12))
		_check(ui.profile.balance == total, "cancelled purchase on drag")
		await _tap(key)
		total -= 9
		_send(at, true)
		_send(at, false)
		ui._activate(key)
		_check(ui.profile.balance == total and ui.profile.plate_owned(id) and key not in ui.ink.hits,
			"one charge for plaque despite second tap and stale callback")
	await _launch()
	_check(ui.profile.balance == 0 and ui.profile.spent == 162 and ui.profile.plates.size() == 6,
		"all stations and plaques persist")
	_check(ui.profile.best == old_scores and ui.profile.unlocked == 162, "no gameplay effects")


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
