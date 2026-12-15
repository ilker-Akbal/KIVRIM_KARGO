extends Control
## Store photography on Android. The storefront banner is drawn separately.
const Main = preload("res://scenes/main.tscn")
const Levels = preload("res://scripts/core/levels.gd")
const Solver = preload("res://scripts/core/solver.gd")
const Art = preload("res://scripts/ui/illustration.gd")
const Ink = preload("res://scripts/ui/ink.gd")
var ui
var count := 0
var scores := {}


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var main = Main.instantiate()
	main.profile_path = "user://store-photography.json"
	add_child(main)
	ui = main.screen
	ui.set_process(false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://shots"))
	for n in range(1, 144):
		scores[str(n)] = Solver.solve(Levels.load_level(n)).path.size()
		if n % 12 == 0:
			await get_tree().process_frame
	for language in ["tr", "en"]:
		var prefix: String = language + "-"
		ui.profile.language = language
		ui.profile.sound = true
		ui.profile.high_contrast = false
		ui.profile.text_size = 0
		ui.profile.animations = true
		ui.profile.stages.assign([3, 2, 1, 0, 0, 0])
		ui.profile.plates.assign([13, 14, 15])
		ui.profile.unlocked = 144
		ui.profile.last_route = 16
		ui.profile.completed.assign(range(1, 144))
		ui.profile.best = scores.duplicate()
		ui._sync_preferences()
		ui._show("home")
		await _shot(prefix + "01-home")
		ui._start(1)
		await _shot(prefix + "02-fold")
		ui._start(117)
		await _shot(prefix + "03-chain")
		var shown := false
		for id in range(7, 25):
			ui._start(id)
			for j in ui.game.cells.size() - 1:
				if ui.game.preview(j,-1).valid and ui.game.preview(j,1).valid:
					ui._activate("joint_%d" % j)
					await _shot(prefix + "04-preview")
					shown = true
					break
			if shown:
				break
		assert(shown)
		ui._start(54)
		ui._hint()
		await _shot(prefix + "05-target")
		ui._activate("routes")
		await _shot(prefix + "06-routes")
		ui._activate("stations")
		ui.menus.station = 2
		await _shot(prefix + "07-station")
		ui._activate("album")
		await _shot(prefix + "08-album")
		ui._activate("plates")
		await _shot(prefix + "09-plaques")
		ui._start(144)
		var path: Array = Solver.solve(ui.game.level).path
		for turn in path.slice(0, -1):
			var accepted: bool = ui.game.turn(turn.x, turn.y)
			assert(accepted)
		ui.selected = path.back().x
		ui._turn(path.back().y)
		ui._process(1.2)
		ui._process(0.75)
		assert(ui.new_card and ui.page == "win")
		await _shot(prefix + "10-result")
		ui.profile.high_contrast = true
		ui.profile.text_size = 2
		ui._sync_preferences()
		for page in ["settings", "privacy"]:
			ui._show(page)
			await _shot(prefix + page)
		for id in range(1,11):
			ui._start(id)
			ui._hint()
			await _shot(prefix + "xl-%03d" % id)
		for id in [54, 153]:
			# Later puzzle from a separate unlocked test position.
			ui.profile.unlocked = maxi(id,145)
			ui._start(id)
			ui._hint()
			await _shot(prefix + "xl-%03d" % id)
	await _feature()
	print("KKSTORE DONE ", count)


func _shot(title: String) -> void:
	ui.queue_redraw()
	await RenderingServer.frame_post_draw
	_save(get_viewport().get_texture().get_image(), title)
	count += 1
	await get_tree().process_frame


func _save(frame: Image, title: String) -> void:
	frame.convert(Image.FORMAT_RGB8)
	var result := frame.save_png("user://shots/" + title + ".png")
	assert(result == OK)


func _feature() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1024, 500)
	view.disable_3d = true
	var page := Control.new()
	page.size = Vector2(1024, 500)
	view.add_child(page)
	add_child(view)
	var ink := Ink.new(page)
	page.draw.connect(func():
		page.draw_rect(Rect2(0,0,1024,500), Ink.PAPER)
		Art.route(ink,Vector2(-22,78),Vector2(236,-95),Vector2(563,243),Vector2(688,108))
		Art.route(ink,Vector2(96,530),Vector2(378,193),Vector2(852,655),Vector2(1040,319))
		page.draw_set_transform(Vector2(13,0),0,Vector2.ONE * 0.82)
		Art.wordmark(ink, 243)
		Art.mascot(ink,Vector2(740,245),0.94,0.15)
	)
	await get_tree().process_frame
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	# A static puzzle can be asleep by now. Request the banner frame explicitly.
	page.queue_redraw()
	queue_redraw()
	await RenderingServer.frame_post_draw
	_save(view.get_texture().get_image(), "feature")
	view.queue_free()
