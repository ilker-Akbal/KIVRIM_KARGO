extends RefCounted
## Animated parcel mascot and postal marks. All shapes are drawn at display size.
const Ink = preload("res://scripts/ui/ink.gd")

static func route(i: Ink, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	for j in range(0, 60, 2):
		var p := a.bezier_interpolate(b, c, d, j / 60.0)
		var q := a.bezier_interpolate(b, c, d, (j + 0.84) / 60.0)
		i.c.draw_line(p, q, Color("#d6b895"), 4, true)


static func sparkle(i: Ink, p: Vector2, r: float, col: Color) -> void:
	i.star(p, r, col, 4, 0.35)


static func mascot(i: Ink, p: Vector2, sc: float, time: float) -> void:
	i.c.draw_set_transform(p, 0, Vector2.ONE * sc)
	i.disc(Vector2.ZERO, 179, Color("#c9ebdb"))
	i.ring(Vector2.ZERO, 166, Color("#fff6df"), 3)
	for idx in 6:
		var angle := TAU * idx / 6.0 - 0.2
		var pos := Vector2.from_angle(angle) * (216 + idx % 2 * 27)
		if idx == 5:
			pos += Vector2(56, 44) # Clear the wordmark at the shortest portrait ratio.
		sparkle(i, pos, 12 + (idx % 3) * 4 + 2 * sin(time * 3 + idx), [Ink.HONEY, Ink.TEAL, Ink.CORAL][idx % 3])
	for side in [-1, 1]:
		for j in 3:
			var x: float = side * (145 + j * 14)
			i.line(Vector2(x, 5 + j * 31), Vector2(x + side * (76 - j * 17), 5 + j * 31), Ink.WHITE, 13)
	i.c.draw_set_transform(p + Vector2(0, sc * sin(time * 2.4) * 8), -0.14 + 0.025 * sin(time * 2.4), Vector2.ONE * sc)
	# Folded paper wings with three rounded feathers.
	for side in [-1, 1]:
		for j in range(2, -1, -1):
			var a := Vector2(88 * side, 13 + j * 10)
			var b := Vector2((189 - j * 22) * side, -54 + j * 32)
			i.line(a, b, Ink.NAVY, 49)
			i.line(a, b, Ink.WHITE, 37)
		i.disc(Vector2(132 * side, 0), 20, Ink.WHITE)
	i.box(Rect2(-119, -102, 238, 226), Ink.RUST, 36, Ink.NAVY, 8)
	i.box(Rect2(-119, -113, 238, 216), Ink.CORAL, 36, Ink.NAVY, 8)
	i.line(Vector2(-78, -97), Vector2(73, -97), Color("#ff9471"), 9)
	i.poly([Vector2(-28, -105), Vector2(28, -105), Vector2(28, -33), Vector2(14, -43), Vector2(0, -33), Vector2(-14, -43), Vector2(-28, -33)], Ink.HONEY)
	for sign_x in [-1, 1]:
		var at := Vector2(56 * sign_x, 10)
		i.box(Rect2(at - Vector2(11, 17), Vector2(22, 34)), Ink.NAVY, 11)
		i.disc(at - Vector2(2, 8), 4, Ink.WHITE)
		i.line(at + Vector2(sign_x * 9 - 9, 26), at + Vector2(sign_x * 9 + 9, 26), Color("#ffad86"), 11)
	i.arc(Vector2(0, 25), 21, 0.23, PI - 0.23, 25, Ink.NAVY, 8, true)
	i.box(Rect2(-88, 63, 58, 23), Ink.WHITE, 6)
	for j in 7:
		i.line(Vector2(-79 + j * 6.3, 69), Vector2(-79 + j * 6.3, 80), Ink.BLUE, 2 if j % 2 else 4)
	var stamp := Vector2(98, 92)
	i.disc(stamp, 51, Ink.NAVY)
	i.disc(stamp, 44, Ink.WHITE)
	i.disc(stamp, 39, Ink.TEAL)
	i.icon("check", stamp, 54, Ink.WHITE)
	i.c.draw_set_transform(Vector2.ZERO)


static func wordmark(i: Ink, y: float) -> void:
	for j in 2:
		var s := "KIVRIM" if j == 0 else "KARGO"
		var loc := Vector2(360, y + j * 104)
		i.label(s, loc + Vector2(0, 7), 126, Color("#d3bca0") if j == 0 else Ink.RUST, 1000, 590)
		i.label(s, loc, 126, Ink.NAVY if j == 0 else Ink.CORAL, 1000, 590)
	for side in [-1, 1]:
		for j in 3:
			var point := Vector2(360 + side * 246, y + 104 + (j - 1) * 22)
			var to := point + Vector2(side * (42 if j == 1 else 28), (j - 1) * 12)
			i.line(point, to, Ink.HONEY, 11)
