extends Control
## Test-only entry point. Exported in a separate lab APK, never in the game.
## Samples the engine frame loop, not display scanout. Avoid fixed FPS and the
## headless renderer for reported results. The small marker keeps frames submitted.
const Main = preload("res://scenes/main.tscn")
const CASES := "KNMBCDEFGJQ"
# Timed ordinary actions are kept separate from frame-driven saturation.
const PLAY := ["joint_5", "left", "undo", "joint_2", "back", "level_53", "back", "level_54", "joint_5", "left", "undo"]
const BROWSE := ["routes", "route_13", "back", "album", "swipe", "back", "back", "stations", "prev_stations"]
const STEP_US := 570000
var step := 0
var next_us := 0
var verified := false
var warm := false
var ui
var data := {}
var segment := ""
var frame := -6
var previous := 0
var started := 0
var cpu_start := 0
var cpu_span := 0
var action_at := 0
var scene_ms := []
var intervals := []
var work := []
var calls := []
var response := []
var fence := 0
var target_joint := -1
var loads := 0
var start_bytes := 0


func _ready() -> void:
	process_priority = -200
	if FileAccess.file_exists("user://minimal"):
		print("KKLAB: empty control")
		set_process(false)
		return
	var main = Main.instantiate()
	main.profile_path = "user://benchmark-only.json"
	add_child(main)
	ui = main.screen
	data = {"version": ProjectSettings.get_setting("application/config/version"),
		"gpu": RenderingServer.get_video_adapter_name(), "api": RenderingServer.get_video_adapter_api_version(),
		"renderer": RenderingServer.get_current_rendering_method(), "resolution": str(DisplayServer.window_get_size()),
		"scenarios": {}}
	ui.profile.animations = true
	ui.profile.sound = true
	ui._sync_preferences()
	RenderingServer.frame_pre_draw.connect(_before_render)
	RenderingServer.frame_post_draw.connect(_after_render)
	previous = Time.get_ticks_usec()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1, 1), Color("#fff6e4"))


func _process(_delta: float) -> void:
	cpu_start = Time.get_ticks_usec()
	queue_redraw()
	if segment.is_empty():
		return
	if fence != 0:
		if cpu_start < fence:
			return
		fence = 0
		_setup()
		return
	if frame < 0:
		return
	match segment:
		"N", "M":
			var actions := PLAY if segment == "N" else BROWSE
			if step < actions.size() and cpu_start >= next_us:
				var key: String = actions[step]
				if key == "swipe":
					action_at = Time.get_ticks_usec()
					for down in [true, false]:
						var touch := InputEventScreenTouch.new()
						touch.pressed = down
						touch.position = ui.get_global_transform_with_canvas() * Vector2(205 if down else 498, 500)
						get_viewport().push_input(touch, true)
				elif key.begins_with("joint_"):
					_tap(ui.play_view.board.joint_centers[int(key.trim_prefix("joint_"))])
				else:
					_navigate(key)
				if key == "left" and ui.game.moves != 1 or key == "undo" and ui.game.moves != 0:
					verified = false
				if key == "swipe" and ui.menus.card != 12:
					verified = false
				step += 1
				next_us = cpu_start + STEP_US
		"B", "C":
			if frame % 6 == 0:
				var joint: int = (frame / 6) % (ui.game.cells.size() - 1)
				_tap(ui.play_view.board.joint_centers[joint])
		"D":
			if not ui.motion.busy():
				if ui.game.moves:
					ui._activate("undo")
				else:
					ui._activate("joint_%d" % target_joint)
					ui._turn(-1)
		"E":
			ui.queue_redraw()
		"F":
			if frame % 6 == 0:
				_navigate("route_7" if ui.page == "routes" else "back")
		"G":
			if frame % 3 == 0:
				_navigate("card_%d" % (1 + (frame / 3) % 12))
		"H":
			ui.queue_redraw()
		"I":
			if ui.page == "win" and ui.reward_time >= 0.68:
				_prepare_win()
			if ui.page == "play" and not ui.game.won:
				ui._turn(-1)
		"J":
			if frame % 6 == 0 and loads < 20:
				var tick := Time.get_ticks_usec()
				ui._start(89+loads)
				loads += 1
				scene_ms.append(Time.get_ticks_usec()-tick)
				action_at = tick


func _tap(at: Vector2) -> void:
	action_at = Time.get_ticks_usec()
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = ui.get_global_transform_with_canvas() * at
		event.pressed = pressed
		get_viewport().push_input(event, true)


func _navigate(id: String) -> void:
	assert(ui.ink.hits.has(id), id)
	if ui.ink.hits.has(id):
		_tap(ui.ink.hits[id].get_center())


func _before_render() -> void:
	cpu_span = Time.get_ticks_usec()-cpu_start


func _after_render() -> void:
	var now := Time.get_ticks_usec()
	if segment.is_empty():
		data["startup_us"] = now
		data["pass"] = "cold"
		segment = CASES[0]
		fence = now + 2200000
		return
	if fence:
		return
	if frame >= 0:
		intervals.append(now-previous)
		work.append(cpu_span)
		calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if action_at:
			response.append(now-action_at)
			action_at = 0
	previous = now
	frame += 1
	if frame == 0:
		started = now
	var stop := 180 if segment in ["B","C","D","E"] else (120 if segment == "J" else 60)
	var done := frame >= stop
	if segment in ["M","N"]:
		done = step == (PLAY.size() if segment == "N" else BROWSE.size()) and now >= next_us
	if done:
		if segment == "N":
			verified = verified and ui.page == "play" and ui.game.level.id == 54
		if segment == "M":
			verified = verified and ui.page == "stations" and ui.menus.station == 5
		data.scenarios[segment] = {"frame_us":intervals, "process_us":work, "draw_calls":calls,
			"verified":verified, "end_us":now,
			"event_us":response, "level_us":scene_ms, "static_bytes":OS.get_static_memory_usage(),
			"initial_bytes":start_bytes, "nodes":get_tree().get_node_count(), "page":ui.page, "events":response.size()}
		var output := FileAccess.open("user://warm.json" if warm else "user://performance.json", FileAccess.WRITE)
		output.store_string(JSON.stringify(data))
		output.close()
		print("KKLAB ", segment, " frames=", frame, " duration_us=",now-started, " events=",response.size())
		var next := CASES.find(segment)+1
		if next == CASES.length():
			if not warm:
				# Repeat in the very same activity with initialized fonts, audio
				# and driver resources. Do not report a second process startup.
				warm = true
				data["pass"] = "warm"
				data.erase("startup_us")
				data.scenarios = {}
				segment = CASES[0]
				fence = now+2200000
				return
			RenderingServer.frame_post_draw.disconnect(_after_render)
			RenderingServer.frame_pre_draw.disconnect(_before_render)
			set_process(false)
			print("KKLAB DONE")
			return
		segment = CASES[next]
		fence = now+100000


func _setup() -> void:
	start_bytes = OS.get_static_memory_usage()
	intervals = []
	work = []
	calls = []
	response = []
	scene_ms = []
	frame = -6
	ui.motion.clear()
	ui.visible = segment not in ["K","Q"]
	verified = true
	step = 0
	next_us = 0
	ui.profile.unlocked = 108
	ui.profile.completed.assign(range(1,109))
	ui.profile.best.clear()
	for id in ui.profile.completed:
		ui.profile.best[str(id)] = 15
	ui.profile.stages.assign([3,3,3,3,3,3])
	match segment:
		"N":
			ui._play_from = "levels"
			ui.menus.route = 6
			ui._start(54)
		"M":
			ui.profile.unlocked = 118
			ui.profile.completed.assign(range(1,118))
			for id in range(109,118):
				ui.profile.best[str(id)] = 15
			ui._show("home")
		"A": ui._show("home")
		"B": ui._start(1)
		"C", "D", "E":
			ui._start(54)
			for j in 7:
				if ui.game.preview(j,-1).valid:
					target_joint = j
					break
			if segment == "E":
				ui._activate("joint_6")
		"F":
			ui.menus.sheet = 1
			ui._show("routes")
		"G": ui._activate("album")
		"H":
			ui.menus.station = 6
			ui._show("stations")
		"I": _prepare_win()
		"J":
			loads = 0
			ui._start(88)
		"K", "Q": ui._show("settings") # before and after controls
	ui.queue_redraw()


func _prepare_win() -> void:
	ui.profile.completed.assign(range(1,9))
	ui.profile.unlocked = 9
	ui.profile.stages.assign([0,0,0,0,0,0])
	ui.profile.best.clear()
	for id in ui.profile.completed:
		ui.profile.best[str(id)] = 15
	ui._start(9)
	ui.game.turn(1, 1)
	ui.game.turn(3, -1)
	ui.game.turn(1, 1)
	ui.selected = 0
