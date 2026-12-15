extends RefCounted
## Small printed landscapes. The same composition is used on a route, its prize and its album page.
const Ink = preload("res://scripts/ui/ink.gd")
const SKIES := [
	"#ffcf98", "#ffcbad", "#8ed9ef", "#ffcf93", "#efacc0", "#85d1d2",
	"#f7dd90", "#a4d4e4", "#f7bb92", "#9ecff1", "#dfb3e0", "#304573",
	"#f6b598", "#ffcd88", "#90d8d6", "#f5da88", "#a3cbe6", "#20375f"
]
const RED := Color("#e5543b")
const DARK := Color("#273f59")
const SEA := Color("#29979d")
const LEAF := Color("#398675")
const GOLD := Color("#ffbc43")
const PALE := Color("#fff4d7")
const SHADOW := Color("#0d30443d")
const LIGHT := Color("#fff3ce87")
const REFLECTION := Color("#a5f0da99")
const RIDGE := Color("#609cb3")
var i: Ink
var _detail := false


func _init(ink: Ink) -> void:
	i = ink


func draw(route: int, p: Vector2, scale: float, locked := false) -> void:
	# At the 0.23 route-grid scale use just the large printed shapes.
	_detail = scale >= 0.4 and not locked
	i.c.draw_set_transform(p, 0, Vector2.ONE * scale)
	var sky := Color("#d4dedb") if locked else Color(SKIES[route-1])
	var ground := Color("#9cb0b3") if locked else (SEA if route in [3, 5, 8, 15] else LEAF)
	var shade := DARK if i.high_contrast else Color("#718493")
	var night := route in [12, 18]
	i.box(Rect2(0, 0, 480, 240), sky, 20)
	if route == 18:
		_polar_sky(locked, shade)
		if not locked:
			ground = Color("#b8dbe2")
	elif not locked:
		match route:
			10, 17: ground = Color("#d3e9ef")
			13: ground = Color("#ebb683")
			14: ground = Color("#cc7958")
		if night:
			if _detail:
				i.disc(Vector2(111, 72), 52, Color("#e8eeff1c"))
				i.path([Vector2(19, 94), Vector2(42, 49), Vector2(67, 42), Vector2(87, 16)],
					Color("#a6cbed"), 1.7)
				for a in [Vector2(19, 94), Vector2(42, 49), Vector2(67, 42), Vector2(87, 16)]:
					i.star(a, 7, PALE, 4, 0.4)
			i.disc(Vector2(111, 72), 41, PALE)
			i.disc(Vector2(128, 58), 37, sky)
			for k in (13 if _detail else 5):
				i.star(Vector2(34 + k * 149 % 410, 21 + k * 43 % 110), 4 + k % 6, GOLD, 4, 0.29)
			ground = DARK
		else:
			var sun := Vector2(244, 120) if route == 1 else Vector2(391, 62)
			if route == 14:
				sun = Vector2(249, 58)
			if _detail:
				i.disc(sun, 99 if route == 1 else 47, Color("#fff5cf50"))
				i.box(Rect2(119, 55, 63, 5), LIGHT, 3)
				i.box(Rect2(37, 84, 31, 4), LIGHT, 2)
			i.disc(sun, 85 if route == 1 else 35, GOLD)
			i.disc(sun, 74 if route == 1 else 29, Color("#fff4ad"))
			if _detail and route != 15:
				_cloud(38, 60)
				_cloud(289, 98)
			if _detail and route in [3, 5, 9]:
				for k in 2:
					var a := Vector2(64 + k * 52, 108 - k * 17)
					i.path([a + Vector2(-10, -6), a, a + Vector2(10, -7)], DARK, 4)
	# The foreground hides the foothills, leaving the outer corners rounded.
	var hills := Color("#a9bcbe") if locked else (Ink.BLUE if night else sky.darkened(0.15))
	if _detail and route != 18:
		i.poly([Vector2(0, 116), Vector2(71, 106), Vector2(141, 128), Vector2(206, 84),
			Vector2(325, 135), Vector2(419, 94), Vector2(480, 114), Vector2(480, 169),
			Vector2(0, 169)], sky.lightened(0.24))
	i.poly([Vector2(0, 153), Vector2(86, 118), Vector2(207, 165), Vector2(310, 119),
		Vector2(376, 143), Vector2(480, 112), Vector2(480, 204), Vector2(0, 204)], hills)
	i.box(Rect2(0, 174, 480, 66), ground, 20)
	i.c.draw_rect(Rect2(0, 174, 480, 34), ground)
	if _detail:
		i.c.draw_rect(Rect2(0, 174, 480, 10), LIGHT if route in [3, 5, 8, 15] else SHADOW)
	var ink := shade if locked else DARK
	var body := shade if locked else PALE
	var accent := shade if locked else RED
	var gold := shade if locked else GOLD
	match route:
		1:
			# Morning mail in flight.
			if _detail:
				for k in 7:
					var ray := Vector2.from_angle(PI + k * PI / 6.0)
					i.box(Rect2(Vector2(241,117) + ray*108, Vector2(6,6)), PALE, 3)
				i.box(Rect2(149, 192, 190, 13), SHADOW, 7)
			for k in 3:
				i.line(Vector2(37 + k*21, 108 + k*19), Vector2(163, 108 + k*19), body, 8)
			_mail(155, 80, ink, body, accent, gold)
			for x in [50, 395, 430]:
				_tree(x, 193, 29, ink, ink)
				if _detail:
					i.disc(Vector2(x-4, 160), 16, LEAF)
		2:
			for k in 3:
				var x := 81 + 108*k
				var y := 91 if k != 1 else 61
				i.box(Rect2(x, y, 101, 201-y), body, 6)
				i.box(Rect2(x+18, y+30, 65, 171-y), ink, 32)
				i.c.draw_rect(Rect2(x+18, y+67, 65, 201-y-67), ink)
				if _detail:
					i.box(Rect2(x+1, y+25, 99, 18), SHADOW, 3)
					i.box(Rect2(x+16, 173, 69, 28), Color("#bd6f44"), 6)
					i.box(Rect2(x+10, 171, 81, 9), gold, 4)
					for j in 4:
						i.disc(Vector2(x+26+j*16, 166), 8, [accent, gold, Ink.MINT][k])
				for j in 5:
					var color := accent if j%2 == 0 else gold
					i.box(Rect2(x - 6 + j * 23, y-4, 23, 42), color, 10)
				i.line(Vector2(x-5, y-3), Vector2(x+107, y-3), ink, 9)
				if _detail:
					i.box(Rect2(x+48, y+22, 4, 36), gold, 2)
					i.disc(Vector2(x+50, y+56), 13, Color("#ffdd7d55"))
					i.disc(Vector2(x+50, y+56), 8, gold)
		3:
			i.line(Vector2(243, 40), Vector2(243, 180), ink, 7)
			i.poly([Vector2(229, 49), Vector2(229, 153), Vector2(128, 153)], body)
			i.poly([Vector2(256, 62), Vector2(337, 153), Vector2(256, 153)], accent)
			i.poly([Vector2(102, 170), Vector2(378, 170), Vector2(342, 201), Vector2(142, 201)], ink)
			i.poly([Vector2(246, 33), Vector2(291, 42), Vector2(246, 55)], gold)
			if _detail:
				i.poly([Vector2(229, 49), Vector2(229, 153), Vector2(197, 153)], SHADOW)
				i.poly([Vector2(256, 62), Vector2(337, 153), Vector2(314, 153)], LIGHT)
				i.box(Rect2(120, 177, 234, 6), GOLD, 3)
				for x in [160, 186, 212, 300, 326]:
					i.disc(Vector2(x, 191), 4, Ink.MINT)
				i.star(Vector2(281, 127), 13, PALE)
		4:
			for k in [2, 1, 3, 0, 4]:
				var x: int = 69 + k * 85
				var y: int = 71 + absi(k-2)*36
				i.box(Rect2(x-39, y, 78, 211-y), body if k%2 == 0 else gold, 2)
				i.poly([Vector2(x-54, y+5), Vector2(x, y-48), Vector2(x+54, y+5)], accent if k%2 == 0 else ink)
				if _detail:
					i.poly([Vector2(x, y-48), Vector2(x+54, y+5), Vector2(x+21, y+5)], SHADOW)
					i.box(Rect2(x-39, y+5, 78, 6), SHADOW, 3)
					i.box(Rect2(x-10, maxi(165, y+46), 21, mini(46, 165-y)), ink, 6)
					i.disc(Vector2(x, y-13), 8, PALE)
					if k == 2:
						i.box(Rect2(x-24, 127, 48, 21), Ink.MINT, 6, ink, 4)
						i.box(Rect2(x-29, 146, 58, 9), accent, 3)
				for side in [-1, 1]:
					i.box(Rect2(x+side*18-8, y+17, 16, 23), ink, 4)
				if _detail:
					_tree(x-32, 216, 20, ink, Ink.TEAL)
		5:
			if _detail:
				i.poly([Vector2(239, 47), Vector2(15, 27), Vector2(15, 92), Vector2(239, 64)], LIGHT)
			i.poly([Vector2(132, 202), Vector2(199, 163), Vector2(330, 175), Vector2(398, 202)], ink)
			i.poly([Vector2(216, 182), Vector2(239, 64), Vector2(278, 64), Vector2(301, 182)], body)
			for k in 2:
				var y := 90 + k*48
				i.c.draw_rect(Rect2(232-k*9, y, 54+k*18, 20), accent)
			i.box(Rect2(232, 39, 54, 34), ink, 6)
			i.box(Rect2(242, 46, 34, 21), gold, 4)
			i.line(Vector2(220, 76), Vector2(298, 76), ink, 8)
			i.poly([Vector2(221, 40), Vector2(259, 12), Vector2(297, 40)], accent)
			if _detail:
				i.poly([Vector2(265, 80), Vector2(281, 80), Vector2(301, 182), Vector2(277, 182)], SHADOW)
				i.box(Rect2(249, 116, 14, 17), ink, 7)
				i.star(Vector2(258, 56), 11, PALE, 4, 0.31)
				i.box(Rect2(205, 181, 111, 12), ink, 5)
		6:
			for k in 7:
				var y: int = [112, 62, 93, 33, 90, 76, 119][k]
				var x := 34 + k*60
				i.box(Rect2(x, y, 54, 196-y), ink if k%2 else accent, 6)
				if _detail:
					i.c.draw_rect(Rect2(x+39,y+1,14,193-y), SHADOW)
					for j in range(y+13, 160, 24):
						for side in 2:
							i.c.draw_rect(Rect2(x+8+side*17, j, 10, 12), body if (j+side)%2 else gold)
				else:
					i.c.draw_rect(Rect2(x+12, y+20, 30, 10), body)
			_mail(155, 107, ink, body, accent, gold)
		7:
			for k in [0, 2, 1]:
				var x: int = 101 + k*137
				var y := 93 if k == 1 else 126
				_tree(x, 213, 213-y, ink, shade if locked else Color("#316a58"))
				if _detail:
					i.box(Rect2(x-46, 207, 92, 12), SHADOW, 6)
					i.disc(Vector2(x - 13, y - 12), 48, Color("#438b65"))
					i.arc(Vector2(x-7, y-7), 47, PI+0.22, 4.31, 12, Color("#80bb74"), 5, true)
				for j in (7 if _detail else 4):
					var a := Vector2(x, y) + Vector2.from_angle(j*2.4 + k*0.91) * (13 + 6*j)
					if _detail:
						i.poly([a + Vector2(0,-7), a+Vector2(-5,-18), a+Vector2(7,-16),
							a+Vector2(10,-7)], Color("#b1d66e"))
						i.disc(a+Vector2(1,3), 12, SHADOW)
					i.disc(a, 12, gold if j%3 == 0 else accent)
					if _detail:
						i.disc(a-Vector2(3, 4), 3, body)
		8:
			for x in [120, 360]:
				i.arc(Vector2(x, 179), 97, PI, TAU, 48, accent, 14, true)
				for j in range(-2, 3, 1 if _detail else 2):
					i.line(Vector2(x+j*34, 170), Vector2(x+j*34, 85+j*j*7), accent, 6)
			i.line(Vector2(9, 170), Vector2(471, 170), ink, 16)
			for k in 4:
				i.box(Rect2(71+k*80, 117, 77, 42), body, 8)
				if _detail:
					for j in 3:
						i.box(Rect2(79+k*80+j*22, 124, 16, 16), ink, 3)
					i.box(Rect2(71+k*80, 146, 77, 8), gold, 3)
					for j in 2:
						i.disc(Vector2(87+k*80+j*44,157), 7, ink)
				else:
					i.box(Rect2(79+k*80, 124, 61, 17), ink, 5)
			if _detail:
				i.box(Rect2(36, 174, 411, 4), LIGHT, 2)
				i.box(Rect2(384, 131, 11, 16), gold, 4)
		9:
			i.poly([Vector2(181, 204), Vector2(210, 87), Vector2(270, 87), Vector2(299, 204)], body)
			i.poly([Vector2(191, 90), Vector2(240, 45), Vector2(289, 90)], accent)
			i.box(Rect2(226, 161, 28, 43), ink, 11)
			if _detail:
				i.poly([Vector2(250, 90), Vector2(270, 90), Vector2(299, 204), Vector2(267, 204)], SHADOW)
				i.box(Rect2(203, 130, 74, 7), accent, 3)
				_tree(99, 200, 34, ink, LEAF)
				_tree(381, 201, 43, ink, LEAF)
			var center := Vector2(240, 101)
			for k in 4:
				var d := Vector2.from_angle(0.66 + k*PI*0.5)
				i.line(center, center + d*98, ink, 6)
				i.poly([center + d*36, center + d*98, center + d*98 + d.orthogonal()*23, center + d*36 + d.orthogonal()*12], gold)
				if _detail:
					i.c.draw_line(center + d*71, center + d*71 + d.orthogonal()*17, PALE, 5, true)
			i.disc(center, 14, ink)
			if _detail:
				i.disc(center, 7, gold)
		10:
			for k in [0, 2, 1]:
				var x: int = 122 + k*118
				var y := 22 if k == 1 else 77
				i.poly([Vector2(x-121, 192), Vector2(x, y), Vector2(x+121, 192)], ink if k == 1 else (shade if locked else Ink.BLUE))
				if _detail:
					i.poly([Vector2(x, y), Vector2(x-27, 192), Vector2(x+121, 192)], RIDGE)
				i.poly([Vector2(x-44, y+64), Vector2(x, y), Vector2(x+44, y+64), Vector2(x+16, y+53), Vector2(x, y+73), Vector2(x-14, y+49)], body)
			for x in [52, 96, 349, 386, 424]:
				i.poly([Vector2(x-21, 216), Vector2(x, 136 + x%39), Vector2(x+21, 216)], ink)
			if _detail:
				i.box(Rect2(191, 176, 98, 38), accent, 4)
				i.poly([Vector2(179,179), Vector2(240,143), Vector2(301,179)], body)
				for x in [211, 257]:
					i.box(Rect2(x,187,15,16), GOLD, 3)
		11:
			for k in 3:
				var x := 106 + k*134
				var y := 80 if k == 1 else 115
				var r := 61 if k == 1 else 37
				var tone := accent if k == 1 else ink
				i.line(Vector2(x-17, y+r), Vector2(x-10, y+r+24), ink, 4)
				i.line(Vector2(x+17, y+r), Vector2(x+10, y+r+24), ink, 4)
				i.disc(Vector2(x, y), r, tone)
				i.box(Rect2(x-r*0.51, y-r, r*1.02, r*2), body, r)
				i.box(Rect2(x-9, y-r, 18, r*2), gold, 9)
				i.box(Rect2(x-16, y+r+18, 32, 24), tone, 5)
				if _detail:
					i.arc(Vector2(x,y), r-7, PI+0.14, 4.19, 12, LIGHT, 5, true)
					i.box(Rect2(x-18, y+r+19, 36, 6), GOLD, 3)
					i.box(Rect2(x-21, y+r-8, 42, 11), tone, 5)
		12:
			i.disc(Vector2(265, 139), 80, body)
			i.box(Rect2(185, 139, 160, 80), body, 4)
			i.line(Vector2(177, 139), Vector2(353, 139), accent, 12)
			i.line(Vector2(276, 101), Vector2(367, 44), ink, 35)
			i.line(Vector2(276, 101), Vector2(367, 44), gold, 21)
			i.line(Vector2(359, 25), Vector2(383, 63), accent, 12)
			for x in [211, 254, 297]:
				i.box(Rect2(x, 160, 23, 34), ink, 9)
				if _detail:
					i.star(Vector2(x+11, 177), 8, GOLD, 4, 0.32)
			if _detail:
				i.box(Rect2(181, 207, 168, 12), RIDGE, 5)
				i.arc(Vector2(265,139), 66, PI+0.08, 4.53, 18, RIDGE, 6, true)
				i.line(Vector2(283,93), Vector2(350,51), LIGHT, 5)
				i.star(Vector2(404, 25), 15, PALE, 4, 0.28)
		13: _bell_court(ink, body, accent, gold)
		14: _canyon(locked, shade)
		15: _crane(ink, body, accent, gold)
		16: _crossroads(ink, body, accent, gold)
		17: _cable_car(ink, body, accent, gold)
		18: _polar_station(ink, body, accent, gold)
	if _detail:
		_foreground(route)
	if _detail or i.high_contrast or locked:
		i.box(Rect2(0, 0, 480, 240), Color.TRANSPARENT, 20,
			DARK if i.high_contrast else SHADOW, 6 if i.high_contrast else 3)
	i.c.draw_set_transform(Vector2.ZERO)


func _bell_court(ink: Color, body: Color, accent: Color, gold: Color) -> void:
	for x in [137, 343]:
		i.box(Rect2(x - 13, 71, 26, 122), ink, 6)
		i.box(Rect2(x - 22, 168, 44, 30), body, 5)
		if _detail:
			i.box(Rect2(x - 9, 80, 6, 83), RIDGE, 3)
			_tree(65 if x == 137 else 415, 194, 46, ink, LEAF)
	i.box(Rect2(98, 190, 284, 17), ink, 5)
	i.line(Vector2(101, 72), Vector2(379, 72), ink, 15)
	i.poly([Vector2(81, 70), Vector2(240, 12), Vector2(399, 70)], accent)
	i.line(Vector2(240, 74), Vector2(240, 103), ink, 10)
	i.disc(Vector2(240, 166), 13, ink)
	i.disc(Vector2(240, 125), 36, gold)
	i.poly([Vector2(204, 123), Vector2(276, 123), Vector2(280, 142), Vector2(296, 160),
		Vector2(184, 160), Vector2(200, 142)], gold)
	i.line(Vector2(184, 160), Vector2(296, 160), accent, 8)
	if _detail:
		i.line(Vector2(143, 60), Vector2(240, 26), LIGHT, 5)
		i.arc(Vector2(240, 125), 25, PI, 4.54, 9, PALE, 6)
		i.star(Vector2(242, 133), 13, accent, 4, 0.35)
		for side in [-1, 1]:
			for y in [112, 130]:
				i.line(Vector2(240 + side * 51, y), Vector2(240 + side * 68, y + (y - 121)), PALE, 5)


func _canyon(locked: bool, shade: Color) -> void:
	var river := shade if locked else SEA
	i.poly([Vector2(231, 145), Vector2(254, 145), Vector2(311, 165), Vector2(236, 193),
		Vector2(348, 240), Vector2(222, 240), Vector2(162, 191), Vector2(262, 166)], river)
	for side in [-1, 1]:
		var edge: int = 240 + side * 148
		var top := 43 if side == -1 else 70
		var rock := Color("#b4523a") if side == -1 else Color("#ab4a3f")
		i.poly([Vector2(edge - 76, 196), Vector2(edge - 59, 128), Vector2(edge - 40, 120),
			Vector2(edge - 36, top), Vector2(edge + 34, top), Vector2(edge + 40, 90),
			Vector2(edge + 54, 99), Vector2(edge + 64, 153), Vector2(edge + 83, 192)], shade if locked else rock)
		if _detail:
			i.poly([Vector2(edge - 76, 196), Vector2(edge - 59, 128), Vector2(edge - 40, 120),
				Vector2(edge - 36, top), Vector2(edge + 8, top), Vector2(edge - 6, 193)], Color("#e78750"))
			for y in [top + 15, 111, 148]:
				i.box(Rect2(edge - 33, y, 52, 7), LIGHT, 3)
			i.box(Rect2(edge - 77, 192, 158, 10), SHADOW, 5)
	if _detail:
		i.path([Vector2(256, 170), Vector2(188, 192), Vector2(229, 221)], REFLECTION, 5)
		for k in 3:
			i.box(Rect2(356 + k * 31, 218 - k % 2 * 7, 21, 7), SHADOW, 4)


func _crane(ink: Color, body: Color, accent: Color, gold: Color) -> void:
	i.line(Vector2(243, 135), Vector2(238, 206), ink, 7)
	i.path([Vector2(219, 138), Vector2(209, 169), Vector2(181, 153)], ink, 7)
	i.poly([Vector2(186, 123), Vector2(312, 107), Vector2(356, 150), Vector2(266, 145)], ink)
	i.path([Vector2(233, 139), Vector2(176, 123), Vector2(161, 101), Vector2(173, 72), Vector2(155, 59)],
		body, 17)
	i.poly([Vector2(147, 55), Vector2(143, 70), Vector2(65, 71)], gold)
	i.disc(Vector2(152, 60), 16, body)
	i.line(Vector2(144, 47), Vector2(158, 47), accent, 7)
	i.disc(Vector2(147, 58), 4, ink)
	# The long feather tips form a distinctive silhouette even at grid size.
	i.poly([Vector2(172, 122), Vector2(228, 92), Vector2(263, 45), Vector2(349, 14),
		Vector2(311, 54), Vector2(355, 35), Vector2(314, 81), Vector2(346, 70),
		Vector2(298, 122), Vector2(251, 153), Vector2(206, 148)], body)
	if _detail:
		i.poly([Vector2(209, 128), Vector2(264, 97), Vector2(304, 53), Vector2(265, 115)], SHADOW)
		i.line(Vector2(215, 202), Vector2(267, 202), REFLECTION, 6)
		for x in [34, 60, 405, 428]:
			var y: int = 119 + x % 41
			i.line(Vector2(x, y), Vector2(x, 196), LEAF, 5)
			i.line(Vector2(x, y - 22), Vector2(x, y), ink, 10)


func _crossroads(ink: Color, body: Color, accent: Color, gold: Color) -> void:
	i.poly([Vector2(103, 174), Vector2(133, 174), Vector2(238, 203), Vector2(341, 174),
		Vector2(377, 174), Vector2(270, 214), Vector2(287, 240), Vector2(186, 240),
		Vector2(204, 213)], gold)
	i.line(Vector2(240, 28), Vector2(240, 203), ink, 24)
	i.poly([Vector2(54, 69), Vector2(106, 27), Vector2(106, 41), Vector2(282, 41),
		Vector2(282, 97), Vector2(106, 97), Vector2(106, 111)], accent)
	var right := [Vector2(425, 130), Vector2(374, 88), Vector2(374, 102), Vector2(198, 102),
		Vector2(198, 158), Vector2(374, 158), Vector2(374, 172)]
	i.poly(right, body)
	right.append(right.front())
	i.path(right, ink, 6)
	i.star(Vector2(154, 69), 20, body)
	i.box(Rect2(284, 114, 55, 33), ink, 4)
	i.path([Vector2(290, 120), Vector2(311, 135), Vector2(333, 120)], body, 4)
	if _detail:
		for y in [69, 130]:
			i.disc(Vector2(240, y), 6, ink)
		for x in [38, 455]:
			_tree(x, 199, 34, ink, DARK)


func _cable_car(ink: Color, body: Color, accent: Color, gold: Color) -> void:
	for summit in [Vector2(75, 66), Vector2(393, 85)]:
		i.poly([summit + Vector2(-74, 129), summit, summit + Vector2(81, 129)], RIDGE if _detail else ink)
		i.poly([summit + Vector2(-30, 52), summit, summit + Vector2(33, 52),
			summit + Vector2(9, 41), summit + Vector2(-8, 55)], body)
	i.line(Vector2(12, 108), Vector2(468, 17), ink, 7)
	i.line(Vector2(231, 64), Vector2(246, 100), ink, 12)
	i.line(Vector2(208, 69), Vector2(253, 60), ink, 13)
	i.box(Rect2(159, 96, 166, 108), accent, 32, ink, 7)
	i.box(Rect2(172, 111, 140, 47), body, 12)
	for x in [216, 267]:
		i.line(Vector2(x, 111), Vector2(x, 156), ink, 7)
	i.line(Vector2(171, 171), Vector2(313, 171), gold, 6)
	if _detail:
		i.box(Rect2(173, 99, 138, 8), ink, 4)
		for x in [184, 232, 281]:
			i.line(Vector2(x, 143), Vector2(x + 16, 123), RIDGE, 6)
		i.star(Vector2(242, 186), 10, PALE)


func _polar_sky(locked: bool, shade: Color) -> void:
	# Two separate aurora ribbons, leaving the dark sky visible between them.
	i.poly([Vector2(0, 37), Vector2(46, 18), Vector2(96, 23), Vector2(154, 53),
		Vector2(204, 61), Vector2(249, 44), Vector2(313, 14), Vector2(369, 16),
		Vector2(427, 41), Vector2(480, 34), Vector2(480, 62), Vector2(427, 73),
		Vector2(367, 48), Vector2(319, 43), Vector2(272, 65), Vector2(209, 91),
		Vector2(145, 78), Vector2(92, 45), Vector2(46, 42), Vector2(0, 68)],
		shade if locked else Color("#49d9b2"))
	i.poly([Vector2(15, 93), Vector2(72, 63), Vector2(125, 84), Vector2(186, 106),
		Vector2(234, 104), Vector2(290, 83), Vector2(368, 61), Vector2(458, 98),
		Vector2(383, 89), Vector2(328, 91), Vector2(274, 111), Vector2(204, 120),
		Vector2(147, 113), Vector2(81, 86)],
		shade if locked else Color("#c2a3fa"))
	if _detail:
		i.path([Vector2(8, 57), Vector2(49, 36), Vector2(93, 39), Vector2(146, 71),
			Vector2(207, 84), Vector2(271, 59), Vector2(319, 36), Vector2(364, 42),
			Vector2(426, 65), Vector2(474, 54)], Ink.MINT, 6)
		for k in 7:
			var a := Vector2(253 + k*15, 65 - mini(30, k*8))
			i.poly([a, a - Vector2(6, 33 - k*2), a + Vector2(5, 0)], Color("#c5f3ed99"))
		for k in 14:
			i.star(Vector2(24 + k * 157 % 423, 14 + k * 37 % 98), 3 + k % 5, PALE, 4, 0.35)


func _polar_station(ink: Color, body: Color, accent: Color, gold: Color) -> void:
	i.box(Rect2(163, 166, 154, 48), accent, 6)
	i.box(Rect2(277, 124, 18, 49), ink, 3)
	i.poly([Vector2(138, 174), Vector2(240, 117), Vector2(342, 174)], ink)
	i.path([Vector2(138, 172), Vector2(240, 115), Vector2(342, 172)], body, 12)
	for x in [177, 278]:
		i.box(Rect2(x, 182, 22, 22), gold, 4)
	i.box(Rect2(224, 179, 32, 35), ink, 7)
	if _detail:
		i.line(Vector2(149, 217), Vector2(331, 217), SHADOW, 11)
		for x in [188, 289]:
			i.disc(Vector2(x, 193), 20, Color("#ffda664d"))
		i.star(Vector2(240, 151), 14, gold, 4, 0.34)


func _foreground(route: int) -> void:
	# Printed ripples on water, grasses in the fields, pines in cold scenes.
	if route in [3, 5, 8, 15]:
		for k in 8:
			var x := 18 + k*57
			var y := 216 + (k%3 - 1)*8
			i.box(Rect2(x,y,31,5), REFLECTION, 3)
			i.box(Rect2(x+17,y+9,22,4), SHADOW, 2)
	elif route in [10, 12, 17, 18]:
		for x in [15, 50, 381, 426, 453]:
			i.poly([Vector2(x-14, 227), Vector2(x, 151 + x%33), Vector2(x+14, 227)], Ink.NAVY)
	elif route == 13:
		for k in 6:
			i.box(Rect2(32 + k * 72, 219, 54, 6), LIGHT, 3)
	elif route != 14:
		for x in [28, 143, 310, 424]:
			var y: int = 220 + x%5
			i.poly([Vector2(x-10, y-6), Vector2(x, y-1), Vector2(x+9, y-12),
				Vector2(x+6, y+2), Vector2(x-3, y+3)], Color("#9dd875"))
			i.disc(Vector2(x+16, y-4), 3, GOLD)


func _cloud(x: int, y: int) -> void:
	i.disc(Vector2(x+45, y-9), 23, PALE)
	i.disc(Vector2(x+23, y), 16, PALE)
	i.box(Rect2(x, y-6, 97, 22), PALE, 11)


func _tree(x: int, y: int, h: int, trunk: Color, leaves: Color) -> void:
	i.line(Vector2(x,y), Vector2(x,y-h), trunk, 10)
	i.disc(Vector2(x,y-h), minf(68, h*0.73), leaves)


func _mail(x: int, y: int, outline: Color, paper: Color, trim: Color, seal: Color) -> void:
	if _detail:
		i.box(Rect2(x+5, y+8, 170, 101), SHADOW, 11)
	i.box(Rect2(x, y, 170, 101), paper, 11, outline, 7)
	if _detail:
		i.poly([Vector2(x+7, y+94), Vector2(x+85, y+37), Vector2(x+163, y+94)], Color("#efd19e"))
		i.poly([Vector2(x+7,y+10), Vector2(x+85, y+73), Vector2(x+163, y+10)], PALE)
	i.path([Vector2(x+6,y+10), Vector2(x+85,y+66), Vector2(x+164,y+10)], trim, 7)
	i.disc(Vector2(x+85,y+61), 17, trim)
	i.star(Vector2(x+85,y+61), 12, seal)
