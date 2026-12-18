extends SceneTree

class FailingSave extends SaveSystem:
	func save_pet(_pet: PetState) -> bool: return false

var passed := 0
var failed := 0
var serial := 0
func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func game() -> GameSession:
	serial += 1
	var s := GameSession.new()
	s.pet = PetState.create(42)
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root().path_join("shared-%d-%d/pet.json" % [Time.get_ticks_usec(), serial]))
	s.wellbeing.begin(s.pet)
	s.active = true
	s.flush()
	return s

func _initialize() -> void:
	_test_initiative()
	var dog := PetState.create(42)
	check(SharedActivities.favorite(dog).is_empty(), "legacy dog has no invented favorite")
	for index in 3: SharedActivities.record(dog, "ball", 1000 + index * 60)
	check(SharedActivities.favorite(dog) == "ball", "three completed sessions teach favorite")
	check(PetState.from_dict(dog.to_dict()).social == dog.social, "preferences survive save roundtrip")
	check(InitiativeSystem.weights(dog, false, 1120).ball == 0, "last completed activity is not immediately proposed again")
	SharedActivities.record(dog, "cuddle", 1300)
	check(InitiativeSystem.weights(dog).ball > 0 and InitiativeSystem.weights(dog, false, 1300).cuddle == 0, "favorite returns after another shared activity")
	var mix := PetState.create(130)
	SharedActivities.record(mix, "tug", 1000)
	mix.social.activities.erase("counted_at")
	SharedActivities.record(mix, "cups", 1020)
	SharedActivities.record(mix, "tug", 1025)
	check(mix.social.activities.counts == {"tug": 1, "cups": 1}, "A/B/A in 25s counts each kind once even on legacy memory")
	SharedActivities.record(mix, "tug", 1030)
	check(mix.social.activities.counts.tug == 2, "30s per game is enough")
	InitiativeSystem.record(mix, "cups", "ignored", 1050)
	var early := InitiativeSystem.weights(mix, false, 1100)
	var later := InitiativeSystem.weights(mix, false, 1400)
	var distant := InitiativeSystem.weights(mix, false, 1050 + 3 * 86400)
	for key in ["tug", "cups"]:
		check(early[key] == 0 and later[key] > 0 and later[key] < distant[key] and distant[key] == InitiativeSystem.weights(mix, false, 1650)[key], "gradual return of " + key)
	check(InitiativeSystem.weights(dog, true, 1300).cuddle > 0, "last gentle choice is never removed")
	for invalid_time in [-1.0, INF, "yesterday"]:
		var corrupt := mix.to_dict()
		corrupt.social.activities.counted_at.tug = invalid_time
		check(PetState.from_dict(corrupt) == null, "reject malformed learning time")
	var before := dog.to_dict()
	InitiativeSystem.record(dog, "ball", "declined", 1400)
	check(dog.needs == before.needs and dog.bond == before.bond and dog.social.activities == before.social.activities, "declining never changes mood needs bond or learned favorite")
	check(SharedActivities.quiet(dog, 1479) and not SharedActivities.quiet(dog, 1480), "quiet interval has a precise end")
	var invalid := dog.to_dict()
	invalid.social.activities.counts.ball = -1
	check(PetState.from_dict(invalid) == null, "corrupt preference memory is rejected")
	for kind in PetState.PLAY_KEYS + SkillPlaySystem.EXTRA:
		var s := game()
		var baseline := s.pet.to_dict()
		s.play.dance_skills.assign(["sit"])
		s.play.start(kind)
		s.cancel_touch_game()
		check(s.pet.to_dict() == baseline, kind + " cancellation grants nothing")
		s.play.dance_skills.assign(["sit"])
		s.play.start(kind)
		s.suspend_session()
		check(s.play.kind.is_empty() and not s.pet.social.has("activities"), kind + " background cancels without learning")
		s.suspended = false
		s.play.dance_skills.assign(["sit"])
		s.play.start(kind)
		s._emotional_play_engaged = true
		if kind == "passes": s.play.rounds = 3
		s.play.phase = "result"
		s._settle_touch_game()
		# Three passes trains the same ball preference in v19. Its accuracy
		# record is separate so older readers can still load the main save.
		var activity: String = "ball" if kind == "passes" else kind
		check(int(s.pet.social.get("activities", {}).get("counts", {}).get(activity, 0)) == 1, kind + " completion is learned")
		var settled := s.pet.to_dict()
		s._settle_touch_game()
		check(s.pet.to_dict() == settled, kind + " duplicate callback grants nothing twice")
		check(s.storage.load_pet().pet.social.activities.counts == s.pet.social.activities.counts and s.storage.load_pet().pet.social.activities.recent == s.pet.social.activities.recent, kind + " learned activity is durable")
		check(not s.offer_initiative("cuddle"), kind + " quiet period blocks automatic invitations")
		s.play.reset()
		s.activity = "idle"
		s.activity_left = 0
		check(CompanionVoice.new().describe(s).action.is_empty(), kind + " completion leaves a peaceful message")
		s.storage = FailingSave.new(s.storage.path)
		baseline = s.pet.to_dict()
		s.play.dance_skills.assign(["sit"])
		s.play.start(kind)
		s._emotional_play_engaged = true
		if kind == "passes": s.play.rounds = 3
		s.play.phase = "result"
		s._settle_touch_game()
		check(s.pet.to_dict() == baseline, kind + " failed save rolls back every reward and memory")
		s.free()
	print("SHARED ACTIVITIES: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_initiative() -> void:
	var s := game()
	s.pet.life.quirks = ["toy_sorter", "window_watch", "dream_runner"]
	s.pet.needs.contact = 80
	s.pet.life.mood = "calm"
	var local := s._local_now()
	for i in 4: SharedActivities.record(s.pet, "cuddle", 1000 + i * 60)
	for i in 3: SharedActivities.record(s.pet, "tug", 2000 + i * 60)
	check(SharedActivities.after_comfort(s.pet, local) == "cuddle", "learned closeness takes priority on a calm day")
	s.pet.life.mood = "playful"
	check(SharedActivities.after_comfort(s.pet, local) == "tug", "playful mood picks the familiar rope")
	s.pet.needs.energy = 40
	check(SharedActivities.after_comfort(s.pet, local) == "rest", "fatigue precedes even a favourite game")
	s.pet.needs.energy = 90
	check(SharedActivities.after_comfort(s.pet, local - 10 * 3600) == "rest", "night leaves the toys alone")
	var baseline := s.pet.to_dict()
	s._start_behavior("ball")
	s.destination_reached()
	check(s.carried_toy == "tug" and not s.busy() and not s.offer_initiative("cups"), "dog fetches its own favourite without another invitation")
	s.destination_reached()
	check(s.carried_toy.is_empty() and s.pet.to_dict() == baseline, "autonomous delivery grants no reward or additional play")
	s._start_behavior("toys")
	s.destination_reached()
	for i in 3: s._advance_behavior()
	check(s.carried_toy == "tug" and not s.busy(), "sorter carries a rope away from the basket")
	s.destination_reached()
	s.destination_reached()
	check(s.carried_toy == "" and s.pet.to_dict() == baseline, "sorter puts the rope back without a task")
	var patrol := BehaviorSystem.steps("window", s.pet, true)
	check(patrol.filter(func(step): return step.get("clip") == "head_tilt_stand").size() == 2 and not patrol.any(func(step): return step.get("clip") == "bark_stand"), "second look at the window stays quiet")
	s.episode.queue_recovery(s)
	s.suspend_session()
	check(s.episode.recovery_choice.is_empty() and s.carried_toy.is_empty(), "background discards pending gesture")
	s.free()
