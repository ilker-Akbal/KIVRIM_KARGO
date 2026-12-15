extends RefCounted
## Six 560 × 300 postal scenes. The same buildings are used for silhouettes,
## thumbnails, full-size previews and the live upgrade animation.

const Ink = preload("res://scripts/ui/ink.gd")
const SKY := ["#ffc9a4", "#89d8e9", "#fcb196", "#bde8d0", "#abd9ee", "#314574"]
const GROUND := ["#f5cd90", "#edb578", "#f5bd91", "#99c96b", "#ecf7ef", "#587393"]
const TRIM := ["#dd583b", "#297694", "#256a69", "#b44936", "#256869", "#575884"]
const CREAM := Color("#fff1cf")
const SUN := Color("#fff0a2")
const RED := Color("#df513b")
const GOLD := Color("#ffbc43")
const WOOD := Color("#a76140")
const LEAF := Color("#277763")
const DARK := Ink.NAVY
const SHADE := Color("#718795")
const LIGHT := Color("#fff5cc83")
const SHADOW := Color("#13284433")
const CONTACT := Color("#13284455")
const BRASS := Color("#bf783a")
const GLASS := Color("#7dd4d6")

var i: Ink
var _origin: Vector2
var _scale: float
var _light := 0.0


func _init(ink: Ink) -> void:
	i = ink


func draw(station: int, stage: int, p: Vector2, scale: float, locked := false, progress := 1.0) -> void:
	_origin = p
	_scale = scale
	_light = smoothstep(0.22, 0.85, progress) if stage == 3 and not locked else 0.0
	i.c.draw_set_transform(p, 0, Vector2.ONE * scale)
	_landscape(station, locked)
	var trim := (DARK if i.high_contrast else SHADE) if locked else Color(TRIM[station - 1])
	if not locked:
		_foundation(station)
	match station:
		1: _market(trim, locked)
		2: _pier(trim, locked)
		3: _clock_tower(trim, locked)
		4: _orchard(trim, locked)
		5: _lodge(trim, locked)
		6: _observatory(trim, locked)
	if not locked:
		_door(trim)
		_improvements(stage, clampf(progress, 0, 1), trim)
	i.c.draw_set_transform(p, 0, Vector2.ONE * scale)
	i.box(Rect2(0, 0, 560, 300), Color.TRANSPARENT, 25,
		DARK if i.high_contrast else SHADOW, 5 if i.high_contrast else 3)
	i.c.draw_set_transform(Vector2.ZERO)


func _foundation(station: int) -> void:
	# Long ambient shadow, a dark contact line and individual paving stones.
	i.box(Rect2(110, 241, 360, 24), SHADOW, 12)
	i.box(Rect2(125, 241, 313, 12), CONTACT, 6)
	if station != 2:
		for j in 3:
			var width := 42 + 11 * j
			i.box(Rect2(277 - width, 256 + 14*j, width, 10), LIGHT, 4)
			i.box(Rect2(283, 256 + 14*j, width, 10), LIGHT, 4)
	# The last upgrade illuminates the pavement, even in the twilight scene.
	if _light > 0:
		for x in [54, 506]:
			i.box(Rect2(x-42, 249, 84, 18), Color(SUN, 0.62 * _light), 9)


func _landscape(station: int, locked: bool) -> void:
	var sky := Color("#d7e1df") if locked else Color(SKY[station - 1])
	var ground := Color("#adbec0") if locked else Color(GROUND[station - 1])
	i.box(Rect2(0, 0, 560, 300), sky, 25)
	if locked:
		_hills(Color("#c1ced0"))
	elif station == 6:
		i.disc(Vector2(83, 56), 42, Color("#c0d9f92b"))
		i.disc(Vector2(83, 56), 31, CREAM)
		i.disc(Vector2(96, 46), 28, sky)
		for k in 16:
			i.star(Vector2(21 + k * 151 % 513, 16 + k * 43 % 126), 3 + k % 5, SUN, 4, 0.27)
		_hills(Color("#485a83"))
		_hills(DARK, 35)
	else:
		var sun := Vector2(457, 53) if station != 3 else Vector2(83, 58)
		i.disc(sun, 48, Color("#fff8ad32"))
		i.disc(sun, 39, Color("#ffedb077"))
		i.disc(sun, 31, SUN)
		i.box(Rect2(sun + Vector2(-27, 14), Vector2(73, 6)), Color("#ffffff99"), 3)
		var cloud_x := 404 if station == 3 else 43
		i.disc(Vector2(cloud_x + 42, 45), 19, Ink.WHITE)
		i.disc(Vector2(cloud_x + 19, 52), 13, Ink.WHITE)
		i.box(Rect2(cloud_x, 46, 99, 19), Ink.WHITE, 10)
		match station:
			1, 3: _streets(station == 3)
			2: _harbor()
			4:
				_hills(Color("#87bf89"))
				_hills(Color("#51a278"), 28)
				for x in [76, 472]:
					i.box(Rect2(x - 7, 143, 14, 84), WOOD, 5)
					for offset in [Vector2(-27, 7), Vector2(25, 5), Vector2(0, -26)]:
						var fruit: Vector2 = Vector2(x, 144) + offset
						i.disc(fruit, 42, LEAF)
						i.disc(fruit - Vector2(4, 3), 37, Color("#469562"))
						for d in [Vector2(-13, -11), Vector2(12, 9)]:
							i.disc(fruit + d, 9, RED)
							i.disc(fruit + d - Vector2(3, 3), 3, CREAM)
			5: _peaks()
	i.box(Rect2(0, 215, 560, 85), ground, 25)
	i.c.draw_rect(Rect2(0, 215, 560, 39), ground)
	if not locked:
		if station == 2:
			for y in [220, 247, 276]:
				i.line(Vector2(7, y), Vector2(553, y), WOOD, 4)
		else:
			i.poly([Vector2(252, 235), Vector2(308, 235), Vector2(361, 300), Vector2(199, 300)],
				Color("#fff3c686") if station != 5 else Color("#cedfe4"))
		for x in [23, 78, 125, 164, 387, 436, 491, 520]:
			var a := Vector2(x, 267 + x * 17 % 19)
			i.box(Rect2(a, Vector2(14 + x * 7 % 15, 5)), LIGHT, 3)
			i.disc(a + Vector2(-5, 3), 2, SHADOW)
	else:
		i.box(Rect2(117, 239, 326, 17), SHADOW, 8)


func _hills(color: Color, shift := 0) -> void:
	i.poly([Vector2(0, 148 + shift), Vector2(79, 111 + shift), Vector2(261, 177 + shift),
		Vector2(431, 98 + shift), Vector2(560, 143 + shift), Vector2(560, 222), Vector2(0, 222)], color)


func _streets(tall: bool) -> void:
	for k in 10:
		var x := k * 56
		var y := (97 if tall else 136) + (k * 29 % 49)
		var tint := Color("#ce7e68") if tall else Color("#df9772")
		i.box(Rect2(x, y, 56, 218 - y), tint.lightened(k % 3 * 0.12), 4)
		if tall:
			i.box(Rect2(x + 10, y - 15, 36, 23), tint, 3)
		else:
			i.poly([Vector2(x, y + 4), Vector2(x + 28, y - 26), Vector2(x + 56, y + 4)], tint)
		for j in 2:
			i.box(Rect2(x + 11 + 22 * j, y + 17, 12, 20), Color("#ffdc9d"), 4)


func _harbor() -> void:
	i.c.draw_rect(Rect2(0, 159, 560, 75), Color("#319da7"))
	for k in 13:
		var a := Vector2(17 + k * 41, 170 + k * 17 % 38)
		i.line(a, a + Vector2(19, 0), Ink.MINT, 4)
	i.line(Vector2(65, 90), Vector2(65, 159), DARK, 4)
	i.poly([Vector2(59, 96), Vector2(59, 152), Vector2(20, 152)], Ink.WHITE)
	i.poly([Vector2(72, 108), Vector2(105, 152), Vector2(72, 152)], RED)
	i.poly([Vector2(14, 158), Vector2(117, 158), Vector2(98, 173), Vector2(32, 173)], DARK)
	for k in 3:
		var p := Vector2(439 + k * 39, 104 + (k % 2) * 20)
		i.path([p + Vector2(-10, -6), p, p + Vector2(10, -6)], DARK, 4)


func _peaks() -> void:
	for x in [85, 459]:
		i.poly([Vector2(x - 85, 217), Vector2(x, 62), Vector2(x + 99, 217)], Color("#75a6be"))
		i.poly([Vector2(x - 32, 121), Vector2(x, 62), Vector2(x + 38, 121),
			Vector2(x + 13, 110), Vector2(x, 128), Vector2(x - 13, 110)], Ink.WHITE)
	for x in [35, 91, 466, 523]:
		for j in 3:
			var y: int = 179 - j * 24 + x % 20
			i.poly([Vector2(x - 31, y + 34), Vector2(x, y - 31), Vector2(x + 31, y + 34)], LEAF)


func _market(trim: Color, locked: bool) -> void:
	var wall := SHADE if locked else CREAM
	i.box(Rect2(128, 102, 304, 144), wall, 8)
	i.box(Rect2(113, 92, 334, 22), trim, 7)
	i.disc(Vector2(280, 99), 61, trim)
	if locked:
		return
	i.box(Rect2(128, 114, 304, 10), SHADOW, 2)
	i.box(Rect2(128, 232, 304, 14), Color("#e6aa6b"), 5)
	i.arc(Vector2(280, 99), 55, PI+0.17, 4.64, 16, LIGHT, 5, true)
	i.disc(Vector2(280, 99), 50, CREAM)
	i.box(Rect2(230, 96, 100, 66), CREAM, 2)
	i.disc(Vector2(280, 83), 23, BRASS)
	i.disc(Vector2(280, 81), 21, GOLD)
	i.star(Vector2(280, 81), 15, trim)
	for side in [-1, 1]:
		var x: int = 280 + side * 99
		i.box(Rect2(x-57, 96, 108, 5), LIGHT, 3)
		i.box(Rect2(x - 38, 127, 76, 106), Color("#edb884"), 38)
		i.box(Rect2(x-9, 125, 18, 16), trim, 5)
		_window(x, 143, 58, 78, true)
		for k in 3:
			i.box(Rect2(x - 40 + k * 29, 82, 21, 12), trim, 4)


func _pier(trim: Color, locked: bool) -> void:
	var wall := SHADE if locked else Ink.WHITE
	i.box(Rect2(148, 108, 264, 138), wall, 6)
	i.poly([Vector2(109, 113), Vector2(280, 32), Vector2(451, 113)], trim)
	i.line(Vector2(112, 113), Vector2(448, 113), trim, 13)
	if locked:
		return
	i.poly([Vector2(280, 32), Vector2(450, 113), Vector2(280, 113)], SHADOW)
	i.path([Vector2(158, 102), Vector2(280, 45), Vector2(402, 102)], Ink.MINT, 6)
	i.box(Rect2(148, 119, 264, 10), SHADOW, 3)
	for y in range(134, 247, 22):
		i.line(Vector2(150, y), Vector2(410, y), Color("#c1e0df"), 4)
	for x in [194, 366]:
		var port := Vector2(x, 182)
		i.disc(port, 34, DARK)
		i.ring(port, 27, RED, 10)
		for j in 4:
			var d := Vector2.from_angle(PI * (0.25 + j * 0.5))
			i.line(port + d * 23, port + d * 31, CREAM, 8)
		i.disc(port, 17, Color("#79cdd7"))
		i.arc(port, 12, 0.1, 1.47, 10, Ink.BLUE, 4, true)
		i.disc(port - Vector2(6, 6), 5, Ink.WHITE)
	i.line(Vector2(131, 240), Vector2(429, 240), trim, 12)
	i.ring(Vector2(280, 65), 6, CREAM, 4)
	i.line(Vector2(280, 72), Vector2(280, 100), CREAM, 5)
	i.line(Vector2(269, 78), Vector2(291, 78), CREAM, 4)
	i.path([Vector2(261, 88), Vector2(267, 96), Vector2(280, 101), Vector2(293, 96), Vector2(299, 88)], CREAM, 5)


func _clock_tower(trim: Color, locked: bool) -> void:
	var wall := SHADE if locked else Color("#f7d59b")
	i.box(Rect2(122, 133, 316, 113), wall, 7)
	i.box(Rect2(111, 121, 338, 23), trim, 5)
	i.box(Rect2(228, 53, 104, 193), SHADE if locked else CREAM, 4)
	i.poly([Vector2(213, 54), Vector2(280, 13), Vector2(347, 54)], trim)
	i.line(Vector2(215, 54), Vector2(345, 54), trim, 9)
	if locked:
		return
	i.poly([Vector2(280, 13), Vector2(347, 54), Vector2(301, 54)], SHADOW)
	i.box(Rect2(228, 58, 104, 8), SHADOW, 2)
	for edge in [115, 335]:
		i.box(Rect2(edge, 125, 110, 4), LIGHT, 2)
		i.box(Rect2(edge+7, 144, 96, 7), SHADOW, 2)
	i.disc(Vector2(280, 12), 7, GOLD)
	for x in [175, 385]:
		_window(x, 154, 47, 70, true)
	var face := Vector2(280, 86)
	i.disc(face, 33, GOLD)
	i.disc(face, 29, DARK)
	i.disc(face, 24, Ink.WHITE)
	for j in 12:
		i.disc(face + Vector2.from_angle(TAU * j / 12.0) * 20, 2, trim)
	i.path([face + Vector2(-10, -6), face, face + Vector2(12, -11)], DARK, 4)
	i.disc(face, 4, RED)


func _orchard(trim: Color, locked: bool) -> void:
	i.box(Rect2(140, 109, 280, 137), SHADE if locked else Color("#e99957"), 7)
	i.poly([Vector2(116, 119), Vector2(162, 56), Vector2(280, 24),
		Vector2(398, 56), Vector2(444, 119)], trim)
	if locked:
		return
	i.poly([Vector2(280, 24), Vector2(398, 56), Vector2(444, 119), Vector2(366, 119)], SHADOW)
	i.path([Vector2(128, 116), Vector2(168, 64), Vector2(280, 34),
		Vector2(392, 64), Vector2(432, 116)], CREAM, 7)
	for x in range(148, 420, 22):
		i.line(Vector2(x, 120), Vector2(x, 242), Color("#cb7846"), 4)
	i.box(Rect2(140, 119, 280, 11), SHADOW, 2)
	for x in [188, 372]:
		i.box(Rect2(x - 33, 146, 66, 87), trim, 5, CREAM, 6)
		for d in [-1, 1]:
			i.line(Vector2(x - 27, 190 + 36 * d), Vector2(x + 27, 190 - 36 * d), CREAM, 6)
	i.disc(Vector2(280, 81), 23, CREAM)
	i.disc(Vector2(275, 84), 10, RED)
	i.disc(Vector2(285, 84), 10, RED)
	i.line(Vector2(280, 76), Vector2(286, 68), LEAF, 6)
	i.disc(Vector2(272, 81), 3, Ink.WHITE)


func _lodge(trim: Color, locked: bool) -> void:
	i.box(Rect2(154, 106, 252, 140), SHADE if locked else WOOD, 5)
	i.box(Rect2(346, 39, 31, 80), SHADE if locked else RED, 5)
	i.box(Rect2(340, 33, 43, 14), SHADE if locked else Ink.WHITE, 6)
	i.poly([Vector2(103, 136), Vector2(280, 21), Vector2(457, 136)], trim)
	i.path([Vector2(103, 136), Vector2(280, 21), Vector2(457, 136)], SHADE if locked else Ink.WHITE, 19)
	if locked:
		return
	i.poly([Vector2(280, 32), Vector2(438, 135), Vector2(361, 135)], SHADOW)
	i.box(Rect2(154, 136, 252, 8), CONTACT, 2)
	for x in [181, 210, 331, 381]:
		i.box(Rect2(x, 128, 9, 18 + x%19), Ink.WHITE, 5)
	for y in range(150, 245, 22):
		i.line(Vector2(154, y), Vector2(406, y), Color("#874432"), 6)
	for x in [190, 370]:
		_window(x, 155, 48, 66, false)
	for j in 4:
		var d := Vector2.from_angle(j * PI / 4) * 21
		i.line(Vector2(280, 81) - d, Vector2(280, 81) + d, CREAM, 5)
	i.disc(Vector2(280, 81), 6, Ink.CORAL)


func _observatory(trim: Color, locked: bool) -> void:
	var wall := SHADE if locked else Color("#e6daf2")
	i.box(Rect2(123, 145, 314, 100), wall, 23)
	i.disc(Vector2(280, 127), 98, trim)
	i.box(Rect2(182, 124, 196, 122), wall, 7)
	i.line(Vector2(175, 124), Vector2(385, 124), SHADE if locked else GOLD, 14)
	i.line(Vector2(307, 84), Vector2(392, 39), SHADE if locked else DARK, 34)
	i.line(Vector2(381, 17), Vector2(403, 61), SHADE if locked else RED, 13)
	if locked:
		return
	i.box(Rect2(182, 131, 196, 9), SHADOW, 4)
	i.line(Vector2(325, 73), Vector2(385, 42), LIGHT, 6)
	i.line(Vector2(310, 83), Vector2(385, 43), GOLD, 18)
	i.line(Vector2(317, 75), Vector2(373, 45), CREAM, 4)
	i.line(Vector2(385, 21), Vector2(402, 55), LIGHT, 4)
	i.star(Vector2(431, 27), 12, SUN, 4, 0.3)
	i.arc(Vector2(280, 127), 86, PI + 0.2, 4.61, 17, Color("#9d93c6"), 7, true)
	for x in [154, 206, 354, 406]:
		i.box(Rect2(x - 16, 164, 32, 58), trim, 16)
		i.star(Vector2(x, 192), 11, SUN, 4, 0.4)


func _window(x: int, y: int, width: int, height: int, arched: bool) -> void:
	var r := Rect2(x - width * 0.5, y, width, height)
	i.box(Rect2(r.position+Vector2(3, 5), r.size), SHADOW, width * 0.5 if arched else 6)
	i.box(r, DARK, width * 0.5 if arched else 6)
	i.box(r.grow(-6), GOLD.lerp(SUN, _light), (width - 12) * 0.5 if arched else 3)
	i.box(Rect2(x-width*0.25, y+14, width*0.5, height*0.22), LIGHT, 6)
	i.line(Vector2(x, y + 4), Vector2(x, r.end.y - 4), DARK, 5)
	i.line(Vector2(r.position.x + 5, r.get_center().y), Vector2(r.end.x - 5, r.get_center().y), DARK, 5)
	i.line(Vector2(r.position.x - 4, r.end.y), Vector2(r.end.x + 4, r.end.y), DARK, 7)


func _door(trim: Color) -> void:
	i.box(Rect2(236, 150, 94, 99), CONTACT, 10)
	i.box(Rect2(236, 149, 88, 98), DARK, 10)
	i.box(Rect2(243, 157, 74, 85), trim, 6)
	i.box(Rect2(246, 160, 4, 78), LIGHT, 2)
	i.box(Rect2(253, 177, 54, 27), SHADOW, 5)
	i.box(Rect2(253, 175, 54, 25), GLASS.lerp(SUN, _light), 5)
	i.poly([Vector2(259, 175), Vector2(276, 175), Vector2(260, 200), Vector2(253, 200), Vector2(253, 185)], LIGHT)
	i.line(Vector2(280, 175), Vector2(280, 200), trim, 5)
	i.box(Rect2(260, 214, 28, 7), DARK, 4)
	i.box(Rect2(260, 213, 28, 3), GOLD, 2)
	i.disc(Vector2(304, 219), 7, SHADOW)
	i.disc(Vector2(304, 216), 6, GOLD)
	i.disc(Vector2(302, 214), 2.2, CREAM)
	i.line(Vector2(228, 247), Vector2(332, 247), DARK, 10)
	# A winged envelope above every entrance ties the six stations together.
	i.box(Rect2(244, 114, 72, 34), DARK, 10)
	i.box(Rect2(249, 117, 62, 4), Color("#8197ac"), 2)
	i.box(Rect2(259, 119, 42, 24), CREAM, 4)
	i.path([Vector2(261, 122), Vector2(280, 135), Vector2(299, 122)], RED, 4)
	for d in [-1, 1]:
		i.line(Vector2(280 + 33*d, 125), Vector2(280 + 50*d, 125), GOLD, 6)
		i.line(Vector2(280 + 33*d, 135), Vector2(280 + 43*d, 135), GOLD, 5)


func _improvements(stage: int, progress: float, trim: Color) -> void:
	if stage >= 1:
		var first := progress if stage == 1 else 1.0
		if _pop(Vector2(107, 260), first):
			_mailbox()
		for x in [158, 469]:
			if _pop(Vector2(x, 260), first, 0.18):
				_flowers(x)
	if stage >= 2:
		var second := progress if stage == 2 else 1.0
		if _pop(Vector2(280, 149), second, 0, true):
			_awning(trim)
		if _pop(Vector2(404, 260), second, 0.18):
			_parcels()
	if stage >= 3:
		for side in [-1, 1]:
			if _pop(Vector2(280 + 235 * side, 251), progress, 0.12 if side == 1 else 0.0):
				_lantern(side)


# New props settle on their own anchors. Fabric unrolls from the roof rail.
# Existing props stay at their final size and do not replay the animation.
static func reveal_scale(progress: float, delay := 0.0, fabric := false) -> Vector2:
	if progress <= delay:
		return Vector2.ZERO
	if progress >= 1.0:
		return Vector2.ONE
	var t := (progress - delay) / (1.0 - delay)
	var end := t - 1.0
	var rise := 1.0 + end * end * (2.12 * end + 1.12)
	var width := smoothstep(0.0, 0.34, t) if fabric else rise
	var settle := sin(t * TAU) * sin(t * PI)
	return Vector2(width * (1 - 0.032 * settle), rise * (1 + 0.047 * settle))


func _pop(pivot: Vector2, progress: float, delay := 0.0, fabric := false) -> bool:
	var factor := reveal_scale(progress, delay, fabric)
	if factor == Vector2.ZERO:
		return false
	i.c.draw_set_transform(_origin + pivot * _scale * (Vector2.ONE - factor), 0, _scale * factor)
	return true


func _mailbox() -> void:
	i.box(Rect2(75, 254, 77, 12), SHADOW, 6)
	i.box(Rect2(99, 203, 16, 57), DARK, 5)
	i.box(Rect2(80, 252, 54, 11), DARK, 5)
	i.box(Rect2(102, 219, 4, 29), Color("#668697"), 2)
	i.box(Rect2(79, 162, 66, 67), SHADOW, 22)
	i.box(Rect2(74, 157, 66, 67), RED, 22, DARK, 5)
	i.box(Rect2(87, 163, 41, 5), LIGHT, 3)
	i.box(Rect2(83, 177, 48, 10), Color("#ff9d74"), 5)
	i.box(Rect2(83, 175, 48, 9), DARK, 4)
	i.box(Rect2(93, 192, 28, 17), CREAM, 4)
	i.path([Vector2(96, 195), Vector2(107, 203), Vector2(118, 195)], RED, 3)
	i.line(Vector2(136, 191), Vector2(136, 145), DARK, 6)
	i.box(Rect2(133, 141, 25, 16), GOLD, 4)
	i.box(Rect2(137, 143, 18, 4), SUN, 2)
	i.disc(Vector2(136, 191), 6, GOLD)
	i.disc(Vector2(136, 191), 2, BRASS)


func _flowers(x: int) -> void:
	i.box(Rect2(x-24, 254, 60, 11), SHADOW, 5)
	for d in [-1, 1]:
		i.poly([Vector2(x, 245), Vector2(x+25*d, 231), Vector2(x+28*d, 221), Vector2(x+9*d, 226)], LEAF)
	for j in 3:
		var p := Vector2(x + 15 * (j - 1), 231 - (j % 2) * 12)
		i.line(p, Vector2(x, 250), LEAF, 7)
		for k in 5:
			i.disc(p + Vector2.from_angle(k * TAU / 5) * 6, 5, Ink.WHITE if j != 1 else Ink.CORAL)
		i.disc(p, 5, GOLD)
	i.box(Rect2(x - 22, 239, 44, 23), WOOD, 6)
	for offset in [-12, 0, 12]:
		i.box(Rect2(x + offset, 245, 3, 15), SHADOW, 1)
	i.line(Vector2(x - 23, 241), Vector2(x + 23, 241), RED, 8)
	i.box(Rect2(x - 20, 238, 38, 3), LIGHT, 2)


func _awning(trim: Color) -> void:
	i.box(Rect2(201, 165, 164, 18), CONTACT, 9)
	for k in 7:
		var left := 220.5 + 17 * k
		var edge := 199.5 + 23 * k
		var col := trim if k % 2 == 0 else Ink.WHITE
		i.poly([Vector2(left, 148), Vector2(left + 17, 148),
			Vector2(edge + 23, 165), Vector2(edge, 165)], col.lightened(0.09))
		i.box(Rect2(edge, 161, 23, 17), col.darkened(0.13), 8)
		i.box(Rect2(edge+3, 162, 17, 3), LIGHT, 1)
		if k % 2 == 0:
			i.box(Rect2(edge+9, 169, 5, 3), GOLD, 2)
	i.line(Vector2(219, 148), Vector2(341, 148), DARK, 6)
	i.disc(Vector2(219, 148), 4, GOLD)
	i.disc(Vector2(341, 148), 4, GOLD)


func _parcels() -> void:
	i.box(Rect2(348, 253, 117, 11), SHADOW, 6)
	for x in [366, 444]:
		i.box(Rect2(x - 7, 218, 14, 42), DARK, 4)
	i.box(Rect2(346, 218, 118, 16), WOOD, 6)
	i.box(Rect2(352, 230, 107, 5), SHADOW, 2)
	i.line(Vector2(352, 219), Vector2(458, 219), CREAM, 5)
	for k in 3:
		var p: Vector2 = [Vector2(357, 187), Vector2(405, 187), Vector2(380, 156)][k]
		var c: Color = [Ink.CORAL, Ink.BLUE, Color("#e6a055")][k]
		i.box(Rect2(p, Vector2(45, 31)), c, 6, DARK, 3)
		i.box(Rect2(p+Vector2(4, 4), Vector2(37, 3)), LIGHT, 2)
		i.box(Rect2(p+Vector2(32, 4), Vector2(10, 24)), SHADOW, 3)
		i.poly([p+Vector2(17, 2), p+Vector2(28, 2), p+Vector2(28, 15),
			p+Vector2(22, 12), p+Vector2(17, 15)], GOLD)
		i.box(Rect2(p+Vector2(8, 19), Vector2(13, 6)), Ink.WHITE, 2)


func _lantern(side: int) -> void:
	var x := 280 + side * 235
	# Bunting drapes between the streetlamp and the eaves.
	var start := Vector2(x, 111)
	for k in 5:
		var next := Vector2(x - side * 26 * (k + 1), 111 + sin((k + 1) * PI / 5) * 21)
		var mid := (start + next) * 0.5
		var tip := mid + Vector2(2, 22 + k%2*3)
		i.poly([start.lerp(next, 0.08), start.lerp(next, 0.92), tip],
			[RED, CREAM, GOLD, Ink.TEAL, RED][k])
		i.poly([mid, start.lerp(next, 0.92), tip], SHADOW)
		i.c.draw_line(start, next, DARK, 4, true)
		start = next
	i.box(Rect2(x - 5, 107, 10, 149), DARK, 5)
	i.box(Rect2(x - 3, 123, 3, 111), Color("#54758d"), 2)
	i.box(Rect2(x - 9, 227, 18, 24), DARK, 4)
	i.box(Rect2(x - 9, 227, 18, 5), GOLD, 2)
	i.box(Rect2(x - 15, 245, 30, 14), DARK, 6)
	i.disc(Vector2(x, 93), 40, Color(GOLD, 0.29 * _light))
	i.disc(Vector2(x, 93), 30, Color(SUN, 0.6 * _light))
	i.box(Rect2(x - 17, 70, 34, 46), SUN, 8, DARK, 5)
	i.poly([Vector2(x - 25, 74), Vector2(x, 51), Vector2(x + 25, 74)], DARK)
	i.poly([Vector2(x - 18, 72), Vector2(x, 56), Vector2(x-4, 72)], Color("#517692"))
	i.line(Vector2(x - 19, 74), Vector2(x + 19, 74), DARK, 5)
	i.box(Rect2(x - 10, 115, 20, 5), GOLD, 2)
	i.disc(Vector2(x, 51), 5, GOLD)
	i.star(Vector2(x, 93), 13, Color("#ffbd45").lerp(Ink.WHITE, _light), 4, 0.35)
