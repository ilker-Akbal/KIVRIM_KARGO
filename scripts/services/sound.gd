extends Node
## Original game sounds, synthesized by tools/generate_audio.gd. No samples,
## external dependencies or runtime synthesis. The bank uses the project license.

const BANK = preload("res://assets/postal_sounds.res")
const GAME_BUS := &"Kivrim"
const UI_BUS := &"Kivrim UI"
const EFFECTS_BUS := &"Kivrim Effects"
const UI_CUES := ["tap", "select", "invalid", "undo"]
const VOICES := 3
const REPEAT_MS := 50

var enabled := true:
	set(value):
		enabled = value
		_sync_mixer()

var _master := 100
var _effects := 100
var _players: Array[AudioStreamPlayer] = []
var _clips: Dictionary = BANK.get_meta("clips")
var _last_play := {}
var _cursor := 0


func _ready() -> void:
	# Own a mixer below Master. Device volume and unrelated buses stay intact.
	_ensure_bus(GAME_BUS, &"Master")
	_ensure_bus(UI_BUS, GAME_BUS)
	_ensure_bus(EFFECTS_BUS, GAME_BUS)
	for index in VOICES:
		var player := AudioStreamPlayer.new()
		player.max_polyphony = 1
		add_child(player)
		_players.append(player)
	_sync_mixer()


func set_volumes(master: int, effects: int) -> void:
	_master = clampi(master, 0, 100)
	_effects = clampi(effects, 0, 100)
	_sync_mixer()


func play(event: String) -> void:
	if not enabled or _master == 0 or _effects == 0 or _players.is_empty() or not _clips.has(event):
		return
	var now := Time.get_ticks_msec()
	if now - _last_play.get(event, -REPEAT_MS) < REPEAT_MS:
		return
	_last_play[event] = now
	var player := _players[_cursor]
	_cursor = (_cursor + 1) % VOICES
	player.bus = UI_BUS if event in UI_CUES else EFFECTS_BUS
	player.stream = _clips[event]
	player.play()


func _sync_mixer() -> void:
	if _players.is_empty():
		return
	_set_gain(GAME_BUS, _master if enabled else 0)
	_set_gain(UI_BUS, _effects)
	_set_gain(EFFECTS_BUS, _effects)
	if not enabled or _master == 0 or _effects == 0:
		_last_play.clear()
		for player in _players:
			player.stop()


static func _ensure_bus(bus: StringName, send: StringName) -> void:
	if AudioServer.get_bus_index(bus) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	AudioServer.set_bus_send(AudioServer.get_bus_index(bus), send)


static func _set_gain(bus: StringName, value: int) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.001, value * 0.01)))
	AudioServer.set_bus_mute(index, value == 0)
