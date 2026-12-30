extends Control
## Standalone render-loop diagnostic. No game scene, font, audio node or player save.
const LABELS := ["empty_1", "pixel_1", "pixel_2", "empty_2"]
var index := 0
var skip := 6
var last := 0
var intervals := []
var calls := []
var samples := {}


func _ready() -> void:
	set_process(false)
	await get_tree().create_timer(2.2).timeout
	RenderingServer.frame_post_draw.connect(_record)
	set_process(true)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if index < LABELS.size() and LABELS[index].begins_with("pixel"):
		draw_rect(Rect2(0, 0, 1, 1), Color("#fff6e4"))


func _record() -> void:
	var now := Time.get_ticks_usec()
	if skip > 0:
		skip -= 1
		last = now
		return
	intervals.append(now - last)
	last = now
	calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	if intervals.size() < 180:
		return
	samples[LABELS[index]] = {"frame_us": intervals, "draw_calls": calls}
	index += 1
	intervals = []
	calls = []
	skip = 6
	if index < LABELS.size():
		return
	RenderingServer.frame_post_draw.disconnect(_record)
	set_process(false)
	var result := {"renderer": RenderingServer.get_current_rendering_method(),
		"api": RenderingServer.get_video_adapter_api_version(),
		"gpu": RenderingServer.get_video_adapter_name(),
		"resolution": str(DisplayServer.window_get_size()), "scenarios": samples}
	var output := FileAccess.open("user://control.json", FileAccess.WRITE)
	output.store_string(JSON.stringify(result))
	output.close()
	print("KKCONTROL DONE")
