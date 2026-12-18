extends SceneTree
class FailingSave extends SaveSystem:
	func save_pet(_pet: PetState) -> bool:
		return false

var passed := 0
var failed := 0
var directory := ""

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func _initialize() -> void:
	directory = preload("res://tests/helper_paths.gd").data_root().path_join("wellbeing-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(directory)
	for pair in [[0, 0], [34.99, 0], [35, 1], [54.99, 1], [55, 2], [74.99, 2], [75, 3], [100, 3]]:
		check(WellbeingSystem.state(pair[0]) == pair[1], "emotion threshold " + str(pair))
	_test_hardening()
	_test_sleep_regeneration()
	_test_absence()
	_test_gestures()
	_test_favorite_strokes()
	_test_session()
	_test_short_return()
	_test_gloria()
	print("WELLBEING RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_sleep_regeneration() -> void:
	var now := Time.get_unix_time_from_system()
	var local_start := floorf(now / 86400.0) * 86400.0 + 7 * 3600
	var awake := PetState.create(222, now)
	awake.needs.energy = 100
	awake.resting = true
	var live := WellbeingSystem.new()
	live.begin(awake)
	awake.needs.energy = 50
	awake.needs.contact -= 10
	live.observe(awake)
	live.save_into(awake, local_start)
	awake.emotion.zone = local_start - now
	awake.emotion.pause_until = now
	var offline := PetState.from_dict(awake.to_dict())
	NeedsSystem.advance_sleep(awake, 7200)
	live.observe(awake, false)
	NeedsSystem.catch_up_rhythm(offline, now + 7200, local_start + 7200)
	var back := WellbeingSystem.new()
	back.begin(offline, 7200, false)
	back.catch_up(offline, now + 7200, local_start + 7200)
	check(awake.needs.energy == offline.needs.energy and back.parts.energy == live.parts.energy, "energy matches before and after the 07-09 nap")
	check(is_equal_approx(live.score(), back.score()) and back.label() == live.label(), "sleep has the same emotional outcome on screen and offline")
	offline.emotion.parts.energy = 0.0
	offline.emotion.at = now
	offline.emotion.zone = 0
	back.begin(offline)
	check(back.parts.energy == offline.needs.energy and back.parts.contact == live.parts.contact, "reload repairs stale emotional energy without raising contact")

func _test_absence() -> void:
	var happy := PetState.create(51)
	var calm := WellbeingSystem.new()
	calm.begin(happy)
	calm.comfort(true)
	calm.advance(30, true)
	var midway := calm.score()
	calm.save_into(happy)
	calm = WellbeingSystem.new()
	calm.begin(happy, 0, false)
	calm.advance(7200, false)
	check(calm.score() == midway and calm.label() == "Zadowolona", "sleep and reload preserve the quiet minute")
	calm.advance(29, true)
	check(calm.score() > midway and calm.label() == "Zadowolona", "relief grows while awake")
	calm.advance(1, true)
	check(calm.label() == "Radosna", "full joy can return without another task")
	calm.begin(happy, 0, false)
	calm.shared_time("pet")
	check(calm.label() == "Zadowolona", "a tap does not skip gradual relief")
	calm.shared_time("round_tug")
	check(calm.label() == "Radosna", "playing together can bring joy sooner")
	happy.emotion.settling_left = 61
	check(not WellbeingSystem.valid_saved(happy.emotion), "invalid quiet minute rejected")
	check(WellbeingSystem.scheduled_awake(22 * 3600, 30 * 3600) == 0, "night pauses longing")
	check(WellbeingSystem.scheduled_awake(0, 86400) == 21600, "six awake hours per day")
	check(WellbeingSystem.scheduled_awake(0, 1000 * 86400) == 21600000, "long absence is bounded computation")
	check(WellbeingSystem.scheduled_awake(7 * 3600, 8 * 3600, 0, 7.5 * 3600) == 1800, "manual wake time counts once")
	check(WellbeingSystem.scheduled_awake(3600, 0) == 0, "backward clock cannot add longing")
	var dog := PetState.create(42)
	var emotion := WellbeingSystem.new()
	emotion.begin(dog, 30 * 86400)
	check(emotion.lonely_seconds == 0, "migration never charges old absence")
	emotion.advance(1799, true)
	check(emotion.label() == "Radosna", "joy lasts throughout the first half hour")
	emotion.advance(1, true)
	check(emotion.label() == "Zadowolona", "first half hour of waking apart changes the mood")
	emotion.advance(1799, true)
	check(emotion.label() == "Zadowolona", "one second before longing")
	emotion.advance(1, true)
	check(emotion.label() == "Stęskniona" and emotion.display_label(true) == "Śpi · stęskniona", "one awake hour causes longing even when the next visit is during sleep")
	emotion.advance(3599, true)
	check(emotion.label() == "Stęskniona", "longing remains gentle")
	emotion.advance(1, true)
	check(emotion.label() == "Stęskniona", "two hours still invite company without blocking play")
	emotion.save_into(dog)
	var storage := SaveSystem.new(directory.path_join("persistent.json"))
	check(storage.save_pet(dog), "emotion save succeeds")
	var restart := WellbeingSystem.new()
	restart.begin(storage.load_pet().pet)
	check(restart.label() == "Stęskniona", "restart preserves longing")
	restart.advance(7 * 86400, true)
	restart.shared_time("pet")
	check(restart.label() == "Stęskniona", "one stroke visibly comforts even after a long absence")
	restart.shared_time("round_ball")
	check(restart.lonely_seconds == 0 and restart.score() >= 75, "completed play restores joy")
	var at := emotion.saved_at
	emotion.catch_up(dog, at - 86400, 0)
	check(emotion.saved_at == at, "clock rollback preserves watermark")
	var legacy := dog.to_dict()
	legacy.erase("emotion")
	var migrated := SaveSystem.migrate(legacy, 17)
	check(migrated.emotion.is_empty(), "v17 starts without emotional debt")
	for key in legacy: check(migrated[key] == legacy[key], "migration preserves " + key)
	check(not WellbeingSystem.valid_saved({"joy": NAN}), "invalid emotion is rejected")
	var pet := PetState.create(42)
	var wellbeing := WellbeingSystem.new()
	wellbeing.begin(pet)
	wellbeing.add_joy("tug", 12)
	var score := wellbeing.score()
	NeedsSystem.advance_sleep(pet, 18 * 3600)
	wellbeing.observe(pet, false)
	wellbeing.advance(18 * 3600, false)
	check(wellbeing.score() >= score and wellbeing.joy == 12, "sleep cannot worsen wellbeing or consume joy")
	wellbeing.advance(1200, true)
	check(is_equal_approx(wellbeing.joy, 6), "joy halves after twenty awake foreground minutes")
	var first := wellbeing.joy
	wellbeing.add_joy("ball", 6)
	wellbeing.add_joy("ball", 6)
	check(is_equal_approx(wellbeing.joy, first + 6), "click repetition cannot farm joy")
	wellbeing.advance(30, true)
	first = wellbeing.joy
	wellbeing.add_joy("ball", 6)
	check(is_equal_approx(wellbeing.joy, first + 3), "same activity has diminishing joy")
	for key in wellbeing.parts: wellbeing.parts[key] = 10.0
	wellbeing.joy = 0
	wellbeing.comfort()
	check(WellbeingSystem.state(wellbeing.score()) == 2, "one cuddle comforts even a very sad dog")
	wellbeing.begin(pet)
	first = wellbeing.score()
	NeedsSystem.change(pet, {"contact": -10})
	wellbeing.observe(pet)
	check(wellbeing.score() < first, "foreground need changes affect emotion")
	NeedsSystem.change(pet, {"contact": 15})
	wellbeing.observe(pet)
	check(wellbeing.score() > first, "care has immediate emotional effect")

func _test_gestures() -> void:
	var model := CuddleSystem.new()
	model.start(1)
	model.advance(60)
	check(model.distance == 0 and model.running(), "holding still cannot complete a cuddle")
	check(model.stroke(5) and model.reaction == "petted_stand", "first movement feels pleasant immediately")
	check(not model.stroke(8), "more touch events in one stroke do not stack purrs")
	model.stroke(20)
	check(model.phase == "result" and model.reaction == "tail_wag_stand", "one short stroke can complete a cuddle")
	model.advance(1)
	check(model.stroke(4) and model.phase == "result", "can keep petting after the first happy response")
	model.cancel()
	check(not model.stroke(40) and model.phase == "idle", "cancelled touch cannot reward")
	model.start(0)
	model.stroke(NAN)
	model.stroke(-2)
	check(model.distance == 0, "invalid movement ignored")

func _test_favorite_strokes() -> void:
	for spot in [CuddleSystem.EAR, CuddleSystem.CHIN]:
		var session := game()
		session.pet.personality_seed = 42 + spot
		var sounds: Array[String] = []
		var clips: Array[String] = []
		session.sound_requested.connect(func(id: String): sounds.append(id))
		session.clip_requested.connect(func(id: String): clips.append(id))
		session.stroke_in_room(5, spot)
		check(sounds == ["purr"], "a brief graze purrs without the favorite squeak")
		session.stroke_in_room(10, spot)
		session.stroke_in_room(20, spot)
		check(sounds == ["purr", "pet_happy"], "favorite spot adds a single squeak")
		check(clips == ["petted_stand" if spot == CuddleSystem.EAR else "chin_lift"], "the chosen gesture survives completion")
		session.end_room_stroke()
		var saved := session.pet.to_dict()
		session._process(0.5)
		check(not clips.has("nuzzle") and not session.busy(), "pause is optional and leaves controls free")
		session._process(0.8)
		check(clips.back() == "nuzzle" and session.pet.social == saved.social and session.pet.bond == saved.bond, "nudge has no extra reward")
		session.stroke_in_room(34, spot)
		session.end_room_stroke()
		session._process(2)
		check(clips.count("nuzzle") == 1, "consecutive cuddles do not repeat the request")
		session.free()

	var dialog := game()
	dialog.start_cuddle()
	dialog.cuddle_stroke(36, dialog.cuddle.favorite)
	dialog.end_cuddle_stroke(true)
	dialog._process(2)
	check(dialog.cuddle.reaction != "nuzzle", "cancelled touches cannot request more")
	dialog.cuddle_stroke(10, dialog.cuddle.favorite)
	dialog.end_cuddle_stroke()
	dialog._process(1.3)
	check(dialog.cuddle.reaction == "nuzzle" and dialog.cuddle.feedback.contains("jeszcze"), "favorite works inside the cuddle dialog")
	dialog.cuddle_stroke(10, CuddleSystem.BODY)
	check(dialog.cuddle.reaction == "tail_wag_stand", "new strokes interrupt the request")
	dialog.free()
	for reason in ["ill", "background", "interrupted"]:
		var room := game()
		var requests: Array[String] = []
		room.clip_requested.connect(func(id: String): requests.append(id))
		if reason == "ill": room.pet.care_episode = CareEpisode._new_state(room.pet, CareEpisode.SICK, Time.get_unix_time_from_system(), 0)
		room.stroke_in_room(36, WellbeingSystem.favorite(room.pet))
		room.end_room_stroke()
		if reason == "background": room.suspend_session()
		if reason == "interrupted": room.start_cuddle()
		room._process(1.5)
		check(not requests.has("nuzzle") and room.cuddle.reaction != "nuzzle", "nudge yields to " + reason)
		room.free()

func game() -> GameSession:
	var result := GameSession.new()
	result.pet = PetState.create(42)
	result.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	result.storage = SaveSystem.new(directory.path_join("pet.json"))
	result.wellbeing.begin(result.pet)
	result.active = true
	return result

func _test_session() -> void:
	for energy in [20, 90]:
		var sad := game()
		sad.pet.needs.energy = energy
		sad.pet.life.mood = "playful"
		sad.pet.care_episode = CareEpisode._new_state(sad.pet, CareEpisode.SAD, Time.get_unix_time_from_system(), 0)
		sad.stroke_in_room(36, CuddleSystem.BODY)
		sad.end_room_stroke()
		check(CareEpisode.kind(sad.pet).is_empty() and sad.feeling_label() == ("Markotna" if energy == 20 else "Zadowolona"), "comfort clears sadness but still signals exhaustion")
		check((sad.episode.recovery_choice == "ball") == (energy == 90), "tired dog does not promise a game after stroking")
		sad.free()
	var session := game()
	var original := session.pet.to_dict()
	check(session.start_cuddle(), "cuddle can start while awake")
	session.cuddle_stroke(4)
	session.suspend_session()
	check(session.cuddle.phase == "idle" and not session.pet.milestones.has("cuddle_favorite"), "background cancels ritual without reward")
	check(session.pet.skills == original.skills and session.pet.bond == original.bond, "cancellation preserves progress")
	session.pet.last_seen_at -= 8 * 3600
	session.resume_session()
	check(session.wellbeing.reunion_left == 60, "real resume arms a welcoming reunion")
	check(session.start_cuddle() and session.cuddle.running(), "reunion offers short cuddle")
	session.cuddle_stroke(36, WellbeingSystem.favorite(session.pet))
	check(session.pet.milestones.has("cuddle_favorite") and session.wellbeing.reunion_left == 0, "completion saves discovery and consumes reunion once")
	var saved := session.pet.to_dict()
	session.cuddle_stroke(40)
	check(session.pet.to_dict() == saved, "completion is settled once")
	var restored := session.storage.load_pet()
	check(restored.pet.milestones.has("cuddle_favorite") and WellbeingSystem.favorite(restored.pet) == WellbeingSystem.favorite(session.pet), "favorite and discovery survive restart in v17")
	for key in ["skills", "bond", "bond_progress", "photos", "decor", "personality_seed", "traits", "exploration", "adventure"]:
		check(session.pet.to_dict()[key] == original[key], "cuddle preserves " + key)
	session.cancel_cuddle()
	session.pet.resting = true
	check(not session.start_cuddle(), "cuddle never wakes sleeping dog")
	session.pet.resting = false
	session.start_cuddle()
	session.local_clock = func(): return 100 * 86400.0 + 13 * 3600
	session._tick_rhythm(0.1)
	check(not session.cuddle.running(), "scheduled sleep can interrupt cuddle")
	session.free()
	var failed_save := game()
	failed_save.storage = FailingSave.new(directory.path_join("failing.json"))
	original = failed_save.pet.to_dict()
	failed_save.start_cuddle()
	failed_save.cuddle_stroke(36)
	check(failed_save.pet.to_dict() == original, "failed save rolls back every pet field")
	check(not failed_save.pet.milestones.has("cuddle_favorite"), "failed save does not announce a discovery")
	failed_save.free()

	var play_session := game()
	play_session.wellbeing.lonely_seconds = 14400
	play_session.play.start("tug")
	play_session.play.phase = "result"
	play_session._settle_touch_game()
	check(play_session.wellbeing.lonely_seconds == 14400, "unattended round cannot erase longing")
	play_session.play.tug_demo_seen = true
	play_session.play.start("tug")
	play_session.play_press(Vector2(0.6, 0.54))
	play_session.play_release(Vector2(0.85, 0.54))
	play_session.play.phase = "result"
	play_session._settle_touch_game()
	check(play_session.wellbeing.lonely_seconds == 0, "participating in a finished round comforts dog")
	play_session.free()
	var meal := game()
	meal.wellbeing.lonely_seconds = WellbeingSystem.SAD_AFTER
	meal.pet.needs.fullness = 20.0
	check(meal.act("feed") and meal.wellbeing.label() == "Stęskniona", "walking to the bowl is not yet a shared meal")
	meal.arrive_at(meal._approach_token)
	check(meal.wellbeing.label() == "Stęskniona" and meal.storage.load_pet().pet.emotion.lonely == WellbeingSystem.SAD_AFTER - 900, "completing genuinely needed care softens and persists relief")
	meal._apply_care_effects("clean", {"hygiene": 25.0}, false)
	check(meal.wellbeing.lonely_seconds == WellbeingSystem.SAD_AFTER - 900, "autonomous care cannot substitute for company")
	meal.free()

func _test_short_return() -> void:
	var s := game()
	for key in PetState.NEED_KEYS: s.pet.needs[key] = 90.0
	s.wellbeing.lonely_seconds = WellbeingSystem.SAD_AFTER
	s.suspend_session()
	var saved: PetState = s.storage.load_pet().pet
	var seen: float = saved.last_seen_at
	var emotion_at: float = saved.emotion.at
	s.flush()
	saved = s.storage.load_pet().pet
	check(saved.last_seen_at == seen and saved.emotion.at == emotion_at, "late focus-out cannot move the watermark while suspended")
	s.resume_session()
	var voice := CompanionVoice.new()
	s.attention_available = false
	for tick in 9: s._process(1.0)
	check(s.invitation.is_empty(), "time in a dialog cannot spend the first offer")
	s.attention_available = true
	for tick in 7: s._process(1.0)
	check(s.invitation.is_empty(), "short visit begins with time to see the dog")
	s._process(1.0)
	var offered: String = s.invitation.get("kind", "")
	check(offered in ["ball", "tug", "cups"] and voice.describe(s).action == "invite:" + offered, "after eight eligible seconds the rested dog missing company offers a concrete game")
	var score := s.wellbeing.score()
	s.decline_invitation()
	check(s.wellbeing.score() == score and voice.describe(s).action.is_empty(), "later preserves mood and immediately gives the dog a quiet break")
	s.suspend_session()
	s.resume_session()
	for tick in 10: s._process(1.0)
	check(s.invitation.is_empty(), "rapid reopen cannot bypass a real offer cooldown")
	var store_path := s.storage.path
	s.free()
	var cold := GameSession.new()
	cold.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	cold.start(store_path)
	for tick in 9: cold._process(1.0)
	check(cold.wellbeing.label() == "Stęskniona" and cold.invitation.is_empty(), "cold launch preserves mood and a recent real offer")
	var clips: Array[String] = []
	cold.clip_requested.connect(func(clip: String): clips.append(clip))
	cold._sync_rhythm_on_return(4 * 3600)
	check(clips.back() == "sit_down" and cold.pose == "sit", "the return greeting remains the last animation requested on return")
	cold.pet.social.last_offer_at -= InitiativeSystem.OFFER_INTERVAL
	cold.pet.needs.fullness = 20
	for tick in 9: cold._process(1.0)
	check(cold.invitation.is_empty() and voice.describe(cold).action == "feed", "real hunger is visible ahead of another play request")
	cold.pet.needs.fullness = 90
	for tick in 8: cold._process(1.0)
	check(not cold.invitation.is_empty(), "an eligible dog asks again after the need is met")
	cold.free()

func _test_gloria() -> void:
	var source := OS.get_environment("YUFRIEND_GLORIA_FIXTURE")
	if source.is_empty(): return
	var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source))
	var path := directory.path_join("gloria-copy.json")
	DirAccess.copy_absolute(source, path)
	var storage := SaveSystem.new(path)
	var loaded := storage.load_pet()
	check(loaded.writable and loaded.pet.pet_name == "Gloria", "real Gloria copy loads")
	check(storage.save_pet(loaded.pet), "real Gloria copy saves")
	var restored := storage.load_pet()
	for key in original.pet: check(JSON.parse_string(JSON.stringify(restored.pet.to_dict()))[key] == original.pet[key], "Gloria preserves " + key)
	check(SaveSystem.VERSION == 19, "save schema supports persistent illness")
	if int(original.schema_version) < SaveSystem.VERSION:
		check(FileAccess.get_sha256(path + ".v%d" % int(original.schema_version)) == FileAccess.get_sha256(source), "migration retains the complete original Gloria save")
	var wellbeing := WellbeingSystem.new()
	wellbeing.begin(restored.pet, 7 * 86400)
	wellbeing.advance(61, true)
	if int(original.schema_version) < 18:
		check(WellbeingSystem.state(wellbeing.score()) == 3, "legacy migration starts without emotional debt")
	else:
		check(is_finite(wellbeing.score()), "current Gloria emotion remains valid after loading")

func _test_hardening() -> void:
	var dog := PetState.create(42)
	var model := WellbeingSystem.new()
	model.begin(dog)
	model.save_into(dog)
	var start := 100 * 86400.0 + 6 * 3600
	dog.emotion.at = start
	dog.emotion.zone = 0.0
	dog.emotion.offset = 0
	dog.emotion.awake_until = 0.0
	dog.emotion.pause_until = start + 300
	model.begin(dog, 0, false)
	model.catch_up(dog, start + 3600, start + 3600 + 9 * 3600)
	check(is_equal_approx(model.lonely_seconds, 3300), "saved timezone and manual nap govern absence despite zone change")
	model.catch_up(dog, start + 3600, start + 3600)
	check(is_equal_approx(model.lonely_seconds, 3300), "repeated resume never counts interval twice")
	model.catch_up(dog, start - 100, start - 100)
	check(is_equal_approx(model.lonely_seconds, 3300), "clock rollback adds no emotion debt")
	var session := game()
	session.wellbeing.lonely_seconds = 14400
	check(session.flush(), "baseline state commits")
	var before := session.pet.to_dict()
	session.storage = FailingSave.new(directory.path_join("unwritable-round.json"))
	session.play.tug_demo_seen = true
	session.play.start("tug")
	session.play_press(Vector2(0.6, 0.54))
	session.play_release(Vector2(0.85, 0.54))
	session.play.phase = "result"
	session._settle_touch_game()
	check(session.pet.to_dict() == before, "failed round restores all durable pet fields")
	check(session.wellbeing.lonely_seconds == 14400, "failed round restores emotion without projecting absence again")
	var voice := CompanionVoice.new()
	session.activity = "idle"
	session.activity_left = 0
	session.pet.needs.energy = 20
	check(voice.describe(session).action == "rest", "exhaustion preempts longing")
	session.pet.needs.energy = 50
	check(voice.describe(session).action == "cuddle", "moderate energy offers quiet closeness")
	check(voice.describe(session, 31).action == "", "optional contact requests leave quiet intervals")
	var report := DiagnosticReport.export_report(session)
	check(not report.is_empty() and JSON.parse_string(report).build == ProjectSettings.get_setting("application/config/build"), "diagnostic report identifies the running build")
	check(not report.contains(session.pet.pet_id) and not report.contains(session.storage.path), "diagnostics exclude identity and local paths")
	session.free()
