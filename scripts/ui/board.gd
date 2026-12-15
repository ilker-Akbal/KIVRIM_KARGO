extends RefCounted
## A single board transform serves the grid, hit tests, previews and the moving chain.
## Positions are computed from Game snapshots. No drawing operation commits a move.
const Ink = preload("res://scripts/ui/ink.gd")
const Game = preload("res://scripts/core/game.gd")
const Motion = preload("res://scripts/ui/motion.gd")
const Rules = preload("res://scripts/core/rules.gd")

const SIDES := [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]
const STAMP_T := (Motion.STAMP_AT - Motion.TURN) / Motion.PACK
const LIFT_HEIGHT := 0.107
const BOARD_RIM := 18.0

var i: Ink
var field: Rect2
var step: float
var joint_centers: Array[Vector2] = []
var _level: Dictionary
var _frame: Rect2
var _safe: Rect2
var _runs: Array[Rect2] = []
var _edges := PackedVector2Array()
var _seams := PackedVector2Array()
var _snapshot: Array
var _selected := -1
var _left := {}
var _right := {}
var _tile_centers := PackedVector2Array()
var _tiles_by_kind: Array[int] = []
var _number_sizes := PackedInt32Array()


func _init(ink: Ink) -> void:
	i = ink


func layout(area: Rect2, game: Game) -> void:
	_safe = area.grow(32)
	var grid := Vector2(game.level.size)
	step = minf(156, minf(area.size.x / grid.x, area.size.y / grid.y))
	var next := Rect2(area.get_center() - grid * step / 2, grid * step)
	if next != field or not is_same(game.level, _level):
		_level = game.level
		field = next
		_selected = -1
		_frame_geometry()
	joint_centers.resize(game.cells.size() - 1)
	for idx in joint_centers.size():
		joint_centers[idx] = (at(game.cells[idx]) + at(game.cells[idx + 1])) * 0.5


func at(cell: Vector2i) -> Vector2:
	return field.position + (Vector2(cell) + Vector2.ONE * 0.5) * step


func nearest(p: Vector2) -> int:
	var best := -1
	var dist := maxf(50, step * 0.45)
	for j in joint_centers.size():
		var distance := p.distance_to(joint_centers[j])
		if distance <= dist:
			dist = distance
			best = j
	return best


## Runs of adjacent target cells let two lids close over a single irregular
## silhouette. Holes, notches and obstacles stay exposed throughout.
func _frame_geometry() -> void:
	_tile_centers.clear()
	_tiles_by_kind.clear()
	_number_sizes.resize(_level.start.size()-1)
	for x in _level.size.x:
		for y in _level.size.y:
			var pos := Vector2i(x,y)
			_tile_centers.append(at(pos))
			_tiles_by_kind.append(1 if pos in _level.target else (2 if pos in _level.blocked else 0))
	_edges.clear()
	_seams.clear()
	_runs.clear()
	for cell: Vector2i in _level.target:
		var p := at(cell)
		if cell + Vector2i.LEFT not in _level.target:
			var count := 1
			while cell + Vector2i.RIGHT * count in _level.target:
				count += 1
			var run := Rect2(p - Vector2.ONE * step * 0.5, Vector2(count, 1) * step)
			_frame = run if _runs.is_empty() else _frame.merge(run)
			_runs.append(run)
		for d: Vector2i in SIDES:
			if cell + d in _level.target:
				continue
			var edge := p + Vector2(d) * step * 0.5
			var half := Vector2(d).orthogonal() * step * 0.5
			_edges.append(edge - half * 1.045)
			_edges.append(edge + half * 1.045)
			var inset := edge - Vector2(d) * minf(9, step * 0.09)
			for j in 4:
				var stitch := inset + half * ((j - 1.5) * 0.43)
				_seams.append(stitch - half * 0.117)
				_seams.append(stitch + half * 0.117)


## The group is rigid. Only its connection to the grounded pivot flexes as
## the whole lifted tail moves upward by the same amount.
func positions(game: Game, motion: Motion) -> PackedVector2Array:
	var points := PackedVector2Array()
	points.resize(game.cells.size())
	var moving := not motion.old.is_empty()
	var pivot := at(motion.old[motion.pivot]) if moving else Vector2.ZERO
	var rise := Vector2.UP * step * LIFT_HEIGHT * motion.lift()
	var angle := motion.angle()
	for idx in points.size():
		if moving and idx > motion.pivot:
			points[idx] = pivot + (at(motion.old[idx]) - pivot).rotated(angle) + rise
		else:
			points[idx] = at(game.cells[idx])
		if _problem(motion, idx):
			points[idx].x += motion.shift()
	return points


func _problem(motion: Motion, idx: int) -> bool:
	return not motion.invalid.is_empty() and idx > motion.pivot and motion.invalid.cells[idx] in motion.invalid.bad


## A long diagonal can leave the screen midway through a legal quarter turn.
## Only then, fit the entire board and airborne tail into the space between
## the HUD and controls. Use a uniform scale, with the opposite edge fixed.
func _motion_view(points: PackedVector2Array, motion: Motion) -> Transform2D:
	var bounds := _safe
	var angle := motion.angle()
	var extent := absf(cos(angle)) + absf(sin(angle))
	# The outer halo has rounded corners. Its projected radius is a circle
	# plus the projection of the smaller square between the corner centres.
	var halo := Vector2.ONE * step * (0.242 + 0.262 * extent)
	var shade := Vector2.DOWN * step * (motion.lift() * 0.14)
	for j in range(motion.pivot + 1, points.size()):
		bounds = bounds.expand(points[j] - halo).expand(points[j] + halo + shade)
	if bounds.is_equal_approx(_safe):
		return Transform2D.IDENTITY
	var zoom := minf(_safe.size.x / bounds.size.x, _safe.size.y / bounds.size.y)
	return Transform2D(0, Vector2.ONE * zoom, 0, _safe.get_center() - bounds.get_center() * zoom)


## The board and the two turn buttons use the same immutable game snapshot.
## A turn, undo or restart replaces cells. Keep just the current pair.
func preview(game: Game, joint: int, dir: int) -> Dictionary:
	if joint != _selected or not is_same(_snapshot, game.cells):
		_snapshot = game.cells
		_selected = joint
		_left = game.preview(joint, -1)
		_right = game.preview(joint, 1)
	return _left if dir < 0 else _right


func render(game: Game, selected: int, motion: Motion, time: float) -> void:
	var lid := motion.lid()
	var moving := not motion.old.is_empty()
	var joint := motion.pivot if moving else (selected if not game.won else -1)
	var points := positions(game, motion)
	var view := _motion_view(points, motion) if moving else Transform2D.IDENTITY
	var normal_step := step
	if view != Transform2D.IDENTITY:
		i.c.draw_set_transform_matrix(view)
	_tiles(lid)
	if view != Transform2D.IDENTITY:
		i.c.draw_set_transform(Vector2.ZERO)
		points = view * points
		step *= view.x.x
	if joint >= 0 and not moving and _level.id == 6 and motion.invalid.is_empty():
		for dir in [-1, 1]:
			if preview(game, joint, dir).valid:
				_lift_arc(points[joint], points[-1], dir)
	if moving:
		# Grounded buttons and straps must never float above the lifted parcels.
		_segment(points, 0, joint, joint, motion, false, time)
		_segment(points, joint + 1, points.size() - 1, joint, motion, false, time)
		step = normal_step
	else:
		var teach: bool = _level.id == 1 and game.moves == 0 and selected == -1
		_segment(points, 0, points.size() - 1, joint, motion, teach, time)
		if joint >= 0:
			if motion.invalid.is_empty():
				for dir in [-1, 1]:
					_preview(preview(game, joint, dir), joint, dir, false)
			else:
				_preview(motion.invalid, joint, motion.direction, true)
		_destination(game)
	if lid > 0:
		_delivery(lid)


func _segment(points: PackedVector2Array, first: int, last: int, joint: int, motion: Motion, teach: bool, time: float) -> void:
	var raised := first > 0
	var rise := motion.lift() if raised else 0.0
	var angle := motion.angle() if raised else 0.0
	var seat := motion.seat() if raised else 0.0
	var side := step * (0.778 + rise * 0.042 - seat * 0.037)
	for idx in range(first, last + 1):
		var active := joint >= 0 and idx > joint
		_parcel(points[idx], side, idx, active, rise, angle, _problem(motion, idx), joint >= 0 and not active)
	for idx in range(maxi(0, first - 1), last):
		var a := points[idx]
		var b := points[idx + 1]
		_strap(a, b, joint >= 0 and idx >= joint)
	for idx in range(maxi(0, first - 1), last):
		var focus := idx == joint
		var accent := motion.accent() if focus else 0.0
		if teach and idx == 1:
			accent = 0.55 + 0.45 * sin(time * 4.4)
		_number_sizes[idx] = _joint(points[idx].lerp(points[idx+1], 0.5), idx, focus, accent)
	# Draw the numerals in one font pass instead of alternating the atlas
	# and the font texture at each joint.
	var ink := Color("#071d35") if i.high_contrast else Ink.NAVY
	for idx in range(maxi(0, first - 1), last):
		var fs := _number_sizes[idx]
		if fs > 0:
			i.label(str(idx + 1), points[idx].lerp(points[idx+1], 0.5), fs, ink, 1000, fs * 1.26)


func _lift_arc(pivot: Vector2, end: Vector2, direction: int) -> void:
	var offset := end - pivot
	var color := _turn_color(direction)
	var count := ceili(offset.length() * PI / 34)
	for j in range(1, count):
		var p := pivot + offset.rotated(direction * j * PI / (2 * count))
		if field.has_point(p):
			i.disc(p, 6.0, Ink.WHITE)
			i.disc(p, 4.1, color)


func _tiles(pack: float) -> void:
	var hc := i.high_contrast
	var rim := Color("#8c7862") if hc else Color("#d6bfa1")
	i.box(field.grow(BOARD_RIM), rim, 37)
	i.box(Rect2(field.position - Vector2(18, 22), field.size + Vector2(36, 33)), Ink.SAND, 37)
	for run in _runs:
		i.c.draw_rect(run.grow(0.4), Color("#89d6bb") if pack > 0 else Ink.MINT)
	var size := Vector2.ONE * step
	for idx in _tile_centers.size():
		var p := _tile_centers[idx]
		var tile := Rect2(p - size * 0.5, size)
		if _tiles_by_kind[idx] == 1:
			i.c.draw_texture_rect_region(Ink.MASK, tile.grow(-4), Ink.TILE, Color("#a9ebd3") if hc else Color("#cff0e1"))
		elif _tiles_by_kind[idx] == 2:
			var edge := Ink.NAVY if hc else Color("#917465")
			i.box(tile.grow(-4), Color("#e2cebb"), step * 0.15, edge, 4 if hc else 3)
			i.icon("blocked", p, step * 0.44, edge)
			for sign_x in [-1, 1]:
				for sign_y in [-1, 1]:
					i.disc(p + Vector2(sign_x, sign_y) * step * 0.317, step * 0.028, edge)
		else:
			i.c.draw_texture_rect_region(Ink.MASK, tile.grow(-3.1), Ink.TILE, Ink.WHITE)
			i.disc(p, 3.5, Color("#e4d6bf"))
	var frame_color := Color("#005244") if hc else Ink.TEAL
	var width := (9.0 if hc else 6.5) + 4.0 * smoothstep(0.0, 0.11, pack)
	i.c.draw_multiline(_edges, frame_color, width)
	if not hc:
		i.c.draw_multiline(_seams, frame_color, 2.1)
	if _level.socket != Rules.NO_SOCKET:
		_target_star(at(_level.socket), step * 0.34)


func _target_star(p: Vector2, radius: float) -> void:
	var teal := Color("#00483f") if i.high_contrast else Ink.TEAL
	i.star(p, radius, teal)
	i.star(p, radius * 0.68, Ink.WHITE)


func _destination(game: Game) -> void:
	if _level.socket == Rules.NO_SOCKET or Rules.delivery_ok(_level, game.cells):
		return
	# Keep the marker visible on top of an incorrectly parked parcel without
	# covering its lock or its label. Pins occupy the upper right corner.
	if _level.socket in game.cells:
		var badge := at(_level.socket) + Vector2(0.245, -0.245) * step
		i.disc(badge, 0.195 * step, Ink.WHITE)
		_target_star(badge, 0.187 * step)
	if _level.entry == Vector2i.ZERO:
		return
	var cell: Vector2i = _level.socket + _level.entry
	var occupied := cell in game.cells
	var p := at(cell) + (Vector2(0.22, -0.22) * step if occupied else Vector2.ZERO)
	var r := step * (0.19 if occupied else 0.268)
	i.disc(p, r + 3.4, Ink.WHITE)
	i.disc(p, r, Color("#00483f") if i.high_contrast else Ink.TEAL)
	i.arrow(p, -Vector2(_level.entry), r * 1.24, Ink.WHITE, r * 0.32)


func _parcel(p: Vector2, side: float, idx: int, active: bool, lift: float, angle: float, bad: bool, stationary: bool) -> void:
	var dark := idx % 2 == 0
	var hc := i.high_contrast
	var face := Ink.BLUE if dark else Ink.CORAL
	var edge := Ink.NAVY if dark else Ink.RUST
	var tape := Color("#91c5d7") if dark else Color("#ffd189")
	if hc:
		face = Color("#123b65") if dark else Color("#d9331f")
		edge = Color("#061827") if dark else Color("#6e180e")
	elif stationary and not bad:
		face = face.lerp(Ink.PAPER, 0.32)
		edge = edge.lerp(Ink.PAPER, 0.18)
		tape = tape.lerp(Ink.PAPER, 0.25)
	# Square cases rotate as a unit. Seals and labels stay upright. The rim is
	# rotationally symmetric and the light and shadow remain in world space.
	var rect := Rect2(-Vector2.ONE * 0.5 * side, Vector2.ONE * side)
	var radius := side * 0.198
	var tilted := angle != 0.0
	if tilted:
		i.c.draw_set_transform(p, angle)
	else:
		rect.position += p
	var down := Vector2.DOWN.rotated(-angle) * side
	var shadow := rect
	shadow.position += down * (0.064 + lift * 0.194)
	i.box(shadow, Color("#142b4438"), radius)
	if active or bad:
		var halo := Ink.DANGER if bad else Ink.HONEY
		if hc:
			halo = Color("#c40831") if bad else Color("#ffcf00")
		i.box(rect.grow(side * 0.111), halo, radius + side * 0.095, Ink.NAVY if hc else Ink.WHITE, 3)
	i.box(rect, edge, radius)
	var inset := rect.grow(-side * (0.051 if hc else 0.034))
	inset.position -= down * 0.039
	i.box(inset, face, radius * 0.86)
	if tilted:
		i.c.draw_set_transform(Vector2.ZERO)
	# A pressed seam and short fibre marks pick up light across the paper.
	var light := Color(1, 1, 1, 0.35)
	var seam := 0.439 - absf(sin(angle * 2.0)) * 0.076
	var left := p - Vector2(0.28, seam) * side
	i.c.draw_texture_rect_region(Ink.MASK, Rect2(left, Vector2(0.56, 0.032)*side), Ink.SOLID, light)
	if not hc:
		var fibres := Rect2(p + Vector2(0.21, -0.265)*side, Vector2(0.134, 0.124)*side)
		i.c.draw_texture_rect_region(Ink.MASK, fibres, Ink.FIBRES, Color("#ffffff40"))
	var top := seam + 0.04
	var ribbon := Rect2(p - Vector2(0.129, top)*side, Vector2(0.258, top-0.116)*side)
	i.c.draw_texture_rect_region(Ink.MASK, ribbon, Ink.TAPE, tape)
	var shine := Rect2(p - Vector2(0.09, top)*side, Vector2(0.023, top-0.19)*side)
	i.c.draw_texture_rect_region(Ink.MASK, shine, Ink.SOLID, light)
	if idx == 0:
		var lock := p + Vector2.DOWN * side * 0.054
		i.icon("lock", lock, side * 0.467, Ink.WHITE)
		i.disc(lock + Vector2.DOWN * side * 0.06, side * 0.05, edge)
		var bar := Rect2(lock + Vector2(-0.0245, 0.06) * side, Vector2(0.049, 0.093) * side)
		i.c.draw_texture_rect_region(Ink.MASK, bar, Ink.SOLID, edge)
	elif idx == _level.start.size() - 1 and _level.socket != Rules.NO_SOCKET:
		i.star(p + Vector2.DOWN * side * 0.071, side * 0.243, Ink.WHITE)
	else:
		var tag := p + side * Vector2(-0.046, 0.099)
		i.box(Rect2(tag - side * Vector2(0.214, 0.122), side * Vector2(0.428, 0.244)), Ink.WHITE, side * 0.044)
		var bars := Rect2(tag - Vector2(0.163, 0.073)*side, Vector2(0.326, 0.146)*side)
		i.c.draw_texture_rect_region(Ink.MASK, bars, Ink.BARCODE, Ink.NAVY)


func _strap(a: Vector2, b: Vector2, active: bool) -> void:
	# A woven strap is visible across the edge of each case. Its ends follow
	# the same centres as the button even during the pivot's vertical flex.
	var axis := (b - a).normalized()
	var side := axis.orthogonal() * step
	var start := a.lerp(b, 0.257)
	var end := a.lerp(b, 0.743)
	i.c.draw_line(start, end, Ink.NAVY, step * 0.283)
	i.c.draw_line(start, end, Ink.HONEY if active else Color("#d6a361"), step * 0.218)
	for sign_y in [-1, 1]:
		var seam: Vector2 = side * 0.075 * sign_y
		i.c.draw_dashed_line(start + seam, end + seam, Ink.WHITE, step * 0.021, step * 0.052)


func _joint(p: Vector2, idx: int, selected: bool, accent: float) -> int:
	var r := clampf(step * 0.246, 19, 35)
	var ink := Color("#071d35") if i.high_contrast else Ink.NAVY
	if selected or accent > 0:
		var expansion := step * 0.045 * accent
		i.disc(p, r * 1.25 + expansion, ink)
		i.disc(p, r * 1.18 + expansion, Ink.HONEY)
		i.disc(p, r * 1.06, Ink.WHITE)
		r += expansion * 0.38
	else:
		i.disc(p + Vector2(0, 3), r + 1, Color("#10213d77"))
	i.disc(p, r, ink)
	i.disc(p, r * 0.825, Ink.WHITE if selected else Ink.HONEY)
	var limit: int = _level.limits.get(str(idx), 0)
	if limit != 0:
		i.icon("right" if limit == 1 else "left", p, r * 1.18, ink)
		return 0
	return roundi(r * 1.16)


func _turn_color(dir: int) -> Color:
	if i.high_contrast:
		return Color("#083669") if dir < 0 else Color("#9a2116")
	return Ink.BLUE if dir < 0 else Ink.RUST


## The reason on the result describes its first failure. A long tail can
## contain several distinct conflicts, so classify every bad cell separately.
func marker_kind(result: Dictionary, cell: Vector2i) -> String:
	if result.reason == "direction":
		return "direction"
	if cell not in result.bad:
		return "landing" if result.valid else ""
	if not Rect2i(Vector2i.ZERO, _level.size).has_point(cell):
		return "bounds"
	return "blocked" if cell in _level.blocked else "overlap"


func marker_position(cell: Vector2i, dir: int) -> Vector2:
	# Opposite corners keep both arrows readable on a shared destination.
	var p := at(cell) + Vector2.ONE * dir * step * 0.235
	return p.clamp(field.position, field.end)


func _preview(result: Dictionary, joint: int, dir: int, failed: bool) -> void:
	if result.reason == "direction":
		if failed:
			var center := joint_centers[joint]
			i.ring(center, step * 0.314, Ink.DANGER, 7)
			i.line(center + Vector2(-0.2, 0.2) * step, center + Vector2(0.2, -0.2) * step, Ink.DANGER, 5)
		return
	var col := _turn_color(dir)
	var radius := clampf(step * 0.18, 14, 24)
	var seen := PackedVector2Array()
	for idx in range(joint + 1, result.cells.size()):
		var cell: Vector2i = result.cells[idx]
		var kind := marker_kind(result, cell)
		if kind.is_empty():
			continue
		var p := at(cell)
		var mark := marker_position(cell, dir)
		if mark in seen:
			continue
		seen.append(mark)
		if kind == "bounds":
			var out := (p - p.clamp(field.position, field.end)).normalized()
			var side := out.orthogonal()
			var bar := mark + out * (radius * 0.79)
			i.line(bar - side * radius, bar + side * radius, Ink.WHITE, 10)
			i.line(bar - side * radius, bar + side * radius, Ink.DANGER, 6)
			mark -= out * radius * 0.67
			var stop := mark - out * (radius * 1.72)
			_conflict(stop, radius * 0.8)
		else:
			var bad := kind != "landing"
			var edge := Ink.DANGER if bad else col
			var opacity := 0.27 if bad else 0.14
			var half := step * (0.438 if dir < 0 else 0.392)
			var r := Rect2(p - Vector2.ONE * half, Vector2.ONE * 2 * half)
			i.box(r, Color(edge, opacity), step * 0.162, edge, 6 if bad or failed else (5 if i.high_contrast else 3))
			if kind == "overlap":
				# Reserve the top right for the destination and the diagonal
				# for turn arrows. Keep the lock and parcel label readable.
				_conflict(p + Vector2(-0.295, 0.205) * step, radius * 0.74)
				if dir > 0:
					mark = p + Vector2(0.295, 0.205) * step
			elif kind == "blocked":
				# Retain the tile's bolted corners and cross.
				i.icon("blocked", p, radius * 2.27, Ink.DANGER)
		# Left uses a square tab. Right uses a round one. Shapes, corners and
		# drawn turn arrows remain distinct even in a monochrome screenshot.
		if dir < 0:
			var tab := Rect2(mark - Vector2.ONE * radius, Vector2.ONE * radius * 2)
			i.box(tab.grow(2.8), Ink.WHITE, radius * 0.57)
			i.box(tab, col, radius * 0.43)
		else:
			i.disc(mark, radius + 2.8, Ink.WHITE)
			i.disc(mark, radius, col)
		i.icon("left" if dir < 0 else "right", mark, radius * 1.4, Ink.WHITE)


func _conflict(p: Vector2, radius: float) -> void:
	i.disc(p, radius + 2.6, Ink.WHITE)
	i.disc(p, radius, Ink.DANGER)
	i.icon("close", p, radius * 1.58, Ink.WHITE)


func _delivery(t: float) -> void:
	# The two cardboard flaps share one meeting line across the whole frame.
	# Clip strips analytically, so even a ring-shaped frame retains its hole.
	var close := smoothstep(0.12, 0.53, t)
	if close <= 0.0:
		return
	var center := _frame.get_center()
	var half := _frame.size.y * 0.5 * close
	var top_y := _frame.position.y + half
	var bottom_y := _frame.end.y - half
	var tape := smoothstep(0.49, 0.62, t) * _frame.size.y
	for strip in _runs:
		var top := minf(strip.end.y, top_y)
		var bottom := maxf(strip.position.y, bottom_y)
		if top > strip.position.y:
			i.c.draw_rect(Rect2(strip.position, Vector2(strip.size.x, top - strip.position.y + 0.35)), Color("#edb76e"))
		if bottom < strip.end.y:
			i.c.draw_rect(Rect2(strip.position.x, bottom, strip.size.x, strip.end.y - bottom + 0.35), Color("#dda059"))
		for y in [top_y, bottom_y]:
			if y >= strip.position.y and y < strip.end.y:
				i.c.draw_line(Vector2(strip.position.x, y), Vector2(strip.end.x, y), Color("#a96739"), 4.0)
		if tape > 0:
			var band := Rect2(center.x - step * 0.196, _frame.position.y, step * 0.392, tape)
			var clipped := strip.intersection(band)
			if clipped.has_area():
				i.c.draw_rect(clipped, Color("#ffda91"))
	i.c.draw_multiline(_edges, Ink.TEAL, 7)
	if t >= STAMP_T - 0.11:
		_postmark(center, t)


func _postmark(center: Vector2, t: float) -> void:
	var press := smoothstep(STAMP_T - 0.11, STAMP_T, t)
	var settle := clampf((t - STAMP_T) / 0.142, 0, 1)
	var scale := press * (1.0 + 0.14 * sin(PI * press) - 0.072 * sin(PI * settle))
	var size := clampf(step * 0.68, 51, 80) * scale
	if size < 1.0:
		return
	var p := center + Vector2.UP * (1 - press) * 34
	var seal := Color("#005145") if i.high_contrast else Ink.TEAL
	i.disc(p + Vector2.DOWN * 4, size, Color("#53352046"))
	i.disc(p, size, Ink.WHITE)
	i.disc(p, size * 0.91, seal)
	i.ring(p, size * 0.78, Ink.WHITE, maxf(1, size * 0.042))
	i.icon("check", p, size * 0.88, Ink.WHITE)
	for sx in [-1, 1]:
		i.star(p + Vector2(sx, 0) * size * 0.577, size * 0.089, Ink.WHITE)
	if t < STAMP_T:
		return
	# The ink has landed. A short burst of paper marks expands and fades.
	var burst := smoothstep(STAMP_T, 1, t)
	for j in 10:
		var d := Vector2.from_angle(TAU * j / 10.0)
		var a := p + d * size * (1.22 + burst * 0.66)
		var b := a + d * size * 0.325 * (1 - burst)
		var color := Ink.CORAL if j % 2 else Ink.HONEY
		i.c.draw_line(a, b, Color(color, 1 - burst), 7, true)
