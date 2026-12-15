extends RefCounted
## Board coordinates are derived from integer state every frame. The same transform
## positions the joint hit areas, the preview, and the animated chain.
const Ink = preload("res://scripts/ui/ink.gd")
const Game = preload("res://scripts/core/game.gd")
const Motion = preload("res://scripts/ui/motion.gd")
const Rules = preload("res://scripts/core/rules.gd")

var i: Ink
var field: Rect2
var step: float
var joint_centers: Array[Vector2] = []
var _level: Dictionary


func _init(ink: Ink) -> void:
	i = ink


func layout(area: Rect2, game: Game) -> void:
	_level = game.level
	var grid := Vector2(_level.size)
	step = minf(156, minf(area.size.x / grid.x, area.size.y / grid.y))
	field = Rect2(area.get_center() - grid * step / 2, grid * step)
	joint_centers.clear()
	for idx in game.cells.size() - 1:
		joint_centers.append((at(game.cells[idx]) + at(game.cells[idx + 1])) * 0.5)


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


func render(game: Game, selected: int, motion: Motion, time: float) -> void:
	_tiles(motion.lid())
	var points: Array[Vector2] = []
	var lift := motion.lift()
	var moving := not motion.old.is_empty()
	var show_selection := selected >= 0 and not moving and not game.won
	if _level.id == 6 and show_selection and motion.invalid.is_empty():
		for dir in [-1, 1]:
			if game.preview(selected, dir).valid:
				_lift_arc(at(game.cells[selected]), at(game.cells.back()), dir)
	for idx in game.cells.size():
		var point := at(game.cells[idx])
		if moving and idx > motion.pivot:
			var pivot := at(motion.old[motion.pivot])
			point = pivot + (at(motion.old[idx]) - pivot).rotated(motion.angle())
			point.y -= step * 0.116 * lift
		if not motion.invalid.is_empty() and motion.invalid.cells[idx] in motion.invalid.bad:
			point.x += motion.shift()
		points.append(point)
	for idx in points.size() - 1:
		var a := points[idx]
		var b := points[idx + 1]
		i.line(a, b, Ink.NAVY, step * 0.29)
		i.line(a, b, Ink.HONEY if show_selection and idx >= selected else Color("#daa55a"), step * 0.23)
		i.c.draw_dashed_line(a, b, Ink.PAPER, 3, 6)
	for idx in points.size():
		var raised := lift if idx > motion.pivot else 0.0
		var active := show_selection and idx > selected
		var bad: bool = not motion.invalid.is_empty() and motion.invalid.cells[idx] in motion.invalid.bad
		var settle := 1.0 - 0.07 * sin(PI * minf(1, motion.lid() * 5))
		_parcel(points[idx], step * (0.786 + raised * 0.06) * settle, idx, active, raised, bad, show_selection and not active)
	if _level.entry != Vector2i.ZERO and not moving and not Rules.delivery_ok(_level, game.cells):
		# Point along the required link, from the preceding parcel towards the star.
		# The marker stays in the preceding tile, so it cannot hide a joint or the star.
		var entry := at(_level.socket + _level.entry)
		i.disc(entry, step * 0.31, Ink.WHITE)
		i.disc(entry, step * 0.278, Ink.TEAL)
		i.arrow(entry, -Vector2(_level.entry), step * 0.35, Ink.WHITE, step * 0.078)
	# A parcel may temporarily cover the destination. Keep its star visible.
	if not moving and _level.socket in game.cells and game.cells.back() != _level.socket:
		var badge := at(_level.socket) + Vector2(0.254, -0.254) * step
		i.disc(badge, 0.165 * step, Ink.WHITE)
		i.disc(badge, 0.145 * step, Ink.TEAL)
		i.star(badge, 0.127 * step, Ink.WHITE)
	for idx in points.size() - 1:
		var loc := (points[idx] + points[idx + 1]) * 0.5
		var pulse: bool = selected == -1 and _level.id == 1 and game.moves == 0 and idx == 1
		_joint(loc, idx, selected == idx and not game.won, pulse, time)
	if show_selection:
		if motion.invalid.is_empty():
			for dir in [-1, 1]:
				_preview(game.preview(selected, dir), selected, dir, false)
		else:
			_preview(motion.invalid, selected, motion.direction, true)
	if motion.lid() > 0:
		_delivery(motion.lid())


func _lift_arc(pivot: Vector2, end: Vector2, direction: int) -> void:
	var offset := end - pivot
	var color := Ink.BLUE if direction < 0 else Ink.CORAL
	var count := ceili(offset.length() * PI / 34)
	for j in range(1, count):
		var p := pivot + offset.rotated(direction * j * PI / (2 * count))
		if field.has_point(p):
			i.disc(p, 6.0, Ink.WHITE)
			i.disc(p, 4.1, color)


func _tiles(pack: float) -> void:
	i.box(field.grow(17), Color("#d9c6a9"), 37)
	i.box(Rect2(field.position - Vector2(17, 22), field.size + Vector2(34, 32)), Color("#ecddc5"), 37)
	for x in _level.size.x:
		for y in _level.size.y:
			var cell := Vector2i(x, y)
			var p := at(cell)
			var r := Rect2(p - Vector2.ONE * step * 0.5, Vector2.ONE * step)
			i.box(r.grow(-3.2), Color("#fff9ec"), step * 0.135)
			if cell in _level.blocked:
				i.box(r.grow(-7), Color("#d0bdac"), 17, Color("#b8a594"), 3)
				i.icon("blocked", p, step * 0.45, Color("#977969"))
			elif cell not in _level.target:
				i.disc(p, 4, Color("#e4d6bf"))
	for cell in _level.target:
		var p := at(cell)
		var r := Rect2(p - Vector2.ONE * step * 0.5, Vector2.ONE * step)
		i.c.draw_rect(r.grow(0.35), Color("#93d8be") if pack > 0 else Ink.MINT)
		i.box(r.grow(-5), Color("#c9eee1"), step * 0.14)
		if cell == _level.socket:
			i.star(p, step * 0.336, Ink.TEAL)
			i.star(p, step * 0.246, Ink.WHITE)
	for cell in _level.target:
		var p := at(cell)
		for d in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
			if cell + d in _level.target:
				continue
			var edge := p + Vector2(d) * step * 0.5
			var half := Vector2(d).orthogonal() * step * 0.50
			i.line(edge - half, edge + half, Ink.TEAL, 11 if pack > 0 else 7)
			var inset := edge - Vector2(d) * 9
			i.c.draw_dashed_line(inset - half * 0.83, inset + half * 0.83, Ink.TEAL, 2, 6)


func _parcel(p: Vector2, s: float, idx: int, active: bool, lift: float, bad: bool, stationary: bool) -> void:
	var rect := Rect2(p - Vector2.ONE * s * 0.5, Vector2.ONE * s)
	var dark := idx % 2 == 0
	var color := Ink.BLUE if dark else Ink.CORAL
	var edge := Ink.NAVY if dark else Ink.RUST
	var tape := Color("#83b7ce") if dark else Color("#ffd084")
	if stationary and not bad:
		color = color.lerp(Ink.PAPER, 0.32)
		edge = edge.lerp(Ink.PAPER, 0.25)
	var r := s * 0.193
	if active or bad:
		i.box(rect.grow(minf(11.0, step * 0.11)), Ink.DANGER if bad else Ink.HONEY, r + 7, Ink.WHITE, 2)
	i.box(Rect2(rect.position + Vector2(0, 5 + lift * 0.18 * s), rect.size), Color("#142b4438"), r)
	i.box(rect, edge, r)
	i.box(Rect2(rect.position, rect.size - Vector2(0, s * 0.084)), color, r)
	i.line(p + Vector2(-0.31, -0.433) * s, p + Vector2(0.31, -0.433) * s, Color("#ffffff38"), s * 0.038)
	var pts := []
	for q in [Vector2(-0.125, -0.5), Vector2(0.125, -0.5), Vector2(0.125, -0.121), Vector2(0.065, -0.169), Vector2(0, -0.121), Vector2(-0.065, -0.169), Vector2(-0.125, -0.121)]:
		pts.append(p + q * s)
	i.poly(pts, tape)
	if idx == 0:
		i.icon("lock", p + Vector2(0, 0.125) * s, 0.442 * s, Ink.WHITE)
		i.disc(p + Vector2(0, 0.183) * s, s * 0.036, edge)
	elif idx == _level.start.size() - 1 and _level.socket != Vector2i(-1, -1):
		i.star(p + Vector2(0, 0.104) * s, s * 0.24, Ink.WHITE)
	else:
		var tag := p + s * Vector2(-0.078, 0.134)
		i.box(Rect2(tag - s * Vector2(0.211, 0.122), s * Vector2(0.422, 0.244)), Ink.WHITE, 5)
		for j in 5:
			var a := tag + Vector2(-0.14 + j * 0.065, -0.067) * s
			i.line(a, a + Vector2(0, 0.135) * s, Ink.NAVY, 2 if j % 2 else 3)


func _joint(p: Vector2, idx: int, selected: bool, pulse: bool, time: float) -> void:
	var r := clampf(step * 0.238, 22, 33)
	if selected or pulse:
		var offset := 6 * sin(time * 4.4) if pulse else 0.0
		i.ring(p, r + 8 + offset, Ink.HONEY, 6)
		i.disc(p, r + 4, Ink.WHITE)
	i.disc(p + Vector2(0, 3), r + 1, Color("#10213d77"))
	i.disc(p, r, Ink.NAVY)
	i.disc(p, r * 0.82, Ink.HONEY if not selected else Ink.WHITE)
	var limit: int = _level.limits.get(str(idx), 0)
	if limit != 0:
		i.icon("right" if limit == 1 else "left", p, r * 1.14, Ink.NAVY)
	else:
		i.label(str(idx + 1), p, roundi(r * 1.1), Ink.NAVY, 1000)


func _preview(result: Dictionary, joint: int, dir: int, failed: bool) -> void:
	if result.reason == "direction":
		if failed:
			i.ring(joint_centers[joint], step * 0.29, Ink.DANGER, 8)
		return
	var col := Ink.BLUE if dir < 0 else Ink.CORAL
	var radius := clampf(step * 0.177, 16, 23)
	var seen := []
	for idx in range(joint + 1, result.cells.size()):
		var cell: Vector2i = result.cells[idx]
		var bad: bool = cell in result.bad
		if not result.valid and not bad:
			continue
		var p := at(cell)
		var out := not field.has_point(p)
		var mark := p + Vector2(dir * 0.23, dir * 0.23) * step
		if out:
			mark = mark.clamp(field.position - Vector2.ONE * 5, field.end + Vector2.ONE * 5)
		if mark in seen:
			continue
		seen.append(mark)
		var outline := Ink.DANGER if bad else col
		if not out:
			var r := Rect2(p - Vector2.ONE * 0.412 * step, Vector2.ONE * 0.824 * step)
			i.box(r, Color(outline, 0.27 if bad else 0.13), step * 0.178, outline, 6 if bad else 3)
			if bad:
				i.disc(p, radius * 1.14, Ink.WHITE)
				i.icon("close", p, radius * 1.84, Ink.DANGER)
		i.disc(mark, radius + 3, Ink.WHITE)
		i.disc(mark, radius, col)
		i.icon("left" if dir < 0 else "right", mark, radius * 1.38, Ink.WHITE)
		if bad and out:
			var x := mark + Vector2(radius * 0.78, -radius * 0.81)
			i.disc(x, radius * 0.78, Ink.WHITE)
			i.disc(x, radius * 0.666, Ink.DANGER)
			i.icon("close", x, radius, Ink.WHITE)


func _delivery(t: float) -> void:
	var amount := smoothstep(0.15, 0.56, t)
	var center := Vector2.ZERO
	for cell in _level.target:
		center += at(cell)
		# Two cardboard flaps meet in the middle of every occupied frame tile.
		var half := step * 0.5
		var p := at(cell) - Vector2.ONE * half
		var dim := Vector2(step, half * amount)
		i.box(Rect2(p, dim), Color("#eaae62"), 4)
		i.box(Rect2(p + Vector2(0, step - dim.y), dim), Color("#d8984c"), 4)
		if amount >= 0.995:
			i.box(Rect2(p + Vector2(half * 0.77, 0), Vector2(half * 0.46, step)), Color("#ffcf82"), 0)
	center /= _level.target.size()
	var size := smoothstep(0.5, 0.67, t) * 65
	if size > 0:
		i.disc(center, size, Ink.WHITE)
		i.disc(center, size * 0.875, Ink.TEAL)
		i.icon("check", center, size * 1.2, Ink.WHITE)
		for idx in 16:
			var d := Vector2.from_angle(TAU * idx / 16.0)
			var a := center + d * (size + (t - 0.5) * 226)
			i.line(a, a + d * 20, [Ink.HONEY, Ink.CORAL, Ink.TEAL][idx % 3], 8)
