extends SceneTree
## Run with Godot --headless --path . -s res://tests/profile_tests.gd

const Profile := preload("res://scripts/services/profile.gd")
const Sound := preload("res://scripts/services/sound.gd")

var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var folder := ProjectSettings.globalize_path(
		"user://profile-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	)
	if DirAccess.make_dir_absolute(folder) != OK:
		push_error("Could not isolate the save tests")
		quit(1)
		return
	var path := folder.path_join("test.json")
	_check(_test_progress(path), "completed the progression test")
	_check(_test_recovery(path), "completed the recovery test")
	_check(_test_audio(), "completed the audio test")
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(path + suffix):
			_check(DirAccess.remove_absolute(path + suffix) == OK, "remove test file")
	_check(DirAccess.remove_absolute(folder) == OK, "remove test directory")
	# Let the audio server release stopped playback buffers before shutdown.
	await create_timer(1.1).timeout
	print("Profile & sound: %d checks, %d failed." % [checks, failures])
	quit(0 if failures == 0 else 1)


func _test_progress(path: String) -> bool:
	var profile := Profile.new(path)
	profile.load_data()
	_check(profile.unlocked == 1 and profile.completed.is_empty(), "fresh campaign")
	_check(profile.language == "tr" and profile.sound and profile.animations, "default settings")
	_check(not profile.complete(2, 1) and not profile.complete(1, 0), "reject invalid wins")
	profile.language = "en"
	profile.sound = false
	profile.animations = false
	_check(profile.complete(1, 4), "first win")
	var loaded := Profile.new(path)
	loaded.load_data()
	_check(loaded.unlocked == 2 and loaded.completed == [1], "next level unlocked")
	_check(loaded.language == "en" and not loaded.sound and not loaded.animations, "preferences")
	_check(loaded.complete(1, 8) and loaded.best["1"] == 4, "retain previous best")
	_check(loaded.complete(1, 3) and loaded.best["1"] == 3, "improve record")
	_check(loaded.unlocked == 2 and loaded.completed.size() == 1, "no duplicate wins")
	for id in range(2, 17):
		_check(loaded.complete(id, 2 * id), "complete %d" % id)
	profile.load_data()
	_check(profile.unlocked == 16 and profile.completed.size() == 16, "campaign cap")
	_check(profile.best["16"] == 32 and profile.best["1"] == 3, "records persist")
	_check(not profile.complete(17, 1), "no level 17")
	return true


func _test_recovery(path: String) -> bool:
	var profile := Profile.new(path)
	var good := FileAccess.get_file_as_string(path)
	_write(path + ".tmp", "{")
	profile.load_data()
	_check(profile.best.get("1") == 3, "ignore interrupted write")
	_write(path, "{")
	profile.load_data()
	_check(profile.unlocked == 16 and profile.language == "en", "fallback after truncation")
	_check(profile.save(), "repair after fallback")
	_check(FileAccess.get_file_as_string(path) == good, "mirror keeps latest win")
	var tampered: Dictionary = JSON.parse_string(good)
	tampered["language"] = "tr"
	_write(path, JSON.stringify(tampered))
	profile.load_data()
	_check(profile.language == "en", "detect valid JSON with bad checksum")
	_write(path + ".bak", "[]")
	for broken in [
		"null", "{}", "false", "9", "{", good.repeat(100),
		JSON.stringify(tampered), '{"version":"1"}',
		'{"version":1,"language":"tr","sound":1}',
	]:
		_write(path, broken)
		profile.load_data()
		_check(profile.unlocked == 1 and profile.best.is_empty() and profile.language == "tr",
			"restore defaults for invalid data")
	_check(profile.save(), "save after reset")
	var invalid := Profile.new(path.path_join("unwritable.json"))
	_check(not invalid.complete(1, 5) and invalid.unlocked == 2, "report failed disk write")
	return true


func _test_audio() -> bool:
	var sounds := Sound.new()
	root.add_child(sounds)
	_check(sounds._clips.size() == 6, "synthesized six cues")
	for event in ["tap", "select", "turn", "invalid", "undo", "win"]:
		var clip: AudioStreamWAV = sounds._clips[event]
		_check(clip.get_length() > 0.05 and clip.get_length() < 1.0, "cue duration " + event)
		var pcm := clip.data
		var peak := 0
		for offset in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(offset)))
		_check(peak > 1000 and peak < 32767, "non-silent, unclipped cue " + event)
		sounds.play(event)
	sounds.enabled = false
	sounds.play("win")
	for player in sounds._players:
		_check(not player.playing, "silent while disabled")
	sounds.free()
	return true


func _write(path: String, content: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)
	file.close()


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAILED: " + label)
