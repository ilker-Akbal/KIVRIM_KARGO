extends SceneTree
## Godot --headless --path . -s res://tests/core_tests.gd

const Game = preload("res://scripts/core/game.gd")
const Geometry = preload("res://scripts/core/geometry.gd")
const Rules = preload("res://scripts/core/rules.gd")
const Levels = preload("res://scripts/core/levels.gd")
const Solver = preload("res://scripts/core/solver.gd")
const REPORT := "res://docs/COZUM_RAPORU.md"

var _checks := 0
var _failures := 0
var _verified := 0
var _states := 0
var _turns := 0
var _previews := 0


func _initialize() -> void:
	_test_geometry()
	_test_game()
	_test_data()
	_test_search()
	if "--unit" not in OS.get_cmdline_user_args():
		_test_campaign()
	print("Core: %d checks, %d failures. Replays: %d/%d, %d moves, %d states, %d previews." % [
		_checks, _failures, _verified, Levels.COUNT, _turns, _states, _previews
	])
	quit(0 if _failures == 0 else 1)


func _check(ok: bool, label: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		printerr("FAIL: " + label)


func _fixture() -> Dictionary:
	return {
		"size": Vector2i(5, 5),
		"start": [Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3)],
		"target": [Vector2i(2, 2), Vector2i(2, 1), Vector2i(2, 0), Vector2i(3, 0)],
		"socket": Rules.NO_SOCKET, "blocked": [], "limits": {}
	}


func _test_geometry() -> void:
	var level := _fixture()
	var cells: Array = level.start.duplicate()
	var right := Rules.preview(level, cells, 0, 1)
	_check(right.valid and right.cells == [
		Vector2i(2, 2), Vector2i(2, 3), Vector2i(1, 3), Vector2i(1, 4)
	], "clockwise tail coordinates")
	var left := Rules.preview(level, cells, 1, -1)
	_check(left.valid and left.cells == [
		Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 1)
	], "counterclockwise suffix and fixed prefix")
	_check(Geometry.connected(left.cells) and Geometry.connected(right.cells), "connected")
	_check(cells == level.start, "pure preview")
	_check(Rules.preview(level, right.cells, 0, -1).cells == cells, "inverse")
	_check(Rules.preview(level, cells, 1, 1).bad == [Vector2i(2, 2)], "overlap cell")
	_check(Rules.preview(level, cells, 1, 1).reason == "overlap", "overlap")
	_check(Rules.preview(level, cells, -1, 1).reason == "joint", "negative joint")
	_check(Rules.preview(level, cells, 3, 1).reason == "joint", "nonexistent joint")
	_check(Rules.preview(level, cells, 0, 0).reason == "direction", "invalid turn")
	var broken := cells.duplicate()
	broken[2] = Vector2i(4, 1)
	_check(Rules.preview(level, broken, 0, 1).reason == "chain", "disconnected")
	level.size = Vector2i(5, 4)
	var outside := Rules.preview(level, cells, 0, 1)
	_check(outside.reason == "bounds" and outside.bad == [Vector2i(1, 4)], "bounds")
	level.size = Vector2i(5, 5)
	level.blocked = [Vector2i(1, 3), Vector2i(1, 4)]
	var blocked := Rules.preview(level, cells, 0, 1)
	_check(blocked.reason == "blocked" and blocked.bad == level.blocked, "blocked cells")
	level.blocked = [Vector2i(3, 4)]
	_check(Rules.preview(level, cells, 0, 1).valid, "lift clears swept obstacle")
	level.limits = {"0": -1, "1": 1}
	_check(Rules.preview(level, cells, 0, 1).reason == "direction", "left only")
	_check(Rules.preview(level, cells, 1, -1).reason == "direction", "right only")
	_check(Rules.preview(level, cells, 0, -1).valid, "allowed direction")


func _test_game() -> void:
	var level := _fixture()
	var game := Game.new(level)
	_check(not game.won and not game.undo(), "fresh game")
	_check(game.turn(0, 1) and game.moves == 1, "turn")
	var after := game.cells.duplicate()
	_check(not game.turn(1, 1), "reject overlapping suffix")
	_check(game.cells == after and game.moves == 1 and not game.won, "atomic rejection")
	_check(game.turn(0, -1) and game.turn(1, -1) and game.moves == 3, "three turns")
	_check(game.undo() and game.cells == level.start and game.moves == 2, "undo")
	_check(game.undo() and game.cells == after and game.moves == 1, "undo twice")
	_check(game.undo() and not game.undo() and game.moves == 0, "history boundary")
	game.turn(0, 1)
	game.restart()
	_check(game.cells == level.start and not game.won and not game.undo(), "restart")
	_check(not Rules.won(level, level.start), "outside frame")
	level.target = level.start.duplicate()
	level.target.append(Vector2i(4, 4))
	_check(Rules.won(level, level.start), "spare target cells")
	level.socket = Vector2i(4, 4)
	_check(not Rules.won(level, level.start), "missing socket")
	level.socket = level.start[1]
	_check(not Rules.won(level, level.start), "wrong parcel on socket")
	level.socket = level.start.back()
	_check(Rules.won(level, level.start), "last on socket")


func _test_data() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/01.json"))
	raw.limits = {"0": -1.0, "1": 1.0}
	var decoded := Levels.decode(raw, 1)
	_check(not decoded.is_empty() and decoded.limits == {"0": -1, "1": 1}, "JSON limits")
	raw.limits = {"-1": 1}
	_check(Levels.decode(raw, 1).is_empty(), "reject unknown limit index")
	raw.limits = {}
	raw.blocked = [raw.start[0]]
	_check(Levels.decode(raw, 1).is_empty(), "reject starting on obstacle")
	raw.blocked = []
	raw.start[1][0] = 1.5
	_check(Levels.decode(raw, 1).is_empty(), "reject fractional coordinates")
	var a := _fixture()
	a.limits = {"0": 1}
	a.socket = Vector2i(3, 0)
	a.blocked = [Vector2i(0, 1)]
	var b := _fixture()
	b.start = [Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 3), Vector2i(0, 3)]
	b.target = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2)]
	b.blocked = [Vector2i(4, 1)]
	b.socket = Vector2i(1, 0)
	b.limits = {"0": -1}
	_check(_layout_key(a) == _layout_key(b), "detect mirrored board")
	b.limits = {"0": 1}
	_check(_layout_key(a) != _layout_key(b), "distinguish directional constraints")


func _test_search() -> void:
	var level := Levels.load_level(1)
	_check(not level.is_empty(), "load first level")
	if level.is_empty():
		return
	var limit := Solver.solve(level, 1)
	_check(limit.status == "limit" and not limit.complete, "budget is inconclusive")
	var found := Solver.solve(level)
	_check(found.status == "solved" and found.complete and found.verified and found.path.size() == 1, "BFS")
	_check(not Solver.replay(level, [Vector2i(0, -1)]), "reject invalid route")
	_check(not Solver.replay(level, [Vector2i(0, 1)]), "reject unfinished route")
	_check(found.explored <= 12 and found.dead_ends == 0, "deduplicate and reverse search")
	level.limits = {"0": -1, "1": -1}
	level.blocked = [Vector2i(2, 0)]
	var impossible := Solver.solve(level)
	_check(impossible.status == "unsolvable" and impossible.complete, "exhaustion")
	_check(impossible.explored == 1 and impossible.dead_ends == 1, "blocked start")

	# A free two-link chain has 4 first directions and 3 second directions.
	# Turning it back on itself takes two quarter-turns either way.
	var free := _fixture()
	free.start = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)]
	free.target = [Vector2i(2, 2), Vector2i(1, 2), Vector2i(0, 2)]
	var reversal := Solver.solve(free)
	_check(reversal.explored == 12 and reversal.dead_ends == 0, "all 4 × 3 states")
	_check(reversal.path.size() == 2 and reversal.shortest_paths == 2, "two optimal paths")
	_check(reversal.shortest_finals == 1 and reversal.finals == 1, "one final placement")


func _test_campaign() -> void:
	var rows := PackedStringArray()
	var layouts := {}
	for id in range(1, Levels.COUNT + 1):
		var before := _failures
		var level := Levels.load_level(id)
		var name := "%02d" % id
		_check(not level.is_empty(), name + " definition")
		if level.is_empty():
			continue
		var signature := _layout_key(level)
		_check(not layouts.has(signature), name + " distinct including mirror and rotation")
		layouts[signature] = true
		var game := Game.new(level)
		_check(not game.won, name + " starts unsolved")
		var result := Solver.solve(level)
		_check(result.status == "solved" and result.complete and result.verified, name + " complete BFS")
		if result.status != "solved":
			continue
		var seen := {}
		_walk(game, seen)
		_check(result.explored == seen.size(), name + " DFS/BFS state count")
		_check(game.moves == 0 and game.cells == level.start, name + " DFS rewind")
		_check(result.dead_ends == 0, name + " no irreversible traps")
		_replay(game, result.path)
		if before != _failures:
			continue
		_verified += 1
		_turns += result.path.size()
		_states += result.explored
		var row := "| %s · %s | %d | %d | %d | %d | %d | %d | %s |" % [
			name, level.title_tr, result.path.size(), result.explored,
			result.shortest_paths, result.shortest_finals, result.finals,
			result.silhouettes, _route_text(result.path)
		]
		print(row)
		rows.append(row)
	if _verified == Levels.COUNT and _failures == 0:
		_write_report(rows)


## Canonical board under the eight axis-aligned rotations and reflections.
## Reflection also reverses the meaning of a clockwise-only restriction.
func _layout_key(level: Dictionary) -> String:
	var images := PackedStringArray()
	for x in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		for sign in [-1, 1]:
			var y := Vector2i(-x.y, x.x) * int(sign)
			var corner: Vector2i = x * (level.size.x - 1) + y * (level.size.y - 1)
			var origin := Vector2i(-mini(corner.x, 0), -mini(corner.y, 0))
			var image := [corner.abs()]
			for key in ["start", "target", "blocked"]:
				var transformed := []
				for cell in level[key]:
					transformed.append(origin + x * cell.x + y * cell.y)
				if key != "start":
					transformed.sort()
				image.append(transformed)
			var socket: Vector2i = level.socket
			image.append(null if socket == Rules.NO_SOCKET else origin + x * socket.x + y * socket.y)
			for joint in range(level.start.size() - 1):
				image.append(sign * level.limits.get(str(joint), 0))
			images.append(str(image))
	images.sort()
	return images[0]


## Enumerate independently through Game, including invalid requests and undo.
## This catches divergences between the in-game API and the BFS transition graph.
func _walk(game: Game, seen: Dictionary) -> void:
	var original := game.cells.duplicate()
	seen[original] = true
	if game.won:
		return
	var moves := game.moves
	for joint in range(original.size() - 1):
		for dir in [-1, 1]:
			_previews += 1
			var preview := game.preview(joint, dir)
			_check(game.cells == original and game.moves == moves, "preview is read-only")
			var accepted := game.turn(joint, dir)
			_check(preview.valid == accepted, "prediction matches acceptance")
			if accepted:
				_check(game.moves == moves + 1 and game.cells == preview.cells, "destination")
				_check(game.cells[0] == game.level.start[0] and Geometry.connected(game.cells),
					"fixed anchor and Manhattan adjacency")
				if not seen.has(game.cells):
					_walk(game, seen)
				_check(game.undo(), "undo branch")
			else:
				_check(not preview.bad.is_empty() and not preview.reason.is_empty(), "explain")
			_check(game.moves == moves and game.cells == original and not game.won,
				"unchanged after rejection or undo")


func _replay(game: Game, path: Array) -> void:
	for move in path:
		_check(not game.won, "no early win")
		var preview := game.preview(move.x, move.y)
		_check(preview.valid and game.turn(move.x, move.y), "replay turn accepted")
		_check(game.cells == preview.cells, "replay matches preview")
	_check(game.moves == path.size() and game.won and Rules.won(game.level, game.cells),
		"real game confirms solution")
	_check(not game.turn(0, 1), "winning state is terminal")
	_check(game.undo() and not game.won, "undo winning move")
	game.restart()
	_check(game.cells == game.level.start and game.moves == 0 and not game.won,
		"restart after replay")


func _route_text(path: Array) -> String:
	var steps := PackedStringArray()
	for move in path:
		steps.append("%d%s" % [move.x + 1, "↻" if move.y == 1 else "↺"])
	return " ".join(steps)


func _write_report(rows: PackedStringArray) -> void:
	var file := FileAccess.open(REPORT, FileAccess.WRITE)
	_check(file != null, "open report")
	if file == null:
		return
	file.store_string("""# KIVRIM KARGO · v0.1.0 · Çözüm doğrulaması

Godot %s ile %d/%d bölüm doğrulandı. BFS toplam %d ayrı durum inceledi.
En kısa yollar gerçek oyun kodunda %d hamlede yeniden oynandı. Başlangıçtan
erişilen tüm durumlarda %d yön ve eklem seçiminin önizlemesi, hamle sonucu
ve geri alma davranışı denetlendi. Dönüş ve yansımalar hesaba katıldığında
aynı düzeni tekrarlayan bölüm bulunmadı.

| Bölüm | En az hamle | Durum | En kısa yol sayısı | En az hamlede son düzen | Tüm son düzenler | Şekil | Örnek çözüm |
|---|---:|---:|---:|---:|---:|---:|---|
%s

Örneklerin her biri en az hamlede kazanır. Eklemler sabit paketten başlayarak
oyunda ve bu tabloda 1'den, kodda 0'dan sayılır. ↻ sağa, ↺ sola 90° dönüşü gösterir.

Aynı son düzene farklı yollardan ulaşılabilir. Tabloda en az hamlede ulaşılan
düzen sayısı ile hamle sınırı olmadan ulaşılan toplam düzen sayısı ayrı verildi.
**Şekil** sütunu paket sırasını göz ardı ederek farklı dolu hücre kümelerini sayar.
Çözücü hedefe ulaştığı dalda yeni hamle aramaz. Kazanılan durumlardan geriye doğru
yapılan taramada geri alma ya da yeniden başlatma gerektiren çıkmaz bulunmadı.

Otomatik doğrulama çözülebilirliği gösterir. İnsanlar için zorluk dengesi,
ipuçları ve dokunmatik kullanım ayrıca oyun testinde değerlendirilmelidir.

Raporu yeniden üretmek için proje kökünde şu komutu çalıştırın.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tests/core_tests.gd
```
""" % [Engine.get_version_info().string, _verified, Levels.COUNT, _states, _turns,
		_previews, "\n".join(rows)])
	file.close()
