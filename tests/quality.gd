extends RefCounted
## Offline design analysis over Solver.solve(..., true). Graph edges are legal
## turns, terminal nodes have no successors, and distances include all goals.
const Rules = preload("res://scripts/core/rules.gd")

var rows := PackedStringArray()
var choice_count := 0
var first_count := 0
var independent_count := 0
var order_count := 0
var legacy_choices := 0
var directed := 0
var directed_shorter := 0
var normal_shapes := 0
var directed_changes := 0
var risk_ok := true
var temptations := PackedStringArray()
var unavoidable := PackedStringArray()
var example := ""
var risks := PackedStringArray()
var layouts := {}
var chains := {}
var frames := {}
var graphs := {}
var openings := {}
var optimal := {}


static func _step(move: Vector2i) -> String:
	return "%d%s" % [move.x + 1, "↻" if move.y > 0 else "↺"]


static func _group(groups: Dictionary, key: String, id: int) -> void:
	if not groups.has(key):
		groups[key] = PackedStringArray()
	groups[key].append("%02d" % id)


## The ordered bends alone ignore translation, grid size, goals, obstacles,
## rotation and reflection. A legal chain cannot reverse onto the previous tile.
static func _chain_key(cells: Array) -> String:
	var direct := ""
	var reflected := ""
	for j in range(1, cells.size() - 1):
		var a: Vector2i = cells[j] - cells[j - 1]
		var b: Vector2i = cells[j + 1] - cells[j]
		var bend := a.x * b.y - a.y * b.x
		direct += str(1 + bend)
		reflected += str(1 - bend)
	return _canonical(direct, reflected)


func unique_new_chains() -> bool:
	for group in chains.values():
		if group.size() > 1 and int(group[-1]) > 16:
			return false
	return true


static func _pairs(groups: Dictionary) -> String:
	var matches := PackedStringArray()
	for group in groups.values():
		if group.size() > 1:
			matches.append("/".join(group))
	return ", ".join(matches) if not matches.is_empty() else "eşleşme yok"


## Canonical numbering by labelled BFS. A reflection reverses every turn.
## Compare all legal transitions, even when blocked cells differ visually.
static func _graph_key(graph: Array, sign: int) -> String:
	var order := [0]
	var ids := {0: 0}
	var parts := PackedStringArray()
	var head := 0
	while head < order.size():
		var node: Dictionary = graph[order[head]]
		head += 1
		var edges := PackedStringArray()
		for j in range(node.cells.size() - 1):
			for d in [-1, 1]:
				var move := Vector2i(j, d)
				var child: int = node.next.get(Vector2i(j, d * sign), -1)
				if child < 0:
					continue
				if not ids.has(child):
					ids[child] = order.size()
					order.append(child)
				edges.append(_step(move) + str(ids[child]))
		parts.append(",".join(edges) if node.distance else "*")
	return ";".join(parts).sha256_text()


## Hash optimal continuations bottom-up. This compares the set of action
## sequences even if different intermediate placements merge at different times.
static func _paths_key(graph: Array, sign: int) -> String:
	var keys := {}
	for index in range(graph.size() - 1, -1, -1):
		var node: Dictionary = graph[index]
		if node.path.size() + node.distance != graph[0].distance:
			continue
		var words := PackedStringArray()
		for move in node.next:
			var child: int = node.next[move]
			if graph[child].distance == node.distance - 1:
				words.append(_step(Vector2i(move.x, sign * move.y)) + keys[child])
		words.sort()
		keys[index] = ",".join(words).sha256_text()
	return keys[0]


static func _opening(graph: Array, sign: int) -> String:
	var moves := PackedStringArray()
	for move in graph[0].next:
		var total: int = 1 + graph[graph[0].next[move]].distance
		moves.append("%s→%d" % [_step(Vector2i(move.x, sign * move.y)), total])
	moves.sort()
	return ", ".join(moves)


static func _canonical(a: String, b: String) -> String:
	return a if a < b else b


## Is a best continuation from this alternative possible without revisiting
## any previous position on the sample path? Only follow decreasing distance.
static func _independent(graph: Array, index: int, prefix: Dictionary) -> bool:
	var seen := prefix.duplicate()
	var stack := [index]
	while not stack.is_empty():
		var current: int = stack.pop_back()
		if seen.has(current):
			continue
		seen[current] = true
		var node: Dictionary = graph[current]
		if node.distance == 0:
			return true
		for child in node.next.values():
			if graph[child].distance == node.distance - 1:
				stack.append(child)
	return false


## Reach a goal along a shortest path that never turns one joint twice in a row.
## A state reached with another previous joint can permit different continuations.
static func _without_repeats(graph: Array) -> bool:
	var stack := [Vector2i(0, -1)]
	var seen := {}
	while not stack.is_empty():
		var key: Vector2i = stack.pop_back()
		if seen.has(key):
			continue
		seen[key] = true
		var node: Dictionary = graph[key.x]
		if node.distance == 0:
			return true
		for move in node.next:
			var child: int = node.next[move]
			if key.y != move.x and graph[child].distance == node.distance - 1:
				stack.append(Vector2i(child, move.x))
	return false


## Compare fresh forward branches, excluding immediate reversal and all states
## already reachable at equal or lower depth. Record one concrete witness.
static func _decisions(graph: Array, path: Array) -> Dictionary:
	var choice := ""
	var order := ""
	var consecutive := 0
	var forced := 0
	var independent := false
	var first := false
	var index := 0
	var prefix := {}
	for k in path.size():
		var step: Vector2i = path[k]
		var node: Dictionary = graph[index]
		prefix[index] = true
		var options := 0
		for other in node.next:
			var child: int = node.next[other]
			if graph[child].path.size() != k + 1:
				continue
			options += 1
			var extra: int = 1 + graph[child].distance - node.distance
			if other.x == step.x or extra <= 0:
				continue
			first = first or k == 0
			var detour := _independent(graph, child, prefix)
			if choice.is_empty() or (detour and not independent):
				choice = "%d. adım %s yerine %s (+%d)" % [k + 1, _step(step), _step(other), extra]
				independent = detour
		if options == 1:
			forced += 1
		if k + 1 < path.size():
			var after: Vector2i = path[k + 1]
			if step.x == after.x:
				consecutive += 1
			elif not node.next.has(after) and order.is_empty():
				order = "%d. %s ⇒ %s" % [k + 1, _step(step), _step(after)]
		index = node.next[step]
	return {"choice": choice, "first": first, "independent": independent,
		"order": order, "repeats": consecutive, "forced": forced}


## Removing the entry requirement can only add earlier terminals. The minimum
## depth of any relaxed goal in the full graph is therefore the exact new cost.
static func _relaxed(level: Dictionary, graph: Array) -> Dictionary:
	var relaxed := level.duplicate()
	relaxed.entry = Vector2i.ZERO
	var cost: int = graph[0].distance
	var excluded := 0
	for node in graph:
		if node.distance != 0 and Rules.won(relaxed, node.cells):
			cost = mini(cost, node.path.size())
			excluded += 1
	return {"cost": cost, "excluded": excluded}


## Compare the visible "inside" counter immediately after each opening.
## Count a misleading choice only if it beats *every* optimal opening on this
## indicator yet incurs a strictly longer shortest route.
func _inside_test(level: Dictionary, graph: Array) -> void:
	var good := {"inside": -1}
	var bad := {"inside": -1}
	for move in graph[0].next:
		var child: Dictionary = graph[graph[0].next[move]]
		var count := 0
		for cell in child.cells:
			count += int(cell in level.target)
		var best: Dictionary = good if child.distance + 1 == graph[0].distance else bad
		if count > best.inside:
			best.inside = count
			best.move = move
			best.cost = child.distance + 1
	if bad.inside > good.inside:
		temptations.append("%02d" % level.id)
		if example.is_empty() or (level.id >= 25 and level.id <= 36):
			example = "%02d. bölümde %s ile %d paket içeride ve toplam %d hamle gerekiyor. " % [
				level.id, _step(bad.move), bad.inside, bad.cost]
			example += "%s ile %d paket içeride kalıyor ve çözüm %d hamle sürüyor." % [
				_step(good.move), good.inside, good.cost]


func record(level: Dictionary, result: Dictionary, layout: String, frame: String) -> void:
	var id: int = level.id
	var graph: Array = result.graph
	var initial := _opening(graph, 1)
	_group(chains, _chain_key(level.start), id)
	_group(layouts, layout, id)
	_group(frames, frame, id)
	_group(openings, _canonical(initial, _opening(graph, -1)), id)
	_group(graphs, _canonical(_graph_key(graph, 1), _graph_key(graph, -1)), id)
	_group(optimal, _canonical(_paths_key(graph, 1), _paths_key(graph, -1)), id)
	var d := _decisions(graph, result.path)
	if d.repeats and not _without_repeats(graph):
		unavoidable.append("%02d" % id)
	if id > 16:
		_inside_test(level, graph)
		choice_count += int(not d.choice.is_empty())
		first_count += int(d.first)
		independent_count += int(d.independent)
		order_count += int(not d.order.is_empty())
	elif not d.choice.is_empty():
		legacy_choices += 1
	var relaxed := "–"
	if level.entry != Vector2i.ZERO:
		directed += 1
		var changes := _relaxed(level, graph)
		relaxed = str(changes.cost)
		directed_shorter += int(changes.cost < graph[0].distance)
		directed_changes += int(changes.excluded > 0)
	elif id > 16 and result.silhouettes > 1:
		normal_shapes += 1
	rows.append("| %02d | %d | %s | %s | %s | %d / %d | %s |" % [
		id, graph[0].next.size(), initial, d.choice + (" ✓" if d.independent else "")
		if d.choice else "–", d.order if d.order else "–", d.forced, d.repeats, relaxed])
	if id in [6, 14, 16]:
		_risk(level, result, initial, d)


func _risk(level: Dictionary, result: Dictionary, initial: String, d: Dictionary) -> void:
	var graph: Array = result.graph
	match level.id:
		6:
			var move: Vector2i = result.path[0]
			var pivot: Vector2i = level.start[move.x]
			var start: Vector2i = level.start.back() - pivot
			var obstacle: Vector2i = level.blocked[0] - pivot
			# Equal radius and a strictly interior angle in the turn direction.
			var dot := start.x * obstacle.x + start.y * obstacle.y
			var cross := start.x * obstacle.y - start.y * obstacle.x
			var crosses := start.length_squared() == obstacle.length_squared() and dot > 0 and move.y * cross > 0
			var landing: Vector2i = graph[graph[0].next[move]].cells.back()
			risk_ok = risk_ok and crosses and landing not in level.blocked
			risks.append("**06 · Havadan geçiş.** En kısa yolun ilk dönüşü %s. " % _step(move)
				+ "Son paketin ızgaradaki dönüş yayı %s engelinin merkezinden geçer. " % level.blocked[0]
				+ "İniş %s hücresinde olduğundan hamle geçerli. " % landing
				+ "Oyuncunun kaldırma efektinden bu ayrımı çıkarıp çıkarmadığı sınanmalı.")
		14:
			var outside := []
			for child in graph[0].next.values():
				var count := 0
				for cell in graph[child].cells:
					count += int(cell not in level.target)
				outside.append(count)
			risk_ok = risk_ok and outside.min() > 0 and not Rules.delivery_ok(level, level.start)
			risks.append("**14 · Bir adım geri.** Başlangıçta altı paket çerçevede, yıldız boş. "
				+ "%d olası ilk hamlenin her biri en az %d paketi dışarı çıkarıyor. " % [
					outside.size(), outside.min()]
				+ "%s hamlesi %s için yer açar. " % [_step(result.path[0]), _step(result.path[1])]
				+ "İlk bakışta tamamlanmış görünen düzenden vazgeçmenin anlaşılabilirliği sınanmalı.")
		16:
			risks.append("**16 · Son teslimat.** İlk hamlelerin toplam maliyeti %s. " % initial
				+ "15. bölüm yedi hamlede altı yoldan çözülebiliyor. Burada en az %d hamle gerekiyor ve bu uzunlukta %d yol var. " % [
					result.path.size(), result.shortest_paths]
				+ "Örnek yolda %d adımda tek ileri seçenek kalıyor. " % d.forced
				+ "Çıkmaz yok. Ucu ters yönde çevirmenin bedelinin öngörülebilirliği oyuncuyla sınanmalı.")


func report() -> String:
	return """## Kararlar ve karşıt hamleler

| Örnek çözümlerde sınanan karar | Bölüm sayısı |
|---|---:|
| Farklı bir eklemdeki geçerli hamle çözümü uzatıyor | %d / 38 |
| Aynı fark ilk hamlede de var | %d / 38 |
| Uzun yola girdikten sonra önceki konumlara dönmeden o seçimin en kısa devamı oynanabiliyor | %d / 38 |
| Bir eklemi çevirmek başka bir eklemdeki sonraki hamleye yer açıyor | %d / 38 |

%d yeni bölümde bir ilk hamle, en kısa yolların tüm başlangıçlarından daha çok
paketi çerçeveye yerleştirdiği hâlde çözümü uzatıyor. %s
Bu durum %s numaralı bölümlerde görülüyor.

İlk sürümde farklı eklem seçimleri %d bölümde çözüm uzunluğunu değiştiriyordu.
Yön oku kullanılmayan %d yeni bulmacada birden çok son şekil mümkün.
Tek yeni kural olan yönlü teslimat %d bölümde kullanılıyor. Son bağlantı
koşulu %d bölümde yıldızdaki en az bir yerleşimi eliyor. Yıldız korunup
ok kaldırılınca %d bölüm daha az hamleyle çözülebiliyor.

Her kazanma durumundan ters yönde yapılan BFS, **geçerli** hamlelerden sonra
kalan kesin uzaklığı verir. İlk hamle sütununda dönüşün yanındaki sayı o seçimle
başlayan en kısa **toplam** hamle sayısıdır. Örnek yoldaki karşılaştırma aynı
başlangıç adımlarından sonra yapılır. ✓ işareti, daha pahalı seçimden sonra
önceki durumlardan geçmeyen bir en kısa devam yolu bulunduğunu gösterir.

İleri seçenekte yeni duruma başlangıçtan ulaşmak için gereken en az hamle
sayısı bir artar. Böylece önceki hamleyi tersine çevirmek elenir.
**Tek / tekrar**, örnek çözümde yalnız bir ileri seçenek kalan adım sayısını
ve aynı eklemin art arda kullanıldığı geçiş sayısını verir. ⇒ işareti, sağdaki
hamlenin soldaki uygulanmadan hemen önce geçersiz olduğunu gösterir.
Son sütun ok kaldırılıp yıldız korunduğunda gereken en az hamle sayısıdır.
Çizgi, ilgili gözlemin bulunmadığını veya o bölümde ok olmadığını gösterir.

| No | Seçenek | İlk hamle → toplam | Başka eklem seçilirse | Açılan hamle | Tek / tekrar | Oksuz |
|---|---:|---|---|---|---:|---:|
%s

## Benzerlik ve tekrar

Her karşılaştırma ayna simetrisini hesaba katar. Geometri karşılaştırması dört
dönüşü de içerir. Renkler, metinler ve bölüm numaraları karşılaştırmaya girmez.

- Alan ve hedefler yok sayıldığında bile başlangıç zincirinin kıvrımları aynı olanlar · %s.
- Başlangıç zinciri, çalışma alanı ve hedef çerçevesi aynı olanlar · %s.
- Engel hücreleri de aynı olanlar · %s.
- İlk seçimler ve en kısa toplam maliyetler aynı olanlar · %s.
- Tüm en kısa eklem ve yön dizileri aynı olanlar · %s.
- Başlangıçtan erişilen tüm yasal geçişler ve kazanan durumlar aynı olanlar · %s.

Her eklemin numarası korunur, yansımada sağ ve sol birlikte değiştirilir.
Son iki kontrol için en kısa hamle dizilerinin ve tüm geçişlerin sabit BFS
sırasındaki SHA-256 özetleri karşılaştırılır. 02 ve 03'te en kısa yollar
aynalandığında eşleşir. Buna rağmen 02'de 10, 03'te 27 duruma erişilir.
Üçüncü bölümde zincir bir paket daha uzundur.

Örnekler en kısa yol olduğundan hiçbirinde aynı duruma dönüş ya da çıkarılabilir
bir hamle dizisi yoktur. %s numaralı bölümlerde aynı eklemi art arda
çevirmeden en kısa uzunluğa ulaşmak mümkün değildir. Bu kontrol, en kısa
yollar üzerinde bir önceki eklemin tekrar seçilmesi yasaklanarak yapıldı.

## İlk sürümden izlenen üç risk

%s""" % [choice_count, first_count, independent_count, order_count, temptations.size(), example,
		", ".join(temptations), legacy_choices,
		normal_shapes, directed, directed_changes, directed_shorter, "\n".join(rows),
		_pairs(chains), _pairs(frames), _pairs(layouts), _pairs(openings), _pairs(optimal), _pairs(graphs),
		", ".join(unavoidable), "\n\n".join(risks)]
