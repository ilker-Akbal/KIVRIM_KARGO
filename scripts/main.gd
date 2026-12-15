extends Control
## Layout uses a fixed design width and expands vertically on tall phones.
const Screen = preload("res://scenes/screen.tscn")
var screen
var profile_path := "user://profile.json"


func _ready() -> void:
	# Static puzzle screens only need a new frame after input or a visual change.
	OS.low_processor_usage_mode = true
	screen = Screen.instantiate()
	screen.profile_path = profile_path
	add_child(screen)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var safe := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var physical := Vector2(DisplayServer.window_get_size())
		var inset := Rect2(DisplayServer.get_display_safe_area())
		if physical.x > 0 and physical.y > 0 and inset.has_area():
			var ratio := size / physical
			safe = safe.intersection(Rect2(inset.position * ratio, inset.size * ratio))
	layout_safe(safe)


func layout_safe(safe: Rect2) -> void:
	if not safe.has_area():
		return
	var factor := minf(safe.size.x / 720.0, safe.size.y / 1240.0)
	var design := Vector2(720, clampf(safe.size.y / factor, 1240, 1640))
	screen.scale = Vector2.ONE * factor
	screen.size = design
	screen.position = (safe.get_center() - design * factor * 0.5).round()
	screen.queue_redraw()
