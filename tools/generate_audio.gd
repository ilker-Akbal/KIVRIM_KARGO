extends SceneTree
## Original KIVRIM KARGO sound design. All tones and paper textures below are
## generated from arithmetic, with no sampled recordings or third-party assets.
## Source and generated sounds follow the project's license.
## Rebuild using Godot --headless --path . -s res://tools/generate_audio.gd
## Optional: pass -- <output.res> to write a separate comparison bank.

const RATE := 16000
const OUTPUT := "res://assets/postal_sounds.res"

# Start (seconds), frequency (Hz), duration (seconds), gain, pitch slide (Hz),
# paper texture. Mallets share a D-major palette. The short descending strokes
# give the wooden counter and rubber stamp some weight without a sharp click.
const CUES := {
	"tap": [[0.0, 440, 0.074, 0.21, -130, 0.22]],
	"select": [[0.0, 587.33, 0.092, 0.19, 0, 0], [0.036, 880, 0.135, 0.16, 0, 0]],
	"lift": [[0.0, 220, 0.097, 0.15, 185, 0.78]],
	"turn": [[0.0, 293.66, 0.145, 0.15, 220, 0.84], [0.055, 440, 0.106, 0.068, 170, 0.5]],
	"land": [[0.0, 213, 0.104, 0.24, -132, 0.16], [0.037, 348, 0.083, 0.088, -80, 0.48]],
	"invalid": [[0.0, 246.94, 0.096, 0.20, -61, 0.24], [0.081, 196, 0.138, 0.18, -38, 0.23]],
	"undo": [[0.0, 659.26, 0.117, 0.15, -70, 0.26], [0.063, 440, 0.145, 0.18, 0, 0.07]],
	"win": [
		[0.0, 440, 0.199, 0.17, 0, 0.06], [0.074, 587.33, 0.23, 0.20, 0, 0],
		[0.151, 739.99, 0.30, 0.15, 0, 0], [0.151, 293.66, 0.30, 0.093, 0, 0],
	],
	"stamp": [[0.0, 165, 0.127, 0.24, -92, 0.31], [0.022, 327, 0.071, 0.12, -170, 0.44]],
	"route": [
		[0.0, 587.33, 0.20, 0.16, 0, 0], [0.078, 739.99, 0.23, 0.17, 0, 0],
		[0.154, 880, 0.30, 0.16, 0, 0], [0.226, 1174.66, 0.346, 0.12, 0, 0],
		[0.226, 587.33, 0.34, 0.11, 0, 0],
	],
	"card": [[0.0, 520, 0.15, 0.16, 121, 0.91], [0.064, 880, 0.19, 0.14, 0, 0.08]],
	"upgrade": [
		[0.0, 195, 0.096, 0.22, -102, 0.31], [0.067, 293.66, 0.17, 0.19, 0, 0.08],
		[0.141, 440, 0.21, 0.19, 0, 0.06], [0.218, 587.33, 0.274, 0.17, 0, 0],
		[0.218, 880, 0.29, 0.10, 0, 0],
	],
}


func _initialize() -> void:
	var output := OUTPUT
	if not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
	var bank := Resource.new()
	var clips := {}
	for event in CUES:
		var clip := _synthesize(CUES[event])
		clip.resource_name = event
		clips[event] = clip
	bank.set_meta("clips", clips)
	var result := ResourceSaver.save(bank, output, ResourceSaver.FLAG_COMPRESS)
	if result != OK:
		printerr("Audio generation failed: ", error_string(result))
		quit(1)
		return
	print("Generated %d original cues in %s." % [clips.size(), output])
	quit()


static func _synthesize(notes: Array) -> AudioStreamWAV:
	var mix := PackedFloat32Array()
	var seed_value := 123456789
	for note in notes:
		var start := roundi(note[0] * RATE)
		var hz: float = note[1]
		var length := roundi(note[2] * RATE)
		var gain: float = note[3]
		var slide: float = note[4]
		var texture: float = note[5]
		var fast := 0.0
		var slow := 0.0
		mix.resize(maxi(mix.size(), start + length))
		for j in range(length):
			var t := float(j) / RATE
			var u := float(j) / (length - 1)
			var phase := TAU * t * (hz + 0.5 * slide * u)
			var overtone := 0.16 * sin(2.01 * phase) + 0.067 * sin(3.97 * phase)
			var tone := sin(phase) + exp(-7.0 * u) * overtone
			var mallet := minf(1.0, t / 0.004) * (1.0 - u) * exp(-3.6 * u)
			# A repeatable, band-limited rustle with its own smooth onset.
			seed_value = (1664525 * seed_value + 1013904223) & 0xffffffff
			var noise := seed_value / 2147483648.0 - 1.0
			fast += (noise - fast) * 0.56
			slow += (fast - slow) * 0.13
			var paper := (fast - slow) * sin(PI * u) * (1.0 - u)
			mix[start + j] += gain * (tone * mallet * (1 - texture) + paper * texture)
	var pcm := PackedByteArray()
	pcm.resize(mix.size() * 2)
	for j in range(mix.size()):
		pcm.encode_s16(j * 2, roundi(clampf(mix[j], -1.0, 1.0) * 32767.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	return clip
