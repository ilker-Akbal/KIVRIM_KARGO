extends Control
## Copied into a transient simulator-only Debug export. Never in the game export.
const Main = preload("res://scenes/main.tscn")
const Ink = preload("res://scripts/ui/ink.gd")
const LEVELS := [1, 6, 37, 54, 108, 153, 162]
signal finished(stage: String, checks: int)

var work := ""
var local := false
var main
var ui
var checks := 0
var failed := false
var safe := Rect2()


# Measure advances after the game's real font fitting, without changing the draw.
class BoundsInk extends Ink:
	var overflow := false
	var advance := 0.0
	var actual := 0

	func _init(target: Control) -> void:
		super(target)

	func _width(s: String, weight: int, fs: int) -> float:
		actual = fs
		advance = super._width(s, weight, fs)
		return advance

	func _text(s: String, p: Vector2, fs: int, color: Color, weight: int, limit: float, align: int) -> void:
		super._text(s, p, fs, color, weight, limit, align)
		var rect := Rect2(p.x + (align - 1) * advance / 2, p.y - actual * 0.5, advance, actual)
		if advance > limit + 1 or not Rect2(Vector2.ZERO, c.size).grow(1).encloses(rect):
			overflow = true


func _ready() -> void:
	if local and DisplayServer.get_name() == "headless" and not work.is_empty():
		pass
	elif OS.has_feature("ios") and OS.has_feature("debug"):
		work = ProjectSettings.globalize_path("user://ios-simulator-test")
	else:
		return
	DirAccess.make_dir_recursive_absolute(work)
	_run.call_deferred()


func _marker(label: String, data := {}) -> void:
	if failed and label != "failed":
		return
	if local:
		if label in ["saved", "done", "failed"]:
			finished.emit(label, checks)
		return
	var path := work.path_join("kk-ios-status.json")
	var output := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	data.label = label
	data.checks = checks
	if label != "failed":
		var version := Engine.get_version_info()
		data.engine = "%d.%d.%d" % [version.major, version.minor, version.patch]
		data.app_version = ProjectSettings.get_setting("application/config/version")
		data.arch = Engine.get_architecture_name()
		data.animations = ui.motion.enabled
		data.renderer = RenderingServer.get_current_rendering_method()
		data.level = ui.game.level.id
		data.moves = ui.game.moves
		data.language = ui.words.language
		data.text_size = ui.ink.text_size
		data.contrast = ui.ink.high_contrast
		data.earned = ui.profile.earned
	output.store_string(JSON.stringify(data))
	output.close()
	DirAccess.rename_absolute(path + ".tmp", path)


func _check(ok: bool, reason: String) -> bool:
	if failed:
		return false
	checks += 1
	if not ok:
		failed = true
		printerr("Simulator assertion: ", reason)
		_marker("failed")
	return ok


func _tap(action: Variant) -> void:
	if failed:
		return
	var point: Vector2
	if action is int:
		point = ui.play_view.board.joint_centers[action]
	else:
		if not _check(ui.ink.hits.has(action), "missing control " + action):
			return
		point = ui.ink.hits[action].get_center()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = ui.get_global_transform_with_canvas() * point
		event.pressed = down
		get_tree().root.push_input(event, true)
	await get_tree().process_frame


func _run() -> void:
	var save := work.path_join("progress.json")
	var resume := FileAccess.file_exists(save)
	main = Main.instantiate()
	main.profile_path = save
	add_child(main)
	ui = main.screen
	ui.ink = BoundsInk.new(ui)
	ui._sync_preferences()
	ui.menus = ui.Menus.new(ui.ink, ui.words, ui.profile)
	ui.play_view = ui.PlayView.new(ui.ink, ui.words)
	await get_tree().process_frame
	await get_tree().process_frame
	var physical := Vector2(DisplayServer.window_get_size())
	if local:
		safe = Rect2(Vector2.ZERO, main.size)
	else:
		safe = Rect2(DisplayServer.get_display_safe_area())
		if not _check(physical.y > physical.x and safe.has_area(), "portrait and system safe area"):
			return
		safe.position *= main.size / physical
		safe.size *= main.size / physical
	if not _check(ui.page == "home" and ui.ink.hits.has("play"), "menu on launch"):
		return
	if not resume:
		await _first_win(save)
		return
	if not _check(ui.profile.completed == [1] and ui.profile.best == {"1": 1}
			and ui.profile.balance == 1 and ui.profile.unlocked == 2, "save survives restart"):
		return
	await _tap("play")
	if not _check(ui.page == "play" and ui.game.level.id == 2, "continue with 002"):
		return
	await _tap("back")
	await _tap("settings")
	for key in ["en", "text_2", "animations", "sound", "contrast"]:
		await _tap(key)
	if not _check(ui.words.language == "en" and ui.ink.text_size == 2 and ui.ink.high_contrast
			and not ui.sound.enabled and not ui.motion.enabled, "large text, contrast, mute and motion"):
		return
	for key in ["sound", "animations", "contrast", "text_0", "tr", "back"]:
		await _tap(key)
	if not _check(ui.sound.enabled and ui.motion.enabled and ui.words.language == "tr", "restore settings"):
		return
	# Permit direct board selection only in memory after the genuine save test.
	# No imported profiles, no synthetic win or reward on these later levels.
	ui.profile.unlocked = 162
	for large in [false, true]:
		for lang in ["tr", "en"]:
			ui.profile.language = lang
			ui.profile.text_size = 2 if large else 0
			ui.profile.high_contrast = large
			ui.profile.animations = not large
			ui._sync_preferences()
			for id in ([54, 153] if large else LEVELS):
				await _board(id, lang + ("-xl-" if large else "-") + ("%03d" % id))
				if failed:
					return
	# Simulated narrower layout, separate from the real full-width screenshots.
	var narrow := Rect2(safe.position, safe.size * Vector2(0.7, 1.0))
	main.layout_safe(narrow)
	await get_tree().process_frame
	if _check(not _geometry(narrow).is_empty(), "narrow layout and text fitting"):
		_marker("done")


func _first_win(save: String) -> void:
	await _tap("play")
	if not _check(ui.page == "play" and ui.game.level.id == 1 and ui.profile.earned == 0, "fresh 001"):
		return
	await _tap(0)
	await _tap("right")
	if not _check(ui.game.moves == 1 and not ui.game.won and ui.sound._last_play.has("lift"),
			"turn and audio cue dispatch"):
		return
	await get_tree().create_timer(0.4).timeout
	await _tap("undo")
	if not _check(ui.game.moves == 0 and ui.game.cells == ui.game.level.start, "undo"):
		return
	await _tap(0)
	await _tap("right")
	if not _check(ui.game.moves == 1 and not ui.game.won, "turn before restart"):
		return
	await _tap("restart")
	if not _check(ui.game.moves == 0 and ui.game.cells == ui.game.level.start
			and ui.profile.earned == 0 and ui.selected == -1, "restart 001"):
		return
	await _tap("hint")
	if not _check(ui.selected == 1 and ui.suggestion.get("move") == Vector2i(1, 1)
			and ui.game.moves == 0, "free hint without automatic move"):
		return
	await _tap("right")
	await get_tree().create_timer(1.5).timeout
	if _check(ui.page == "win" and ui.game.moves == 1 and ui.profile.earned == 1
			and FileAccess.file_exists(save) and FileAccess.file_exists(save + ".bak")
			and FileAccess.get_sha256(save) == FileAccess.get_sha256(save + ".bak"), "award and save"):
		_marker("saved")


func _geometry(area: Rect2) -> Dictionary:
	var board = ui.play_view.board
	var canvas := Rect2(Vector2.ZERO, ui.size)
	var occupied := Rect2(ui.position, ui.size * ui.scale)
	if ui.ink.overflow or not area.grow(1).encloses(occupied) or not canvas.encloses(board.field):
		return {}
	if board.joint_centers.size() != ui.game.cells.size() - 1 or board.step <= 0:
		return {}
	var smallest := INF
	for hit in ui.ink.hits.values():
		if not hit.has_area() or not canvas.grow(1).encloses(hit):
			return {}
		smallest = minf(smallest, minf(hit.size.x, hit.size.y))
	if not is_finite(smallest):
		return {}
	return {"safe_width": area.size.x, "safe_height": area.size.y,
		"board_width": board.field.size.x * ui.scale.x, "min_button": smallest * ui.scale.x}


func _board(id: int, label: String) -> void:
	ui._start(id)
	await get_tree().process_frame
	if not _check(ui.page == "play" and ui.game.level.id == id and ui.words.language == label.left(2),
			"level and language " + label):
		return
	if id == 6:
		await _tap(1)
	elif id != 1:
		await _tap("hint")
		if not _check(ui.selected >= 0 and ui.game.moves == 0 and ui.suggestion.has("move")
				and ui.game.preview(ui.selected, ui.suggestion.move.y).valid, "valid preview " + label):
			return
	var geometry := _geometry(safe)
	if not _check(not geometry.is_empty(), "geometry " + label) or local:
		return
	ui.queue_redraw()
	await RenderingServer.frame_post_draw
	var frame := get_viewport().get_texture().get_image()
	if not _check(frame != null and not frame.is_empty(), "viewport"):
		return
	var colors := {}
	for x in range(0, frame.get_width(), 32):
		for y in range(0, frame.get_height(), 32):
			colors[frame.get_pixel(x, y).to_rgba32()] = true
	if not _check(colors.size() >= 12, "blank frame " + label):
		return
	frame.convert(Image.FORMAT_RGB8)
	if not _check(frame.save_png(work.path_join(label + ".png")) == OK, "save RGB screenshot"):
		return
	_marker(label, geometry)
	var deadline := Time.get_ticks_msec() + 60000
	while not FileAccess.file_exists(work.path_join(label + ".ack")):
		if Time.get_ticks_msec() >= deadline:
			_check(false, "native capture timeout")
			return
		await get_tree().create_timer(0.15).timeout
