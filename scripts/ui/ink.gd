extends RefCounted
## Shared palette, lettering, vector glyphs and touch targets in 720-unit coordinates.
const FONT = preload("res://assets/Nunito.ttf")
const MASK = preload("res://assets/stencils.svg")
const SOLID := Rect2(60, 60, 8, 8)
const CIRCLE := Rect2(2, 2, 124, 124)
const TILE := Rect2(258, 258, 124, 124)
const CASE := Rect2(386, 258, 124, 124)
const TAPE := Rect2(2, 386, 124, 124)
const BARCODE := Rect2(130, 386, 124, 124)
const FIBRES := Rect2(258, 386, 124, 124)
const HALO := Rect2(386, 386, 124, 124)
static var NO_UV := PackedVector2Array()
const GLYPHS := {"left":0, "right":1, "restart":0, "undo":2, "lock":3, "back":4, "next":5,
	"check":6, "close":7, "blocked":7, "play":8, "tip":9, "station":10, "album":11, "grid":12,
	"settings":13, "entry":14, "star":15}
const TEXT_SCALE := [1.0, 1.14, 1.28]
const DARK := Color("#071e34")
const FOREST := Color("#005343")
const BRICK := Color("#a02818")
const TITLE := 47
const BODY := 29
const SMALL := 25
const MARGIN := 36
const RADIUS := 30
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
var high_contrast := false
var text_size := 0
var hits := {}
var down := ""
var hover := ""
var _fonts := {}
var _metrics := {700: {}, 850: {}, 1000: {}}
var _last_paragraph := ""
var _last_area := Vector2.ZERO
var _last_style := Vector2i.ZERO
var _line_size := 0
var _lines: Array[String] = []
# Buffer runs of non-overlapping labels so drawing each button does not
# require two texture changes. Storage is reused across frames.
var _batch := false
var _text_count := 0
var _labels: Array[Array] = []


func begin_labels() -> void:
	assert(not _batch)
	_batch = true


func end_labels() -> void:
	for index in _text_count:
		var row := _labels[index]
		c.draw_string(row[0], row[1], row[2], HORIZONTAL_ALIGNMENT_LEFT, -1, row[3], row[4])
	_text_count = 0
	_batch = false


func _init(canvas: Control) -> void:
	c = canvas
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for weight in [700, 850, 1000]:
		var face := FontVariation.new()
		face.base_font = FONT
		face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_fonts[weight] = face


# One small alpha atlas. Split each rounded shape into straight spans and
# four corners, keeping native texture batches instead of a mesh per corner.
func box(r: Rect2, color: Color, radius: float, border := Color.TRANSPARENT, width := 0) -> void:
	if not r.has_area():
		return
	var rad := minf(radius, minf(r.size.x, r.size.y) * 0.5)
	if color.a > 0:
		_round(r, color, rad, 0.0)
	if width > 0 and border.a > 0:
		_round(r, border, rad, width)


func _round(r: Rect2, tint: Color, rad: float, stroke: float) -> void:
	if rad < 1:
		c.draw_rect(r, tint, stroke == 0, maxf(1.0, stroke))
		return
	# Most tiles and parcels have a fixed corner-to-side ratio. They can
	# share a single quad instead of cutting the same corners every frame.
	if not stroke and is_equal_approx(r.size.x, r.size.y):
		var ratio := rad / r.size.x
		if ratio > 0.132 and ratio < 0.251:
			var src := TILE if ratio < 0.166 else (CASE if ratio < 0.218 else HALO)
			c.draw_texture_rect_region(MASK, r, src, tint)
			return
	var tile := clampi(roundi(stroke*15.5/rad), 1, 9) if stroke > 0 else 0
	var base := Vector2((tile%4)*128+2, floorf(tile/4.0)*128+2)
	var a := r.position
	var b := r.end - Vector2.ONE*rad
	var span := r.size - Vector2.ONE*rad*2.0
	c.draw_texture_rect_region(MASK, Rect2(a.x, a.y, rad, rad), Rect2(base.x, base.y, 62, 62), tint)
	c.draw_texture_rect_region(MASK, Rect2(b.x, a.y, rad, rad), Rect2(base.x+62, base.y, 62, 62), tint)
	c.draw_texture_rect_region(MASK, Rect2(a.x, b.y, rad, rad), Rect2(base.x, base.y+62, 62, 62), tint)
	c.draw_texture_rect_region(MASK, Rect2(b.x, b.y, rad, rad), Rect2(base.x+62, base.y+62, 62, 62), tint)
	var thickness := minf(rad, stroke) if stroke else rad
	if span.x > 0.01:
		if stroke:
			c.draw_texture_rect_region(MASK, Rect2(a.x+rad, a.y, span.x, thickness), SOLID, tint)
			c.draw_texture_rect_region(MASK, Rect2(a.x+rad, r.end.y-thickness, span.x, thickness), SOLID, tint)
		else:
			c.draw_texture_rect_region(MASK, Rect2(a.x+rad, a.y, span.x, r.size.y), SOLID, tint)
	if span.y > 0.01:
		c.draw_texture_rect_region(MASK, Rect2(a.x, a.y+rad, thickness, span.y), SOLID, tint)
		c.draw_texture_rect_region(MASK, Rect2(r.end.x-thickness, a.y+rad, thickness, span.y), SOLID, tint)


func disc(p: Vector2, r: float, col: Color) -> void:
	c.draw_texture_rect_region(MASK, Rect2(p - Vector2.ONE*r, Vector2.ONE*r*2), CIRCLE, col)


func ring(p: Vector2, r: float, col: Color, w: float) -> void:
	var size := r+w*0.5
	var tile := clampi(roundi(w*15.5/size), 1, 9)
	var src := Rect2((tile%4)*128+2, floorf(tile/4.0)*128+2, 124, 124)
	c.draw_texture_rect_region(MASK, Rect2(p - Vector2.ONE*size, Vector2.ONE*size*2), src, col)


func line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	c.draw_line(a, b, col, w, a.x != b.x and a.y != b.y)
	disc(a, w * 0.5, col)
	disc(b, w * 0.5, col)


func path(points: Array, col: Color, w: float) -> void:
	for j in range(1, points.size()):
		c.draw_line(points[j-1], points[j], col, w, true)
	for p in points:
		disc(p, w * 0.5, col)


func arc(center: Vector2, radius: float, start: float, end: float, segments: int, col: Color, w: float, _aa := true) -> void:
	var count := mini(segments, ceili(4 + absf(end-start)*sqrt(radius)*1.12))
	var colors := PackedColorArray([col])
	var axis := Vector2.from_angle(start)
	var near := radius-w*0.5
	var far := radius+w*0.5
	for j in range(1, count+1):
		var next := Vector2.from_angle(lerpf(start, end, float(j)/count))
		c.draw_primitive(PackedVector2Array([center+axis*near, center+axis*far, center+next*far, center+next*near]), colors, NO_UV)
		axis = next


func poly(points: Array, col: Color) -> void:
	var colors := PackedColorArray([col])
	if points.size() == 3:
		c.draw_primitive(PackedVector2Array(points), colors, NO_UV)
		return
	var indices := Geometry2D.triangulate_polygon(PackedVector2Array(points))
	for j in range(0, indices.size(), 3):
		c.draw_primitive(PackedVector2Array([points[indices[j]], points[indices[j+1]], points[indices[j+2]]]), colors, NO_UV)


func scaled(fs: int) -> int:
	# Keep the masthead fixed. Text in controls is then fitted to its actual slot.
	return fs if fs >= 80 else roundi(fs * TEXT_SCALE[text_size])


func _width(s: String, weight: int, fs: int) -> float:
	var bucket: Dictionary = _metrics[weight]
	var key := str(fs) + "_" + s
	if not bucket.has(key):
		if bucket.size() >= 2048:
			bucket.clear()
		bucket[key] = _fonts[weight].get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	return bucket[key]


func label(s: String, p: Vector2, fs: int, color := NAVY, weight := 850, max_width := 680.0, align := 0) -> void:
	_text(s, p, scaled(fs), color, weight, max_width, align)


func _text(s: String, p: Vector2, fs: int, color: Color, weight: int, max_width: float, align: int) -> void:
	var face: Font = _fonts[weight]
	var length := _width(s, weight, fs)
	while length > max_width and fs > 10:
		fs = maxi(10, mini(fs-1, int(fs*max_width/length)))
		length = _width(s, weight, fs)
	if high_contrast:
		if color in [NAVY, MUTED, BLUE]:
			color = DARK
		elif color == TEAL:
			color = FOREST
		elif color in [CORAL, RUST, DANGER]:
			color = BRICK
	var baseline := p + Vector2((align - 1) * length / 2.0, (face.get_ascent(fs) - face.get_descent(fs)) / 2.0)
	if not _batch:
		c.draw_string(face, baseline.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
		return
	if _text_count == _labels.size():
		_labels.append([null, null, null, null, null])
	var row := _labels[_text_count]
	row[0] = face
	row[1] = baseline.round()
	row[2] = s
	row[3] = fs
	row[4] = color
	_text_count += 1


func paragraph(s: String, area: Rect2, fs := 28, color := NAVY, align := 1, weight := 700) -> void:
	fs = scaled(fs)
	# The same two-line tip stays visible throughout a fold. Cache exactly
	# one reflow, while keeping position, tint and focus live on each draw.
	var style := Vector2i(fs, weight)
	if s != _last_paragraph or area.size != _last_area or style != _last_style:
		_last_paragraph = s
		_last_style = style
		_last_area = area.size
		_line_size = _wrap(s, area.size, fs, weight)
	fs = _line_size
	var pos := area.get_center() - Vector2(align * area.size.x / 2, (_lines.size()-1)*fs*0.58)
	for row in _lines:
		_text(row, pos, fs, color, weight, area.size.x, align)
		pos.y += fs * 1.16


func _wrap(s: String, size: Vector2, fs: int, weight: int) -> int:
	var words := s.split(" ", false)
	while true:
		_lines.clear()
		var row := ""
		for word in words:
			var next := word if row.is_empty() else row + " " + word
			if not row.is_empty() and _width(next, weight, fs) > size.x:
				_lines.append(row)
				row = word
			else:
				row = next
		_lines.append(row)
		if _lines.size() * fs * 1.16 <= size.y or fs <= 19:
			break
		fs -= 1
	return fs


func panel(r: Rect2, color := WHITE, radius := 30, accent := Color.TRANSPARENT) -> void:
	box(Rect2(r.position+Vector2(0,6), r.size), Color("#74381521"), radius)
	var edge := DARK if high_contrast else accent
	box(r, color, radius, edge, 3 if edge.a else 0)


func focus_ring(id: String) -> void:
	if hits.has(id):
		var r: Rect2 = hits[id]
		box(r.grow(-2), Color.TRANSPARENT, 22, WHITE, 8)
		box(r.grow(-2), Color.TRANSPARENT, 22, DARK, 5)
		box(r.grow(-7), Color.TRANSPARENT, 18, HONEY, 3)


func zone(id: String, r: Rect2) -> void:
	hits[id] = r


func hit(p: Vector2) -> String:
	for key in hits:
		if hits[key].has_point(p):
			return key
	return ""


func button(id: String, r: Rect2, s: String, glyph := "", bg := WHITE, fg := NAVY, fs := 34, enabled := true, chevron := false) -> void:
	if high_contrast:
		if bg == CORAL:
			bg = BRICK
		elif bg in [NAVY, BLUE]:
			bg = DARK
		elif bg == TEAL:
			bg = FOREST
		if fg == NAVY:
			fg = DARK
	elif bg == CORAL:
		bg = Color("#e75239")
	var shadow := SAND if bg == WHITE else bg.darkened(0.22)
	if enabled:
		zone(id, r.grow(4))
		if down == id:
			r.position.y += 6
		elif hover == id:
			bg = bg.lightened(0.075)
	else:
		fg = MUTED if high_contrast else Color("#7b7061")
		bg = Color("#f0e6d3")
		shadow = SAND
	var radius := minf(32, r.size.y * 0.33)
	box(Rect2(r.position + Vector2(0, 7 if down != id else 2), r.size), shadow, radius)
	box(r, bg, radius, DARK if high_contrast else Color("#e3cfb2"), 3 if high_contrast else (2 if bg == WHITE else 0))
	if enabled and bg not in [WHITE, DARK] and r.size.x >= 160:
		box(Rect2(r.position.x + radius, r.position.y+3, r.size.x-radius*2, 3), Color("#ffffff38"), 1.5)
	var center := r.get_center()
	var gap := 0.0
	if not glyph.is_empty():
		var length := minf(_width(s, 1000, scaled(fs)), r.size.x - 100)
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
			label(s, center + Vector2(gap, 0), fs, fg, 1000, r.size.x - gap * 2.0 - 40)


func star(p: Vector2, r: float, col: Color, n := 5, inner := 0.55) -> void:
	if n == 5 and is_equal_approx(inner, 0.55):
		icon("star", p, r * 2, col)
		return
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
	if name in GLYPHS:
		var id: int = GLYPHS[name]
		var tile := Rect2(512+(id%4)*128, floorf(id/4.0)*128, 128, 128)
		c.draw_texture_rect_region(MASK, Rect2(p-Vector2.ONE*s*0.5, Vector2.ONE*s), tile, col)
		return
	match name:
		"stamp":
			box(Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), HONEY, 5)
			for side in [-1, 1]:
				for j in range(-2, 3):
					disc(p + Vector2(side * r, j * r * 0.4), w * 0.74, HONEY)
					disc(p + Vector2(j * r * 0.4, side * r), w * 0.74, HONEY)
			box(Rect2(p - Vector2.ONE * r * 0.82, Vector2.ONE * r * 1.64), CORAL, 4)
			star(p, s * 0.28, WHITE)
		"target":
			box(Rect2(p - Vector2.ONE * s * 0.425, Vector2.ONE * s * 0.85), MINT, s * 0.22, col, maxi(2, roundi(w)))
		"joint":
			disc(p, s * 0.48, NAVY)
			disc(p, s * 0.38, HONEY)
			disc(p, s * 0.13, NAVY)
		"help":
			label("?", p, int(s * 1.36), col, 1000)
