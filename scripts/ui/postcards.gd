extends RefCounted
## Small printed landscapes. The same composition is used on a route, its prize and its album page.
const Ink = preload("res://scripts/ui/ink.gd")
const SKIES := [
	"#ffcf98", "#ffcbad", "#8ed9ef", "#ffcf93", "#efacc0", "#85d1d2",
	"#f7dd90", "#a4d4e4", "#f7bb92", "#9ecff1", "#dfb3e0", "#304573"
]
const RED := Color("#e5543b")
const DARK := Color("#273f59")
const SEA := Color("#29979d")
const LEAF := Color("#398675")
const GOLD := Color("#ffbc43")
const PALE := Color("#fff4d7")
var i: Ink


func _init(ink: Ink) -> void:
	i = ink


func draw(route: int, p: Vector2, scale: float, locked := false) -> void:
	i.c.draw_set_transform(p, 0, Vector2.ONE * scale)
	var sky := Color("#d4dedb") if locked else Color(SKIES[route-1])
	var ground := Color("#9cb0b3") if locked else (SEA if route in [3, 5, 8] else LEAF)
	var shade := Color("#758997")
	var night := route == 12
	i.box(Rect2(0, 0, 480, 240), sky, 20)
	if not locked:
		if night:
			i.disc(Vector2(111, 72), 41, PALE)
			i.disc(Vector2(128, 58), 37, sky)
			for k in 17:
				i.star(Vector2(34 + k * 149 % 410, 21 + k * 43 % 110), 4 + k % 6, GOLD, 4, 0.29)
			ground = DARK
		else:
			var sun := Vector2(244, 120) if route == 1 else Vector2(391, 62)
			i.disc(sun, 85 if route == 1 else 35, GOLD)
			i.disc(sun, 74 if route == 1 else 29, Color("#fff4ad"))
			_cloud(38, 60)
			_cloud(289, 98)
			if route in [3, 5, 9]:
				for k in 3:
					var a := Vector2(112 + k * 39, 98 - k % 2 * 29)
					i.path([a + Vector2(-10, -6), a, a + Vector2(10, -7)], DARK, 4)
	# The foreground hides the foothills, leaving the outer corners rounded.
	var hills := Color("#a9bcbe") if locked else (Ink.BLUE if night else sky.darkened(0.15))
	i.poly([Vector2(0, 153), Vector2(86, 118), Vector2(207, 165), Vector2(310, 119),
		Vector2(376, 143), Vector2(480, 112), Vector2(480, 204), Vector2(0, 204)], hills)
	i.box(Rect2(0, 174, 480, 66), ground, 20)
	i.c.draw_rect(Rect2(0, 174, 480, 34), ground)
	var ink := shade if locked else DARK
	var body := shade if locked else PALE
	var accent := shade if locked else RED
	var gold := shade if locked else GOLD
	match route:
		1:
			# Morning mail in flight.
			for k in 3:
				i.line(Vector2(37 + k*21, 108 + k*19), Vector2(163, 108 + k*19), body, 8)
			_mail(155, 80, ink, body, accent, gold)
			for x in [50, 395, 430]:
				_tree(x, 193, 29, ink, ink)
		2:
			for k in 3:
				var x := 81 + 108*k
				var y := 91 if k != 1 else 61
				i.box(Rect2(x, y, 101, 201-y), body, 6)
				i.box(Rect2(x+18, y+30, 65, 97), ink, 32)
				i.box(Rect2(x+18, y+67, 65, 201-y-67), ink, 0)
				for j in 5:
					var color := accent if j%2 == 0 else gold
					i.box(Rect2(x - 6 + j * 23, y-4, 23, 42), color, 10)
				i.line(Vector2(x-5, y-3), Vector2(x+107, y-3), ink, 9)
				i.disc(Vector2(x+50, y+56), 9, gold)
		3:
			i.line(Vector2(243, 40), Vector2(243, 180), ink, 7)
			i.poly([Vector2(229, 49), Vector2(229, 153), Vector2(128, 153)], body)
			i.poly([Vector2(256, 62), Vector2(337, 153), Vector2(256, 153)], accent)
			i.poly([Vector2(102, 170), Vector2(378, 170), Vector2(342, 201), Vector2(142, 201)], ink)
			i.poly([Vector2(246, 33), Vector2(291, 42), Vector2(246, 55)], gold)
		4:
			for k in [2, 1, 3, 0, 4]:
				var x: int = 69 + k * 85
				var y: int = 71 + absi(k-2)*36
				i.box(Rect2(x-39, y, 78, 211-y), body if k%2 == 0 else gold, 2)
				i.poly([Vector2(x-54, y+5), Vector2(x, y-48), Vector2(x+54, y+5)], accent if k%2 == 0 else ink)
				for side in [-1, 1]:
					i.box(Rect2(x+side*18-8, y+17, 16, 23), ink, 4)
				_tree(x-32, 216, 20, ink, ink)
		5:
			i.poly([Vector2(132, 202), Vector2(199, 163), Vector2(330, 175), Vector2(398, 202)], ink)
			i.poly([Vector2(216, 182), Vector2(239, 64), Vector2(278, 64), Vector2(301, 182)], body)
			for k in 2:
				var y := 90 + k*48
				i.c.draw_rect(Rect2(232-k*9, y, 54+k*18, 20), accent)
			i.box(Rect2(232, 39, 54, 34), ink, 6)
			i.box(Rect2(242, 46, 34, 21), gold, 4)
			i.line(Vector2(220, 76), Vector2(298, 76), ink, 8)
			i.poly([Vector2(221, 40), Vector2(259, 12), Vector2(297, 40)], accent)
		6:
			for k in 7:
				var y: int = [112, 62, 93, 33, 90, 76, 119][k]
				var x := 34 + k*60
				i.box(Rect2(x, y, 54, 196-y), ink if k%2 else accent, 6)
				for j in range(y+13, 172, 23):
					for side in 2:
						i.box(Rect2(x+11+side*20, j, 12, 13), body if j%2 else gold, 2)
			_mail(155, 107, ink, body, accent, gold)
		7:
			for k in [0, 2, 1]:
				var x: int = 101 + k*137
				var y := 93 if k == 1 else 126
				_tree(x, 213, 213-y, ink, shade if locked else Color("#316a58"))
				for j in 7:
					var a := Vector2(x, y) + Vector2.from_angle(j*2.4) * (13 + 6*j)
					i.disc(a, 12, gold if j%3 == 0 else accent)
					i.disc(a-Vector2(3, 4), 3, body)
		8:
			for x in [120, 360]:
				i.c.draw_arc(Vector2(x, 179), 97, PI, TAU, 48, accent, 14, true)
				for j in range(-2, 3):
					i.line(Vector2(x+j*34, 180), Vector2(x+j*34, 85+j*j*7), accent, 6)
			i.line(Vector2(9, 170), Vector2(471, 170), ink, 16)
			for k in 4:
				i.box(Rect2(71+k*80, 117, 77, 42), body, 8)
				for j in 3:
					i.box(Rect2(79+k*80+j*22, 124, 16, 16), ink, 3)
				i.box(Rect2(71+k*80, 146, 77, 8), gold, 3)
		9:
			i.poly([Vector2(181, 204), Vector2(210, 87), Vector2(270, 87), Vector2(299, 204)], body)
			i.poly([Vector2(191, 90), Vector2(240, 45), Vector2(289, 90)], accent)
			i.box(Rect2(226, 161, 28, 43), ink, 11)
			var center := Vector2(240, 101)
			for k in 4:
				var d := Vector2.from_angle(0.66 + k*PI*0.5)
				i.line(center, center + d*106, ink, 6)
				i.poly([center + d*36, center + d*106, center + d*106 + d.orthogonal()*23, center + d*36 + d.orthogonal()*12], gold)
			i.disc(center, 14, ink)
		10:
			for k in [0, 2, 1]:
				var x: int = 122 + k*118
				var y := 22 if k == 1 else 77
				i.poly([Vector2(x-121, 192), Vector2(x, y), Vector2(x+121, 192)], ink if k == 1 else (shade if locked else Ink.BLUE))
				i.poly([Vector2(x-44, y+64), Vector2(x, y), Vector2(x+44, y+64), Vector2(x+16, y+53), Vector2(x, y+73), Vector2(x-14, y+49)], body)
			for x in [52, 96, 349, 386, 424]:
				i.poly([Vector2(x-21, 216), Vector2(x, 136 + x%39), Vector2(x+21, 216)], ink)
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
		12:
			i.disc(Vector2(265, 139), 80, body)
			i.box(Rect2(185, 139, 160, 64), body, 4)
			i.line(Vector2(177, 139), Vector2(353, 139), accent, 12)
			i.line(Vector2(276, 101), Vector2(367, 44), ink, 35)
			i.line(Vector2(276, 101), Vector2(367, 44), gold, 21)
			i.line(Vector2(359, 25), Vector2(383, 63), accent, 12)
			for x in [211, 254, 297]:
				i.box(Rect2(x, 160, 23, 34), ink, 9)
	if not locked:
		for k in 8:
			var a := Vector2(23 + k*58, 219 + (k % 3 - 1)*7)
			i.line(a, a + Vector2(13 + k*7%21, 0), Color("#ffffff88"), 5)
	i.c.draw_set_transform(Vector2.ZERO)


func _cloud(x: int, y: int) -> void:
	i.disc(Vector2(x+45, y-9), 23, PALE)
	i.disc(Vector2(x+23, y), 16, PALE)
	i.box(Rect2(x, y-6, 97, 22), PALE, 11)


func _tree(x: int, y: int, h: int, trunk: Color, leaves: Color) -> void:
	i.line(Vector2(x,y), Vector2(x,y-h), trunk, 10)
	i.disc(Vector2(x,y-h), minf(68, h*0.73), leaves)


func _mail(x: int, y: int, outline: Color, paper: Color, trim: Color, seal: Color) -> void:
	i.box(Rect2(x, y, 170, 101), paper, 11, outline, 7)
	i.path([Vector2(x+6,y+10), Vector2(x+85,y+66), Vector2(x+164,y+10)], trim, 7)
	i.disc(Vector2(x+85,y+61), 17, trim)
	i.star(Vector2(x+85,y+61), 12, seal)
