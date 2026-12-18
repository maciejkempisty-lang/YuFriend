extends SceneTree

var passed := 0
var failed := 0
var path := preload("res://tests/helper_paths.gd").data_root().path_join("home-86-%d/pet.json" % Time.get_ticks_usec())

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	_geometry()
	_mixups()
	_trails()
	_timing()
	_session()
	print("HOME GAMES: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _home(kind: String, seed_value := 1) -> SkillPlaySystem:
	var g := SkillPlaySystem.new()
	g.dance_skills.assign(["sit", "paw", "spin", "bow", "roll", "lie"])
	g.start(kind, seed_value)
	g.prepare_home()
	return g

func _tap(g: SkillPlaySystem, point: Vector2, cancel := false) -> void:
	g.press(point)
	g.release(point, cancel)

func _geometry() -> void:
	for field in [Vector2(260, 212), Vector2(260, 277), Vector2(324, 277), Vector2(324, 346)]:
		for axis in [Vector2.RIGHT, Vector2.UP]:
			for offset in [0.98, 1.02]:
				var g := _home("passes")
				g.passes.field = field
				var target: Vector2 = g.passes.target() + axis * (offset * g.passes.radius()) / field
				g.press(g.passes.ORIGIN)
				g.release(target)
				check(g.passes.hit == (offset < 1), "visible radius on both axes at %s" % field)
	for n in range(1, 41):
		var g := _home("passes", n)
		g.passes.field = Vector2(260, 290)
		for i in 3:
			var first := g.passes.target()
			g.advance(0.7)
			var target := g.passes.target()
			check((first == target) == (i == 0) and target.x > 0.12 and target.x < 0.88, "reachable moving hoop")
			g.press(g.passes.ORIGIN)
			g.release(target, true)
			check(g.phase == "aim" and g.passes.history.is_empty() == (i == 0), "cancelled pass")
			g.press(g.passes.ORIGIN)
			g.move(target)
			g.release(target)
			g.advance(0.7)
			check(g.passes.target() == target and g.rounds == i, "target frozen until return")
			g.advance(1.05)
		check(g.stars == 3 and g.passes.centers == 3 and g.rounds == 3, "all hoops reachable")
		check(g.passes.delivered_ball(Vector2(0.45, 0.55)).is_equal_approx(g.passes.ORIGIN) and g.passes.dog().is_equal_approx(g.passes.START), "ball is back on rug clear of face")

func _mixups() -> void:
	for n in range(1, 31):
		for level in 5:
			var g := _home("cups2", n)
			g.select_cups(level)
			g.advance(100)
			check(g.phase == "ready" and g.total == 0, "read the instructions at any pace")
			for stage in 3:
				g.cue()
				g.advance(0.61)
				check(g.treat_cup in [g.swap_a, g.swap_b], "first swap carries treat")
				var seen := {}
				while g.phase == "shuffle":
					var index := g.biscuits.step
					var pair := g.biscuits.pairs[index]
					seen[pair.x + pair.y] = true
					g.advance(g.swap_duration - g.elapsed + 0.001)
					if g.phase == "shuffle":
						var next := g.biscuits.pairs[index+1]
						check(next.x + next.y != pair.x + pair.y, "no immediate reversal of slots")
				check(g.phase == "guess" and seen.size() >= 2, "mixed cups reach decision")
				var point := g.cup_point(g.treat_cup) - Vector2(0, 0.1)
				_tap(g, point, true)
				g.press(point)
				g.move(Vector2.ZERO)
				g.release(point)
				check(g.phase == "guess", "no score on cancellation or leaving cup")
				_tap(g, point)
				g.advance(1.3)
				if stage < 2:
					check(g.phase == "between" and g.score == stage+1 and not g.settled,"one answer isn't a session")
					g.cue()
			check(g.stars == 3 and g.success and g.score == 3, "all levels solvable")
	var assisted := _home("cups2")
	for i in 3:
		if i: assisted.cue()
		assisted.cue()
		assisted.advance(8)
		assisted.small_hint()
		assisted.advance(1.2)
		_tap(assisted, assisted.cup_point(assisted.eliminated))
		check(assisted.phase == "guess","excluded empty cup stays inactive")
		_tap(assisted, assisted.cup_point(assisted.treat_cup))
		assisted.advance(1.3)
	check(assisted.stars == 2 and assisted.biscuits.solo == 0, "assisted session earns two stars")

func _trails() -> void:
	for n in range(1, 28):
		var g := _home("cups", n)
		var t := g.trail
		var place := n % 3
		_tap(g, t.pad(place), true)
		check(g.phase == "hide", "cancel cannot choose the cushion")
		_tap(g, t.pad(place))
		g.cue()
		for stage in 3:
			if stage > 0: g.advance(1)
			var route := t.route.duplicate()
			check(route.size() == stage + 2 and route.back() == place, "trail ends at chosen place")
			for i in route.size():
				g.advance(t.LEAD_IN + (i + 0.3) * t.interval() - g.elapsed)
				check(t.lit_pad(g) == route[i], "visible cue matches required step")
				_tap(g, t.pad(route[i]))
			g.advance(2)
			check(g.phase == "repeat" and t.index == 0, "no early inputs")
			if stage == 1:
				_tap(g, t.pad((route[0] + 1) % 3))
				check(g.phase == "retry" and t.index == 0, "a miss replays the same route")
				g.advance(1)
				check(g.phase == "watch" and t.route == route and t.interval() > 0.8, "slower retry")
				g.advance(6)
				g.cue()
				g.advance(6)
				check(t.guided and t.lit_pad(g) == route[0], "guided next step after two attempts")
			for id in route:
				var previous := t.index
				_tap(g, t.pad(id), true)
				check(t.index == previous, "cancel does not consume step")
				_tap(g, t.pad(id))
		check(g.phase == "found" and not g.success, "praise required")
		g.cue()
		check(g.success and g.score == 2, "assistance affects only its own sequence")

func _timing() -> void:
	for fps in [24, 30, 60, 120]:
		var rope := _home("tug")
		rope.press(rope.tug_handle)
		rope.move(Vector2(0.84, 0.54))
		rope.release(rope.tug_handle)
		rope.cue()
		rope.advance(35)
		check(rope.phase == "pull" and rope.tug_round == 0, "rope waits until grabbed")
		for i in 5:
			rope.press(rope.tug_handle)
			rope.move(rope.rope.END/rope.rope.FIELD)
			for j in ceili((rope.rope.beat(rope).x+0.20)*fps): rope.advance(1.0 / fps)
			check(rope.phase == "warning", "honest release cue at %d fps" % fps)
			if i == 1:
				rope.release(rope.tug_handle, true)
				check(rope.tug_good == 1 and rope.strokes == 1 and rope.tug_round == 1 and rope.phase == "pull", "interrupted gesture costs no turn")
				rope.press(rope.tug_handle)
				rope.move(rope.rope.END / rope.rope.FIELD)
				rope.advance(rope.rope.beat(rope).x+0.25)
			rope.release(Vector2(1.2,0.65))
			for j in 2 * fps: rope.advance(1.0 / fps)
		check(rope.tug_good == 5 and rope.strokes == 5 and rope.tug_round == 5, "five shots following one cancelled drag")
		for count in [4, 8, 12]:
			var g := _home("freestyle")
			g.set_dance(count)
			check(g.dance_duration() == count * 2.5 and g.record_key() == "freestyle_%d" % (count * 5), "legacy dance history retained")
			g.cue()
			for i in count:
				var time := g.dance_note_time(i)
				while g.total + 0.00001 < time: g.advance(1.0 / fps)
				_tap(g, Vector2(0.5, 0.5), true)
				check(g.dance_index == i, "cancel cannot dance")
				_tap(g, Vector2(0.5, 0.5))
				_tap(g, Vector2(0.5, 0.5))
				check(g.dance_index == i + 1, "one note per tap")
			g.advance(2)
			check(g.stars == 3 and g.score == 2 * count, "max combo at %d fps" % fps)

func _session() -> void:
	var s := GameSession.new()
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	s.start(path)
	s.player_activity()
	s.pet.needs.energy = 90
	s.pet.needs.hygiene = 90
	s.pet.needs.fullness = 90
	s.pet.pet_name = "Gloria"
	s.pet.remember("before_play", "Wspomnienie", "Pierwsze spotkanie")
	var skills := s.pet.skills.duplicate(true)
	var initial: Dictionary = s.pet.social.games.duplicate(true)
	var bond := s.pet.bond
	var records := ConfigFile.new()
	records.set_value("freestyle_20", "score", 8)
	records.set_value("bubbles_alt", "score", 11)
	records.set_value("cups2", "score", 4)
	records.save(path + ".games.cfg")
	var hash_before := FileAccess.get_sha256(path + ".games.cfg")
	for key in ["tug_alt", "bubbles", "frisbee", "bubbles_alt", "tag", "tag_alt"]:
		check(not s.start_touch_game(key), "hidden game cannot start from home " + key)
	for key in ActivityAccess.HOME_GAMES:
		check(s.start_touch_game(key), "every home game starts with a new puppy " + key)
		s.suspend_session()
		s.resume_session()
		check(s.play.kind.is_empty() and s.pet.social.games == initial and s.pet.bond == bond, "pause without progress " + key)
	s.start_touch_game("passes")
	s.play_press(s.play.passes.ORIGIN)
	s.play_release(s.play.passes.target())
	s.play.advance(2)
	s.play.advance(100)
	s._settle_touch_game()
	check(s.play.settled and s.pet.social.games == initial and s.pet.bond == bond, "one of three passes is not a round")
	s.cancel_touch_game()
	s.start_touch_game("tug")
	s.play_press(s.play.tug_handle)
	s.play_move(Vector2(0.85, 0.54))
	s.play_release(s.play.tug_handle)
	s.play_cue()
	s.play_press(s.play.tug_handle)
	s.play_move(Vector2(0.85, 0.54))
	s.play.advance(2)
	s.play_release(s.play.tug_handle, true)
	s.play.advance(20)
	s._settle_touch_game()
	check(not s.play.settled and s.play.tug_round == 0 and s.pet.social.games == initial and s.pet.bond == bond, "cancelled rope exchange earns nothing and waits")
	s.cancel_touch_game()
	check(FileAccess.get_sha256(path + ".games.cfg") == hash_before, "no record change on interruption")
	s.start_touch_game("freestyle")
	s.play_cue()
	for i in 4:
		s.play.advance(s.play.dance_note_time(i) - s.play.total)
		s.play_press(Vector2(0.5, 0.5))
		s.play_release(Vector2(0.5, 0.5))
	s.play.advance(2)
	s._settle_touch_game()
	check(s.play.score == 8 and s.play.record_key() == "freestyle_warmup" and not s.pet.milestones.has("freestyle_full"), "warm-up has its own record")
	var once := s.pet.to_dict()
	s._settle_touch_game()
	check(s.pet.to_dict() == once, "one settlement")
	s.cancel_touch_game()
	var loaded := s.storage.load_pet()
	check(loaded.writable and loaded.pet.pet_name == "Gloria" and loaded.pet.skills == skills and loaded.pet.milestones.has("before_play"), "identity, tricks and memories preserved")
	check(SkillRecords.read(path, "freestyle_20").score == 8 and SkillRecords.read(path, "bubbles_alt").score == 11 and SkillRecords.read(path, "cups2").score == 4, "old and hidden records preserved")
	s.free()
