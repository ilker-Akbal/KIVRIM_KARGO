extends RefCounted
## Visual clock only. The game commits the new integer cells before begin().
## Cue offsets are measured from the successful input, including delivery.
const LIFT_AT := 0.012
const TURN_AT := 0.050
const LAND_AT := 0.225
const STAMP_AT := 0.790
const TURN := 0.265
const GUARD := 0.280
const PACK := 0.800
const INVALID := 0.82
const NUDGE := 0.17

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
	# Game keeps immutable snapshots for undo. Do not edit this array in place.
	old = cells if enabled else []
	pivot = joint
	direction = dir
	delivering = completed
	guard = GUARD if enabled else 0.23


func reject(result: Dictionary, joint: int, dir: int) -> void:
	clear()
	invalid = result
	invalid_left = INVALID
	pivot = joint
	direction = dir
	guard = NUDGE


func busy() -> bool:
	return guard > 0 or delivering


func tick(delta: float) -> bool:
	guard = maxf(0, guard - delta)
	if invalid_left > 0:
		invalid_left = maxf(0, invalid_left - delta)
		if invalid_left == 0:
			clear_warning()
	elapsed += delta
	if not old.is_empty() and (not enabled or elapsed >= TURN):
		old = []
	if delivering and (not enabled or elapsed >= TURN + PACK):
		delivering = false
		return true
	return false


func lid() -> float:
	if not enabled or not delivering:
		return 0.0
	return clampf((elapsed - TURN) / PACK, 0, 1)


func accent() -> float:
	if old.is_empty():
		return 0.0
	return smoothstep(0, TURN_AT, elapsed) * (1 - smoothstep(TURN_AT, 0.132, elapsed))


func angle() -> float:
	# Lift and landing overlap the sweep, with zero angular speed at contact.
	var fraction := smoothstep(TURN_AT - 0.016, LAND_AT - 0.009, elapsed)
	return direction * PI * 0.5 * fraction


func lift() -> float:
	if old.is_empty():
		return 0.0
	return smoothstep(LIFT_AT, 0.085, elapsed) * (1 - smoothstep(0.155, LAND_AT, elapsed))


func seat() -> float:
	if old.is_empty() or elapsed <= LAND_AT:
		return 0.0
	# A single fast compression and soft rebound, without changing grid position.
	return sin(PI * clampf((elapsed - LAND_AT) / (TURN - LAND_AT), 0, 1))


func shift() -> float:
	if not enabled or invalid.is_empty() or elapsed >= NUDGE:
		return 0.0
	var t := elapsed / NUDGE
	return direction * 7.0 * sin(TAU * t) * (1 - smoothstep(0, 1, t))
