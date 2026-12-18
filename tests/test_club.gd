extends SceneTree

const N := preload("res://scripts/systems/neighborhood.gd")
const Lesson := preload("res://scripts/systems/academy_lesson.gd")
class FailedStorage extends SaveSystem:
	func save_pet(_pet: PetState) -> bool:
		return false

var passed := 0
var failed := 0
var day := 100
var s := GameSession.new()
var r := s.club

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func fresh() -> void:
	r.abort(s)
	s.pet.fatigue = 0
	s.pet.needs.energy = 95.0
	s.pet.needs.fullness = 95.0
	s.pet.social.last_reward_at = 0

func gesture() -> void:
	var l := r.lesson
	if l.key in Lesson.CASES:
		r.choose(l.key)
	elif not l.points.is_empty():
		r.touch("down", l.points[0])
		for p in l.points: r.touch("move", p)
		r.touch("up", l.points.back())
	elif l.key == "leave":
		r.touch("down", Lesson.HOLD)
		for i in 12: r.advance(s, 0.11)
		r.touch("up", Lesson.HOLD)
	elif l.key == "five":
		r.advance(s, 0.9)
		r.touch("down", Lesson.PAW)
		r.touch("up", Lesson.PAW)
	else:
		if l.key == "find":
			r.touch("down", Lesson.SAMPLE)
			r.touch("up", Lesson.SAMPLE)
		r.touch("down", l.spot(l.target))
		r.touch("up", l.spot(l.target))

func solve() -> bool:
	for i in 60:
		match r.phase:
			"movie", "watch": r.advance(s, 2.1)
			"greet", "bow": r.choose("bow")
			"rush": r.choose("stay")
			"free": r.choose("go")
			"bring": r.choose("come")
			"pass":
				r.touch("down", r.ORIGIN)
				r.touch("cancel", Vector2.ZERO)
				r.touch("up", r.GOAL)
				check(r.phase == "pass" and not r.held, "canceled drag cannot become a pass")
				r.touch("down", r.ORIGIN)
				r.touch("up", r.GOAL)
			"imitate": r.choose(r.sequence[r.index])
			"lead": r.choose(r.MIRROR[r.index])
			"race":
				r.advance(s, r.window() * 0.61)
				r.choose(r.sequence[r.turn])
			"scent": r.choose(str(r.sequence[r.turn]))
			"search", "flower", "seed": r.choose(str(r.clue))
			"cover": r.choose("1")
			"pull", "relax":
				r.advance(s, r.duration + 0.01)
				r.choose(r.phase)
			"lesson": gesture()
			"parcel": r.choose("sit")
			"accept": r.choose("take")
			"water": r.choose("water")
			"song": r.choose("beat")
			"rest": r.choose("lie")
			"cat": r.choose("wait")
			"praise": return true
			_: return false
	return false

func finish(label: String) -> void:
	check(solve(), label + " reaches praise: " + r.phase)
	check(r.praise(s), label + " saves once: " + s.storage.last_error)
	var snapshot := s.pet.to_dict()
	check(not r.praise(s) and snapshot == s.pet.to_dict(), label + " duplicate callback ignored")
	r.abort(s)

func friendships() -> void:
	var prior := s.pet.to_dict()
	for guest in N.ALL: N.describe(s.pet, guest)
	for game in N.GAMES: N.record(s.pet, game)
	for key in N.COMMANDS: N.stage(s.pet, key)
	check(s.pet.to_dict() == prior and not s.pet.social.has("neighborhood"), "v19 read has no side effects")
	var visits := []
	for i in (3 + 2*N.NEW.size()):
		s.visitors.begin_visit()
		s.visitors.advance(s, 16)
		visits.append(s.visitors.kind)
		s.visitors.finish(s, "")
	check(visits.slice(0, 3) == YardVisitors.KINDS, "first visits stay familiar")
	for k in N.ALL: check(k in visits, "not starved " + k)
	check(s.pet.yard_routines.visitor_next < 3, "classic rotation stays valid")
	for i in 3: s.pet.remember("visitor_cat_calm_%d" % (day - 2 + i), "Kot", "Wspólny dzień")
	s.pet.remember("visitor_cat_friend", "Kot", "Przyjaciel")
	check(N.level(s.pet, "cat") == 3, "old friend still recognized")
	N.meet(s.pet, "cat", s._local_now(), "lesson")
	check(N.level(s.pet, "cat") == 3 and N.friend(s.pet, "cat").days == 3, "old day not counted twice")
	for delta in [0, 0, -1, 1, 2, 3, 4]:
		N.meet(s.pet, "luna", s._local_now() + delta * 86400, "meet")
		check(N.level(s.pet, "luna") == clampi(delta + 1, 1, 3), "distinct days only")
	check(not r.start(s, "ritual", "luna"), "needs a shared activity")
	day += 4
	for k in N.ALL:
		fresh()
		check(r.start(s, "meet", k), k + " meeting")
		finish(k)
		check(N.level(s.pet, k) > 0, k + " friend recognized")
	check(VisitorMemory.level(s.pet, "bird") == 1, "old milestone updated through new panel")
	check(not r.start(s, "rope", "cat") and not r.start(s, "bad", "luna"), "invalid guest/game rejected")

func games() -> void:
	for game in N.GAMES:
		for reverse in [false, true]:
			fresh()
			check(r.start(s, game, "luna", false, "", reverse, 36), "start " + game)
			check(s.busy() and not r.start(s, game, "figa"), "one active round")
			if game == "mirror": check(r.phase == ("lead" if reverse else "watch"), "mirror roles")
			if game == "seek": check(r.phase == ("cover" if reverse else "search"), "seek roles")
			finish(game)
			var rec := N.record(s.pet, game)
			check(rec.plays == (2 if reverse else 1) and rec.best == 5 and rec.level == (3 if reverse else 2), game + " adapts and remembers")
			if game == "relay": check(s.pet.skills.stay.mastery > 92, "stay has practical impact")
	check(N.level(s.pet, "luna") == 4 and N.favorite(s.pet) == "luna", "favorite and fifth day")
	check(r.start(s, "ritual", "luna"), "ritual unlocked")
	finish("ritual")
	check(s.pet.milestones.has("ritual_luna"), "ritual memory")
	fresh()
	r.start(s, "race", "figa", false)
	r.choose(r.sequence[0])
	check(r.turn == 0 and r.mistakes == 1, "early race gesture")
	r.choose("help")
	r.advance(s, 15)
	check(r.calm and r.mistakes == 1, "slowdown stops timeout")
	finish("assisted race")
	check(N.record(s.pet, "race").best == 5, "assistance preserves high score")
	var bond := s.pet.bond
	var skills := s.pet.skills.duplicate(true)
	r.start(s, "relay", "figa")
	finish("cooldown")
	check(s.pet.bond == bond and s.pet.skills == skills, "single play reward within cooldown")
	r.start(s, "rope", "figa", false)
	r.choose("relax")
	check(r.phase == "pull" and r.mistakes == 1, "tug starts with pull")
	r.advance(s, r.duration + 0.01)
	check(r.hint().contains("Pociągnij"), "new cue replaces warning")
	r.abort(s)

func academy() -> void:
	fresh()
	s.in_yard = false
	s.training_view_active = true
	var relations: Dictionary = N.data(s.pet).friends.duplicate(true)
	r.start(s, "lesson", "figa", true, "weave")
	r.touch("down", r.lesson.points[0])
	r.touch("up", r.lesson.points.back())
	check(r.phase == "lesson" and not r.lesson.done, "no skipping gates")
	r.choose("assist")
	finish("first assistance")
	check(N.stage(s.pet, "weave") == 1, "initial stage with assistance")
	r.start(s, "lesson", "figa", true, "weave")
	r.choose("assist")
	finish("second assistance")
	check(N.stage(s.pet, "weave") == 1, "repeat assistance cannot advance")
	fresh()
	r.start(s, "lesson", "figa", true, "drop")
	r.touch("down", Lesson.BALL)
	r.lesson.spread(0.3)
	r.touch("up", Lesson.BALL)
	check(r.phase == "movie", "two-finger release")
	r.abort(s)
	r.start(s, "lesson", "figa", true, "leave")
	r.touch("down", Lesson.HOLD)
	r.advance(s, 5)
	r.touch("up", Lesson.HOLD)
	check(r.phase == "lesson", "single stall cannot qualify as a hold")
	r.abort(s)
	for key in N.COMMANDS.keys() + PetState.TRICK_KEYS:
		var initial := N.stage(s.pet, key)
		for step in range(initial, 4):
			fresh()
			check(r.start(s, "lesson", "figa", true, key, false, step + 1), "start lesson " + key)
			check(r.lesson.chain == (step == 3), "two movements at final level")
			finish(key + " stage " + str(step + 1))
			check(N.stage(s.pet, key) == step + 1, "progress " + key)
		check(s.pet.milestones.has("academy_" + key), "mastery memory " + key)
	check(N.data(s.pet).friends == relations, "at-home lessons do not award visits")
	var loaded := s.storage.load_pet()
	check(loaded.status == "loaded" and loaded.writable, "save reopens")
	check(N.data(loaded.pet) == N.data(s.pet), "neighborhood round trip")
	check(loaded.pet.skills == s.pet.skills and loaded.pet.milestones == s.pet.milestones, "existing progress reloads")
	for invalid in [{"academy": {"heel": 5}}, {"friends": {"x": {}}}, {"next": N.NEW.size()}, {"turn": 1}, {"records": {"race": {"best": 6, "level": 1, "plays": 1}}}]:
		var data := s.pet.social.duplicate(true)
		data.neighborhood = invalid
		check(not PetState.valid_social(data), "invalid extension rejected")

func rituals() -> void:
	s.training_view_active = false
	s.in_yard = true
	for guest in N.ALL:
		for i in 5: N.meet(s.pet, guest, s._local_now() + 86400 * (i + 1), "lesson")
		fresh()
		check(r.start(s, "ritual", guest), "special moment " + guest)
		finish("ritual " + guest)
		check(s.pet.milestones.has("ritual_" + guest), "memory " + guest)

func interruptions() -> void:
	fresh()
	s.training_view_active = false
	s.in_yard = true
	s.pet.resting = true
	check(not r.start(s, "seek", "luna"), "sleep protected")
	s.pet.resting = false
	s.pet.fatigue = 76
	check(not r.start(s, "race", "figa"), "rest protected")
	s.pet.fatigue = 0
	s.pet.care_episode = {"kind": CareEpisode.SICK, "stage": 0}
	check(not r.start(s, "race", "figa"), "sickness protected")
	s.pet.care_episode = {}
	for need in ["fullness", "hygiene"]:
		s.pet.needs[need] = 25.1
		check(r.start(s, "trail", "bruno") and solve(), "ready until praise "+need)
		s.pet.needs[need] = 25.0
		check(r.praise(s) and not r.praise(s), "one valid praise on threshold "+need)
		s.pet.needs[need] = 25.0
		check(not r.start(s, "trail", "bruno"), "care before another round "+need)
		s.pet.needs[need] = 95.0
	var before := s.pet.to_dict()
	r.start(s, "trail", "bruno")
	check(solve(), "trail to praise")
	var original := s.pet
	s.pet = PetState.create(57)
	check(not r.praise(s), "cannot reward another dog")
	s.pet = original
	var source := s.storage
	s.storage = SaveSystem.new(source.path + ".trial")
	check(not r.praise(s), "cannot reward trial with the same dog ID")
	s.storage = source
	r.abort(s)
	check(s.pet.to_dict() == before, "aborting before praise is free")
	r.start(s, "trail", "bruno")
	check(solve(), "trail to failed save")
	var storage := s.storage
	s.storage = FailedStorage.new(storage.path)
	var success := r.praise(s)
	check(not success and not r.trophy and s.pet.to_dict() == before, "rejected write rolls back")
	s.storage = storage
	fresh()
	r.start(s, "seek", "figa")
	s.suspend_session()
	check(s.suspended and not r.active() and not r.praise(s), "suspending cancels round")

func _initialize() -> void:
	s.friends_enabled = true
	s.pet = PetState.create(77)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root() + "/yuf-test-club-%s/pet.json"% Time.get_ticks_usec())
	s.local_clock = func(): return day * 86400.0 + 12 * 3600
	s.active = true
	s.in_yard = true
	s.wellbeing.begin(s.pet)
	fresh()
	for k in s.pet.skills: s.pet.skills[k].mastery = 100
	s.pet.skills.stay.mastery = 92
	s.flush()
	friendships()
	games()
	academy()
	rituals()
	interruptions()
	s.free()
	print("CLUB: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
