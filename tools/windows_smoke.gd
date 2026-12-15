extends SceneTree
## External Windows harness. Run via windows_smoke.ps1, never ship in the PCK.

const Main = preload("res://scenes/main.tscn")
var ui
var stage: String
var folder: String
var images := {}


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> bool:
	if not ok:
		printerr("SMOKE FAILED: ", message)
		quit(1)
	return ok


func _tap(action: String, mouse: bool) -> bool:
	if not _check(ui.ink.hits.has(action), "missing " + action + " on " + ui.page):
		return false
	var at: Vector2 = ui.get_global_transform_with_canvas() * ui.ink.hits[action].get_center()
	for down in [true, false]:
		var event
		if mouse:
			event = InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
		else:
			event = InputEventScreenTouch.new()
			event.index = 0
		event.pressed = down
		event.position = at
		root.push_input(event, true)
		await RenderingServer.frame_post_draw
	return true


func _capture(label: String) -> bool:
	var frame := root.get_texture().get_image()
	if not _check(frame != null and not frame.is_empty(), "empty viewport"):
		return false
	var colors := {}
	for y in range(0, frame.get_height(), 16):
		for x in range(0, frame.get_width(), 16):
			colors[frame.get_pixel(x, y).to_rgba32()] = true
	if not _check(colors.size() >= 12, "blank or incomplete image on " + label):
		return false
	var file := folder.path_join(label + ".png")
	if not _check(frame.save_png(file) == OK, "write " + label):
		return false
	var digest := FileAccess.get_sha256(file)
	if not _check(not digest in images.values(), "identical frames on " + label):
		return false
	images[label] = digest
	return true


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size() == 3 and args[0] in ["solve", "reload"], "use windows_smoke.ps1"):
		return
	stage = args[0]
	folder = args[1].replace("\\", "/").simplify_path()
	var save := ProjectSettings.globalize_path("user://profile.json").replace("\\", "/").simplify_path()
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	if not _check(folder.is_absolute_path() and folder.get_file().begins_with("windows-smoke-")
			and save.begins_with(folder + "/roaming/"), "save path outside isolated directory"):
		return
	if not _check(version == args[2] and DisplayServer.get_name() == "Windows", "version or Windows driver"):
		return
	if not _check(FileAccess.file_exists(save) == (stage == "reload"), "unexpected initial save"):
		return
	var scene = Main.instantiate()
	scene.profile_path = save
	root.add_child(scene)
	current_scene = scene
	ui = scene.screen
	await RenderingServer.frame_post_draw
	if not _check(ui.page == "home" and ui.profile._path == save, "home or profile routing"):
		return
	if not _capture("home-" + stage):
		return
	if stage == "solve":
		if not _check(ui.profile.earned == 0 and ui.profile.unlocked == 1, "fresh start"):
			return
		if not await _tap("play", true):
			return
		if not _check(ui.page == "play" and ui.game.level.id == 1, "open level 001"):
			return
		if not await _tap("hint", false):
			return
		if not _check(ui.selected == 1 and ui.suggestion.get("move") == Vector2i(1, 1)
				and ui.game.moves == 0, "hint should select joint 2 clockwise"):
			return
		if not _capture("hint-001") or not await _tap("right", true):
			return
		var deadline := Time.get_ticks_msec() + 8000
		while ui.page != "win" and Time.get_ticks_msec() < deadline:
			await process_frame
		if not _check(ui.page == "win" and ui.game.won and ui.game.moves == 1, "level 001 result"):
			return
		await create_timer(0.6).timeout
		await process_frame
		if not _capture("result-001"):
			return
	else:
		if not await _tap("play", false):
			return
		if not _check(ui.page == "play" and ui.game.level.id == 2 and ui.game.moves == 0, "resume 002"):
			return
		if not _capture("resume-002"):
			return
	if not _check(ui.profile.completed == [1] and ui.profile.best == {"1": 1}
			and ui.profile.unlocked == 2 and ui.profile.balance == 1, "progress and reward"):
		return
	if not _check(FileAccess.file_exists(save + ".bak") and FileAccess.file_exists(save)
			and FileAccess.get_sha256(save) == FileAccess.get_sha256(save + ".bak"), "save mirror"):
		return
	var report := FileAccess.open(folder.path_join(stage + ".json"), FileAccess.WRITE)
	if not _check(report != null, "write report"):
		return
	report.store_string(JSON.stringify({
		"stage": stage, "version": version, "process": OS.get_process_id(),
		"driver": DisplayServer.get_name(), "gpu": RenderingServer.get_video_adapter_name(),
		"level": ui.game.level.id, "moves": ui.game.moves, "unlocked": ui.profile.unlocked,
		"save_sha256": FileAccess.get_sha256(save), "images_sha256": images
	}, "  "))
	report.close()
	# Let the dummy audio thread drain the final tap before releasing its WAV.
	await create_timer(1.15).timeout
	scene.queue_free()
	await process_frame
	await process_frame
	quit(0)
