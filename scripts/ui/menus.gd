extends RefCounted
const Ink = preload("res://scripts/ui/ink.gd")
const Art = preload("res://scripts/ui/illustration.gd")
const Copy = preload("res://scripts/ui/strings.gd")
const Profile = preload("res://scripts/services/profile.gd")

var i: Ink
var words: Copy
var profile: Profile
var h: float
var license_page := 0
var _license_lines := PackedStringArray()


func _init(ink: Ink, language: Copy, data: Profile) -> void:
	i = ink
	words = language
	profile = data


func home(time: float) -> void:
	var extra := (h - 1240) * 0.5
	var y := 469 + 0.98 * extra
	Art.route(i, Vector2(-25, y - 130), Vector2(250, y - 205), Vector2(-80, y + 230), Vector2(310, y + 75))
	Art.route(i, Vector2(475, y - 52), Vector2(815, y - 225), Vector2(428, y + 155), Vector2(750, y + 138))
	Art.wordmark(i, 97 + extra * 0.36)
	Art.mascot(i, Vector2(360, y), 0.97 + extra * 0.00075, time)
	var base := h - 514 - 0.42 * extra
	i.button("play", Rect2(93, base, 534, 120), words.t("play"), "play", Ink.CORAL, Ink.WHITE, 46)
	i.button("levels", Rect2(93, base + 152, 534, 99), words.t("levels"), "grid", Ink.WHITE, Ink.NAVY, 34, true, true)
	i.button("settings", Rect2(93, base + 278, 534, 99), words.t("settings"), "settings", Ink.WHITE, Ink.NAVY, 34, true, true)
	progress(base + 454 + 0.10 * extra)


func progress(y: float) -> void:
	var total := profile.completed.size()
	i.label(words.t("progress") % total, Vector2(360, y - 19), 26, Ink.MUTED, 850)
	for j in 16:
		i.disc(Vector2(180 + 24 * j, y + 17), 7, Ink.TEAL if total > j else Ink.SAND)


func header(title: String) -> void:
	i.button("back", Rect2(36, 33, 88, 84), "", "back")
	i.label(title, Vector2(360, 76), 49, Ink.NAVY, 1000, 446)


func levels() -> void:
	header(words.t("levels"))
	var d := h - 1240.0
	progress(203 + d * 0.2)
	var gap := 22 + d * 0.045
	for idx in 16:
		var id := idx + 1
		var r := Rect2(43 + idx % 4 * 162, 282 + d * 0.37 + floorf(idx / 4.0) * (170 + gap), 148, 170)
		var locked := id > profile.unlocked
		var done := id in profile.completed
		var id_key := "level_%02d" % id
		var bg := Color("#f3e8d4") if locked else (Ink.WHITE if done else Ink.CORAL)
		var fg := Color("#897e70") if locked else (Ink.NAVY if done else Ink.WHITE)
		if not locked:
			i.zone(id_key, r.grow(4))
		if id_key == i.down:
			r.position.y += 5
		i.box(Rect2(r.position + Vector2(0, 7), r.size), Ink.SAND if locked or done else Ink.RUST, 30)
		i.box(r, bg, 30, Color("#e6d7c0") if locked else Color.TRANSPARENT, 2)
		var center := r.get_center()
		i.label("%02d" % id, center + Vector2(0, -21), 54, fg, 1000)
		if done:
			i.icon("check", center + Vector2(-27, 39), 29, Ink.TEAL)
			i.label(str(profile.best[str(id)]), center + Vector2(17, 39), 30, Ink.TEAL, 1000, 60)
		else:
			i.icon("lock" if locked else "play", center + Vector2(0, 39), 35, fg)
	var hint := "locked" if profile.completed.is_empty() else "record"
	i.paragraph(words.t(hint), Rect2(68, h - 172 - 0.15 * d, 584, 110), 29, Ink.MUTED, 0)


func settings() -> void:
	header(words.t("settings"))
	var top := 214 + 0.25 * (h - 1240)
	i.label(words.t("language"), Vector2(68, top), 34, Ink.NAVY, 1000, 500, 1)
	for j in 2:
		var code := "tr" if j == 0 else "en"
		var active := code == profile.language
		i.button(code, Rect2(56 + j * 314, top + 49, 294, 98), "Türkçe" if j == 0 else "English",
				"", Ink.TEAL if active else Ink.WHITE, Ink.WHITE if active else Ink.NAVY)
	for j in 2:
		var key := "sound" if j == 0 else "animations"
		var enabled := profile.sound if j == 0 else profile.animations
		var y := top + 252 + j * 140
		var r := Rect2(55, y - 59, 610, 118)
		i.box(r, Ink.WHITE, 30)
		i.zone(key, r)
		i.label(words.t(key), Vector2(83, y), 32, Ink.NAVY, 850, 292, 1)
		i.label(words.t("on" if enabled else "off"), Vector2(458, y), 25, Ink.MUTED)
		i.box(Rect2(527, y - 31, 110, 62), Ink.TEAL if enabled else Color("#ada597"), 32)
		i.disc(Vector2(606 if enabled else 558, y), 24, Ink.WHITE)
	i.button("help", Rect2(55, top + 515, 610, 102), words.t("help"), "help", Ink.NAVY, Ink.WHITE)
	i.button("licenses", Rect2(55, top + 650, 610, 93), words.t("credits"), "")
	i.label("KIVRIM KARGO   /   0.1.0", Vector2(360, h - 76), 24, Ink.MUTED, 850)


func help() -> void:
	header(words.t("help"))
	var dy := (h - 337) / 6.0
	var icons := ["target", "joint", "tip", "blocked", "right", "star"]
	for j in 6:
		var y := 158 + (j + 0.5) * dy
		var key: String = ["goal", "joint_rule", "lift", "collision", "arrow", "socket"][j]
		var col: Color = [Ink.TEAL, Ink.NAVY, Ink.NAVY, Ink.DANGER, Ink.BLUE, Ink.RUST][j]
		i.disc(Vector2(80, y), 41, Ink.WHITE)
		i.icon(icons[j], Vector2(80, y), 46, col)
		i.paragraph(words.t(key), Rect2(145, y - dy * 0.465, 535, dy * 0.93), 27, Ink.NAVY)
	i.button("back_ok", Rect2(68, h - 143, 584, 98), words.t("ok"), "check", Ink.TEAL, Ink.WHITE)


func licenses() -> void:
	header(words.t("credits"))
	if _license_lines.is_empty():
		for path in ["res://assets/OFL-Nunito.txt", "res://assets/LICENSE-Godot.txt"]:
			for row in FileAccess.get_file_as_string(path).split("\n"):
				while row.length() > 64:
					var cut := row.rfind(" ", 64)
					if cut <= 0:
						cut = 64
					_license_lines.append(row.left(cut))
					row = row.substr(cut).strip_edges()
				_license_lines.append(row)
	var page_size := int((h - 330) / 26)
	var pages := ceili(float(_license_lines.size()) / page_size)
	license_page = clampi(license_page, 0, pages - 1)
	for j in page_size:
		var idx := license_page * page_size + j
		if idx >= _license_lines.size():
			break
		i.label(_license_lines[idx], Vector2(41, 167 + j * 26), 20, Ink.NAVY, 700, 635, 1)
	i.label(words.t("page") % [license_page + 1, pages], Vector2(360, h - 83), 30)
	i.button("prev_license", Rect2(41, h - 132, 120, 94), "", "back", Ink.WHITE, Ink.NAVY, 30, license_page > 0)
	i.button("next_license", Rect2(559, h - 132, 120, 94), "", "next", Ink.WHITE, Ink.NAVY, 30, license_page < pages - 1)


func win(id: int, moves: int, time: float) -> void:
	i.hits.clear()
	i.c.draw_rect(Rect2(-2048, -2048, 4816, h + 4096), Color("#112c48ab"))
	var y := h / 2.0 - 382
	i.box(Rect2(48, y + 10, 624, 795), Ink.NAVY, 54)
	i.box(Rect2(48, y, 624, 795), Ink.PAPER, 54)
	Art.mascot(i, Vector2(360, y + 35), 0.605, time)
	i.label(words.t("all_done" if id == 16 else "done"), Vector2(360, y + 211), 54, Ink.NAVY, 1000, 556)
	i.label(words.t("level") % id, Vector2(360, y + 280), 26, Ink.TEAL, 1000)
	for j in 2:
		var x := 230 + 260 * j
		i.label(words.t("moves" if j == 0 else "best"), Vector2(x, y + 340), 26, Ink.MUTED)
		i.label(str(moves if j == 0 else profile.best.get(str(id), moves)), Vector2(x, y + 391), 48, Ink.NAVY, 1000)
	i.line(Vector2(360, y + 331), Vector2(360, y + 408), Ink.SAND, 3)
	var key := "next" if id < 16 else "levels"
	i.button(key, Rect2(101, y + 462, 518, 102), words.t(key), "play" if id < 16 else "grid", Ink.CORAL, Ink.WHITE)
	i.button("replay", Rect2(101, y + 592, 518, 90), words.t("replay"), "restart")
	i.zone("home", Rect2(150, y + 699, 420, 91))
	i.label(words.t("home"), Vector2(360, y + 739), 28, Ink.MUTED, 850)
