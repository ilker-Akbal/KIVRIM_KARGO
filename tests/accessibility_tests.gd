extends SceneTree
## Exercise the shipped input path. Only the animation clock and an isolated
## fully unlocked campaign fixture are supplied by the harness.
const Main = preload("res://scenes/main.tscn")
const Profile = preload("res://scripts/services/profile.gd")
const Solver = preload("res://scripts/core/solver.gd")
const Ink = preload("res://scripts/ui/ink.gd")
const SIZES := [Vector2(360, 640), Vector2(720, 1280), Vector2(1080, 1920), Vector2(1080, 2400)]
const INSET := Rect2(23, 96, 1000, 2141)
const TEACH := [6, 14, 16, 37, 54, 90, 108, 117, 126, 135, 144, 153, 162]

var path := "user://accessibility-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
var main
var ui
var checks := 0
var failures := 0
var layouts := 0
var context := ""
var minimum := INF


## Let the real fitting and drawing code run. The last _width call made by
## _text uses the final font size, including any automatic reduction.
class MeasuredInk extends Ink:
	var slot := Rect2()
	var width := 0.0
	var font_size := 0
	var faults: Array[String] = []

	func _init(canvas: Control) -> void:
		super(canvas)

	func _width(s: String, weight: int, fs: int) -> float:
		font_size = fs
		width = super._width(s, weight, fs)
		return width

	func button(id: String, r: Rect2, s: String, glyph := "", bg := WHITE, fg := NAVY, fs := 34, enabled := true, chevron := false) -> void:
		slot = r
		super.button(id, r, s, glyph, bg, fg, fs, enabled, chevron)
		slot = Rect2()

	func paragraph(s: String, area: Rect2, fs := 28, color := NAVY, align := 1, weight := 700) -> void:
		slot = area
		super.paragraph(s, area, fs, color, align, weight)
		slot = Rect2()

	func _text(s: String, p: Vector2, fs: int, color: Color, weight: int, max_width: float, align: int) -> void:
		super._text(s, p, fs, color, weight, max_width, align)
		# Test the advance and one em vertically, allowing pixel rounding.
		var bounds := Rect2(p.x + (align - 1) * width / 2.0, p.y - font_size * 0.5, width, font_size)
		var area := slot if slot.has_area() else Rect2(Vector2.ZERO, c.size)
		if width > max_width + 1 or not area.grow(1).encloses(bounds):
			faults.append("'%s' %s outside %s" % [s, bounds, area])


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _launch()
	await _keyboard()
	if not failures:
		await _preferences()
	if not failures:
		var data := Profile.new(path)
		data.load_data()
		for id in range(data.earned + 1, Profile.LEVEL_COUNT + 1):
			data.completed.append(id)
			data.best[str(id)] = 100
		data.unlocked = Profile.LEVEL_COUNT
		_check(data.save(), "write isolated fully unlocked fixture")
		await _launch()
		await _album()
	if not failures:
		await _matrix()
	main.free()
	# The audio thread releases stopped clips in real time, even at --fixed-fps.
	var deadline := Time.get_ticks_msec() + 1100
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(8)
		await process_frame
	for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
		var temp := ProjectSettings.globalize_path(path + suffix)
		if FileAccess.file_exists(temp):
			_check(DirAccess.remove_absolute(temp) == OK, "clean test profile")
	print("Accessibility: %d checks, %d failures, %d layouts, minimum control %.1f px at 360 px width." % [
		checks, failures, layouts, minimum])
	quit(1 if failures else 0)


func _launch(measure := false) -> void:
	if is_instance_valid(main):
		main.free()
	main = Main.instantiate()
	main.profile_path = path
	root.add_child(main)
	ui = main.screen
	ui.set_process(false)
	if measure:
		ui.ink = MeasuredInk.new(ui)
		ui._sync_preferences()
		ui.menus = ui.Menus.new(ui.ink, ui.words, ui.profile)
		ui.play_view = ui.PlayView.new(ui.ink, ui.words)
	OS.low_processor_usage_mode = false
	await process_frame
	await process_frame
	_check(ui.page == "home" and "play" in ui.ink.hits, "home ready")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL %s %s %s" % [context, ui.page if is_instance_valid(ui) else "", label])


func _tap(key: String) -> void:
	if key not in ui.ink.hits:
		_check(false, "cannot tap " + key)
		return
	var zone: Rect2 = ui.ink.hits[key]
	var position: Vector2 = ui.get_global_transform_with_canvas() * zone.get_center()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = position
		event.pressed = down
		root.push_input(event, true)
	await process_frame


func _press(code: Key, shifted := false, echo := false) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.shift_pressed = shifted
		event.echo = echo and down
		event.pressed = down
		root.push_input(event, true)
	await process_frame


func _keyboard() -> void:
	var order: Array = ui.ink.hits.keys()
	for key in order:
		await _press(KEY_TAB)
		_check(ui.focus_key == key, "tab visits " + key)
	await _press(KEY_DOWN)
	_check(ui.focus_key == "play", "forward focus wraps")
	await _press(KEY_TAB, true)
	_check(ui.focus_key == "settings", "shift tab wraps")
	await _press(KEY_UP)
	_check(ui.focus_key == "album", "up moves backward")
	await _press(KEY_DOWN)
	await _press(KEY_SPACE)
	_check(ui.page == "settings" and ui.focus_key.is_empty(), "space opens focused screen")
	await _press(KEY_TAB)
	await _press(KEY_ENTER)
	_check(ui.page == "home" and ui.focus_key.is_empty(), "enter activates back")
	await _press(KEY_TAB)
	await _press(KEY_ENTER)
	for key in ["back", "help", "joint_0", "joint_1"]:
		await _press(KEY_TAB)
		_check(ui.focus_key == key, "play focus " + key)
	await _press(KEY_SPACE)
	_check(ui.selected == 1, "space selects joint without toolbar")
	await _press(KEY_1)
	await _press(KEY_RIGHT, false, true)
	_check(ui.selected == 0 and ui.game.moves == 0, "ignore keyboard echo")
	await _press(KEY_RIGHT)
	await _press(KEY_LEFT)
	_check(ui.game.moves == 1, "arrow turn and guard")
	await _press(KEY_Z)
	_check(ui.game.moves == 0 and not ui.motion.busy(), "keyboard undo during turn")
	await _press(KEY_1)
	await _press(KEY_D)
	ui._process(0.4)
	await _press(KEY_A)
	_check(ui.game.moves == 2 and ui.game.cells == ui.game.level.start, "D and A turn in opposite directions")
	await _press(KEY_R)
	await _press(KEY_H)
	_check(ui.game.moves == 0 and ui.suggestion.get("move") == Vector2i(1, 1), "restart and hint")
	await _press(KEY_RIGHT)
	await _press(KEY_ENTER)
	_check(ui.page == "win" and ui.profile.earned == 1, "skip from keyboard")
	await _press(KEY_ESCAPE)
	_check(ui.page == "home", "escape returns home")


func _preferences() -> void:
	await _tap("settings")
	for key in ["en", "contrast", "text_2", "animations", "sound"]:
		await _tap(key)
	for key in ["master", "effects"]:
		var property: String = key + "_volume"
		_check(key + "_more" not in ui.ink.hits, key + " upper bound disabled")
		for j in 10:
			await _tap(key + "_less")
			_check(ui.profile.get(property) == 90 - 10 * j, key + " volume down")
		_check(key + "_less" not in ui.ink.hits, key + " lower bound disabled")
		for j in (7 if key == "master" else 4):
			await _tap(key + "_more")
			_check(ui.profile.get(property) == 10 + 10 * j, key + " volume up")
	await _launch()
	_check(not ui.sound.enabled and not ui.motion.enabled and ui.words.language == "en", "mute, motion, language restored")
	_check(ui.ink.text_size == 2 and ui.ink.high_contrast, "largest text and contrast restored")
	_check(ui.profile.master_volume == 70 and ui.profile.effects_volume == 40 and ui.profile.earned == 1,
		"independent levels and campaign progress retained while muted")
	for key in ["settings", "sound", "animations", "contrast", "text_1", "tr"]:
		await _tap(key)
	await _launch()
	_check(ui.sound.enabled and ui.motion.enabled and ui.words.language == "tr", "reverse toggles restored")
	_check(ui.ink.text_size == 1 and not ui.ink.high_contrast, "large text and standard contrast restored")
	_check(ui.sound._master == 70 and ui.sound._effects == 40, "unmute restores saved levels")


func _album() -> void:
	var before := FileAccess.get_file_as_string(path)
	await _tap("album")
	for card in [3, 12, 7, 4, 2, 1, 5, 9, 8, 6, 10, 11, 14, 16, 18, 15, 13, 17]:
		await _tap("card_%d" % card)
		ui._process(0.016)
		_check(ui.menus.card == card and ui.menus.flip < 1, "rapid change while flip active")
	await _press(KEY_RIGHT)
	await _press(KEY_RIGHT)
	_check(ui.menus.card == 18, "album keyboard end")
	await _press(KEY_LEFT)
	ui._process(0.5)
	_check(ui.menus.card == 17 and ui.menus.flip == 1, "last card settles")
	await _tap("back")
	_check(FileAccess.get_file_as_string(path) == before, "card navigation does not write saves")


func _matrix() -> void:
	for lang in ["tr", "en"]:
		for scale in 3:
			for contrast in [false, true]:
				await _tap("settings")
				await _tap(lang)
				await _tap("text_%d" % scale)
				if ui.ink.high_contrast != contrast:
					await _tap("contrast")
				await _launch(true)
				context = "%s, text %d, contrast %s" % [lang, scale, contrast]
				_check(ui.words.language == lang and ui.ink.text_size == scale and ui.ink.high_contrast == contrast,
					"active preferences after reload")
				await _bounds()
				for page in ["settings", "help", "back_ok", "privacy", "back", "licenses", "back", "back",
						"stations", "back", "album", "plates", "plate_13", "back", "back", "routes", "prev_routes"]:
					await _tap(page)
					if page not in ["back", "back_ok"]:
						await _bounds()
					if page == "plate_13":
						# Render the decorated variant without changing the campaign fixture.
						ui.profile.plates.assign(range(13, 19))
						ui.queue_redraw()
						await process_frame
						_check("buy_13" not in ui.ink.hits, "owned plaque action disabled")
						await _bounds()
						ui.profile.plates.clear()
				for id in TEACH:
					if id == 90:
						await _press(KEY_RIGHT)
					await _lesson(id)
					if failures:
						return
				await _tap("prev_routes")
				await _tap("route_1")
				await _tap("level_01")
				await _press(KEY_2)
				await _press(KEY_RIGHT)
				ui._process(1.1)
				await process_frame
				_check(ui.page == "win" and not ui.first_delivery, "result screen after replay")
				await _bounds()
				await _tap("home")


func _bounds() -> void:
	for idx in range(SIZES.size() + 1):
		var inset := idx == SIZES.size()
		var viewport: Vector2 = SIZES[-1] if inset else SIZES[idx]
		var safe := INSET if inset else Rect2(Vector2.ZERO, viewport)
		main.size = viewport
		if inset:
			main.layout_safe(safe)
		await process_frame
		var info := "%s inset %s " % [viewport, inset]
		_check(ui.ink.faults.is_empty(), info + "text fit " + str(ui.ink.faults))
		ui.ink.faults.clear()
		var design := Rect2(Vector2.ZERO, ui.size)
		var screen := Rect2(ui.position, ui.size * ui.scale)
		_check(safe.grow(1).encloses(screen) and screen.get_center().distance_to(safe.get_center()) < 1.0,
			info + "content centered inside safe area")
		var keys: Array = ui.ink.hits.keys()
		var board: Rect2
		var tip: Rect2
		if ui.page == "play":
			board = ui.play_view.board.field.grow(26)
			tip = ui.play_view.tip_rect
			_check(design.encloses(board) and design.encloses(tip) and not board.intersects(tip),
				info + "grid and lesson separated")
		for j in keys.size():
			var key: String = keys[j]
			var r: Rect2 = ui.ink.hits[key]
			var side: float = minf(r.size.x, r.size.y) * ui.scale.x
			minimum = minf(minimum, side)
			_check(design.encloses(r) and side >= 44 and ui._hit(r.get_center()) == key,
				info + "reachable control " + key)
			if ui.page == "play":
				_check(not board.intersects(r) and not tip.intersects(r), info + key + " clear of lesson and board")
			for other in j:
				var other_rect: Rect2 = ui.ink.hits[keys[other]]
				if r.intersects(other_rect):
					_check(false, info + key + " overlaps " + keys[other])
		layouts += 1


func _lesson(id: int) -> void:
	await _tap("route_%d" % ceili(id / 9.0))
	if id in [54, 162]:
		await _bounds()
	await _tap("level_%02d" % id)
	var lessons := {6: "lift_path", 14: "make_room", 16: "order", 37: "link",
		54: "joint_picker", 90: "detour", 108: "last_link"}
	if id == 6:
		await _press(KEY_2)
	if id in lessons:
		_check(ui.play_view.tip_text == ui.words.t(lessons[id]), "contextual tip %d" % id)
	else:
		_check(not ui.play_view.tip_text.is_empty(), "localized prompt %d" % id)
	if id == 54:
		await _tap("joint_6")
		_check(ui.selected == 6 and ui.play_view.tip_text == ui.words.t("moving") % [7, 1], "last joint movement count")
	elif id != 6:
		await _press(KEY_1)
	await _bounds()
	var initial: Array = ui.game.cells.duplicate()
	var expected: Dictionary = Solver.hint(ui.game.level, initial)
	await _tap("hint")
	_check(ui.suggestion.get("move") == expected.move and ui.selected == expected.move.x
		and ui.game.cells == initial and ui.game.moves == 0 and ui.profile.balance == Profile.LEVEL_COUNT,
		"free hint uses live puzzle %d" % id)
	if id == 16 or id == 37:
		if id == 37:
			await _press(KEY_2)
			await _press(KEY_LEFT)
		else:
			await _press(KEY_LEFT if expected.move.y < 0 else KEY_RIGHT)
		ui._process(0.45)
		await process_frame
		_check(ui.play_view.tip_text == ui.words.t("compare" if id == 16 else "above"), "tip changes after fold %d" % id)
		var next: Dictionary = Solver.hint(ui.game.level, ui.game.cells)
		await _press(KEY_H)
		_check(ui.suggestion.get("move") == next.move and ui.game.moves == 1, "hint updated after movement")
	await _tap("back")
	await _tap("back")
