extends SceneTree
var root_dir := preload("res://tests/helper_paths.gd").data_root().path_join("short-visit-%d" % Time.get_ticks_usec())
var local := 100 * 86400.0 + 12 * 3600
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func game(name: String) -> GameSession:
	var s := GameSession.new()
	s.local_clock = func(): return local
	s.start(root_dir.path_join(name).path_join("pet.json"))
	s.pet.skills.sit.mastery = 100
	s.pet.pet_name = "Luna"
	s.player_activity()
	s._brain_left = INF
	return s

func _initialize() -> void:
	var s := game("invites")
	check(s.offer_initiative("ball") and s.start_touch_game("freestyle"), "another game replaces ball")
	check(s.pet.social.responses.ball.accepted == 0 and s.pet.social.responses.ball.declined == 0, "dance never answers ball")
	s.play_cue()
	s.play.advance(26)
	s._settle_touch_game()
	check(not s.pet.social.has("activities") and not s.pet.milestones.has("touch_play_freestyle"), "starting a clock does not teach a favorite")
	s.free()
	s = game("cups")
	s.wellbeing.lonely_seconds = 5000
	check(s.start_touch_game("cups2"), "cups enter")
	s.play.advance(20)
	check(s.play.phase == "ready" and s.play.total == 0, "cups wait for explicit start")
	s.play_cue()
	s.play_press(Vector2(0.01, 0.01))
	s.play_release(Vector2(0.01, 0.01), true)
	s.play.advance(91)
	s._settle_touch_game()
	check(not s.play.settled and s.play.phase == "guess" and s.wellbeing.lonely_seconds == 5000 and not s.pet.social.has("activities") and s.pet.social.games.cups == 0, "no comfort or game history without a guess")
	s.cancel_touch_game()
	check(s.start_touch_game("cups2"), "second game")
	for i in 3:
		if i: s.play_cue()
		s.play_cue()
		s.play.advance(8)
		var point := s.play.cup_point((s.play.treat_cup+1)%3)
		s.play_press(point)
		s.play_release(point)
		s.play.advance(1.5)
		s._settle_touch_game()
		if i < 2: check(s.wellbeing.lonely_seconds == 5000, "no comfort before full session")
	check(not s.play.success and s.wellbeing.lonely_seconds == 0 and s.storage.load_pet().pet.social.activities.counts.cups2 == 1, "wrong but real guess counts")
	s.free()
	for kind in ["tug", "cups", "bubbles", "freestyle"]:
		s = game("sleep-" + kind)
		if kind == "bubbles": s.change_yard(true)
		check(s.start_touch_game(kind), "instructions available " + kind)
		s.attention_available = false
		s._process(40)
		check(s.play.kind == kind and s.pregame_idle == 0, "no deadline before bedtime")
		local += 3600
		for i in 16: s._process(1)
		check(s.pregame_idle >= GameSession.PREGAME_WARNING and s.play.kind == kind, "warn before sleep " + kind)
		for i in 50:
			s._process(1)
			if not s._sequence_id.is_empty() and s.activity == "walk": s.destination_reached()
		check(s.play.kind.is_empty() and s.is_sleeping() and not s.pet.social.has("activities"), "sleep without scoring %s (%s, %s, %s, %.1f, %s)" % [kind, s.play.phase, s.activity, s._sequence_id, s._bedtime_seconds, s.pet.rhythm])
		s.free()
		local -= 3600
	s = game("hide")
	s.change_yard(true)
	s.start_hide("dog", 2)
	s._tick_hide(1.3)
	s.choose_hide_bush(s.hide_game.hiding_spot)
	s._process(1.6)
	var p: PetState = s.storage.load_pet().pet
	check(SharedActivities.quiet(p) and not s.offer_initiative("yard_ball"), "yard hide starts quiet period")
	if p.social.has("activities"):
		var until := float(p.social.activities.quiet_until)
		check(SharedActivities.quiet(p, until - 1) and not SharedActivities.quiet(p, until), "180s boundary")
	check(s.start_touch_game("cups"), "player can still play")
	s.free()
	s = game("favorite-stroke")
	s.start_cuddle()
	s.cuddle_stroke(36, CuddleSystem.BODY)
	check(s.cuddle.settled and not s.pet.milestones.has("cuddle_favorite"), "body comforts without discovering a favorite")
	s.free()
	var pet := PetState.create(60)
	for offset in [-30, 0, 90, 180]:
		pet.rhythm.offset_minutes = offset
		var wrong := 0
		for minute in 1440:
			var at := 100*86400.0 + minute*60
			pet.resting = DailyRhythm.should_sleep(pet, at)
			if pet.resting and TodayPlan.suggestions(pet, at).any(func(item): return item.id not in ["wake","album"]): wrong += 1
		check(wrong == 0, "no inaccessible shortcuts across a full day, offset %d" % offset)
	print("SHORT VISIT RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
