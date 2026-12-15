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
	_check(_test_upgrade(path), "completed the v0.1.0 upgrade test")
	_check(_test_v2(path), "completed the v0.2.0 upgrade test")
	_check(_test_v3(path), "completed the v0.3.0 upgrade test")
	_check(_test_accessibility(path), "completed the preferences test")
	_check(_test_v4(path), "completed the v0.4.0 upgrade test")
	_check(_test_v5(path), "completed the v0.5.0 compatibility test")
	_check(_test_economy(path), "completed the 162-stamp campaign")
	_check(_test_meta_recovery(path), "completed the cosmetic recovery test")
	_check(_test_mixed_purchases(path), "completed the mixed purchases test")
	_check(_test_audio(), "completed the audio test")
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(path + suffix):
			_check(DirAccess.remove_absolute(path + suffix) == OK, "remove test file")
	_check(DirAccess.remove_absolute(folder) == OK, "remove test directory")
	# The audio thread uses wall time even when --fixed-fps advances the test
	# clock faster. Keep pumping frames until stopped buffers can be released.
	var deadline := Time.get_ticks_msec() + 1100
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(8)
		await process_frame
	print("Profile & sound: %d checks, %d failed." % [checks, failures])
	quit(0 if failures == 0 else 1)


func _test_progress(path: String) -> bool:
	var profile := Profile.new(path)
	profile.load_data()
	_check(profile.unlocked == 1 and profile.completed.is_empty(), "fresh campaign")
	_check(profile.earned == 0 and profile.spent == 0 and profile.balance == 0, "no free stamps")
	_check(profile.plates.is_empty() and not profile.buy_plate(13), "fresh profile has no plates")
	_check(not profile.upgrade(1, 1), "insufficient balance")
	_check(profile.language == "tr" and profile.sound and profile.animations, "default settings")
	_check(_default_preferences(profile), "clean install defaults")
	_check(not profile.complete(2, 1) and not profile.complete(1, 0), "reject invalid wins")
	profile.language = "en"
	profile.sound = false
	profile.animations = false
	_check(profile.complete(1, 4), "first win")
	_check(profile.earned == 1 and profile.balance == 1, "first win awards one stamp")
	var loaded := Profile.new(path)
	loaded.load_data()
	_check(loaded.unlocked == 2 and loaded.completed == [1], "next level unlocked")
	_check(loaded.language == "en" and not loaded.sound and not loaded.animations, "preferences")
	_check(loaded.complete(1, 8) and loaded.best["1"] == 4, "retain previous best")
	_check(loaded.complete(1, 3) and loaded.best["1"] == 3, "improve record")
	_check(loaded.unlocked == 2 and loaded.completed.size() == 1, "no duplicate wins")
	_check(loaded.balance == 1 and loaded.earned == 1, "replays never award stamps")
	for id in range(2, 55):
		_check(loaded.complete(id, 2 * id), "complete %d" % id)
		_check(loaded.unlocked == id + 1, "unlock after %d" % id)
	profile.load_data()
	_check(profile.unlocked == 55 and profile.completed.size() == 54, "second half opens")
	_check(profile.best["16"] == 32 and profile.best["1"] == 3, "records persist")
	_check(profile.best["54"] == 108 and profile.best.size() == 54, "all 54 records persist")
	_check(not profile.complete(56, 1), "cannot skip level 55")
	return true


func _test_recovery(path: String) -> bool:
	var profile := Profile.new(path)
	var good := FileAccess.get_file_as_string(path)
	_write(path + ".tmp", "{")
	profile.load_data()
	_check(profile.best.get("1") == 3, "ignore interrupted write")
	_write(path, "{")
	profile.load_data()
	_check(profile.unlocked == 55 and profile.language == "en", "fallback after truncation")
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


func _default_preferences(profile: Profile) -> bool:
	return profile.text_size == 0 and not profile.high_contrast \
		and profile.master_volume == 100 and profile.effects_volume == 100


func _test_upgrade(path: String) -> bool:
	# Generated by the original de6cc53 Profile.complete() using the 16 shortest
	# solutions. No current serializer is involved in producing the migration inputs.
	var partial := FileAccess.get_file_as_string("res://tests/fixtures/profile-v1-partial.json")
	var complete := FileAccess.get_file_as_string("res://tests/fixtures/profile-v1-complete.json")
	var original: Dictionary = JSON.parse_string(complete)
	var profile := Profile.new(path)
	_write(path, partial)
	_write(path + ".bak", partial)
	profile.load_data()
	_check(profile.unlocked == 16 and profile.completed == range(1, 16), "v1 level 16 pending")
	_check(profile.balance == 15 and profile.route_progress(2) == 6, "v1 partial backfill")
	_check(not profile.complete(17, 4), "v1 pending level cannot be skipped")
	_check(profile.language == "tr" and not profile.sound and profile.animations, "partial v1 settings")
	_check(profile.complete(16, 8) and profile.unlocked == 17, "unlock 17 by winning level 16")
	_check(profile.save(), "write upgraded save")
	var upgraded: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(upgraded.version == 5 and upgraded.unlocked == 17 and upgraded.plates.is_empty(),
		"direct v1 to v5 migration")
	_check(upgraded.best == original.best, "records retained when continuing a partial v1 game")

	_write(path, complete)
	_write(path + ".bak", complete)
	profile.load_data()
	_check(FileAccess.get_file_as_string(path) == complete, "reading v1 alone never rewrites it")
	_check(profile.unlocked == 17 and profile.completed == range(1, 17), "v1 winner gains level 17")
	_check(profile.balance == 16 and profile.card_unlocked(1) and not profile.card_unlocked(2),
		"v1 stamps and cards")
	_check(profile.language == "en" and not profile.sound and not profile.animations, "full v1 settings")
	for id in range(1, 17):
		_check(profile.best.get(str(id)) == original.best[str(id)], "v1 score %d" % id)
	_check(profile.complete(16, 12) and profile.best["16"] == 8, "replay never erases old record")
	_check(profile.complete(17, 9), "continue campaign on level 17")
	var reloaded := Profile.new(path)
	reloaded.load_data()
	_check(reloaded.unlocked == 18 and reloaded.completed == range(1, 18), "continued save reload")
	_check(reloaded.best["17"] == 9 and reloaded.best["16"] == 8, "old and new records coexist")
	_check(reloaded.language == "en" and not reloaded.animations and not reloaded.sound,
		"old settings after v5 save")
	_check(_default_preferences(reloaded), "v1 gets default volume and accessibility")
	_check(reloaded.balance == 17 and reloaded.earned == 17, "no repeat v1 reward")

	# Recovery validates the legacy checksum before changing the unlocked cap.
	_write(path, complete.replace('"en"', '"tr"'))
	_write(path + ".bak", partial)
	profile.load_data()
	_check(profile.unlocked == 16 and profile.animations, "tampered v1 primary rejected")
	_write(path, "{")
	_write(path + ".bak", complete)
	profile.load_data()
	_check(profile.unlocked == 17 and profile.best.get("16") == 8, "migrate from v1 backup")
	_check(profile.save(), "repair primary with recovered data")
	_check(FileAccess.get_file_as_string(path) == FileAccess.get_file_as_string(path + ".bak"),
		"backup updated after migration")
	return true


func _test_v2(path: String) -> bool:
	# The v0.2.0 Windows PCK produced these files from its own solver and profile.
	var partial := FileAccess.get_file_as_string("res://tests/fixtures/profile-v2-partial.json")
	var complete := FileAccess.get_file_as_string("res://tests/fixtures/profile-v2-complete.json")
	var old: Dictionary = JSON.parse_string(complete)
	var profile := Profile.new(path)
	_write(path, partial)
	_write(path + ".bak", partial)
	profile.load_data()
	_check(profile.earned == 53 and profile.unlocked == 54, "v2 pending final")
	_check(profile.language == "en" and profile.sound and not profile.animations, "v2 partial settings")
	_check(profile.route_progress(6) == 8 and not profile.station_unlocked(3), "v2 unfinished route")
	_check(not profile.complete(55, 9), "no premature access to 55")
	_write(path, complete)
	_write(path + ".bak", complete)
	profile.load_data()
	_check(profile.unlocked == 55 and profile.completed == range(1, 55), "v2 winner gets 55")
	_check(profile.earned == 54 and profile.balance == 54 and profile.spent == 0, "54 old wins credited")
	_check(profile.language == "tr" and not profile.sound and profile.animations, "v2 settings")
	_check(FileAccess.get_file_as_string(path) == complete, "reading v2 does not overwrite it")
	for route in range(1, 13):
		_check(profile.card_unlocked(route) == (route <= 6), "legacy card %d" % route)
		_check(profile.route_unlocked(route) == (route <= 7), "legacy route %d" % route)
	for station in range(1, 7):
		_check(profile.station_unlocked(station) == (station <= 3), "legacy station %d" % station)
	_check(profile.complete(54, 100) and profile.earned == 54, "v2 replay awards nothing")
	_check(profile.save(), "persist v2 migration")
	var migrated: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(migrated.version == 5 and migrated.best == old.best and migrated.plates.is_empty(),
		"all v2 records migrated")
	_check(migrated.stages.size() == 6 and migrated.stages.all(func(value): return value == 0),
		"v2 has no purchases")
	_check(profile.upgrade(3, 1) and profile.balance == 51, "legacy stamps spendable out of order")
	profile.load_data()
	_check(profile.earned == 54 and profile.spent == 3 and profile.balance == 51, "no migration rerun")
	_check(_default_preferences(profile) and not profile.sound, "v2 muted preference retained")
	_check(profile.complete(55, 11) and profile.balance == 52, "post-migration new win")
	_write(path, complete.replace('"tr"', '"en"'))
	_write(path + ".bak", partial)
	profile.load_data()
	_check(profile.earned == 53 and profile.animations == false, "reject bad v2 checksum")
	_write(path, "{")
	_write(path + ".bak", complete)
	profile.load_data()
	_check(profile.earned == 54 and profile.balance == 54, "migrate from v2 backup")
	return true


func _test_v3(path: String) -> bool:
	# Captured from the 9cf73c0 Windows PCK using that version's solver and
	# upgrade() implementation. Each snapshot has different purchases.
	for count in [54, 63, 108]:
		var source := FileAccess.get_file_as_string("res://tests/fixtures/profile-v3-%03d.json" % count)
		var old: Dictionary = JSON.parse_string(source)
		var expected: Array[int] = []
		expected.assign(old.stages)
		var spent: int = {54: 12, 63: 30, 108: 69}[count]
		_write(path, source)
		_write(path + ".bak", source)
		var profile := Profile.new(path)
		profile.load_data()
		_check(FileAccess.get_file_as_string(path) == source, "v3 load is non-destructive")
		_check(profile.completed == range(1, count + 1) and profile.unlocked == count + 1,
			"v3 campaign progress")
		_check(profile.stages == expected and profile.earned == count and profile.spent == spent
			and profile.balance == count - spent, "v3 purchases and balance")
		_check(_default_preferences(profile), "v3 new preference defaults")
		_check(profile.language == old.language and profile.animations == old.animations
			and profile.sound == old.sound, "v3 existing preferences")
		for route in range(1, 13):
			_check(profile.card_unlocked(route) == (route * 9 <= count)
				and profile.route_unlocked(route) == ((route - 1) * 9 <= count), "v3 cards and routes")
		_check(not profile.upgrade(1, expected[0]), "v3 duplicate purchase rejected")
		_check(profile.complete(count, 123) and profile.balance == count - spent, "no repeat payout")
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		_check(data.version == 5 and data.stages == old.stages and data.best == old.best and data.plates.is_empty(),
			"v3 records and stages serialized identically")
		profile.load_data()
		_check(profile.balance == count - spent and profile.stages == expected, "v5 reload after v3")
		_write(path, source.replace('"version": 3', '"version": 4'))
		_write(path + ".bak", source)
		profile.load_data()
		_check(profile.spent == spent and profile.stages == expected, "v3 backup migration")
	return true


func _test_accessibility(path: String) -> bool:
	var profile := Profile.new(path)
	profile.load_data()
	for size in range(3):
		profile.text_size = size
		profile.high_contrast = size > 0
		profile.animations = size == 0
		profile.sound = size != 0
		profile.master_volume = [100, 0, 62][size]
		profile.effects_volume = [0, 100, 37][size]
		_check(profile.save(), "save text size %d and volumes" % size)
		var loaded := Profile.new(path)
		loaded.load_data()
		_check(loaded.text_size == size and loaded.high_contrast == profile.high_contrast
			and loaded.animations == profile.animations, "read accessibility preferences")
		_check(loaded.master_volume == profile.master_volume and loaded.effects_volume == profile.effects_volume
			and loaded.sound == profile.sound, "mute and volume saved independently")
		_check(loaded.earned == 108 and loaded.spent == 69 and loaded.best.size() == 108,
			"preference changes preserve campaign")
	var good := FileAccess.get_file_as_string(path)
	var data: Dictionary = JSON.parse_string(good)
	for field in ["master_volume", "effects_volume", "text_size", "high_contrast"]:
		var invalid := [null, "0", -1, 0.5, 101] if field != "high_contrast" else [null, 0, 1, "true"]
		if field == "text_size":
			invalid.append(3)
		for value in invalid:
			var bad := data.duplicate()
			bad[field] = value
			_check(Profile._normalize(bad).is_empty(), "reject invalid " + field)
	profile.master_volume = 101
	_check(not profile.save() and FileAccess.get_file_as_string(path) == good,
		"invalid preference cannot overwrite prior save")
	data.text_size = 0
	_write(path, JSON.stringify(data))
	profile.load_data()
	_check(profile.text_size == 2 and profile.high_contrast and profile.master_volume == 62
		and profile.effects_volume == 37 and profile.balance == 39, "v5 preferences covered by checksum")
	return true


func _test_v4(path: String) -> bool:
	# The b9c0c2e Windows PCK replayed the known solutions, completed the
	# levels and bought station upgrades. Both 107 and 108 stored unlocked=108.
	for count in [54, 107, 108]:
		var source := FileAccess.get_file_as_string("res://tests/fixtures/profile-v4-%03d.json" % count)
		var old: Dictionary = JSON.parse_string(source)
		var spent: int = {54: 12, 107: 57, 108: 60}[count]
		_write(path, source)
		_write(path + ".bak", source)
		var profile := Profile.new(path)
		profile.load_data()
		_check(FileAccess.get_file_as_string(path) == source, "v4 read leaves source unchanged")
		_check(profile.earned == count and profile.unlocked == count + 1, "v4 next level after %d" % count)
		_check(profile.last_route == ceili(count / 9.0), "recent route defaults to last delivered route on migration")
		_check(profile.spent == spent and profile.balance == count - spent, "v4 station costs")
		_check(profile.plates.is_empty() and not profile.buy_plate(13), "v4 stamps cannot bypass route 13")
		_check(profile.card_unlocked(12) == (count == 108) and profile.route_unlocked(13) == (count == 108)
			and not profile.card_unlocked(13), "route 13 opens precisely at 108 wins")
		_check(profile.complete(count, 100) and profile.earned == count, "v4 replay has no new reward")
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		_check(data.version == 5 and data.plates.is_empty() and data.stages == old.stages
			and data.completed == old.completed and data.best == old.best, "v4 scores and purchases serialized")
		var invalid := data.duplicate()
		invalid.last_route = ceili(data.unlocked / 9.0) + 1
		_check(Profile._normalize(invalid).is_empty(), "recent route cannot open a future sheet")
		profile = Profile.new(path)
		profile.load_data()
		_check(profile.language == old.language and profile.sound == old.sound
			and profile.master_volume == old.master_volume and profile.effects_volume == old.effects_volume,
			"v4 language, mute and independent volumes")
		_check(profile.animations == old.animations and profile.text_size == old.text_size
			and profile.high_contrast == old.high_contrast, "v4 display settings")
		_check(profile.spent == spent and profile.earned == count, "v5 reload after v4")
		if count == 107:
			_check(not profile.complete(109, 10) and profile.complete(108, 12) and profile.unlocked == 109,
				"pending v4 final level cannot be skipped")
		elif count == 108:
			_check(profile.complete(109, 10) and profile.balance == 49 and profile.route_progress(13) == 1,
				"v4 winner proceeds immediately to 109")
		_write(path, source.replace('"version": 4', '"version": 5'))
		_write(path + ".bak", source)
		profile.load_data()
		_check(profile.balance == count - spent and profile.unlocked == count + 1,
			"recover a v4 backup under the old cap")
	return true


func _test_v5(path: String) -> bool:
	# Commit 2a2ef08 produced both fixtures via complete(), upgrade() and
	# buy_plate(). They share unlocked=162, but only one has won the finale.
	var expected := {}
	for reference in ["levels_v2.tsv", "levels_v3.tsv", "levels_v5.tsv"]:
		var file := FileAccess.open("res://tests/fixtures/" + reference, FileAccess.READ)
		if file == null:
			return false
		file.get_line()
		while file.get_position() < file.get_length():
			var row := file.get_csv_line("\t")
			if row.size() == 11:
				expected[row[0]] = int(row[1])
		file.close()
	_check(Profile.VERSION == 5 and expected.size() == 162, "unchanged v5 schema and all score references")
	var complete := FileAccess.get_file_as_string("res://tests/fixtures/profile-v5-162.json")
	for count in [161, 162]:
		var source := FileAccess.get_file_as_string("res://tests/fixtures/profile-v5-%d.json" % count)
		var finished: bool = count == 162
		var records := expected.duplicate()
		if not finished:
			records.erase("162")
		_write(path, source)
		_write(path + ".bak", "{")
		var player := Profile.new(path)
		player.load_data()
		_check(FileAccess.get_file_as_string(path) == source, "v5 open leaves the save unchanged")
		_check(player.unlocked == 162 and player.completed == range(1, count + 1)
			and player.best == records and player.last_route == 18, "v5 progress and exact BFS scores")
		_check(player.language == "tr" and player.high_contrast and player.text_size == 1
			and not player.animations, "v5 language and display preferences")
		_check(not player.sound and player.master_volume == 64 and player.effects_volume == 37,
			"v5 mute and both independent volumes")
		_check(player.earned == count and player.spent == (162 if finished else 153)
			and player.balance == (0 if finished else 8), "v5 earned, spent and available stamps")
		_check(player.stages == [3, 3, 3, 3, 3, 3] and player.plates == range(13, 19 if finished else 18),
			"v5 all station purchases and exact plate ownership")
		for route in range(1, 19):
			var won: bool = route < 18 or finished
			_check(player.route_unlocked(route) and player.route_progress(route) == (9 if won else 8)
				and player.card_unlocked(route) == won, "v5 route %d and matching card" % route)
			if route >= 13:
				_check(player.plate_owned(route) == won and player.plate_unlocked(route) == won
					and not player.buy_plate(route), "v5 plate %d availability and ownership" % route)
		_check(player.save() and JSON.parse_string(FileAccess.get_file_as_string(path)) == JSON.parse_string(source),
			"v5 save round trip keeps all fields and checksum")
		_write(path, "{")
		player = Profile.new(path)
		player.load_data()
		_check(player.best == records and player.earned == count and player.high_contrast,
			"v5 recover the matching campaign from backup")
		if not finished:
			_check(player.complete(162, expected["162"]) and player.balance == 9 and player.card_unlocked(18),
				"v5 pending final earns exactly the last stamp and card")
			_check(player.buy_plate(18) and player.balance == 0, "v5 last nine stamps fund the final plate")
		_check(player.complete(162, 20) and player.best == expected and player.earned == 162
			and player.balance == 0, "v5 replay cannot replace a record or pay twice")
		_check(JSON.parse_string(FileAccess.get_file_as_string(path)) == JSON.parse_string(complete)
			and FileAccess.get_file_as_string(path) == FileAccess.get_file_as_string(path + ".bak"),
			"v5 repaired save and backup match the original completed campaign")
	return true


func _test_economy(path: String) -> bool:
	var profile := Profile.new(path)
	_check(Profile.ROUTE_COUNT == 18 and Profile.ROUTE_SIZE == 9 and not profile.route_unlocked(0)
		and not profile.route_unlocked(19), "18 routes of nine levels")
	_check(Profile.COSTS == [3, 6, 9] and Profile.PLATE_COUNT == 6 and Profile.PLATE_COST == 9,
		"station and plate prices")
	_check(not profile.station_unlocked(0) and not profile.station_unlocked(7), "station bounds")
	for route in range(1, 19):
		_check(profile.route_unlocked(route) and profile.route_progress(route) == 0, "empty open route")
		_check(not profile.route_unlocked(route + 1), "next route locked at entry")
		for step in range(1, 10):
			var id := (route - 1) * 9 + step
			_check(profile.complete(id, id), "win %d" % id)
			_check(profile.earned == id and profile.route_progress(route) == step, "one stamp %d" % id)
			_check(profile.card_unlocked(route) == (step == 9), "card threshold %d" % id)
			_check(profile.route_unlocked(route + 1) == (step == 9 and route < 18), "next route %d" % id)
			if route >= 13 and step == 8:
				_check(profile.balance == 8 and not profile.buy_plate(route)
					and not profile.plate_owned(route), "eight stamps cannot buy the plate")
		profile.load_data() # Result animation may not have started before closing.
		_check(profile.card_unlocked(route) and profile.earned == route * 9, "award survives exit")
		_check(profile.complete(route * 9, 200) and profile.earned == route * 9, "no duplicate route award")
		if route >= 13:
			_check(profile.plate_unlocked(route) and profile.balance == 9 and not profile.plate_owned(route),
				"route grants eligibility, not ownership")
			_check(not profile.buy_plate(12) and not profile.buy_plate(route + 1), "route gate and bounds")
			_check(profile.buy_plate(route) and profile.balance == 0 and profile.spent == route * 9,
				"plate costs exactly nine")
			profile = Profile.new(path)
			profile.load_data()
			_check(profile.plate_owned(route) and not profile.buy_plate(route) and profile.balance == 0,
				"purchases persist after relaunch")
			_check(profile.unlocked == mini(route * 9 + 1, 162), "plates have no effect on progression")
			continue
		var station := ceili(route / 2.0)
		if route % 2:
			_check(not profile.upgrade(station, 1) and profile.balance == 9, "one route insufficient")
			continue
		_check(profile.station_unlocked(station) and profile.balance == 18, "pair funds one station")
		_check(not profile.upgrade(station, 2), "cannot skip a stage")
		_check(not profile.upgrade(0, 1) and not profile.upgrade(7, 1), "invalid station")
		_check(not profile.upgrade(station, 0) and not profile.upgrade(station, 4), "invalid stage")
		for target in range(1, 4):
			var before := profile.balance
			_check(profile.upgrade(station, target), "purchase %d.%d" % [station, target])
			var cost: int = [3, 6, 9][target - 1]
			_check(profile.balance == before - cost and profile.spent == profile.earned - profile.balance,
				"exact stage cost")
			_check(not profile.upgrade(station, target), "rapid repeated purchase rejected")
			profile = Profile.new(path)
			profile.load_data()
			_check(profile.balance == before - cost and profile.stages[station - 1] == target,
				"purchase survives exit")
			_check(not profile.upgrade(station, target), "duplicate after reload rejected")
			_check(profile.unlocked == route * 9 + 1, "cosmetics never alter level locks")
		if route == 12:
			_check(profile.earned == 108 and profile.spent == 108 and profile.balance == 0
				and profile.stages == [3, 3, 3, 3, 3, 3], "six complete stations cost 108")
	_check(profile.earned == 162 and profile.spent == 162 and profile.balance == 0, "162 stamps in and out")
	_check(profile.plates == range(13, 19) and profile.spent - 108 == 54, "six plates cost 54")
	_check(not profile.complete(163, 1) and profile.complete(162, 8) and profile.balance == 0, "campaign cap")
	return true


func _test_meta_recovery(path: String) -> bool:
	var profile := Profile.new(path)
	var good := FileAccess.get_file_as_string(path)
	var record: Dictionary = JSON.parse_string(good)
	_check(not record.has("balance") and not record.has("earned") and not record.has("spent"),
		"no redundant financial fields")
	_write(path + ".bak", "[]")
	profile.load_data()
	_check(profile.spent == 162 and profile.earned == 162, "invalid backup ignored")
	_check(profile.save(), "repair invalid backup")
	for bad in [null, [], [0], [4, 0, 0, 0, 0, 0], [-1, 0, 0, 0, 0, 0],
			[0.5, 0, 0, 0, 0, 0], ["1", 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0]]:
		record.stages = bad
		_check(Profile._normalize(record).is_empty(), "malformed stages rejected")
	record = JSON.parse_string(good)
	for bad in [null, "13", [12], [19], [13.5], ["13"], [13, 13], [14, 13], [13, 14, 15, 16, 17, 18, 19]]:
		record.plates = bad
		_check(Profile._normalize(record).is_empty(), "malformed plates rejected")
	record.plates = []
	_write(path, JSON.stringify(record))
	profile.load_data()
	_check(profile.plates == range(13, 19) and profile.balance == 0, "plate ownership protected by checksum")
	record = JSON.parse_string(good)
	record.stages = [0, 0, 0, 0, 0, 0]
	_write(path, JSON.stringify(record))
	profile.load_data()
	_check(profile.earned == 162 and profile.spent == 162 and profile.balance == 0,
		"tampering cannot reset purchases, recover from mirror")
	_write(path + ".bak", "{")
	profile.load_data()
	_check(profile.earned == 0 and profile.spent == 0 and profile.stages == [0, 0, 0, 0, 0, 0]
		and profile.plates.is_empty(),
		"two corrupt records reset safely")
	_check(profile.complete(1, 1), "restart clean campaign")
	record = JSON.parse_string(FileAccess.get_file_as_string(path))
	record.stages = [1, 0, 0, 0, 0, 0]
	_check(Profile._normalize(record).is_empty(), "unfunded stage rejected")
	_write(path, FileAccess.get_file_as_string("res://tests/fixtures/profile-v2-complete.json"))
	profile.load_data()
	profile._path = path.path_join("unwritable.json")
	_check(not profile.upgrade(1, 1) and profile.balance == 54 and profile.stages[0] == 0,
		"failed purchase write leaves stage and balance unchanged")
	return true


func _test_mixed_purchases(path: String) -> bool:
	_write(path, FileAccess.get_file_as_string("res://tests/fixtures/profile-v4-108.json"))
	var profile := Profile.new(path)
	profile.load_data()
	_check(profile.save(), "v4 player with unused stamps")
	var record: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	record.plates = [13]
	_check(Profile._normalize(record).is_empty(), "enough stamps cannot authorize an incomplete route")
	for id in range(109, 127):
		if not profile.complete(id, 10):
			return false
	_check(profile.balance == 66 and profile.buy_plate(14) and profile.balance == 57, "later plate first")
	var before := FileAccess.get_file_as_string(path)
	_check(not profile.buy_plate(14) and FileAccess.get_file_as_string(path) == before and profile.balance == 57,
		"duplicate with sufficient funds leaves disk and balance intact")
	var failed := Profile.new(path)
	failed.load_data()
	failed._path = path.path_join("unwritable.json")
	_check(not failed.buy_plate(13) and failed.plates == [14] and failed.balance == 57,
		"failed plate write leaves ownership and balance unchanged")
	_check(profile.upgrade(2, 3) and profile.buy_plate(13) and profile.balance == 39,
		"station and plate purchases interleave")
	profile.load_data()
	_check(profile.stages[1] == 3 and profile.plates == [13, 14] and profile.spent == 87,
		"both purchase types persist in canonical order")
	_check(not profile.buy_plate(14) and profile.complete(126, 8) and profile.balance == 39,
		"no repeat purchase or replay payout after reload")
	return true


func _test_audio() -> bool:
	var global_db := AudioServer.get_bus_volume_db(0)
	var sounds := Sound.new()
	sounds.set_volumes(50, 25)
	root.add_child(sounds)
	var buses := AudioServer.bus_count
	var master := AudioServer.get_bus_index(Sound.GAME_BUS)
	var effects := AudioServer.get_bus_index(Sound.EFFECTS_BUS)
	var ui := AudioServer.get_bus_index(Sound.UI_BUS)
	_check(master > 0 and effects > master and ui > master and effects != ui, "separate buses")
	_check(AudioServer.get_bus_send(ui) == Sound.GAME_BUS and AudioServer.get_bus_send(effects) == Sound.GAME_BUS
		and AudioServer.get_bus_send(master) == &"Master", "both effects buses feed game volume")
	_check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(master)), 0.5)
		and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(ui)), 0.25)
		and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(effects)), 0.25),
		"mixer applies independent gains")
	var events := ["tap", "select", "lift", "turn", "land", "invalid", "undo",
		"win", "stamp", "route", "card", "upgrade"]
	_check(sounds._clips.size() == events.size(), "all 12 cues present")
	var signatures := {}
	for event in events:
		var clip: AudioStreamWAV = sounds._clips[event]
		_check(clip.get_length() > 0.05 and clip.get_length() < 1.0, "cue duration " + event)
		var pcm := clip.data
		signatures[hash(pcm)] = true
		var peak := 0
		for offset in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(offset)))
		_check(peak > 1000 and peak * Sound.VOICES < 32767, "headroom at full polyphony " + event)
		_check(pcm.decode_s16(0) == 0 and pcm.decode_s16(pcm.size() - 2) == 0, "clean edges " + event)
		var slot := sounds._cursor
		sounds.play(event)
		var player := sounds._players[slot]
		var bus := Sound.UI_BUS if event in ["tap", "select", "invalid", "undo"] else Sound.EFFECTS_BUS
		_check(player.stream == clip and player.bus == bus and player.max_polyphony == 1, "routing " + event)
		var after := sounds._cursor
		sounds.play(event)
		_check(sounds._cursor == after, "rapid duplicate ignored " + event)
	_check(signatures.size() == events.size(), "distinct PCM for every cue")
	_check(sounds._players.size() == 3, "fixed pool of three voices")
	sounds.enabled = false
	sounds.play("win")
	_check(AudioServer.is_bus_mute(master), "game muted")
	for player in sounds._players:
		_check(not player.playing, "silent while disabled")
	sounds.enabled = true
	_check(not AudioServer.is_bus_mute(master)
		and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(master)), 0.5), "unmute restores gain")
	sounds.set_volumes(0, 70)
	sounds.play("tap")
	_check(AudioServer.is_bus_mute(master) and sounds._last_play.is_empty(), "master zero is silent")
	sounds.set_volumes(70, 0)
	sounds.play("turn")
	_check(AudioServer.is_bus_mute(effects) and AudioServer.is_bus_mute(ui)
		and sounds._last_play.is_empty(), "effects zero is silent")
	sounds.free()
	var next := Sound.new()
	root.add_child(next)
	_check(AudioServer.bus_count == buses and not AudioServer.is_bus_mute(ui), "reuse buses on relaunch")
	_check(AudioServer.get_bus_volume_db(0) == global_db, "global mixer unchanged")
	next.free()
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
