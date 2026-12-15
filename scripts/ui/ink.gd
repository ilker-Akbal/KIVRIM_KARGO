extends RefCounted
## Shared palette, lettering, vector glyphs and touch targets in 720-unit coordinates.
const FONT = preload("res://assets/Nunito.ttf")
const PAPER := Color("#fff6e4")
const WHITE := Color("#fffdf6")
const NAVY := Color("#1c3650")
const BLUE := Color("#315c80")
const CORAL := Color("#f6664d")
const RUST := Color("#c64736")
const MINT := Color("#b7e7d6")
const TEAL := Color("#158474")
const HONEY := Color("#ffca56")
const SAND := Color("#e6d5b9")
const MUTED := Color("#52687a")
const PINK := Color("#ffe0d8")
const DANGER := Color("#bc3742")

var c: Control
var hits := {}
var down := ""
var hover := ""
var _fonts := {}
var _boxes := {}


func _init(canvas: Control) -> void:
	c = canvas
	for weight in [700, 850, 1000]:
		var face := FontVariation.new()
		face.base_font = FONT
		face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[weight] = face


func box(r: Rect2, color: Color, radius: float, border := Color.TRANSPARENT, width := 0) -> void:
	if r.size.x <= 0 or r.size.y <= 0:
		return
	var rad := roundi(radius)
	var key := [color, rad, border, width]
	if not _boxes.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(rad)
		style.set_border_width_all(width)
		style.border_color = border
		style.corner_detail = 12
		if _boxes.size() > 128:
			_boxes.clear()
		_boxes[key] = style
	c.draw_style_box(_boxes[key], r)


func disc(p: Vector2, r: float, col: Color) -> void:
	c.draw_circle(p, r, col, true, -1, true)


func ring(p: Vector2, r: float, col: Color, w: float) -> void:
	c.draw_circle(p, r, col, false, w, true)


func line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	c.draw_line(a, b, col, w, true)
	disc(a, w * 0.5, col)
	disc(b, w * 0.5, col)


func path(points: Array, col: Color, w: float) -> void:
	c.draw_polyline(PackedVector2Array(points), col, w, true)
	for p in points:
		disc(p, w * 0.5, col)


func poly(points: Array, col: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array(points), col)


func label(s: String, p: Vector2, fs: int, color := NAVY, weight := 850, max_width := 680.0, align := 0) -> void:
	var face: Font = _fonts[weight]
	var length := face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if length > max_width:
		fs = maxi(10, int(fs * max_width / length))
		length = face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var baseline := p + Vector2((align - 1) * length / 2.0, (face.get_ascent(fs) - face.get_descent(fs)) / 2.0)
	c.draw_string(face, baseline.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)


func paragraph(s: String, area: Rect2, fs := 28, color := NAVY, align := 1, weight := 700) -> void:
	var face: Font = _fonts[weight]
	var rows: Array[String] = []
	while true:
		rows.clear()
		var row := ""
		for word in s.split(" ", false):
			var next := word if row.is_empty() else row + " " + word
			if not row.is_empty() and face.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > area.size.x:
				rows.append(row)
				row = word
			else:
				row = next
		rows.append(row)
		if rows.size() * fs * 1.2 <= area.size.y or fs <= 19:
			break
		fs -= 1
	var pos := area.get_center() - Vector2(align * area.size.x / 2, (rows.size() - 1) * fs * 0.6)
	for row in rows:
		label(row, pos, fs, color, weight, area.size.x, align)
		pos.y += fs * 1.2


func zone(id: String, r: Rect2) -> void:
	hits[id] = r


func hit(p: Vector2) -> String:
	for key in hits:
		if hits[key].has_point(p):
			return key
	return ""


func button(id: String, r: Rect2, s: String, glyph := "", bg := WHITE, fg := NAVY, fs := 34, enabled := true, chevron := false) -> void:
	var shadow := SAND if bg == WHITE else bg.darkened(0.22)
	if enabled:
		zone(id, r.grow(4))
		if down == id:
			r.position.y += 6
		elif hover == id:
			bg = bg.lightened(0.075)
	else:
		fg = Color("#897f72")
		bg = Color("#f0e6d3")
		shadow = SAND
	var radius := minf(32, r.size.y * 0.33)
	box(Rect2(r.position + Vector2(0, 7 if down != id else 2), r.size), shadow, radius)
	box(r, bg, radius, Color("#eadcc6") if bg == WHITE else Color.TRANSPARENT, 2 if bg == WHITE else 0)
	var center := r.get_center()
	var gap := 0.0
	if not glyph.is_empty():
		var face: Font = _fonts[1000]
		var length := minf(face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, r.size.x - 100)
		gap = 30 if not s.is_empty() else 0
		var dx := -(length + 17) / 2.0 if not s.is_empty() else 0.0
		if chevron:
			dx = 58 - r.size.x / 2.0
		icon(glyph, center + Vector2(dx, 0), 41 if not s.is_empty() else 38, fg)
	if not s.is_empty():
		if chevron:
			label(s, Vector2(r.position.x + 105, center.y), fs, fg, 850, r.size.x - 177, 1)
			icon("next", Vector2(r.end.x - 49, center.y), 29, MUTED)
		else:
			label(s, center + Vector2(gap, 0), fs, fg, 1000, r.size.x - gap * 2.0 - 36)


func star(p: Vector2, r: float, col: Color, n := 5, inner := 0.55) -> void:
	var pts := []
	for i in n * 2:
		pts.append(p + Vector2.UP.rotated(i * PI / n) * r * (1.0 if i % 2 == 0 else inner))
	poly(pts, col)


func arrow(p: Vector2, direction: Vector2, length: float, color: Color, width: float) -> void:
	var head := p + direction * length * 0.5
	var corner := head - direction * length * 0.41
	var wing := direction.orthogonal() * length * 0.38
	line(head - direction * length, head, color, width)
	path([corner + wing, head, corner - wing], color, width)


func icon(name: String, p: Vector2, s: float, col: Color) -> void:
	var w := s * 0.112
	var r := s * 0.39
	match name:
		"station":
			path([p + Vector2(-0.47, -0.06)*s, p + Vector2(0, -0.43)*s, p + Vector2(0.47, -0.06)*s], col, w)
			path([p + Vector2(-0.34, -0.12)*s, p + Vector2(-0.34, 0.39)*s, p + Vector2(0.34, 0.39)*s, p + Vector2(0.34, -0.12)*s], col, w)
			line(p + Vector2(0, 0.1)*s, p + Vector2(0, 0.36)*s, col, w * 1.65)
		"album":
			for side in [-1, 1]:
				var v := Vector2(side, 0) * s
				var a := p - Vector2(0, s * 0.26)
				var b := p + Vector2(0, s * 0.38)
				path([a, a + v * 0.42 - Vector2(0, 0.1*s), b + v * 0.42 - Vector2(0, 0.1*s), b, a], col, w)
		"stamp":
			box(Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), HONEY, 5)
			for side in [-1, 1]:
				for j in range(-2, 3):
					disc(p + Vector2(side * r, j * r * 0.4), w * 0.74, HONEY)
					disc(p + Vector2(j * r * 0.4, side * r), w * 0.74, HONEY)
			box(Rect2(p - Vector2.ONE * r * 0.82, Vector2.ONE * r * 1.64), CORAL, 4)
			star(p, s * 0.28, WHITE)
		"entry":
			arrow(p, Vector2.DOWN, s * 0.77, col, s * 0.164)
		"play":
			var pts := [p + Vector2(-0.24, -0.36) * s, p + Vector2(0.35, 0) * s, p + Vector2(-0.24, 0.36) * s]
			poly(pts, col)
			path([pts[0], pts[1], pts[2], pts[0]], col, w * 1.3)
		"grid":
			for x in [-1, 1]:
				for y in [-1, 1]:
					box(Rect2(p + Vector2(x, y) * s * 0.248 - Vector2.ONE * s * 0.192, Vector2.ONE * s * 0.384), col, s * 0.091)
		"settings":
			ring(p, s * 0.297, col, s * 0.204)
			for i in 8:
				var d := Vector2.UP.rotated(i * PI / 4.0)
				line(p + d * s * 0.35, p + d * s * 0.423, col, s * 0.166)
		"back", "next":
			var d := -1 if name == "back" else 1
			path([p + Vector2(-0.16 * d, -0.34) * s, p + Vector2(0.18 * d, 0) * s, p + Vector2(-0.16 * d, 0.34) * s], col, w * 1.3)
		"left", "right", "restart":
			var d := 1 if name == "right" else -1
			var a := -0.35 if d == 1 else PI + 0.35
			c.draw_arc(p, r, a - d * 4.97, a, 44, col, w, true)
			var tip := p + Vector2.from_angle(a) * r
			path([tip + Vector2(-0.24 * d, -0.07) * s, tip, tip + Vector2(0.095 * d, -0.22) * s], col, w)
		"undo":
			path([p + Vector2(-0.16, -0.41) * s, p + Vector2(-0.41, -0.17) * s, p + Vector2(-0.16, 0.06) * s], col, w)
			line(p + Vector2(-0.4, -0.17) * s, p + Vector2(0.13, -0.17) * s, col, w)
			c.draw_arc(p + Vector2(0.13, 0.10) * s, s * 0.27, -PI / 2, PI / 2, 32, col, w, true)
			line(p + Vector2(0.13, 0.37) * s, p + Vector2(-0.05, 0.37) * s, col, w)
		"check":
			path([p + Vector2(-0.37, -0.01) * s, p + Vector2(-0.095, 0.26) * s, p + Vector2(0.385, -0.27) * s], col, w * 1.35)
		"lock":
			c.draw_arc(p - Vector2(0, s * 0.096), s * 0.234, -PI, 0, 32, col, w, true)
			box(Rect2(p - Vector2(0.36, 0.12) * s, Vector2(0.72, 0.54) * s), col, s * 0.1)
		"close", "blocked":
			for sign_x in [-1, 1]:
				line(p + Vector2(sign_x, -1) * s * 0.29, p + Vector2(-sign_x, 1) * s * 0.29, col, w * 1.4)
		"star":
			star(p, s * 0.51, col)
		"target":
			box(Rect2(p - Vector2.ONE * s * 0.425, Vector2.ONE * s * 0.85), MINT, s * 0.22, col, maxi(2, roundi(w)))
		"tip":
			ring(p - Vector2(0, 0.105 * s), s * 0.294, col, w)
			line(p + Vector2(-0.12, 0.39) * s, p + Vector2(0.12, 0.39) * s, col, w)
		"joint":
			disc(p, s * 0.48, NAVY)
			disc(p, s * 0.38, HONEY)
			disc(p, s * 0.13, NAVY)
		"help":
			label("?", p, int(s * 1.36), col, 1000)
