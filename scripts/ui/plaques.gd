extends RefCounted
## Die-cut brass plaques. Each route has a different mark, also visible in relief
## on the uncollected and locked versions. Coordinates are local to the round die.
const Ink = preload("res://scripts/ui/ink.gd")
const GOLD := Color("#ffcc61")
const BRASS := Color("#975220")
const CREAM := Color("#fff1b9")
const ENAMEL := [Color("#9f412d"), Color("#763d37"), Color("#006667"),
	Color("#355779"), Color("#902951"), Color("#303669")]


static func draw(i: Ink, r: Rect2, id: int, selected: bool, open: bool, owned: bool) -> void:
	var center := r.get_center()
	var base := Color("#fff1c4") if owned else (Ink.WHITE if open else Color("#f0e7d7"))
	var border := Ink.DARK if i.high_contrast else (BRASS if owned else Ink.SAND)
	i.box(Rect2(r.position+Vector2(0,6), r.size), BRASS if owned else Ink.SAND, 27)
	i.box(r, base, 27, (Ink.BRICK if i.high_contrast else Ink.RUST) if selected else border, 6 if selected else 3)
	if selected:
		i.poly([center+Vector2(-15,r.size.y/2-3), center+Vector2(0,r.size.y/2+11), center+Vector2(15,r.size.y/2-3)], Ink.BRICK if i.high_contrast else Ink.RUST)
	var p := center - Vector2(0,46)
	var tone: Color = ENAMEL[id - 13] if open else Ink.MUTED
	var state := "check" if owned else ("star" if open else "lock")
	i.disc(p+Vector2(106,0), 22, Ink.TEAL if owned else tone)
	i.icon(state, p+Vector2(106,0), 27, Ink.WHITE)
	i.label("%02d" % id, p-Vector2(106,0), 25, tone, 1000, 51)
	if owned:
		for side in [-1,1]:
			var foot := p+Vector2(24*side,10)
			i.poly([foot, foot+Vector2(31*side,37), foot+Vector2(13*side,34),
					foot+Vector2(4*side,45), foot-Vector2(14*side,7)], tone)
	i.disc(p+Vector2(0,3), 48, BRASS if owned else tone)
	i.disc(p, 48, GOLD if owned else (Ink.HONEY if open else Ink.SAND))
	i.disc(p, 41, tone if owned else Ink.WHITE)
	if owned:
		i.ring(p, 45, CREAM, 2.4)
		i.star(p+Vector2(-35,-32), 13, Ink.WHITE, 4, 0.32)
	i.c.draw_set_transform(p)
	_mark(i, id, CREAM if owned else tone)
	i.c.draw_set_transform(Vector2.ZERO)


static func _mark(i: Ink, id: int, col: Color) -> void:
	match id:
		13: # Bell and clapper
			i.disc(Vector2(0,-21), 6, col)
			i.disc(Vector2(0,-5), 16, col)
			i.poly([Vector2(-16,-6), Vector2(16,-6), Vector2(21,11), Vector2(-21,11)], col)
			i.line(Vector2(-23,11), Vector2(23,11), col, 5)
			i.disc(Vector2(0,21), 5, col)
		14: # Narrow gorge, negative space between the cliffs
			i.poly([Vector2(-26,16), Vector2(-26,-13), Vector2(-16,-13), Vector2(-16,-22), Vector2(-3,-22), Vector2(-7,0), Vector2(-13,16)], col)
			i.poly([Vector2(4,-14), Vector2(19,-14), Vector2(19,-5), Vector2(27,-5), Vector2(27,16), Vector2(13,16)], col)
			i.line(Vector2(-14,23), Vector2(14,23), col, 4)
		15: # Folded crane in flight
			i.poly([Vector2(-31,-15), Vector2(2,-5), Vector2(11,-20), Vector2(7,5), Vector2(-9,12)], col)
			i.path([Vector2(-7,9), Vector2(12,4), Vector2(21,-10), Vector2(28,-8)], col, 5)
			i.line(Vector2(-18,19), Vector2(10,19), col, 4)
		16: # Two sign boards
			i.line(Vector2(0,-25), Vector2(0,25), col, 6)
			for k in [-1,1]:
				var y: int = k*10
				i.poly([Vector2(17*k,y-7), Vector2(-17*k,y-7), Vector2(-27*k,y), Vector2(-17*k,y+7), Vector2(17*k,y+7)], col)
		17: # Cable and suspended car
			i.line(Vector2(-26,-12), Vector2(23,-22), col, 5)
			i.line(Vector2(0,-17), Vector2(0,-5), col, 5)
			i.box(Rect2(-20,-5,40,28), Color.TRANSPARENT, 7, col, 5)
			i.line(Vector2(0,-5), Vector2(0,12), col, 4)
			i.line(Vector2(-18,15), Vector2(18,15), col, 7)
		18: # Aurora and guiding star
			i.star(Vector2(10,-16), 12, col, 4, 0.34)
			for k in 3:
				var y := k*10
				i.path([Vector2(-26,y-6), Vector2(-13,y-12), Vector2(6,y), Vector2(23,y-6)], col, 5)
