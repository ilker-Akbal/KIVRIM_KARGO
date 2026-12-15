extends RefCounted
const Ink = preload("res://scripts/ui/ink.gd")
const Board = preload("res://scripts/ui/board.gd")
const Motion = preload("res://scripts/ui/motion.gd")
const Copy = preload("res://scripts/ui/strings.gd")
const Game = preload("res://scripts/core/game.gd")
const Rules = preload("res://scripts/core/rules.gd")
const SIDES := {
	Vector2i.UP: "above", Vector2i.DOWN: "below",
	Vector2i.LEFT: "west", Vector2i.RIGHT: "east",
}

var i: Ink
var words: Copy
var board: Board
var tip_rect: Rect2
var tip_text := ""


func _init(ink: Ink, language: Copy) -> void:
	i = ink
	words = language
	board = Board.new(i)


func render(h: float, game: Game, selected: int, motion: Motion, time: float, suggestion: Dictionary) -> void:
	var level := game.level
	var top := 32.0 + (h - 1240) * 0.074
	i.begin_labels()
	i.button("back", Rect2(34, top, 88, 84), "", "back")
	i.button("help", Rect2(598, top, 88, 84), "", "help")
	var route := ceili(level.id / 9.0)
	i.label(words.t("route") % route + "   ·   " + words.t("level") % level.id, Vector2(360, top + 11), Ink.SMALL, Ink.TEAL, 1000, 432)
	i.label(level["title_" + words.language], Vector2(360, top + 64), 43, Ink.NAVY, 1000, 445)
	# One short mark per stop in the active route.
	for j in 9:
		var active: bool = j == (level.id-1)%9
		var tint := Ink.RUST if active else (Ink.TEAL if j < (level.id-1)%9 else Ink.SAND)
		i.box(Rect2(249+j*25,top+106,21,9 if active else 6),tint,3)
	var inside := 0
	for cell in game.cells:
		if cell in level.target:
			inside += 1
	var info_y := top + 151
	i.icon("target", Vector2(65, info_y), 34, Ink.TEAL)
	i.label(words.t("inside") + "  %d/%d" % [inside, game.cells.size()], Vector2(95, info_y), 28, Ink.TEAL, 850, 195, 1)
	if level.socket != Vector2i(-1, -1):
		var delivered := Rules.delivery_ok(level, game.cells)
		var color := Ink.TEAL if delivered else Ink.RUST
		if level.entry != Vector2i.ZERO:
			i.arrow(Vector2(314, info_y), -Vector2(level.entry), 30, color, 7)
		i.star(Vector2(363, info_y), 21, color)
		if delivered:
			i.icon("check", Vector2(406, info_y), 31, Ink.TEAL)
		else:
			i.ring(Vector2(406, info_y), 12, Ink.MUTED, 3)
	i.label(words.t("moves") + "  %d" % game.moves, Vector2(664, info_y), 28, Ink.NAVY, 850, 230, -1)
	i.end_labels()
	var controls := h - 454 - (h - 1240) * 0.106
	var start := info_y + 69
	board.layout(Rect2(50, start, 620, controls - start - 41), game)
	board.render(game, selected, motion, time)
	i.begin_labels()
	if motion.delivering:
		i.button("skip", Rect2(152, controls, 416, 91), words.t("skip"), "next", Ink.TEAL, Ink.WHITE)
	else:
		_tip(controls, game, motion, selected, suggestion)
	_selection(controls + 151, game, selected)
	var recommended: int = suggestion.move.y if suggestion.has("move") else 0
	for dir in [-1, 1]:
		var key := "left" if dir == -1 else "right"
		var x := 35 if dir == -1 else 372
		var bg := Ink.BLUE if dir == -1 else Ink.CORAL
		var ready := selected >= 0 and not game.won
		var r := Rect2(x, controls + 206, 313, 105)
		if dir == recommended:
			i.box(r.grow(9), Ink.HONEY, 39)
		i.button(key, r, words.t(key), key, bg, Ink.WHITE, 34, ready)
		if dir == recommended:
			i.disc(r.position+Vector2(290,11), 21, Ink.HONEY)
			i.icon("check", r.position+Vector2(290,11), 26, Ink.DARK)
		if ready and motion.old.is_empty() and not board.preview(game, selected, dir).valid:
			var p := r.position + Vector2(290, 11)
			i.disc(p, 21, Ink.WHITE)
			i.icon("close", p, 30, Ink.DANGER)
	var by := controls + 337
	i.button("undo", Rect2(35, by, 206, 89), words.t("undo"), "undo", Ink.WHITE, Ink.NAVY, 27, game.moves > 0 and not game.won)
	i.button("hint", Rect2(256, by, 208, 89), words.t("hint"), "tip", Ink.HONEY, Ink.NAVY, 28, not game.won)
	i.button("restart", Rect2(479, by, 206, 89), words.t("restart"), "restart", Ink.WHITE, Ink.NAVY, 27, not game.won)
	i.end_labels()


func _selection(y: float, game: Game, selected: int) -> void:
	# Alternative targets make it possible to pick tightly clustered joints.
	var count := game.cells.size() - 1
	if count >= 5:
		var stride := minf(96, (644.0 if count == 7 else 558.0) / count)
		var x := 360.0 - stride * count * 0.5 + (0 if count == 7 else 45)
		if count < 7:
			i.label(words.t("joints"), Vector2(x - 47, y), 25, Ink.MUTED, 850, 83)
		for j in count:
			var p := Vector2(x + stride * (j + 0.5), y)
			var key := "joint_%d" % j
			var active := selected == j
			var col := Ink.NAVY if active else Ink.WHITE
			if not game.won:
				i.zone(key, Rect2(p - Vector2(stride / 2, 46), Vector2(stride, 92)))
			var rim := Ink.DARK if i.high_contrast else Ink.SAND
			i.disc(p, 38 if active else 35, Ink.HONEY if active or i.down == key else rim)
			i.disc(p, 30 if active else 32, col)
			if active:
				i.poly([p+Vector2(-10,31),p+Vector2(10,31),p+Vector2(0,45)],Ink.NAVY)
			var limit: int = game.level.limits.get(str(j), 0)
			if limit != 0:
				var badge := p + Vector2(22, -22)
				i.disc(badge, 16, Ink.HONEY)
				i.icon("left" if limit < 0 else "right", badge, 23, Ink.NAVY)
		for j in count:
			var p := Vector2(x + stride * (j + 0.5), y)
			i.label(str(j + 1), p, 32, Ink.WHITE if selected == j else Ink.NAVY, 1000, 49)
		return
	var label := words.t("choose")
	if selected >= 0:
		var limit: int = game.level.limits.get(str(selected), 0)
		label = words.t("selected") % [selected + 1, game.cells.size() - selected - 1]
		if limit:
			label = words.t("only_right" if limit == 1 else "only_left")
	i.label(label, Vector2(360, y), 27, Ink.NAVY, 850, 620)


func _tip(y: float, game: Game, motion: Motion, selected: int, suggestion: Dictionary) -> void:
	var failed := not motion.invalid.is_empty()
	var fg := Ink.DANGER if failed else Ink.MUTED
	var level := game.level
	var icon := "tip"
	var accent := Ink.HONEY
	tip_text = level["tip_" + words.language]
	if failed:
		tip_text = words.t(motion.invalid.reason)
		icon = "close"
		accent = Ink.DANGER
	elif suggestion.has("move"):
		var right: bool = suggestion.move.y == 1
		icon = "right" if right else "left"
		accent = Ink.CORAL if right else Ink.BLUE
		fg = Ink.NAVY
		tip_text = words.t("hint_" + icon) % (suggestion.move.x + 1)
	elif not suggestion.is_empty():
		tip_text = words.t("no_hint")
	elif level.entry != Vector2i.ZERO and game.cells.back() == level.socket and not Rules.delivery_ok(level, game.cells):
		tip_text = words.t(SIDES[level.entry])
		icon = "entry"
	elif level.id == 1 and game.moves > 0:
		tip_text = words.t("goal")
	elif level.id == 6 and selected >= 0:
		tip_text = words.t("lift_path")
	elif level.id == 14:
		var inside := game.cells.filter(func(cell): return cell in level.target).size()
		tip_text = words.t("return" if inside <= 2 else "make_room")
	elif level.id == 16:
		tip_text = words.t("order" if game.moves == 0 else "compare")
	elif level.id == 37 and not Rules.delivery_ok(level, game.cells):
		tip_text = words.t("link")
		icon = "entry"
	elif level.id == 54:
		tip_text = words.t("joint_picker") if selected < 0 else words.t("moving") % [selected+1, game.cells.size()-selected-1]
	elif level.id == 90 and game.moves == 0:
		tip_text = words.t("detour")
	elif level.id == 108 and not Rules.delivery_ok(level, game.cells):
		tip_text = words.t("last_link")
		icon = "entry"
	tip_rect = Rect2(35, y, 650, 101)
	i.panel(tip_rect, Ink.PINK if failed else Ink.WHITE, 26, Ink.DANGER if failed else Ink.SAND)
	var p := Vector2(84, y + 50)
	i.disc(p, 30, accent)
	if icon == "entry":
		i.arrow(p, -Vector2(level.entry), 32, Ink.NAVY, 6)
	else:
		i.icon(icon, p, 39, Ink.NAVY if accent == Ink.HONEY else Ink.WHITE)
	i.paragraph(tip_text, Rect2(131, y + 4, 530, 93), 27, fg)
