extends Node
## Short, offline mallet sounds. Each row is onset, Hz, duration, gain,
## and the change in Hz over the note. Chimes share a D-major palette.

const RATE := 22050
const CUES := {
	"tap": [[0.0, 440.0, 0.070, 0.29, -70.0]],
	"select": [[0.0, 587.33, 0.105, 0.28, 0.0], [0.038, 880.0, 0.12, 0.21, 0.0]],
	"turn": [[0.0, 293.66, 0.150, 0.31, 250.0], [0.092, 659.26, 0.125, 0.20, 0.0]],
	"invalid": [[0.0, 220.0, 0.095, 0.30, -70.0], [0.076, 174.61, 0.14, 0.28, -45.0]],
	"undo": [[0.0, 659.26, 0.110, 0.24, -50.0], [0.063, 440.0, 0.140, 0.26, 0.0]],
	"win": [
		[0.0, 440.0, 0.26, 0.24, 0.0], [0.079, 587.33, 0.29, 0.27, 0.0],
		[0.163, 739.99, 0.31, 0.24, 0.0], [0.252, 880.0, 0.45, 0.21, 0.0],
		[0.252, 1174.66, 0.53, 0.19, 0.0],
	],
}

var enabled := true:
	set(value):
		enabled = value
		if not enabled:
			for player in _players:
				player.stop()

var _players: Array[AudioStreamPlayer] = []
var _cursor := 0
var _clips := {}


func _ready() -> void:
	for index in range(3):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	for event in CUES:
		_clips[event] = _synthesize(CUES[event])


func play(event: String) -> void:
	if not enabled or not _clips.has(event):
		return
	var player := _players[_cursor]
	_cursor = (_cursor + 1) % _players.size()
	player.stream = _clips[event]
	player.play()


static func _synthesize(notes: Array) -> AudioStreamWAV:
	var mix := PackedFloat32Array()
	for note in notes:
		var start := int(note[0] * RATE)
		var hz: float = note[1]
		var length := int(note[2] * RATE)
		var gain: float = note[3]
		var slide: float = note[4]
		mix.resize(maxi(mix.size(), start + length))
		for i in range(length):
			var t := float(i) / RATE
			var u := float(i) / length
			var phase := TAU * t * (hz + 0.5 * slide * u)
			var attack := minf(t / 0.003, 1.0)
			var envelope := gain * attack * (1.0 - u) * exp(-3.8 * u)
			var overtone := 0.19 * sin(2.01 * phase) + 0.09 * sin(3.97 * phase)
			mix[start + i] += envelope * (sin(phase) + exp(-8.0 * u) * overtone)
	var pcm := PackedByteArray()
	pcm.resize(mix.size() * 2)
	for i in range(mix.size()):
		pcm.encode_s16(i * 2, roundi(clampf(mix[i], -1.0, 1.0) * 32767.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	return clip
