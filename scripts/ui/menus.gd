extends RefCounted
const Ink = preload("res://scripts/ui/ink.gd")
const Art = preload("res://scripts/ui/illustration.gd")
const Copy = preload("res://scripts/ui/strings.gd")
const Profile = preload("res://scripts/services/profile.gd")
const Postcards = preload("res://scripts/ui/postcards.gd")
const StationArt = preload("res://scripts/ui/station_art.gd")
const Plaques = preload("res://scripts/ui/plaques.gd")
const PAGE_SIZE := Profile.ROUTE_SIZE
const PAGE_COUNT := Profile.ROUTE_COUNT
const ROUTES_PER_SHEET := 9
const SHEETS := ceili(float(PAGE_COUNT) / ROUTES_PER_SHEET)
const COLUMNS := 3
const REVEAL := 0.68

var i: Ink
var words: Copy
var profile: Profile
var h: float
var route := 1
var sheet := 1
var plate := Profile.FIRST_PLATE_ROUTE
var card := 1
var flip := 1.0
var station := 1
var license_page := 0
var _license_lines := PackedStringArray()
var prints: Postcards
var buildings: StationArt


func _init(ink: Ink, language: Copy, data: Profile) -> void:
	i = ink
	words = language
	profile = data
	prints = Postcards.new(i)
	buildings = StationArt.new(i)


func home(time: float) -> void:
	var extra := h - 1240
	var y := 385 + 0.49 * extra
	Art.route(i, Vector2(-25, y-90), Vector2(250, y-205), Vector2(-80, y+180), Vector2(310, y+75))
	Art.route(i, Vector2(475, y-52), Vector2(815, y-175), Vector2(428, y+105), Vector2(750, y+138))
	Art.wordmark(i, 73 + extra * 0.16)
	Art.mascot(i, Vector2(360, y), 0.72 + extra * 0.00062, time)
	var base := 556 + 0.77 * extra
	var step := 112 + extra * 0.04
	var caption := words.t("play") + "   ·   %03d" % profile.unlocked
	i.button("play", Rect2(81, base, 558, 108), caption, "play", Ink.CORAL, Ink.WHITE, 40)
	var keys := ["routes", "stations", "album", "settings"]
	var icons := ["grid", "station", "album", "settings"]
	for j in keys.size():
		i.button(keys[j], Rect2(81, base + 135 + step*j, 558, 90), words.t(keys[j]),
			icons[j], Ink.WHITE, Ink.NAVY, 34, true, true)
	progress(h - 63 - extra*0.04)


func progress(y: float) -> void:
	i.label(words.t("progress") % [profile.earned, Profile.LEVEL_COUNT], Vector2(279, y - 15), 28, Ink.MUTED, 850, 323)
	i.icon("stamp", Vector2(480, y - 16), 35, Ink.NAVY)
	i.label(str(profile.balance), Vector2(511, y - 15), 28, Ink.NAVY, 1000, 95, 1)
	var pitch := 540.0 / PAGE_COUNT
	for j in PAGE_COUNT:
		var track := Rect2(93 + pitch*j, y + 14, pitch-6, 12)
		i.box(track, Ink.SAND, 6)
		track.size.x *= profile.route_progress(j+1) / float(PAGE_SIZE)
		i.box(track, Ink.TEAL, 6)


func header(title: String) -> void:
	i.button("back", Rect2(36, 33, 88, 84), "", "back")
	i.label(title, Vector2(360, 74), Ink.TITLE, Ink.NAVY, 1000, 440)
	for side in [-1, 1]:
		for j in 4:
			var a := Vector2(360+side*(24+20*j),122)
			i.line(a, a+Vector2(side*9,0), Ink.SAND, 3)
	i.star(Vector2(360,122), 10, Ink.RUST, 4, 0.42)


func routes() -> void:
	header(words.t("routes"))
	progress(179)
	var stride := (h - 494) / 5.0
	var first := (sheet - 1) * ROUTES_PER_SHEET + 1
	_arrows("routes", 224, sheet, SHEETS)
	i.label(words.t("route_span") % [first, first + ROUTES_PER_SHEET - 1], Vector2(360, 268), 33, Ink.NAVY, 1000, 385)
	i.begin_labels()
	for j in ROUTES_PER_SHEET:
		var rect := Rect2(36 + (j%2)*332, 348 + floorf(j/2.0)*stride, 316, stride - 18)
		_route_tile(first+j, rect)
	var corner := Rect2(368, 348+4*stride, 316, stride-18)
	i.button("album", corner, words.t("album_short"), "album", Ink.NAVY, Ink.WHITE, 32)
	var done := profile.earned == Profile.LEVEL_COUNT
	var recent := profile.last_route > 0
	if recent:
		i.button("recent", Rect2(38, h-138, 287, 96), words.t("recent") % profile.last_route, "", Ink.WHITE, Ink.NAVY, 30)
	var title := words.t("replay" if done else ("next_short" if recent else "next_stop")) + "  ·  %03d" % profile.unlocked
	var button := Rect2(345, h-138, 337, 96) if recent else Rect2(46, h-138, 628, 96)
	i.button("play", button, title, "play", Ink.CORAL, Ink.WHITE, 32)
	i.end_labels()


func _route_tile(id: int, r: Rect2) -> void:
	var key := "route_%d" % id
	var opened := profile.route_unlocked(id)
	var done := profile.card_unlocked(id)
	var current := opened and not done
	var tint := Ink.CORAL if current else (Ink.TEAL if done else Ink.MUTED)
	if opened:
		i.zone(key, r.grow(3))
		r.position.y += 4 if i.down == key else (-2 if i.hover == key else 0)
	i.box(Rect2(r.position + Vector2(0, 5), r.size), Ink.RUST if current else Ink.SAND, 22)
	var outline := Ink.DARK if i.high_contrast else (Ink.CORAL if current else Color.TRANSPARENT)
	i.box(r, Ink.WHITE if opened else Color("#f1e6d3"), 22, outline, 5 if current else 2)
	var center := r.get_center()
	var p := Vector2(r.position.x, center.y)
	i.label("%02d" % id, p + Vector2(35, -30), 25, tint, 1000, 44)
	i.label(words.t(key), p + Vector2(184, -30), 29, Ink.NAVY if opened else tint, 1000, 230)
	prints.draw(id, p + Vector2(20, 0), 0.23, not opened)
	var next_locked := not opened and profile.route_unlocked(id-1)
	if next_locked:
		i.label(words.t("upcoming"), p + Vector2(193, 13), 22, Ink.NAVY, 1000, 105)
	var row := 41 if next_locked else 26
	i.label("%d / 9" % profile.route_progress(id), p + Vector2(193, row), 23 if next_locked else 27, tint, 1000, 97)
	i.disc(p + Vector2(273, 26), 23, tint if opened else Ink.SAND)
	i.icon("check" if done else ("play" if opened else "lock"), p + Vector2(273, 26), 26,
		Ink.WHITE if opened else Ink.MUTED)


func levels() -> void:
	header(words.t("route") % route)
	var first := 1 + PAGE_SIZE * (route-1)
	var last := first + PAGE_SIZE - 1
	var d := h - 1240.0
	var top := 356 + d * 0.22
	var bottom := h - 264 - d * 0.12
	var height := (bottom - top - 40) / 3.0
	i.panel(Rect2(42, 151, 636, top-193), Ink.WHITE, 28)
	var center := (top + 109) / 2
	prints.draw(route, Vector2(62, center - 60), 0.5, not profile.route_unlocked(route))
	i.label(words.t("route_%d" % route), Vector2(485, center - 29), 39, Ink.NAVY, 1000, 340)
	i.label(words.t("progress") % [profile.route_progress(route), PAGE_SIZE], Vector2(485, center+31), 28, Ink.TEAL, 850, 340)
	i.begin_labels()
	for id in range(first, last + 1):
		var idx := id - first
		var x := 41 + idx % COLUMNS * 218
		var y := top + floorf(float(idx) / COLUMNS) * (height + 20)
		_level_tile(id, Rect2(x, y, 202, height))
	i.end_labels()
	var hint := "locked" if profile.earned < first else "record"
	var nav := h - 143 - 0.055 * d
	i.paragraph(words.t(hint), Rect2(46, bottom+14, 628, nav-bottom-24), 27, Ink.MUTED, 0)
	_arrows("levels", nav, route, PAGE_COUNT)
	i.label("%03d – %03d" % [first, last], Vector2(360, nav+27), 36, Ink.NAVY, 1000)
	i.label(words.t("page") % [route, PAGE_COUNT], Vector2(360, nav+72), 25, Ink.MUTED)


func _arrows(key: String, y: float, id: int, total: int) -> void:
	i.button("prev_" + key, Rect2(41, y, 107, 94), "", "back", Ink.WHITE, Ink.NAVY, 30, id > 1)
	i.button("next_" + key, Rect2(572, y, 107, 94), "", "next", Ink.WHITE, Ink.NAVY, 30, id < total)


func _level_tile(id: int, r: Rect2) -> void:
	var locked := id > profile.unlocked
	var done := id in profile.completed
	var key := "level_%02d" % id
	var bg := Color("#f3e8d4") if locked else (Ink.WHITE if done else Ink.CORAL)
	var fg := Color("#796f61") if locked else (Ink.NAVY if done else Ink.WHITE)
	if not locked:
		i.zone(key, r.grow(4))
		if key == i.down:
			r.position.y += 5
		elif key == i.hover:
			r.position.y -= 2
	var depth := 2 if key == i.down else 7
	i.box(Rect2(r.position + Vector2(0, depth), r.size), Ink.SAND if locked or done else Ink.RUST, 26)
	if i.high_contrast:
		fg = Ink.DARK if locked or done else Ink.WHITE
		if not locked and not done:
			bg = Ink.BRICK
	i.box(r, bg, 26, Ink.DARK if i.high_contrast else (Color("#e6d7c0") if locked else Ink.SAND), 3 if i.high_contrast else 2)
	var center := r.get_center()
	var scale := minf(1.18, r.size.y / 106)
	i.label("%03d" % id, center - Vector2(0, 18 * scale), roundi(45 * scale), fg, 1000)
	var status := center + Vector2(0, 26 * scale)
	if done:
		i.icon("check", status - Vector2(26, 0), 25 * scale, Ink.TEAL)
		i.label(str(profile.best[str(id)]), status + Vector2(17, 0), roundi(28 * scale), Ink.TEAL, 1000, 72)
	else:
		i.icon("lock" if locked else "play", status, 29 * scale, fg)


func settings() -> void:
	header(words.t("settings"))
	var d := h - 1240
	var top := 149 + 0.115*d
	var step := 109.0 + 0.079*d
	for j in 2:
		var code := "tr" if j == 0 else "en"
		_choice(code, Rect2(47+j*320, top, 306, 87), "Türkçe" if j == 0 else "English", profile.language == code)
	_toggle("sound", top+step, profile.sound)
	_volume("master", top+step*2, profile.master_volume)
	_volume("effects", top+step*3, profile.effects_volume)
	_toggle("animations", top+step*4, profile.animations)
	_toggle("contrast", top+step*5, profile.high_contrast)
	i.label(words.t("text_scale"), Vector2(360, top+step*6+22), Ink.BODY, Ink.MUTED, 1000)
	for j in 3:
		var key := "text_%d" % j
		var x: int = [47, 243, 425][j]
		var width: int = [183, 169, 248][j]
		_choice(key, Rect2(x, top+step*6+61, width, 88), words.t(key), profile.text_size==j)
	var help_top := h-240-d*0.19
	i.button("help", Rect2(47, help_top, 242, 94), words.t("help"), "", Ink.NAVY, Ink.WHITE, 28)
	i.button("privacy", Rect2(303, help_top, 177, 94), words.t("privacy"), "", Ink.WHITE, Ink.NAVY, 28)
	i.button("licenses", Rect2(494, help_top, 179, 94), words.t("credits"), "", Ink.WHITE, Ink.NAVY, 28)
	var version := str(ProjectSettings.get_setting("application/config/version"))
	i.label("KIVRIM KARGO   /   " + version, Vector2(360, h-72-d*0.07), 23, Ink.MUTED, 850)


func _choice(key: String, r: Rect2, text: String, active: bool) -> void:
	i.button(key, r, "", "", Ink.TEAL if active else Ink.WHITE)
	var fg := Ink.WHITE if active else Ink.NAVY
	var center := r.get_center()
	if active:
		i.icon("check", Vector2(r.position.x+30, center.y), 26, fg)
	i.label(text, center + Vector2(17 if active else 0, 0), 30, fg, 1000, r.size.x-(62 if active else 28))


func _toggle(key: String, y: float, active: bool) -> void:
	var r := Rect2(47,y,626,92)
	i.zone(key, r.grow(3))
	i.panel(r, Ink.PINK if i.down == key else Ink.WHITE, 25)
	i.label(words.t(key), Vector2(76,y+46), 31, Ink.NAVY, 850, 347, 1)
	i.label(words.t("on" if active else "off"), Vector2(478,y+46), 25, Ink.MUTED, 1000, 104)
	var tint := Ink.FOREST if i.high_contrast else Ink.TEAL
	i.box(Rect2(542,y+16,107,60), tint if active else Ink.MUTED, 30)
	var p := Vector2(618 if active else 573, y+46)
	i.disc(p, 23, Ink.WHITE)
	i.icon("check" if active else "close", p, 25, tint if active else Ink.MUTED)


func _volume(key: String, y: float, value: int) -> void:
	i.label(words.t(key), Vector2(68,y+46), 31, Ink.NAVY, 850, 236, 1)
	i.button(key+"_less", Rect2(324,y,91,87), "−", "", Ink.WHITE, Ink.NAVY, 39, value>0)
	i.button(key+"_more", Rect2(581,y,91,87), "+", "", Ink.WHITE, Ink.NAVY, 39, value<100)
	i.label("%d%%" % value, Vector2(499,y+33), 29, Ink.NAVY, 1000, 147)
	i.box(Rect2(442,y+67,112,11), Ink.SAND, 5)
	i.box(Rect2(442,y+67,1.12*value,11), Ink.FOREST if i.high_contrast else Ink.TEAL, 5)


func help() -> void:
	header(words.t("help"))
	var icons := ["target", "joint", "tip", "blocked", "left", "right", "star", "entry"]
	var keys := ["goal", "joint_rule", "lift", "collision", "preview_rule", "arrow", "socket", "entry_rule"]
	var colors := [Ink.TEAL, Ink.NAVY, Ink.NAVY, Ink.DANGER, Ink.BLUE, Ink.RUST, Ink.RUST, Ink.TEAL]
	var dy := (h - 337) / icons.size()
	for j in icons.size():
		var y := 158 + (j + 0.5) * dy
		i.disc(Vector2(80, y), 41, Ink.WHITE)
		i.icon(icons[j], Vector2(80, y), 46, colors[j])
		i.paragraph(words.t(keys[j]), Rect2(145, y - dy * 0.465, 535, dy * 0.93), 27, Ink.NAVY)
	i.button("back_ok", Rect2(68, h - 143, 584, 98), words.t("ok"), "check", Ink.TEAL, Ink.WHITE)


func privacy() -> void:
	header(words.t("privacy_title"))
	var span := (h - 334) / 3.0
	for n in 3:
		var y := 154 + n * span
		var key: String = ["privacy_local", "privacy_data", "privacy_erase"][n]
		i.panel(Rect2(40, y, 640, span - 19))
		i.paragraph(words.t(key), Rect2(68, y + 14, 584, span - 47), 31)
	i.label("KIVRIM KARGO   /   " + str(ProjectSettings.get_setting("application/config/version")), Vector2(360, h - 127), 26, Ink.TEAL, 1000)
	i.label("15.12.2026", Vector2(360, h - 72), 24, Ink.MUTED, 850)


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
	var height := i.scaled(26)
	var page_size := int((h - 330) / height)
	var pages := ceili(float(_license_lines.size()) / page_size)
	license_page = clampi(license_page, 0, pages - 1)
	for j in page_size:
		var idx := license_page * page_size + j
		if idx >= _license_lines.size():
			break
		i.label(_license_lines[idx], Vector2(41, 167 + j * height), 20, Ink.NAVY, 700, 635, 1)
	i.label(words.t("page") % [license_page + 1, pages], Vector2(360, h - 83), 30)
	i.button("prev_license", Rect2(41, h - 132, 120, 94), "", "back", Ink.WHITE, Ink.NAVY, 30, license_page > 0)
	i.button("next_license", Rect2(559, h - 132, 120, 94), "", "next", Ink.WHITE, Ink.NAVY, 30, license_page < pages - 1)


func album() -> void:
	header(words.t("album"))
	var d := h - 1240
	var open := profile.card_unlocked(card)
	var top := 149 + d * 0.22
	var name := words.t("route_%d" % card)
	_arrows("album", top, card, PAGE_COUNT)
	i.label(words.t("route") % card, Vector2(360, top+18), 25, Ink.TEAL, 1000)
	i.label(name, Vector2(360, top+70), 40, Ink.NAVY, 1000, 400)
	var y := top + 127 + 0.14*d
	_paper(y, 460)
	var scale := 1.13 - 0.065*(1-smoothstep(0,1,flip))
	prints.draw(card, Vector2(360, y+166) - Vector2(240,120)*scale, scale, not open)
	i.c.draw_dashed_line(Vector2(95, y+317), Vector2(621,y+317), Ink.SAND, 3, 9)
	var status := "done" if open else "locked_card"
	if profile.plate_unlocked(card):
		status = "plate_owned" if profile.plate_owned(card) else "plate_new"
	i.label(words.t(status), Vector2(94, y+359), 31, Ink.TEAL if open else Ink.MUTED, 1000, 348, 1)
	i.label(words.t("progress") % [profile.route_progress(card), PAGE_SIZE], Vector2(95, y+409), 27, Ink.MUTED, 850, 343, 1)
	_postmark(Vector2(558, y+386), 50, open)
	var bar := h - 468 - d*0.24
	i.label(words.t("cards") % [floori(profile.earned / float(PAGE_SIZE)), PAGE_COUNT], Vector2(176, bar+47), 30, Ink.NAVY, 1000, 249)
	i.button("plates", Rect2(321, bar, 351, 88), words.t("plates"), "star", Ink.HONEY, Ink.NAVY, 30)
	var grid := h - 350 - d*0.12
	for j in PAGE_COUNT:
		var id := j+1
		var rect := Rect2(45 + j%6*106, grid+floorf(j/6.0)*108, 97, 94)
		var done := profile.card_unlocked(id)
		var key := "card_%d" % id
		i.zone(key, rect.grow(3))
		var selected := card == id or key == i.down
		var selected_color := Ink.BRICK if i.high_contrast else Ink.RUST
		i.box(rect, selected_color if selected else (Ink.WHITE if done else Color("#efe3ce")), 20,
			Ink.DARK if i.high_contrast else Ink.SAND, 3 if i.high_contrast else 2)
		var fg := Ink.WHITE if selected else (Ink.TEAL if done else Ink.MUTED)
		i.icon("check" if done else "lock", rect.get_center() + Vector2(0, 21), 24, fg)
		if profile.plate_owned(id):
			i.star(rect.position + Vector2(80, 68), 12, Ink.HONEY if selected else Ink.RUST)
	for j in PAGE_COUNT:
		var id := j + 1
		var active := card == id or "card_%d" % id == i.down
		var color := Ink.WHITE if active else (Ink.TEAL if profile.card_unlocked(id) else Ink.MUTED)
		i.label("%02d" % id, Vector2(93.5 + j%6*106, grid+floorf(j/6.0)*108+32), 31, color, 1000)


func plates() -> void:
	header(words.t("plates"))
	var d := h - 1240.0
	i.label(words.t("plate_count") % [profile.plates.size(), Profile.PLATE_COUNT], Vector2(177, 184), 29, Ink.NAVY, 1000, 250)
	i.icon("stamp", Vector2(471,184), 42, Ink.RUST)
	i.label(words.t("cost") % profile.balance, Vector2(575,184), 32, Ink.NAVY, 1000, 159)
	var stride := (h - 542 - d*0.24) / 3.0
	for j in Profile.PLATE_COUNT:
		var id := Profile.FIRST_PLATE_ROUTE + j
		var r := Rect2(42 + j%2*328, 237+floorf(j/2.0)*stride + 0.1*d, 308, stride - 20)
		var key := "plate_%d" % id
		i.zone(key, r.grow(3))
		var owned := profile.plate_owned(id)
		var open := profile.plate_unlocked(id)
		var selected := plate == id
		if i.down == key:
			r.position.y += 4
		Plaques.draw(i, r, id, selected, open, owned)
		i.label(words.t("route_%d" % id), r.get_center()+Vector2(0,33), 29, Ink.NAVY, 1000, 270)
		var state := "plate_owned" if owned else ("plate_ready" if open else "locked_card")
		var caption := words.t(state) if open else (words.t("route") % id)
		i.label(caption, r.get_center()+Vector2(0,74), 23, Ink.TEAL if owned else Ink.MUTED, 850, 250)
	var bottom := h-145-d*0.05
	var can_buy := profile.plate_unlocked(plate) and not profile.plate_owned(plate)
	var title := words.t("plate_locked") % plate
	if profile.plate_owned(plate):
		title = words.t("plate_owned")
	elif can_buy:
		if profile.balance < Profile.PLATE_COST:
			title = words.t("plate_short") % (Profile.PLATE_COST-profile.balance)
			can_buy = false
		else:
			title = words.t("plate_buy") % Profile.PLATE_COST
	i.label(words.t("route_%d" % plate), Vector2(360,bottom-110), 34, Ink.NAVY, 1000, 585)
	i.label(words.t("plate_note"), Vector2(360,bottom-59), 26, Ink.MUTED, 850, 638)
	var symbol := "check" if profile.plate_owned(plate) else ("stamp" if profile.plate_unlocked(plate) else "lock")
	i.button("buy_%d" % plate, Rect2(51,bottom,618,101), title, symbol, Ink.CORAL, Ink.WHITE, 34, can_buy)


func _paper(y: float, height: float) -> void:
	i.box(Rect2(53, y+8, 614, height), Ink.SAND, 24)
	i.box(Rect2(53, y, 614, height), Ink.WHITE, 24)
	for j in 16:
		for dy in [0, height+6]:
			i.disc(Vector2(90 + j*36, y+dy), 8, Ink.PAPER)


func _postmark(p: Vector2, r: float, open: bool) -> void:
	var tint := Ink.RUST if open else Ink.MUTED
	i.disc(p, r, Ink.WHITE)
	i.ring(p, r, tint, 5)
	i.ring(p, r - 9, tint, 2)
	i.icon("check" if open else "lock", p, r, tint)
	if open:
		for j in 3:
			var a := p + Vector2(-r-9, (j-1)*14)
			i.path([a-Vector2(39,0), a-Vector2(27,4), a-Vector2(13,-3), a], tint, 4)


func stations(anim: float, guarded: bool) -> void:
	header(words.t("stations"))
	var d := h - 1240
	var top := 146 + d * 0.15
	var open := profile.station_unlocked(station)
	var stage := profile.stages[station-1]
	var full := stage == Profile.COSTS.size()
	_arrows("stations", top, station, Profile.STATION_COUNT)
	i.label(words.t("station_%d" % station), Vector2(360, top+24), 39, Ink.NAVY, 1000, 391)
	i.label(words.t("station_id") % [station, station*2-1, station*2], Vector2(360, top+76), 25, Ink.TEAL, 850, 390)
	var y := top + 120 + d*0.12
	i.panel(Rect2(58, y, 604, 422), Ink.WHITE, 33)
	buildings.draw(station, stage, Vector2(80, y+22), 1.0, not open, anim)
	for j in 3:
		var p := Vector2(201+j*159, y+371)
		if j < 2:
			i.line(p, p+Vector2(159,0), Ink.TEAL if stage > j+1 else Ink.SAND, 6)
		i.disc(p, 28, Ink.TEAL if stage > j else Ink.SAND)
		if stage > j:
			i.icon("check", p, 31, Ink.WHITE)
		else:
			i.label(str(j+1), p, 26, Ink.NAVY, 1000)
	var bar := y + 481 + d*0.14
	i.icon("stamp", Vector2(181, bar), 48, Ink.NAVY)
	i.label(words.t("available"), Vector2(356, bar), 30, Ink.MUTED, 850, 257)
	i.label(str(profile.balance), Vector2(547, bar), 39, Ink.NAVY, 1000, 102)
	var area := Rect2(55, bar+57+d*0.10, 610, 191)
	var c := area.get_center()
	i.panel(area)
	var button := Rect2(66, h-156-d*0.13, 588, 103)
	if not open or full:
		i.icon("check" if full else "lock", c - Vector2(0, 43), 52, Ink.TEAL if full else Ink.MUTED)
		var msg := words.t("finished") if full else words.t("open_pair") % [station*2-1, station*2]
		i.paragraph(msg, Rect2(c-Vector2(291, 4), Vector2(582, 82)), 32, Ink.NAVY, 0, 850)
		var key := "next_station" if full and station < Profile.STATION_COUNT else "routes"
		var label := words.t("station_%d" % (station+1)) if key == "next_station" else words.t(key)
		i.button(key, button, label, "next" if full else "grid", Ink.TEAL, Ink.WHITE, 34, not guarded)
	else:
		var cost: int = Profile.COSTS[stage]
		buildings.draw(station, stage+1, Vector2(77, c.y-69), 0.46)
		i.label(words.t("preview"), Vector2(491, c.y-57), 25, Ink.TEAL, 1000)
		i.paragraph(words.t("stage_%d" % (stage+1)), Rect2(343, c.y-38, 297, 73), 28, Ink.NAVY, 0, 850)
		i.label(words.t("cost") % cost, Vector2(491, c.y+55), 29, Ink.RUST, 1000)
		i.button("upgrade_%d_%d" % [station, stage+1], button, words.t("upgrade") + "   ·   " + words.t("cost") % cost,
			"stamp", Ink.CORAL, Ink.WHITE, 36, not guarded and profile.balance >= cost)


func win(id: int, moves: int, time: float, first: bool, prize: bool) -> void:
	i.hits.clear()
	i.c.draw_rect(Rect2(-2048, -2048, 4816, h + 4096), Color("#112c48b8"))
	var y := h / 2.0 - 482
	i.box(Rect2(48, y + 10, 624, 998), Ink.NAVY, 54)
	i.box(Rect2(48, y, 624, 998), Ink.PAPER, 54, Ink.NAVY if i.high_contrast else Ink.WHITE, 4)
	i.c.draw_dashed_line(Vector2(96,y+538), Vector2(624,y+538), Ink.SAND, 3, 10)
	var final := id == Profile.LEVEL_COUNT
	var title := words.t("all_done") % Profile.LEVEL_COUNT if final else words.t("route_win" if prize else "done")
	var line := floori((id-1) / 9.0) + 1
	i.label(title, Vector2(360, y+77), 50, Ink.NAVY, 1000, 553)
	i.label(words.t("level") % id + "   ·   " + words.t("route_%d" % line), Vector2(360, y+143), 27, Ink.TEAL, 1000, 574)
	var rise := smoothstep(0, 0.29, time)
	if first:
		var row := y+213+10*(1-rise)
		i.icon("stamp", Vector2(225, row), 53 * (1+0.35*sin(PI*rise)), Ink.NAVY)
		i.label(words.t("stamp"), Vector2(397, row), 35, Ink.RUST, 1000, 271)
	else:
		i.label(words.t("progress") % [profile.route_progress(line), PAGE_SIZE], Vector2(360, y+213), 30, Ink.MUTED)
	if prize:
		var show := smoothstep(0.18, 0.53, time)
		var scale := 0.52 + show*0.29
		var center := Vector2(360, y+370+22*(1-show))
		var size := Vector2(480, 240)*scale
		i.box(Rect2(center-size*0.5, size).grow(11), Ink.WHITE, 24)
		prints.draw(line, center-size*0.5, scale)
		i.label(words.t("new_card") + "   ·   " + words.t("route_%d" % line), Vector2(360, y+507), 29, Ink.RUST, 1000, 558)
		if time >= 0.48:
			var impact := smoothstep(0.48, REVEAL, time)
			_postmark(Vector2(555, y+422-51*(1-impact)), 46+16*(1-impact), true)
	else:
		Art.mascot(i, Vector2(360, y+387), 0.6, time)
	if first and time < REVEAL:
		i.zone("skip", Rect2(80, y+159, 560, 365))
		i.label(words.t("skip"), Vector2(600, y+212), 25, Ink.MUTED)
	for j in 2:
		var x := 230 + 260 * j
		i.label(words.t("moves" if j == 0 else "best"), Vector2(x, y+570), 26, Ink.MUTED)
		i.label(str(moves if j == 0 else profile.best.get(str(id), moves)), Vector2(x, y+620), 46, Ink.NAVY, 1000)
	i.line(Vector2(360, y+566), Vector2(360, y+636), Ink.SAND, 3)
	var key := "routes" if final else "next"
	i.button(key, Rect2(101, y+681, 518, 100), words.t(key), "grid" if final else "play", Ink.CORAL, Ink.WHITE)
	i.button("replay", Rect2(101, y+807, 518, 89), words.t("replay"), "restart")
	i.zone("home", Rect2(150, y+905, 420, 90))
	i.label(words.t("home"), Vector2(360, y+949), 28, Ink.MUTED, 850)
