extends SceneTree
## Headless rehearsal of the simulator driver. No Xcode build or screenshots.
const Probe = preload("res://tools/ios_smoke.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		quit(1)
		return
	var total := 0
	for area in [Vector2(720, 1564), Vector2(960, 1280)]:
		var folder := ProjectSettings.globalize_path(
			"user://ios-probe-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
		if DirAccess.make_dir_absolute(folder) != OK:
			quit(1)
			return
		for expected in ["saved", "done"]:
			var probe := Probe.new()
			probe.local = true
			probe.work = folder
			probe.size = area
			root.add_child(probe)
			var result: Array = await probe.finished
			total += result[1]
			probe.queue_free()
			await process_frame
			if result[0] != expected:
				quit(1)
				return
		for file in ["progress.json", "progress.json.bak", ""]:
			if DirAccess.remove_absolute(folder.path_join(file)) != OK:
				quit(1)
				return
	var deadline := Time.get_ticks_msec() + 1100
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(8)
		await process_frame
	print("PASS local rehearsal only: %d checks, two simulated layouts, no simulator or screenshots" % total)
	quit(0)
