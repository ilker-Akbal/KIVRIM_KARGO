extends RefCounted
## One owner per gesture, one activation on release. Synthesized mouse events
## are disabled in project settings so physical touch never dispatches twice.
const MOUSE := -1
const IDLE := -2
var owner := IDLE
var pressed := ""


func cancel() -> void:
	owner = IDLE
	pressed = ""


func handle(event: InputEvent, hit: String) -> String:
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
		return ""
	if owner != id:
		return ""
	var action := pressed if hit == pressed else ""
	cancel()
	return action
