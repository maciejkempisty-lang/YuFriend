extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	var s := GameSession.new()
	s.pet = PetState.create(77)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root() + "/yuf-variants-%s/pet.json" % Time.get_ticks_usec())
	s.pet.needs.energy = 95
	s.pet.needs.fullness = 95
	for key in s.pet.skills: s.pet.skills[key].mastery = 100
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	s.in_yard = true
	s.active = true
	s.wellbeing.begin(s.pet)
	s.flush()
	_course(s)
	_tug(s)
	_disk(s)
	_variants(s)
	_dance()
	_bubbles()
	s.free()
	print("PLAY VARIANTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _course(s: GameSession) -> void:
	var t := s.timed_course
	var original := s.pet.bond
	check(t.start(s), "course starts")
	t.advance(s, 3.01)
	s.destination_reached()
	t.advance(s, 3.39)
	for j in 4: s.destination_reached()
	t.advance(s, 3.39)
	s.destination_reached()
	s.destination_reached()
	t.advance(s, 4.2)
	check(t.settled and t.inputs == 0 and t.stars == 0 and t.mistakes == 3, "passive finish is a demo")
	check(not s.pet.milestones.has("timed_course") and s.pet.bond == original and not FileAccess.file_exists(s.storage.path + ".games.cfg"), "no passive milestone, record or reward")
	check(t.start(s, true), "long route starts")
	t.advance(s, 3.01)
	s.destination_reached()
	for i in 3:
		t.advance(s, 1.5)
		check(t.cue(s), "long course active cue")
		t.advance(s, 0.4)
		if i == 0:
			for j in 6: s.destination_reached()
		elif i == 1:
			s.destination_reached()
			s.destination_reached()
	t.advance(s, 0.8)
	check(t.settled and t.stars == 3 and t.tip.contains("ms"), "precision and long finish")
	check(SkillRecords.read(s.storage.path, "agility_long_clean").stars == 3 and SkillRecords.read(s.storage.path, "agility").stars == 0, "course records separate")

func _tug(s: GameSession) -> void:
	var sounds := []
	s.sound_requested.connect(func(event): sounds.append(event))
	TugRecord.write(s.storage.path, 5, true)
	check(s.start_touch_game("tug"), "classic rope available")
	s.play_press(s.play.tug_handle)
	s.play_move(Vector2(0.82, 0.54))
	s.play_release(Vector2(0.82, 0.54))
	s.play.advance(21)
	s._settle_touch_game()
	check(s.play.tug_good == 0 and not s.play.success and not sounds.has("success"), "an early tug does not play a victory sound")
	check(s.start_touch_game("tug_alt") and s.play.tug_best == 0, "fresh alternate record")
	var timings := {}
	for i in 5:
		var g := s.play
		timings[g.pull_seconds] = true
		s.play_press(g.tug_handle)
		s.play_move(Vector2(0.82, 0.54))
		g.advance(g.pull_seconds - g.elapsed + 0.01)
		check(g.phase == "warning", "honest warning")
		s.play_release(g.tug_handle)
		g.advance(1.995)
	s._settle_touch_game()
	check(timings.size() >= 2 and s.play.tug_good == 5 and s.play.success, "varied pulls remain fair")
	check(TugRecord.read(s.storage.path, true).best == 5 and TugRecord.read(s.storage.path).best == 5, "both rope records persist")
	s.cancel_touch_game()

func _disk(s: GameSession) -> void:
	var g := s.play
	check(s.start_touch_game("frisbee"), "disc begins")
	for i in 5:
		g.wind = 0
		s.play_press(Vector2(0.25, 0.5))
		s.play_release(Vector2(0.75, 0.5))
		g.advance([0.2, 2.25, 0.7, 1.332, 1.332][i])
		if i != 2: s.play_cue()
		g.advance(g.flight_duration() - g.elapsed + 0.1)
		check(g.feedback.contains(["Za wcześnie", "Za późno", "Skacz", "Idealny", "Idealny"][i]), "coaching by error direction " + str(i))
		g.advance(0.85)
	s._settle_touch_game()
	check(g.score == 4 and g.best_streak == 2, "streak and series")
	var before := s.pet.to_dict()
	var record := FileAccess.get_sha256(s.storage.path + ".games.cfg")
	check(s.start_touch_game("frisbee", {"shot": g.last_miss}), "same throw can be repeated")
	check(g.phase == "practice" and g.wind == 0 and g.disk_power == 0.5, "same power and wind")
	check(not g.jumped and g.shot_score == 0, "drill forgets the previous jump")
	s.play_cue()
	g.advance(4)
	s._settle_touch_game()
	check(g.settled and not g.success and g.score == 0 and g.feedback.contains("Skacz"), "no automatic jump when repeating")
	check(s.start_touch_game("frisbee", {"shot": g.last_throw}), "practice can be repeated after missing")
	s.play_cue()
	g.advance(1.332)
	s.play_cue()
	g.advance(3)
	s._settle_touch_game()
	check(g.settled and g.success and g.score == 2, "drill plays one throw")
	check(s.pet.to_dict() == before and FileAccess.get_sha256(s.storage.path + ".games.cfg") == record, "drill does not modify results")
	s.cancel_touch_game()

func _variants(s: GameSession) -> void:
	var g := s.play
	for mode in ["tag_alt", "bubbles_alt"]:
		s.in_yard = false
		check(not s.start_touch_game(mode), "no outdoor variant in room")
		s.in_yard = true
		check(s.start_touch_game(mode) and g.record_key() == mode, "variant starts with own record key")
		if mode == "tag_alt":
			g.advance(1.81)
			check(g.phase == "bow", "first invitation is genuine")
			g.advance(1.51)
			check(g.tag_target == 0.5, "alternate track returns to center")
			g.press(Vector2(g.tag_x, 0.60))
			g.release(Vector2(g.tag_x, 0.60))
			check(g.hint().contains("Unik"), "miss feedback is visible")
		s.cancel_touch_game()
	check(s.start_touch_game("passes"), "start passes")
	var yard := s.pet.yard_record
	for i in 3:
		s.play_press(g.passes.ORIGIN)
		s.play_release(g.passes.target(), true)
		check(g.phase == "aim", "cancelled pass does not count")
		s.play_press(g.passes.ORIGIN)
		s.play_release(g.passes.target())
		check(g.phase == "return", "pass flies")
		g.advance(1.8)
	s._settle_touch_game()
	check(s.pet.social.activities.counts.get("ball", 0) == 1 and not s.pet.social.activities.counts.has("passes"), "passes feed the v19 ball preference once")
	check(g.score == 3 and SkillRecords.read(s.storage.path, "passes").score == 3 and s.pet.yard_record == yard, "accuracy separate from distance")
	s.cancel_touch_game()
	for stage in 3:
		check(s.start_touch_game("cups2") and g.level == stage, "cup difficulty increases")
		g.advance(6)
		s.play_press(g.cup_point(g.treat_cup))
		s.play_release(g.cup_point(g.treat_cup))
	s.cancel_touch_game()
	check(s.start_touch_game("cups2", {"level": 2}) and g.level == 2 and g.swaps_left == 5, "return to learned level")
	g.advance(6)
	g.small_hint()
	check(g.eliminated != g.treat_cup and not g.assisted, "partial hint excludes empty cup")
	s.play_press(g.cup_point(g.eliminated))
	s.play_release(g.cup_point(g.eliminated))
	check(g.phase == "guess", "excluded choice blocked")
	s.play_cue()
	check(g.phase == "hint", "full hint remains available")
	s.cancel_touch_game()

func _dance() -> void:
	var g := SkillPlaySystem.new()
	g.dance_skills.assign(["sit", "paw", "lie", "bow", "spin", "roll"])
	var dances := {}
	for i in range(1, 101):
		g.start("freestyle", i)
		dances[str(g.dance_notes)] = true
	check(dances.size() > 5, "varied known choreography")
	for count in [4, 8, 12]:
		g.start("freestyle", 1)
		g.set_dance(count, "bow")
		check(g.dance_notes[-1] == "bow" and g.dance_duration() == count * 5, "select length and finale")
		g.cue()
		for j in count:
			g.advance(g.dance_note_time(j) - g.total)
			g.cue()
			g.advance(0.05)
			g.cue()
		g.advance(2)
		check(g.stars == 3, "double taps do not burn future notes")

func _bubbles() -> void:
	for i in 101:
		var b := BubblePlay.new()
		var wind := -1.0 + 0.02 * i
		b.start(wind, true)
		for j in 10:
			var spot := b.goal() / b.WORLD
			b.press(spot)
			b.advance(0.9)
			b.release(spot)
			b.advance(1.7)
		b.advance(30)
		check(b.score == 12, "both alternating goals reachable in wind " + str(i))
		b.start(wind, true)
		for j in 10:
			var center := Vector2(0.5, 0.70)
			b.press(center)
			b.advance(1.21)
			b.release(center)
			b.advance(0.32)
		b.advance(30)
		check(b.score == 0, "standing still cannot win side game")
