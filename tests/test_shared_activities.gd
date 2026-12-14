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
	var dog := PetState.create(42)
	check(SharedActivities.favorite(dog).is_empty(), "legacy dog has no invented favorite")
	for index in 3: SharedActivities.record(dog, "ball", 1000 + index * 60)
	check(SharedActivities.favorite(dog) == "ball", "three completed sessions teach favorite")
	check(PetState.from_dict(dog.to_dict()).social == dog.social, "preferences survive save roundtrip")
	check(InitiativeSystem.weights(dog).ball == 0, "last completed activity is not immediately proposed again")
	SharedActivities.record(dog, "cuddle", 1300)
	check(InitiativeSystem.weights(dog).ball > 0 and InitiativeSystem.weights(dog).cuddle == 0, "favorite returns after another shared activity")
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
		s.play.phase = "result"
		s._settle_touch_game()
		check(int(s.pet.social.get("activities", {}).get("counts", {}).get(kind, 0)) == 1, kind + " completion is learned")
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
		s.play.phase = "result"
		s._settle_touch_game()
		check(s.pet.to_dict() == baseline, kind + " failed save rolls back every reward and memory")
		s.free()
	print("SHARED ACTIVITIES: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
