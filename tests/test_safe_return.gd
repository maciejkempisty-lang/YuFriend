extends SceneTree

var base := preload("res://tests/helper_paths.gd").data_root().path_join("safe-return-%d" % Time.get_ticks_usec())
var noon := 100 * 86400.0 + 12 * 3600 + 600
var failed := 0
var passed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func game(label: String) -> GameSession:
	var s := GameSession.new()
	s.local_clock = func(): return noon
	s.start(base.path_join(label).path_join("pet.json"))
	s.initiatives_enabled = false
	s._brain_left = INF
	return s

func _initialize() -> void:
	for mode in ["broken", "missing", "backup", "newer", "foreign", "bad_marker"]:
		var s := game(mode)
		var live := s.storage.path
		var original := FileAccess.get_sha256(live)
		check(CareTrial.enter(live).is_empty(), mode + " original copied")
		var path := CareTrial.selected(live)
		var store := SaveSystem.new(path)
		match mode:
			"broken", "backup", "newer":
				if mode == "backup": check(store.save_pet(s.pet), "backup created")
				var bad := FileAccess.open(path, FileAccess.WRITE)
				bad.store_string(JSON.stringify({"schema_version": 99,"pet": s.pet.to_dict()}) if mode == "newer" else "invalid")
				bad.close()
			"missing": DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			"foreign": store.save_pet(PetState.create(18))
			"bad_marker":
				var marker := FileAccess.open(CareTrial._root(live).path_join("active"), FileAccess.WRITE)
				marker.store_string("../other")
				marker.close()
		var old_hash := FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
		check(CareTrial.selected(live) == (path if mode == "backup" else ""), mode + " validates recovery and identity")
		check(CareTrial.leave(live) and not CareTrial.marked(live), mode + " exit always available")
		check(FileAccess.get_sha256(live) == original and (FileAccess.get_sha256(path) == old_hash if FileAccess.file_exists(path) else old_hash.is_empty()), mode + " no source overwritten")
		s.free()
	for suffix in [".tmp", ".bak.tmp"]:
		var s := game("pending"+suffix)
		s.pet.needs.fullness = 35
		s.wellbeing.lonely_seconds = 5000
		check(s.flush(), "baseline saved")
		var blocked := ProjectSettings.globalize_path(s.storage.path + suffix)
		check(DirAccess.make_dir_absolute(blocked) == OK, "block output")
		check(s.act("feed"), "start feed")
		s.arrive_at(s._approach_token)
		check(not s.save_ok and s.storage.load_pet().pet.needs.fullness == 35, "disk unchanged")
		check(not s.rename_pet("Luna") and not s.save_ok, "rename reports pending")
		DirAccess.remove_absolute(blocked)
		check(s.flush(true) and s.flush(), "retry twice")
		var p: PetState = s.storage.load_pet().pet
		check(p.pet_name == "Luna" and p.needs.fullness == 57 and p.emotion.lonely == 4100, "one full effect after retry")
		s.free()
	# Recover from a valid backup when the destination name is temporarily occupied.
	var swap := game("final-rename")
	swap.pet.needs.fullness = 35
	swap.wellbeing.lonely_seconds = 5000
	check(swap.flush() and swap.flush(), "two good copies before final rename")
	var destination := ProjectSettings.globalize_path(swap.storage.path)
	var preserved := destination + ".preserved"
	var recovery_hash := FileAccess.get_sha256(destination + ".bak")
	check(DirAccess.rename_absolute(destination, preserved) == OK and DirAccess.make_dir_absolute(destination) == OK, "block last rename only")
	check(swap.act("feed"), "feed before last rename")
	swap.arrive_at(swap._approach_token)
	check(not swap.save_ok and FileAccess.file_exists(destination + ".tmp") and swap.storage.last_error.contains("zatwierdzić"), "final rename refused")
	check(not recovery_hash.is_empty() and FileAccess.get_sha256(destination + ".bak") == recovery_hash, "good recovery copy survives")
	DirAccess.remove_absolute(destination)
	check(swap.flush(true) and swap.storage.load_pet().pet.needs.fullness == 57 and swap.storage.load_pet().pet.emotion.lonely == 4100, "last-rename retry commits the one pending meal")
	swap.free()
	var tx := game("rollback")
	var block := ProjectSettings.globalize_path(tx.storage.path + ".tmp")
	DirAccess.make_dir_absolute(block)
	check(not tx.begin_training("come", true) and tx.training.phase == "idle" and tx.pet.skills.come.attempts == 0, "attempt cancelled on save failure")
	tx.pet.needs.hygiene = 70
	tx.start_bath()
	tx.bath.stage = 3
	check(not tx.finish_bath() and tx.pet.needs.hygiene == 70 and not tx.bath.settled, "bath rolled back")
	DirAccess.remove_absolute(block)
	check(tx.finish_bath() and tx.pet.needs.hygiene == 100 and tx.last_message.contains("+30"), "actual gain, retry once")
	tx.free()
	for duration in [1.0, 30.0, 70.0, 600.0]:
		var s := game("nap-%d" % duration)
		s.pet.needs.energy = 30
		check(s.act("rest"), "manual rest")
		s.arrive_at(s._approach_token)
		var loaded: PetState = s.storage.load_pet().pet
		var seen := loaded.last_seen_at
		NeedsSystem.catch_up_rhythm(loaded, seen - 10, noon - 10)
		check(loaded.needs.energy == 30, "backwards clock")
		for n in [0.5, 1.0, 1.0]:
			NeedsSystem.catch_up_rhythm(loaded, seen + duration*n, noon + duration*n)
		s._process(duration)
		check(loaded.resting == s.is_sleeping() and absf(loaded.needs.energy - s.pet.needs.energy) < 0.01, "manual nap parity %d" % duration)
		if duration == 30:
			check(absf(loaded.needs.energy - 53.9583) < 0.01 and loaded.resting, "30s energy and sleep")
			s.suspend_session()
			s.pet.last_seen_at -= 10
			s.resume_session()
			check(s.is_sleeping() and not s.scheduled_sleep and absf(s.pet.needs.energy - 61.94) < 0.1, "resume manual nap")
			var cold := GameSession.new()
			cold.local_clock = func(): return noon
			cold.start(s.storage.path)
			check(cold.is_sleeping() and not cold.scheduled_sleep, "restart still asleep")
			cold.free()
		s.free()
	var dog := PetState.create(59)
	dog.resting = true
	var plan := TodayPlan.suggestions(dog, noon + 3600)
	check(plan.size() == 2 and plan[0].id == "wake" and plan[0].detail.contains("15:00") and plan[1].id == "album", "healthy afternoon nap offers no exit")
	print("SAFE RETURN RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
