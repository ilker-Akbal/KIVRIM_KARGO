extends RefCounted
## One owner per gesture, one activation on release. Synthesized mouse events
## are disabled in project settings so physical touch never dispatches twice.
const MOUSE := -1
const IDLE := -2
var owner := IDLE
var pressed := ""
var origin := Vector2.ZERO
var dragged := false


func cancel() -> void:
	owner = IDLE
	pressed = ""
	dragged = false


func track(event: InputEvent, at: Vector2) -> void:
	var id: int = event.index if event is InputEventScreenDrag else MOUSE
	if owner == id and at.distance_to(origin) > 24:
		dragged = true
		pressed = ""


func handle(event: InputEvent, hit: String, at: Vector2) -> String:
	var id := MOUSE
	if event is InputEventScreenTouch:
		id = event.index
	elif not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return ""
	if event.canceled:
		if owner == id:
			cancel()
		return ""
	if event.pressed:
		if owner == IDLE:
			owner = id
			pressed = hit
			origin = at
		return ""
	if owner != id:
		return ""
	var offset := at - origin
	var action := ""
	if not dragged and offset.length() <= 24 and hit == pressed:
		action = pressed
	elif absf(offset.x) > maxf(90, absf(offset.y) * 1.6):
		action = "swipe_next" if offset.x < 0 else "swipe_prev"
	cancel()
	return action
