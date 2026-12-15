extends Control

const Levels = preload("res://scripts/core/levels.gd")
const Game = preload("res://scripts/core/game.gd")
const Solver = preload("res://scripts/core/solver.gd")
const Profile = preload("res://scripts/services/profile.gd")
const Sound = preload("res://scripts/services/sound.gd")
const Motion = preload("res://scripts/ui/motion.gd")
const Ink = preload("res://scripts/ui/ink.gd")
const Copy = preload("res://scripts/ui/strings.gd")
const Menus = preload("res://scripts/ui/menus.gd")
const PlayView = preload("res://scripts/ui/play_view.gd")
const Pointer = preload("res://scripts/ui/pointer.gd")

var profile_path: String
var profile: Profile
var sound := Sound.new()
var motion := Motion.new()
var words := Copy.new()
var pointer := Pointer.new()
var ink: Ink
var menus: Menus
var play_view: PlayView
var page := "home"
var _return_to := "home"
var game: Game
var selected := -1
var suggestion := {}
var _time := 0.0
var _save_error := 0.0
var first_delivery := false
var new_card := false
var reward_time := 0.0
var upgrade_time := 1.0
var _play_from := "home"
const UPGRADE_DURATION := 0.56


func _ready() -> void:
	profile = Profile.new(profile_path)
	profile.load_data()
	add_child(sound)
	_sync_preferences()
	ink = Ink.new(self)
	menus = Menus.new(ink, words, profile)
	play_view = PlayView.new(ink, words)


func _sync_preferences() -> void:
	sound.enabled = profile.sound
	motion.enabled = profile.animations
	words.language = profile.language


func _process(delta: float) -> void:
	if _save_error > 0:
		_save_error = maxf(0, _save_error - delta)
		queue_redraw()
	if page == "play" and (motion.busy() or not motion.invalid.is_empty()):
		if motion.tick(delta):
			_result(false)
		queue_redraw()
	elif page == "win" and reward_time < Menus.REVEAL:
		reward_time = minf(Menus.REVEAL, reward_time + delta)
		queue_redraw()
	if upgrade_time < UPGRADE_DURATION:
		upgrade_time = minf(UPGRADE_DURATION, upgrade_time + delta)
		if page == "stations" and (profile.animations or upgrade_time == UPGRADE_DURATION):
			queue_redraw()
	if profile.animations and (page == "home" or (page == "play" and selected < 0 and game.level.id == 1)):
		_time += delta
		queue_redraw()


func _draw() -> void:
	if not ink:
		return
	ink.hits.clear()
	ink.down = pointer.pressed
	menus.h = size.y
	var t := _time if profile.animations else 0.0
	match page:
		"home": menus.home(t)
		"routes": menus.routes()
		"album": menus.album()
		"stations":
			var progress := upgrade_time / UPGRADE_DURATION if profile.animations else 1.0
			menus.stations(progress, upgrade_time < UPGRADE_DURATION)
		"levels": menus.levels()
		"settings": menus.settings()
		"help": menus.help()
		"licenses": menus.licenses()
		"play", "win":
			play_view.render(size.y, game, selected, motion, t, suggestion)
			if page == "win":
				menus.win(game.level.id, game.moves, reward_time, first_delivery, new_card)
	if _save_error > 0:
		ink.box(Rect2(62, 139, 596, 86), Ink.DANGER, 20)
		ink.label(words.t("save_error"), Vector2(360, 182), 27, Ink.WHITE, 850, 576)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pointer.cancel()
		queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			_key(event.keycode)
		return
	if not (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventMouseMotion or event is InputEventScreenDrag):
		return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var hit := _hit(p)
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		pointer.track(event, p)
		if event is InputEventScreenDrag:
			if pointer.dragged:
				queue_redraw()
			return
		if ink.hover != hit:
			ink.hover = hit
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hit else Input.CURSOR_ARROW)
			queue_redraw()
		return
	var action := pointer.handle(event, hit, p)
	if action.begins_with("swipe_"):
		action = action.trim_prefix("swipe_") + "_" + page
		if page not in ["album", "stations", "levels"] or action not in ink.hits:
			action = ""
	if not action.is_empty():
		_activate(action)
	queue_redraw()


func _hit(p: Vector2) -> String:
	var button := ink.hit(p)
	if page != "play":
		return button
	if motion.delivering:
		return button if button in ["skip", "back"] else ""
	if motion.busy() and button not in ["undo", "restart", "back"]:
		return ""
	if button:
		return button
	var joint := play_view.board.nearest(p)
	if joint >= 0:
		return "joint_%d" % joint
	return "blank" if play_view.board.field.has_point(p) else ""


func _key(key: Key) -> void:
	if key == KEY_ESCAPE:
		_back()
	elif page == "play" and not motion.delivering:
		match key:
			KEY_LEFT, KEY_A: _turn(-1)
			KEY_RIGHT, KEY_D: _turn(1)
			KEY_Z, KEY_BACKSPACE: _activate("undo")
			KEY_R: _activate("restart")
			KEY_H: _hint()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7:
				if key - KEY_1 < game.cells.size() - 1 and not motion.busy():
					_activate("joint_%d" % (key - KEY_1))
	queue_redraw()


func _show(next: String) -> void:
	pointer.cancel()
	ink.hits.clear()
	ink.hover = ""
	page = next
	queue_redraw()


func _back() -> void:
	match page:
		"home":
			if OS.has_feature("android"):
				get_tree().quit()
		"help": _show(_return_to)
		"licenses": _show("settings")
		"levels": _show("routes")
		"play":
			if motion.delivering:
				_result(true)
				return
			motion.clear()
			menus.route = ceili(game.level.id / float(Menus.PAGE_SIZE))
			_show(_play_from)
		_:
			motion.clear()
			_show("home")


func _activate(action: String) -> void:
	if action.begins_with("joint_") and page == "play":
		if not motion.busy():
			selected = int(action.trim_prefix("joint_"))
			suggestion = {}
			motion.clear_warning()
			sound.play("select")
		return
	if action == "left" or action == "right":
		_turn(1 if action == "right" else -1)
		return
	if action.begins_with("level_"):
		sound.play("tap")
		_play_from = "levels"
		_start(int(action.trim_prefix("level_")))
		return
	if action.begins_with("route_") and page == "routes":
		menus.route = int(action.trim_prefix("route_"))
		sound.play("tap")
		_show("levels")
		return
	if action.begins_with("card_") and page == "album":
		menus.card = int(action.trim_prefix("card_"))
		sound.play("tap")
		_show("album")
		return
	if action.begins_with("upgrade_") and page == "stations":
		var target := action.split("_")
		_upgrade(int(target[1]), int(target[2]))
		return
	if action not in ["undo", "blank", "sound"]:
		sound.play("tap")
	match action:
		"back", "back_ok", "home": _back()
		"play":
			_play_from = page
			_start(profile.unlocked)
		"routes": _show("routes")
		"album":
			menus.card = maxi(1, floori(profile.earned / float(Menus.PAGE_SIZE)))
			_show("album")
		"stations":
			menus.station = 1
			while menus.station < Profile.STATION_COUNT and profile.stages[menus.station-1] == 3:
				menus.station += 1
			_show("stations")
		"prev_album", "next_album":
			menus.card += 1 if action == "next_album" else -1
			_show("album")
		"prev_stations", "next_stations", "next_station":
			menus.station += -1 if action == "prev_stations" else 1
			upgrade_time = UPGRADE_DURATION
			_show("stations")
		"prev_levels", "next_levels":
			menus.route += 1 if action == "next_levels" else -1
			_show("levels")
		"skip":
			if page == "play" and motion.delivering:
				_result(true)
			elif page == "win":
				reward_time = Menus.REVEAL
		"settings": _show(action)
		"hint": _hint()
		"help":
			_return_to = page
			_show("help")
		"licenses":
			menus.license_page = 0
			_show("licenses")
		"prev_license": menus.license_page -= 1
		"next_license": menus.license_page += 1
		"tr", "en", "sound", "animations":
			if action == "sound":
				profile.sound = not profile.sound
			elif action == "animations":
				profile.animations = not profile.animations
			else:
				profile.language = action
			_sync_preferences()
			if action == "sound":
				sound.play("tap")
			if not profile.save():
				_save_error = 3.0
		"blank":
			selected = -1
			suggestion = {}
			motion.clear_warning()
		"next": _start(game.level.id + 1)
		"replay", "restart":
			game.restart()
			_reset_view()
		"undo":
			if game.undo():
				sound.play("undo")
				_reset_view()


func _start(id: int) -> void:
	if id < 1 or id > profile.unlocked:
		return
	var level := Levels.load_level(id)
	if level.is_empty():
		return
	game = Game.new(level)
	_reset_view()


func _reset_view() -> void:
	selected = -1
	suggestion = {}
	first_delivery = false
	new_card = false
	motion.clear()
	_show("play")


func _hint(budget := 10000) -> void:
	if page != "play" or motion.busy() or game.won:
		return
	motion.clear_warning()
	suggestion = Solver.hint(game.level, game.cells, budget)
	selected = suggestion.move.x if suggestion.has("move") else -1
	queue_redraw()


func _turn(dir: int) -> void:
	if page != "play" or motion.busy() or selected < 0 or game.won:
		return
	var before := game.cells
	suggestion = {}
	if not game.turn(selected, dir):
		motion.reject(game.preview(selected, dir), selected, dir)
		sound.play("invalid")
		return
	motion.begin(before, selected, dir, game.won)
	sound.play("turn")
	if game.won:
		# Persist before the lid starts closing. The result screen never grants rewards.
		var id: int = game.level.id
		var route := ceili(id / float(Menus.PAGE_SIZE))
		var old_count := profile.earned
		var had_card := profile.card_unlocked(route)
		if not profile.complete(id, game.moves):
			_save_error = 3.0
		first_delivery = profile.earned > old_count
		new_card = not had_card and profile.card_unlocked(route)


func _result(skipped: bool) -> void:
	motion.clear()
	reward_time = 0 if profile.animations and first_delivery and not skipped else Menus.REVEAL
	sound.play("win")
	_show("win")


func _upgrade(station: int, stage: int) -> void:
	if upgrade_time < UPGRADE_DURATION or station != menus.station:
		return
	if stage != profile.stages[station-1]+1 or not profile.station_unlocked(station):
		return
	if profile.upgrade(station, stage):
		upgrade_time = 0
		sound.play("win")
		_show("stations")
	else:
		_save_error = 3
