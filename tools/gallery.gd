extends Control
## Reproducible Android captures. Only the lab entry point can run this.
const Main = preload("res://scenes/main.tscn")
const Solver = preload("res://scripts/core/solver.gd")
var ui
var count := 0


func _ready() -> void:
	_shoot.call_deferred()


func _shoot() -> void:
	var root = Main.instantiate()
	root.profile_path = "user://gallery-test.json"
	add_child(root)
	ui = root.screen
	ui.set_process(false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://shots"))
	ui.profile.sound = false
	ui.profile.animations = true
	ui.profile.language = "tr"
	ui.profile.high_contrast = false
	ui.profile.text_size = 0
	ui._sync_preferences()
	_seed(54)
	await _shot("menu-v4")
	ui._activate("routes")
	await _shot("rotalar-v4")
	ui._activate("route_7")
	await _shot("bolumler-v4")
	ui._activate("album")
	await _shot("album-v4")
	ui.menus.card = 7
	await _shot("kilitli-v4")
	ui._activate("stations")
	ui.menus.station = 2
	for stage in 4:
		ui.profile.stages[1] = stage
		await _shot("iskele-%d" % stage)
	ui._start(1)
	await _shot("ilk-v4")
	ui._activate("joint_0")
	ui._turn(-1)
	await _shot("sinir-v4")
	ui._start(6)
	ui._activate("joint_1")
	await _shot("havadan-v4")
	ui._start(37)
	await _shot("yon-v4")
	ui._activate("joint_1")
	ui._turn(-1)
	ui._process(0.5)
	await _shot("yon-uyari-v4")
	ui._start(54)
	await _shot("uzun-v4")
	ui._activate("joint_5")
	await _shot("uzun-secim-v4")
	ui._turn(-1)
	ui._process(0.123)
	await _shot("kivrim-v4")
	for id in range(2, 16):
		ui._start(id)
		for j in ui.game.cells.size() - 1:
			if ui.game.preview(j,-1).valid and ui.game.preview(j,1).valid:
				ui._activate("joint_%d" % j)
				await _shot("iki-yon-v4")
				break
		if ui.selected >= 0:
			break
	ui._show("settings")
	await _shot("ayarlar-v4")
	ui._show("help")
	await _shot("yardim-v4")
	_seed(107)
	ui._start(108)
	await _shot("final-v4")
	var path: Array = Solver.solve(ui.game.level).path
	for turn in path.slice(0,-1):
		assert(ui.game.turn(turn.x,turn.y))
	ui.selected = path.back().x
	ui._turn(path.back().y)
	ui._process(0.949)
	await _shot("damga-v4")
	ui._process(0.3)
	ui._process(0.75)
	assert(ui.new_card and ui.page == "win")
	await _shot("sonuc-v4")
	_seed(63)
	ui.profile.text_size = 1
	ui._sync_preferences()
	ui._start(16)
	await _shot("buyuk-v4")
	ui.profile.text_size = 2
	ui.profile.high_contrast = true
	ui._sync_preferences()
	ui._start(54)
	ui._hint()
	await _shot("kontrast-v4")
	ui._show("settings")
	await _shot("ayarlar-xl")
	ui._show("routes")
	await _shot("rotalar-xl")
	ui._show("home")
	await _shot("menu-xl")
	ui.profile.language = "en"
	ui._sync_preferences()
	ui._show("settings")
	await _shot("settings-xl")
	ui._show("stations")
	await _shot("station-xl")
	ui._show("album")
	await _shot("album-xl")
	ui._show("help")
	await _shot("help-xl")
	ui._start(37)
	await _shot("entry-xl")
	await _phase_five()
	print("KKGALLERY DONE ", count)


func _phase_five() -> void:
	_seed(117)
	ui.profile.high_contrast = false
	ui.profile.text_size = 0
	ui.profile.language = "tr"
	ui._sync_preferences()
	ui._show("home")
	await _shot("menu-v5")
	ui._activate("routes")
	await _shot("rotalar-10-18")
	ui._activate("prev_routes")
	await _shot("rotalar-01-09")
	ui._activate("album")
	await _shot("album-13")
	ui._activate("plates")
	await _shot("plakalar-ilk")
	ui._activate("buy_13")
	await _shot("plakalar-alindi")
	ui._activate("plate_14")
	await _shot("plakalar-kilit")
	ui._start(54)
	ui._hint()
	await _shot("onizleme-054")
	_seed(162)
	ui._activate("album")
	for id in range(13, 19):
		ui.menus.card = id
		await _shot("kart-%d" % id)
		assert(ui.profile.buy_plate(id))
	ui._activate("plates")
	await _shot("plakalar-tam")
	ui.profile.language = "en"
	ui.profile.high_contrast = true
	ui.profile.text_size = 2
	ui._sync_preferences()
	await _shot("plaques-xl")
	ui._activate("album")
	await _shot("album-18-xl")
	ui._activate("routes")
	await _shot("routes-18-xl")
	ui._activate("route_18")
	await _shot("levels-18-xl")
	ui._start(54)
	ui._hint()
	await _shot("preview-054-xl")
	if not FileAccess.file_exists("res://data/levels/162.json"):
		return
	for id in [109, 117, 126, 135, 144, 153, 162]:
		ui._start(id)
		ui._hint()
		await _shot("preview-%03d-xl" % id)
	_seed(161)
	ui.profile.language = "tr"
	ui.profile.high_contrast = false
	ui.profile.text_size = 0
	ui._sync_preferences()
	ui._start(162)
	await _shot("final-162")
	var path: Array = Solver.solve(ui.game.level).path
	for turn in path.slice(0,-1):
		assert(ui.game.turn(turn.x,turn.y))
	ui.selected = path.back().x
	ui._turn(path.back().y)
	ui._process(1.2)
	ui._process(0.75)
	assert(ui.new_card and ui.page == "win")
	await _shot("sonuc-162")


func _seed(n: int) -> void:
	ui.profile.unlocked = mini(ui.profile.LEVEL_COUNT, n+1)
	ui.profile.plates.clear()
	ui.profile.last_route = ceili(n / 9.0)
	ui.profile.completed.assign(range(1,n+1))
	ui.profile.best.clear()
	for id in ui.profile.completed:
		ui.profile.best[str(id)] = 15
	ui.profile.stages.assign([0,0,0,0,0,0])


func _shot(name: String) -> void:
	ui.queue_redraw()
	await RenderingServer.frame_post_draw
	var frame := get_viewport().get_texture().get_image()
	var error := frame.save_png("user://shots/" + name + ".png")
	if error != OK:
		push_error("Gallery save failed: " + name)
	count += 1
	await get_tree().process_frame
