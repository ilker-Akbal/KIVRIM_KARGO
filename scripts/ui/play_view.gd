extends RefCounted
const Ink = preload("res://scripts/ui/ink.gd")
const Board = preload("res://scripts/ui/board.gd")
const Motion = preload("res://scripts/ui/motion.gd")
const Copy = preload("res://scripts/ui/strings.gd")
const Game = preload("res://scripts/core/game.gd")

var i: Ink
var words: Copy
var board: Board


func _init(ink: Ink, language: Copy) -> void:
	i = ink
	words = language
	board = Board.new(i)


func render(h: float, game: Game, selected: int, motion: Motion, time: float) -> void:
	var level := game.level
	var top := 32.0 + (h - 1240) * 0.074
	i.button("back", Rect2(34, top, 88, 84), "", "back")
	i.button("help", Rect2(598, top, 88, 84), "", "help")
	i.label(words.t("level") % level.id, Vector2(360, top + 11), 25, Ink.TEAL, 1000)
	i.label(level["title_" + words.language], Vector2(360, top + 62), 43, Ink.NAVY, 1000, 450)
	var inside := 0
	for cell in game.cells:
		if cell in level.target:
			inside += 1
	var info_y := top + 151
	i.icon("target", Vector2(65, info_y), 34, Ink.TEAL)
	i.label(words.t("inside") + "  %d/%d" % [inside, game.cells.size()], Vector2(95, info_y), 28, Ink.TEAL, 850, 195, 1)
	if level.socket != Vector2i(-1, -1):
		i.star(Vector2(334, info_y), 21, Ink.TEAL if game.cells.back() == level.socket else Ink.RUST)
		if game.cells.back() == level.socket:
			i.icon("check", Vector2(375, info_y), 31, Ink.TEAL)
		else:
			i.ring(Vector2(375, info_y), 12, Ink.MUTED, 3)
	i.label(words.t("moves") + "  %d" % game.moves, Vector2(664, info_y), 28, Ink.NAVY, 850, 230, -1)
	var controls := h - 432 - (h - 1240) * 0.106
	var start := info_y + 69
	board.layout(Rect2(50, start, 620, controls - start - 41), game)
	board.render(game, selected, motion, time)
	_tip(controls, game, motion)
	var label := words.t("choose")
	if selected >= 0:
		var limit: int = level.limits.get(str(selected), 0)
		label = words.t("selected") % [selected + 1, game.cells.size() - selected - 1]
		if limit:
			label = words.t("only_right" if limit == 1 else "only_left")
	i.label(label, Vector2(360, controls + 142), 27, Ink.NAVY, 850, 620)
	for dir in [-1, 1]:
		var key := "left" if dir == -1 else "right"
		var x := 35 if dir == -1 else 372
		var bg := Ink.BLUE if dir == -1 else Ink.CORAL
		var ready := selected >= 0 and not game.won
		var r := Rect2(x, controls + 178, 313, 111)
		i.button(key, r, words.t(key), key, bg, Ink.WHITE, 34, ready)
		if ready and motion.old.is_empty() and not game.preview(selected, dir).valid:
			var p := r.position + Vector2(282, 18)
			i.disc(p, 21, Ink.WHITE)
			i.icon("close", p, 30, Ink.DANGER)
	var by := controls + 317
	i.button("undo", Rect2(35, by, 313, 88), words.t("undo"), "undo", Ink.WHITE, Ink.NAVY, 29, game.moves > 0)
	i.button("restart", Rect2(372, by, 313, 88), words.t("restart"), "restart", Ink.WHITE, Ink.NAVY, 29)


func _tip(y: float, game: Game, motion: Motion) -> void:
	var failed := not motion.invalid.is_empty()
	var fg := Ink.DANGER if failed else Ink.MUTED
	var s: String = game.level["tip_" + words.language]
	if game.level.id == 1 and game.moves > 0:
		s = words.t("goal")
	if failed:
		s = words.t(motion.invalid.reason)
	i.box(Rect2(35, y, 650, 107), Ink.PINK if failed else Ink.WHITE, 26)
	i.disc(Vector2(84, y + 53), 30, Ink.DANGER if failed else Ink.HONEY)
	i.icon("close" if failed else "tip", Vector2(84, y + 53), 39, Ink.WHITE if failed else Ink.NAVY)
	i.paragraph(s, Rect2(131, y + 6, 530, 95), 27, fg)
