extends SceneTree

class FailingSave extends SaveSystem:
	func save_pet(_pet: PetState) -> bool:
		return false

var passed := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func _initialize() -> void:
	var folder := preload("res://tests/helper_paths.gd").data_root().path_join("care-episode-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	var live := folder.path_join("pet.json")
	var storage := SaveSystem.new(live)
	var dog := PetState.create(51)
	dog.pet_name = "Gloria"
	check(storage.save_pet(dog), "save built before episodes")
	var original := FileAccess.get_sha256(live)
	check(not storage.load_pet().pet.to_dict().has("care_episode"), "old save keeps original shape")
	var cfg := FileAccess.open(live + ".games.cfg", FileAccess.WRITE)
	cfg.store_string("record=51")
	cfg.close()
	var prod := GameSession.new()
	prod.start(live)
	check(not prod.episode.force_on_copy(prod, CareEpisode.WEAK), "manual trigger refuses live path")
	prod.free()
	original = FileAccess.get_sha256(live)
	check(CareTrial.enter(live).is_empty(), "open practice")
	var path := CareTrial.selected(live)
	check(path == CareTrial.copy_path(live, dog.pet_id) and FileAccess.get_sha256(path) == original, "first copy byte-identical")
	check(FileAccess.get_sha256(live + ".games.cfg") == FileAccess.get_sha256(path + ".games.cfg"), "copies game records")
	var s := GameSession.new()
	s.local_clock = func(): return 100 * 86400.0 + 2 * 3600
	s.trial_live_path = live
	s.start(path)
	check(s.is_sleeping(), "fixture starts during real night")
	check(s.episode.force_on_copy(s, CareEpisode.SAD) and not s.is_sleeping(), "force sadness at night only on copy")
	check(s.feeling_label() == "Smutna" and not s.act("play") and not s.throw_ball(RoomLayout.START), "sad dog turns down ball")
	check(not s.start_touch_game("tug") and not s.offer_initiative("ball"), "refusal also applies to other games and invitations")
	check(CompanionVoice.new().describe(s).action == "care:sit" and s.can_pet(), "alternative care available")
	check(s.episode.care(s, "sit"), "start quiet company")
	s.episode.tick(s, 7)
	check(s.pet.care_episode.stage == 1 and s.pose == "sit", "first reaction offers a paw")
	check(s.feeling_label() == "Spokojniejsza" and s.feeling_state() == 1 and CareEpisode.refusal(s.pet).contains("Już mi lepiej"), "offering a paw softens the refusal")
	s.episode.tick(s, 3)
	s.suspend_session()
	s.episode.tick(s, 20)
	check(s.pet.care_episode.elapsed == 3, "background does not complete a visit")
	s.free()
	s = GameSession.new()
	s.local_clock = func(): return 100 * 86400.0 + 2 * 3600
	s.trial_live_path = live
	s.start(CareTrial.selected(live))
	check(s.pet.care_episode.helping and s.pet.care_episode.stage == 1 and s.pet.care_episode.elapsed == 3, "restart resumes the same stage and elapsed time")
	check(s.feeling_label() == "Spokojniejsza" and s.reunion_greeting(600).clip == "give_paw", "restart keeps the calmer greeting")
	check(SharedActivities.after_comfort(s.pet, s._local_now()) == "rest", "no toy delivery at night")
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	s.pet.life.mood = "playful"
	s.episode.tick(s, 4)
	check(CareEpisode.kind(s.pet).is_empty() and s.play_readiness().is_empty(), "company restores play")
	check(s.feeling_label() == "Zadowolona" and s.storage.load_pet().pet.emotion.get("settling_left") == WellbeingSystem.SETTLING_SECONDS, "comfort saves a gradual return to joy")
	s.episode.tick(s, 0.1)
	check(s._sequence_id == "recovery_ball", "Gloria goes to the ball herself")
	s.destination_reached()
	check(s.carried_toy == "ball" and not s.pet.milestones.has("comfort_ball"), "memory waits for delivery of the ball")
	s.destination_reached()
	check(s.carried_toy.is_empty() and s.storage.load_pet().pet.milestones.has("comfort_ball"), "dropping the returned ball saves the memory")
	check(s.episode.force_on_copy(s, CareEpisode.WEAK) and s.feeling_label() == "Osłabiona", "switch to weakness on the same copy")
	check(not s.start_touch_game("cups") and not s.begin_training("spin", false), "weak dog refuses games and vigorous training")
	check(not s.episode.care(s, "blanket"), "water comes before blanket")
	check(s.episode.care(s, "water"), "walk to water")
	s.destination_reached()
	s.home_drink.advance(s, 2)
	s.home_drink.start(s)
	check(s.pet.care_episode.stage == 0, "interrupted drink doesn't count")
	check(s.episode.care(s, "water"), "can try water again")
	s.destination_reached()
	s.home_drink.advance(s, 4.3)
	check(s.pet.care_episode.stage == 1 and s.episode.care(s, "blanket"), "completed drink unlocks blanket")
	check(s.pet.care_episode.stage == 2 and s.episode.care(s, "sit"), "stay with dog under blanket")
	s.attention_available = false
	s.episode.tick(s, 40)
	check(s.pet.care_episode.elapsed == 0, "other screens do not count as sitting")
	s.attention_available = true
	s.episode.tick(s, 10)
	check(s.pose == "stand" and s.play_readiness().is_empty() and CareEpisode.kind(s.pet).is_empty(), "dog stands up after care")
	check(CareTrial.enter(live).is_empty() and SaveSystem.new(path).load_pet().pet.care_episode.weak_after > 0, "reentering preserves trial progress")
	check(CareTrial.leave(live) and CareTrial.selected(live).is_empty() and FileAccess.get_sha256(live) == original, "all practice leaves live save intact")
	s.free()
	_test_spontaneous(folder)
	_test_absence(folder)
	_test_legacy_weakness(folder)
	print("CARE EPISODE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _seed_for(slot: float, which: String) -> int:
	var ranges := {CareEpisode.SAD: Vector2(0.07, 0.23), CareEpisode.WEAK: Vector2(0, 0.07), CareEpisode.SICK: Vector2(0.23, 0.27)}
	var bounds: Vector2 = ranges[which]
	var rng := RandomNumberGenerator.new()
	for seed_value in 1000:
		rng.seed = hash([seed_value, int(slot), "care"])
		rng.randf_range(20, 200)
		var roll := rng.randf()
		if roll >= bounds.x and roll < bounds.y: return seed_value
	return -1

func _test_spontaneous(folder: String) -> void:
	var now := Time.get_unix_time_from_system()
	var day := floorf(now / 86400) * 86400
	var local := day + 12 * 3600 + 300
	for which: String in [CareEpisode.SAD, CareEpisode.WEAK, CareEpisode.SICK]:
		var s := GameSession.new()
		s.local_clock = func(): return local
		s.start(folder.path_join(which + ".json"))
		s.pet.rhythm.offset_minutes = 0
		var slot := DailyRhythm.wake_slot(s.pet, local)
		s.pet.personality_seed = _seed_for(slot, which)
		s.emotional_foreground = false
		s.episode.consider(s, now, local)
		s.emotional_foreground = true
		s.episode.consider(s, now, day + 2 * 3600)
		s.episode.consider(s, now, slot + 1)
		check(s.pet.care_episode.is_empty(), "no offline, sleeping or immediate draw")
		s.episode.consider(s, now, local)
		check(CareEpisode.kind(s.pet, now) == which, "spontaneous " + which)
		if not s.pet.care_episode.is_empty():
			check(s.pet.care_episode[which + "_after"] == now + float(CareEpisode.COOLDOWN[which]), "cooldown persisted")
			if which == CareEpisode.SICK:
				_test_medicine(s, now, local)
			else:
				check(CareEpisode.kind(s.pet, s.pet.care_episode.until).is_empty(), "sadness and weakness expire unaided")
			s.pet.care_episode.until = now - 1
			s.episode.tick(s, 1)
			s.episode.checked_slot = -1
			s.episode.consider(s, now, local)
			check(s.pet.care_episode.kind == "" and s.play_readiness().is_empty(), "restart cannot reroll the same wake period")
			if which == CareEpisode.SICK:
				for days in [1, 7]:
					var elapsed: int = days * 86400
					s.pet.personality_seed = _seed_for(slot + elapsed, which)
					s.episode.consider(s, now + elapsed, local + elapsed)
					check((CareEpisode.kind(s.pet, now + elapsed) == which) == (days == 7), "weekly cooldown on a fresh illness draw, day %d" % days)
		s.free()

func _test_medicine(s: GameSession, now: float, local: float) -> void:
	var storage := s.storage
	var path := storage.path
	var original_bond := s.pet.bond
	check(not s.is_care_trial() and s.feeling_label() == "Chora", "illness appears on a normal save")
	check(s.pet.care_episode.sick_after == now + 7 * 86400, "weekly illness cooldown")
	check(CareEpisode.kind(s.pet, now + 14 * 86400) == CareEpisode.SICK, "untreated illness waits for a dose")
	s.episode.note_absence(s, now, now + 14 * 86400, local + 14 * 86400)
	check(CareEpisode.kind(s.pet) == CareEpisode.SICK and s.pet.bond == original_bond, "a long absence cannot replace illness or cost friendship")
	check(not s.start_touch_game("tug") and not s.begin_training("sit", true) and not s.offer_initiative("ball"), "sick dog refuses play, training and invitations")
	var ideas := TodayPlan.suggestions(s.pet, local)
	check(ideas[0].detail.contains("lek") and ideas.all(func(idea): return idea.id in ["together", "album"]), "Today offers care Gloria can accept")
	check(not s.episode.care(s, "sit") and not s.episode.care(s, "water"), "comfort and water cannot replace the medicine")
	check(s.change_yard(true) and not s.start_sniff() and not DiggingSystem.start(s), "sick dog avoids outdoor exertion")
	check(CompanionVoice.new().describe(s).action == "home" and not s.episode.care(s, "medicine"), "medicine is in the house")
	check(s.change_yard(false), "can return home while sick")
	s.pet.needs.fullness = 20
	check(CompanionVoice.new().describe(s).action == "care:medicine" and CompanionVoice.wake_report(s).label == "Podaj lek", "medicine remains accessible even when hungry")
	s.pet.needs.fullness = 90
	s.storage = FailingSave.new(path)
	check(not s.episode.care(s, "medicine") and s.pet.care_episode.stage == 0, "failed save does not consume the dose")
	s.storage = storage
	check(s.episode.care(s, "medicine") and not s.episode.care(s, "medicine"), "one dose starts recovery and cannot be repeated")
	s.episode.tick(s, 1)
	check(s._sequence_id == "medicine_rest" and not s.pet.milestones.has("medicine_recovery"), "after swallowing Gloria walks to her bed")
	s.destination_reached()
	check(s.pose == "lie", "Gloria lies down on arrival")
	var deadline: float = s.pet.care_episode.until
	check(absf(deadline - Time.get_unix_time_from_system() - CareEpisode.MEDICINE_REST_SECONDS) < 1 and CareEpisode.kind(s.pet, deadline).is_empty(), "recovery finishes at the one-minute deadline")
	var recovered := GameSession.new()
	recovered.local_clock = func(): return local
	recovered.start(path)
	check(recovered.pet.care_episode.stage == 1 and not recovered.episode.care(recovered, "medicine"), "restart remembers the dose")
	check(absf(float(recovered.pet.care_episode.until) - deadline) < 0.001, "restart preserves the same recovery deadline")
	check(not recovered.start_touch_game("tug") and recovered.episode.care(recovered, "sit"), "after the dose Gloria asks for rest")
	recovered.attention_available = false
	recovered.episode.tick(recovered, 10)
	check(recovered.pet.care_episode.elapsed == 0, "off-screen time does not count as sitting together")
	recovered.attention_available = true
	recovered.episode.tick(recovered, 10)
	check(CareEpisode.kind(recovered.pet).is_empty() and recovered.play_readiness().is_empty(), "company after medicine restores play")
	check(recovered.storage.load_pet().pet.milestones.has("medicine_recovery"), "first recovery is saved in the album")
	recovered.free()
	s.pet.care_episode.until = now - 1
	s.suspend_session()
	s.resume_session()
	check(s.play_readiness().is_empty() and not s.episode.care(s, "medicine"), "after a minute away a treated dog can play again unaided")
	s.episode.tick(s, 1)
	check(s.storage.load_pet().pet.journal.filter(func(entry): return entry.key == "medicine_recovery").size() == 1, "offline recovery and the next tick create one memory")

func _set_absence(pet: PetState, since: float, local_now: float, now: float) -> void:
	pet.last_seen_at = since
	pet.emotion.at = since
	pet.emotion.pause_until = since
	pet.emotion.zone = local_now - now
	pet.emotion.offset = 0
	pet.emotion.awake_until = 0

func _test_absence(folder: String) -> void:
	var now := Time.get_unix_time_from_system()
	var day := floorf(now / 86400) * 86400
	var local := day + 12 * 3600 + 900
	var seen := now - (local - day - 6 * 3600)
	var storage := SaveSystem.new(folder.path_join("return.json"))
	var dog := PetState.create(53, seen)
	for key in dog.needs: dog.needs[key] = 100
	var wellbeing := WellbeingSystem.new()
	wellbeing.begin(dog)
	wellbeing.save_into(dog)
	_set_absence(dog, seen, local, now)
	check(storage.save_pet(dog), "save before two missed wake periods")
	var s := GameSession.new()
	s.local_clock = func(): return local
	s.start(storage.path)
	check(CareEpisode.kind(s.pet).is_empty() and s.feeling_label() == "Stęskniona", "a cold launch invites contact without mandatory care")
	check(s._sequence_id == "seek_company", "Gloria approaches for company on a long return")
	s.destination_reached()
	check(s.pose == "stand" and s._sequence_id.is_empty(), "Gloria pauses for a stroke when she reaches the player")
	check(s.reunion_greeting(now - seen).text.contains("Tęskniłam") and s.play_readiness().is_empty() and s.can_pet(), "both play and stroking are available after a long absence")
	check(s.episode.care(s, "sit"), "a live visit can comfort Gloria")
	s.episode.tick(s, 7)
	s.episode.tick(s, 7)
	check(CareEpisode.kind(s.pet).is_empty() and s.play_readiness().is_empty(), "after company ordinary play is available")
	s.suspend_session()
	s.resume_session()
	check(CareEpisode.kind(s.pet).is_empty(), "a second immediate visit cannot reuse an old absence")
	s.suspend_session()
	_set_absence(s.pet, seen, local, now)
	s.wellbeing.saved_at = seen
	s.resume_session()
	check(CareEpisode.kind(s.pet).is_empty() and s.play_readiness().is_empty() and s.feeling_label() == "Stęskniona", "a second absence does not reimpose care")
	s.free()
	var probe := GameSession.new()
	probe.pet = dog
	probe.writable = true
	_set_absence(dog, seen, local, now)
	var two_hours := seen + 4 * 3600 # The 06:00 and 09:00 wake periods.
	probe.episode.note_absence(probe, seen, seen - 3600, day + 5 * 3600)
	probe.episode.note_absence(probe, seen, two_hours - 1, day + 10 * 3600 - 1)
	check(dog.care_episode.is_empty(), "rollback and one second below threshold do not cause sadness")
	probe.episode.note_absence(probe, seen, two_hours, day + 10 * 3600)
	check(dog.care_episode.is_empty() and probe.episode.welcome_pending, "threshold during a nap defers an optional greeting until waking")
	dog.care_episode = {}
	var morning := day + 6 * 3600
	_set_absence(dog, now - 8 * 3600, morning, now)
	probe.episode.note_absence(probe, dog.last_seen_at, now, morning)
	check(dog.care_episode.is_empty(), "eight sleeping hours alone cause no sadness")
	_set_absence(dog, seen, local, now)
	dog.emotion.pause_until = now
	probe.episode.note_absence(probe, seen, now, local)
	check(dog.care_episode.is_empty(), "voluntary rest pauses the absence clock")
	dog.emotion = {}
	probe.episode.note_absence(probe, seen, now, local)
	check(dog.care_episode.is_empty(), "a legacy save with no emotional history starts without an invented absence")
	var legacy := CareEpisode._new_state(dog, CareEpisode.SAD, now, local)
	legacy.from_absence = true
	legacy.sick_after = now + 80000
	dog.care_episode = legacy.duplicate(true)
	probe.episode.note_absence(probe, seen, now, local)
	check(CareEpisode.kind(dog).is_empty() and dog.care_episode.sick_after == legacy.sick_after, "unstarted legacy absence releases the game and keeps medical cooldowns")
	legacy.helping = true
	legacy.stage = 1
	legacy.elapsed = 3.5
	dog.care_episode = legacy.duplicate(true)
	probe.episode.note_absence(probe, seen, now, local)
	check(dog.care_episode == legacy, "a visit already in progress keeps its exact stage")
	probe.free()

func _test_legacy_weakness(folder: String) -> void:
	var now := Time.get_unix_time_from_system()
	var pet := PetState.create(51)
	pet.care_episode = {"kind": "weak", "until": now + 3600, "slot": now - 60, "sad_after": 0.0, "weak_after": now + 86400, "stage": 1, "helping": false, "elapsed": 0.0}
	var path := folder.path_join("build51-stage.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema_version": 18, "pet": pet.to_dict()}))
	file.close()
	var original := FileAccess.get_sha256(path)
	var s := GameSession.new()
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	s.start(path)
	check(s.writable and s.pet.pet_id == pet.pet_id and CareEpisode.request(s.pet)[1] == "blanket", "build 51 resumes weakness after water at the blanket step")
	check(FileAccess.get_sha256(path + ".v18") == original and s.episode.care(s, "blanket"), "archived v18 is byte-identical and care continues in v19")
	s.free()
