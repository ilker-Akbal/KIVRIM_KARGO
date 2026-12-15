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
			sound.play("win")
			_show("win")
		queue_redraw()
	if profile.animations and (page in ["home", "win"] or (page == "play" and selected < 0 and game.level.id == 1)):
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
		"levels": menus.levels()
		"settings": menus.settings()
		"help": menus.help()
		"licenses": menus.licenses()
		"play", "win":
			play_view.render(size.y, game, selected, motion, t, suggestion)
			if page == "win":
				menus.win(game.level.id, game.moves, t)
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
	if not (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventMouseMotion):
		return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var hit := _hit(p)
	if event is InputEventMouseMotion:
		if ink.hover != hit:
			ink.hover = hit
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hit else Input.CURSOR_ARROW)
			queue_redraw()
		return
	var action := pointer.handle(event, hit)
	if not action.is_empty():
		_activate(action)
	queue_redraw()


func _hit(p: Vector2) -> String:
	var button := ink.hit(p)
	if page != "play":
		return button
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
	elif page == "play":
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
		_start(int(action.trim_prefix("level_")))
		return
	if action not in ["undo", "blank", "sound"]:
		sound.play("tap")
	match action:
		"back", "back_ok", "home": _back()
		"play": _start(profile.unlocked)
		"levels":
			menus.level_page = floori((profile.unlocked - 1) / float(Menus.PAGE_SIZE))
			_show("levels")
		"prev_levels", "next_levels":
			menus.level_page += 1 if action == "next_levels" else -1
			_show("levels")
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
	if game.won and not profile.complete(game.level.id, game.moves):
		_save_error = 3.0
