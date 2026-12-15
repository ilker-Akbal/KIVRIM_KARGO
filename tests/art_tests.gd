extends SceneTree
## Godot --headless --path . -s res://tests/art_tests.gd
## Compare local vector geometry. This is not a pixel or GPU comparison.
const Ink = preload("res://scripts/ui/ink.gd")
const StationArt = preload("res://scripts/ui/station_art.gd")
const Postcards = preload("res://scripts/ui/postcards.gd")

# Forward the actual Ink primitives while collecting their geometry. The
# signature ignores color, draw order and duplicate shapes. Direct CanvasItem
# calls (background fills and arcs) still run, but do not enter the signature.
class GeometryInk:
	extends Ink
	var shapes: Dictionary = {}
	var bounds: Rect2

	func reset() -> void:
		shapes.clear()
		bounds = Rect2()

	func signature() -> String:
		var keys := shapes.keys()
		keys.sort()
		return "\n".join(keys).sha256_text()

	func box(r: Rect2, color: Color, radius: float, border := Color.TRANSPARENT, width := 0) -> void:
		shapes[var_to_str(["box", r, radius, width])] = true
		bounds = bounds.merge(r)
		super.box(r, color, radius, border, width)

	func disc(p: Vector2, r: float, col: Color) -> void:
		shapes[var_to_str(["disc", p, r])] = true
		bounds = bounds.merge(Rect2(p, Vector2.ZERO).grow(r))
		super.disc(p, r, col)

	func ring(p: Vector2, r: float, col: Color, w: float) -> void:
		shapes[var_to_str(["ring", p, r, w])] = true
		bounds = bounds.merge(Rect2(p, Vector2.ZERO).grow(r + w * 0.5))
		super.ring(p, r, col, w)

	func line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
		shapes[var_to_str(["line", a, b, w])] = true
		super.line(a, b, col, w) # Round caps call disc() at both endpoints.

	func path(points: Array, col: Color, w: float) -> void:
		shapes[var_to_str(["path", points, w])] = true
		super.path(points, col, w)

	func poly(points: Array, col: Color) -> void:
		shapes[var_to_str(["poly", points])] = true
		for p in points:
			bounds = bounds.expand(p)
		super.poly(points, col)


var checks := 0
var failures := 0
var station_signatures := {}
var card_signatures := {}
var ink: GeometryInk
var stations: StationArt
var cards: Postcards


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var canvas := Control.new()
	root.add_child(canvas)
	ink = GeometryInk.new(canvas)
	stations = StationArt.new(ink)
	cards = Postcards.new(ink)
	canvas.draw.connect(_test_drawings, CONNECT_ONE_SHOT)
	canvas.queue_redraw()
	await process_frame
	await process_frame
	_check(station_signatures.size() == 30, "6 silhouettes + 6 × 4 station designs")
	_check(card_signatures.size() == 24, "12 locked + 12 unlocked postcards")
	canvas.free()
	print("Art: %d checks, %d failed. %d station and %d postcard signatures." %
		[checks, failures, station_signatures.size(), card_signatures.size()])
	quit(0 if failures == 0 else 1)


func _test_drawings() -> void:
	for id in range(1, 7):
		var silhouette := _station(id, 0, true)
		_check(not station_signatures.has(silhouette), "unique locked building %d" % id)
		station_signatures[silhouette] = true
		_check(silhouette == _station(id, 3, true), "locked station hides upgrades")
		var previous := silhouette
		for stage in range(4):
			var label := "station %d stage %d" % [id, stage]
			var sig := _station(id, stage, false)
			_check(not station_signatures.has(sig), label + " unique geometry")
			station_signatures[sig] = true
			_check(sig == _station(id, stage, false, 1.0, 0.45), label + " thumbnail matches")
			if stage > 0:
				_check(_station(id, stage, false, 0.0) == previous, label + " starts at prior stage")
				_check(_station(id, stage, false, 0.5) == sig, label + " new elements appear")
			previous = sig
	for id in range(1, 13):
		for locked in [true, false]:
			var label := "postcard %d locked=%s" % [id, locked]
			var sig := _card(id, locked, 1.0)
			_check(not card_signatures.has(sig), label + " unique geometry")
			card_signatures[sig] = true
			_check(sig == _card(id, locked, 0.45), label + " thumbnail matches")


func _station(id: int, stage: int, locked: bool, progress := 1.0, scale := 1.0) -> String:
	ink.reset()
	stations.draw(id, stage, Vector2.ZERO, scale, locked, progress)
	_check(ink.bounds == Rect2(0, 0, 560, 300), "station %d stage %d bounds %s" % [id, stage, ink.bounds])
	return ink.signature()


func _card(id: int, locked: bool, scale: float) -> String:
	ink.reset()
	cards.draw(id, Vector2.ZERO, scale, locked)
	_check(ink.bounds == Rect2(0, 0, 480, 240), "postcard %d bounds %s" % [id, ink.bounds])
	return ink.signature()


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)
