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
var _album_from := "home"
var game: Game
var selected := -1
var suggestion := {}
var _time := 0.0
var _idle_redraw := 0.0
var focus_key := ""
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
	ink = Ink.new(self)
	_sync_preferences()
	menus = Menus.new(ink, words, profile)
	play_view = PlayView.new(ink, words)


func _sync_preferences() -> void:
	sound.set_volumes(profile.master_volume, profile.effects_volume)
	sound.enabled = profile.sound
	ink.text_size = profile.text_size
	ink.high_contrast = profile.high_contrast
	motion.enabled = profile.animations
	words.language = profile.language


func _process(delta: float) -> void:
	if _save_error > 0:
		_save_error = maxf(0, _save_error - delta)
		if _save_error == 0:
			queue_redraw()
	if page == "play" and (motion.busy() or not motion.invalid.is_empty()):
		var was := motion.elapsed
		var rejected := not motion.invalid.is_empty()
		var finished := motion.tick(delta)
		if not rejected and profile.animations:
			if was < Motion.TURN_AT and motion.elapsed >= Motion.TURN_AT:
				sound.play("turn")
			if was < Motion.LAND_AT and motion.elapsed >= Motion.LAND_AT:
				sound.play("land")
		if finished:
			_result(false)
		if (not rejected and profile.animations) or (rejected and (motion.invalid.is_empty() or (profile.animations and was <= Motion.NUDGE))):
			queue_redraw()
	elif page == "win" and reward_time < Menus.REVEAL:
		var before := reward_time
		reward_time = minf(Menus.REVEAL, reward_time + delta)
		if before < 0.09 and reward_time >= 0.09:
			sound.play("stamp")
		if new_card and before < 0.25 and reward_time >= 0.25:
			sound.play("route")
		if new_card and before < 0.48 and reward_time >= 0.48:
			sound.play("card")
		queue_redraw()
	if page == "album" and menus.flip < 1.0:
		menus.flip = minf(1, menus.flip + delta / 0.155)
		queue_redraw()
	if upgrade_time < UPGRADE_DURATION:
		upgrade_time = minf(UPGRADE_DURATION, upgrade_time + delta)
		if page == "stations" and (profile.animations or upgrade_time == UPGRADE_DURATION):
			queue_redraw()
	if profile.animations and (page == "home" or (page == "play" and selected < 0 and game.level.id == 1)):
		_time += delta
		# Subtle idle motion can rest between frames. Never throttle a turn.
		if _time >= _idle_redraw:
			_idle_redraw = _time + 1.0/24.0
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
		"plates": menus.plates()
		"stations":
			var progress := upgrade_time / UPGRADE_DURATION if profile.animations else 1.0
			menus.stations(progress, upgrade_time < UPGRADE_DURATION)
		"levels": menus.levels()
		"settings": menus.settings()
		"privacy": menus.privacy()
		"help": menus.help()
		"licenses": menus.licenses()
		"play", "win":
			play_view.render(size.y, game, selected, motion, t, suggestion)
			if page == "win":
				menus.win(game.level.id, game.moves, reward_time, first_delivery, new_card)
	if not focus_key.is_empty():
		if focus_key in ink.hits:
			ink.focus_ring(focus_key)
		elif page == "play" and focus_key.begins_with("joint_") and not motion.busy():
			var center := play_view.board.joint_centers[int(focus_key.trim_prefix("joint_"))]
			ink.ring(center, 37, Ink.DARK, 6)
			ink.ring(center, 32, Ink.HONEY, 4)
	if _save_error > 0:
		ink.box(Rect2(62, 139, 596, 86), Ink.DANGER, 20)
		ink.label(words.t("save_error"), Vector2(360, 182), 27, Ink.WHITE, 850, 576)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
	elif what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		_remember_route()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pointer.cancel()
		queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			_key(event.keycode, event.shift_pressed)
		return
	if not (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventMouseMotion or event is InputEventScreenDrag):
		return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var hit := _hit(p)
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		var was_dragged := pointer.dragged
		pointer.track(event, p)
		if event is InputEventScreenDrag:
			if pointer.dragged and not was_dragged:
				queue_redraw()
			return
		if ink.hover != hit:
			ink.hover = hit
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hit else Input.CURSOR_ARROW)
			queue_redraw()
		return
	focus_key = ""
	var action := pointer.handle(event, hit, p)
	if action.begins_with("swipe_"):
		action = action.trim_prefix("swipe_") + "_" + page
		if page not in ["album", "stations", "levels", "routes"] or action not in ink.hits:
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


func _focus_step(backward: bool) -> void:
	var keys := ink.hits.keys()
	if page == "play":
		if motion.delivering:
			keys = ["skip"]
		elif not motion.busy() and "joint_0" not in keys:
			for j in game.cells.size()-1:
				keys.insert(mini(2+j, keys.size()), "joint_%d" % j)
	if keys.is_empty():
		return
	var current := keys.find(focus_key)
	if current < 0:
		focus_key = keys.back() if backward else keys.front()
	else:
		focus_key = keys[posmod(current + (-1 if backward else 1), keys.size())]


func _key(key: Key, shifted := false) -> void:
	if key == KEY_ESCAPE:
		_back()
	elif key in [KEY_TAB, KEY_UP, KEY_DOWN]:
		_focus_step(shifted or key == KEY_UP)
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		if page == "play" and motion.delivering:
			_result(true)
		elif page == "play" and motion.busy() and focus_key not in ["back", "undo", "restart"]:
			return
		elif focus_key in ink.hits or (page == "play" and focus_key.begins_with("joint_")):
			_activate(focus_key)
		else:
			_focus_step(false)
	elif page in ["album", "stations", "levels", "routes"] and key in [KEY_LEFT, KEY_RIGHT]:
		var arrow := ("prev_" if key == KEY_LEFT else "next_") + page
		if arrow in ink.hits:
			_activate(arrow)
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
	focus_key = ""
	page = next
	queue_redraw()


func _back() -> void:
	match page:
		"home":
			if OS.has_feature("android"):
				get_tree().quit()
		"help": _show(_return_to)
		"licenses", "privacy": _show("settings")
		"plates": _show("album")
		"album": _show(_album_from)
		"levels": _routes_for(menus.route)
		"play":
			_remember_route()
			if motion.delivering:
				_result(true)
				return
			motion.clear()
			menus.route = ceili(game.level.id / float(Menus.PAGE_SIZE))
			_show(_play_from)
		_:
			motion.clear()
			_show("home")


func _routes_for(id: int) -> void:
	menus.sheet = ceili(float(id) / Menus.ROUTES_PER_SHEET)
	_show("routes")


func _remember_route() -> void:
	if not game or not (page == "play" or (page == "help" and _return_to == "play")):
		return
	var id := ceili(game.level.id / float(Menus.PAGE_SIZE))
	if profile.last_route != id:
		profile.last_route = id
		if not profile.save():
			_save_error = 3.0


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
		var id := int(action.trim_prefix("route_"))
		if not profile.route_unlocked(id):
			return
		menus.route = id
		sound.play("tap")
		_show("levels")
		return
	if action.begins_with("card_") and page == "album":
		menus.card = int(action.trim_prefix("card_"))
		menus.flip = 0 if profile.animations else 1
		sound.play("tap")
		_show("album")
		return
	if page == "plates" and action.begins_with("plate_") and action in ink.hits:
		menus.plate = int(action.trim_prefix("plate_"))
		sound.play("select")
		_show("plates")
		return
	if page == "plates" and action.begins_with("buy_"):
		if action not in ink.hits or action != "buy_%d" % menus.plate:
			return
		if profile.buy_plate(menus.plate):
			sound.play("upgrade")
		else:
			_save_error = 3.0
		_show("plates")
		return
	if action.begins_with("upgrade_") and page == "stations":
		var target := action.split("_")
		_upgrade(int(target[1]), int(target[2]))
		return
	if action in ["tr", "en", "sound", "animations", "contrast", "text_0", "text_1", "text_2",
			"master_less", "master_more", "effects_less", "effects_more"]:
		_preference(action)
		return
	if action not in ["undo", "blank"]:
		sound.play("tap")
	match action:
		"back", "back_ok", "home": _back()
		"play":
			_play_from = page
			_start(profile.unlocked)
		"routes": _routes_for(ceili(profile.unlocked / float(Menus.PAGE_SIZE)))
		"recent":
			if page == "routes" and profile.route_unlocked(profile.last_route):
				menus.route = profile.last_route
				_show("levels")
		"prev_routes", "next_routes":
			menus.sheet = clampi(menus.sheet + (1 if action == "next_routes" else -1), 1, Menus.SHEETS)
			_show("routes")
		"album":
			_album_from = "routes" if page == "routes" else "home"
			menus.flip = 1
			menus.card = maxi(1, floori(profile.earned / float(Menus.PAGE_SIZE)))
			_show("album")
		"plates":
			menus.plate = maxi(Profile.FIRST_PLATE_ROUTE, menus.card)
			_show("plates")
		"stations":
			menus.station = 1
			while menus.station < Profile.STATION_COUNT and profile.stages[menus.station-1] == 3:
				menus.station += 1
			_show("stations")
		"prev_album", "next_album":
			menus.flip = 0 if profile.animations else 1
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
		"settings", "privacy": _show(action)
		"hint": _hint()
		"help":
			_return_to = page
			_show("help")
		"licenses":
			menus.license_page = 0
			_show("licenses")
		"prev_license": menus.license_page -= 1
		"next_license": menus.license_page += 1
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


func _preference(action: String) -> void:
	var step := 10 if action.ends_with("_more") else -10
	match action:
		"tr", "en": profile.language = action
		"sound": profile.sound = not profile.sound
		"animations": profile.animations = not profile.animations
		"contrast": profile.high_contrast = not profile.high_contrast
		"text_0", "text_1", "text_2": profile.text_size = int(action.right(1))
		"master_less", "master_more":
			profile.master_volume = clampi(profile.master_volume + step, 0, 100)
		"effects_less", "effects_more":
			profile.effects_volume = clampi(profile.effects_volume + step, 0, 100)
	_sync_preferences()
	sound.play("tap")
	if not profile.save():
		_save_error = 3.0
	queue_redraw()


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
	sound.play("lift" if profile.animations else "land")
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
	if first_delivery and reward_time >= Menus.REVEAL:
		sound.play("card" if new_card else "stamp")
	_show("win")


func _upgrade(station: int, stage: int) -> void:
	if upgrade_time < UPGRADE_DURATION or station != menus.station:
		return
	if stage != profile.stages[station-1]+1 or not profile.station_unlocked(station):
		return
	if profile.upgrade(station, stage):
		upgrade_time = 0
		sound.play("upgrade")
		_show("stations")
	else:
		_save_error = 3
