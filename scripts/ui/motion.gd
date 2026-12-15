extends RefCounted
## The rules commit before a turn starts. Render only the old snapshot until landing.
const TURN := 0.34
const PACK := 1.1
const INVALID := 1.36

var old: Array = []
var pivot := -1
var direction := 0
var elapsed := 0.0
var invalid := {}
var invalid_left := 0.0
var delivering := false
var guard := 0.0
var enabled := true


func clear() -> void:
	old = []
	pivot = -1
	direction = 0
	delivering = false
	elapsed = 0
	guard = 0
	clear_warning()


func clear_warning() -> void:
	invalid = {}
	invalid_left = 0


func begin(cells: Array, joint: int, dir: int, completed: bool) -> void:
	clear()
	old = cells if enabled else []
	pivot = joint
	direction = dir
	delivering = completed
	guard = TURN + 0.045 if enabled else 0.23


func reject(result: Dictionary, joint: int, dir: int) -> void:
	clear()
	invalid = result
	invalid_left = INVALID
	pivot = joint
	direction = dir
	guard = 0.17


func busy() -> bool:
	return guard > 0 or delivering


func tick(delta: float) -> bool:
	guard = maxf(0, guard - delta)
	invalid_left = maxf(0, invalid_left - delta)
	if invalid_left == 0:
		invalid = {}
	elapsed += delta
	if elapsed >= TURN:
		old = []
	if delivering and (not enabled or elapsed >= TURN + PACK):
		delivering = false
		return true
	return false


func lid() -> float:
	if not enabled or not delivering:
		return 0.0
	return clampf((elapsed - TURN) / PACK, 0, 1)


func angle() -> float:
	return direction * PI * 0.5 * smoothstep(0, TURN, elapsed)


func lift() -> float:
	return sin(PI * clampf(elapsed / TURN, 0, 1)) if not old.is_empty() else 0.0


func shift() -> float:
	if not enabled or invalid.is_empty() or elapsed >= 0.32:
		return 0
	return 8 * sin(elapsed * 64) * (1 - elapsed / 0.32)
