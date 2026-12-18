extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(what)

func _initialize() -> void:
	_paths()
	_replays()
	_timing()
	_storage()
	print("HOME REMATCH: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

func _game(key: String, seed_value: int, mode: int) -> SkillPlaySystem:
	var g := SkillPlaySystem.new()
	g.start(key,seed_value)
	g.prepare_home(mode,"playful" if seed_value % 2 else "calm")
	return g

func _paths() -> void:
	var model := _game("cups2",1,0).biscuits
	for i in 3:
		for j in 3:
			if j == i: continue
			for frame in 241:
				var p: Array[Vector2] = []
				for id in 3: p.append(model.arc(id,Vector2i(i,j),frame/240.0))
				for id in 3:
					var d := (p[id]-p[(id+1)%3]).abs()
					check(d.x >= 84 or d.y >= 80,"cup silhouettes never touch")

func _replays() -> void:
	var finals := {}
	for seed_value in range(1,51):
		for level in 5:
			for mode in 3:
				var g := _game("cups2",seed_value,mode)
				g.select_cups(level)
				var c := g.biscuits
				for stage in 3:
					var surprise := (mode == 2 and stage > 0) or (mode == 1 and stage == 2)
					check((c.request < 0) == surprise and (g.treat_cup < 0) == surprise, "deferred request")
					check((c.cookies.y >= 0) == (mode > 0) and c.cookies.x != c.cookies.y,"two distinct snacks")
					var route := [0,1,2]
					g.cue()
					g.advance(0.6)
					for pair in c.pairs:
						var temp: int = route[pair.x]
						route[pair.x] = route[pair.y]
						route[pair.y] = temp
						if surprise: check(g.treat_cup == -1, "no target leaked during shuffle")
						g.advance(g.swap_duration-g.elapsed+0.001)
					check(g.phase == "guess" and g.treat_cup == c.cookies[c.request] and route[g.slots[g.treat_cup]] == g.treat_cup,"followed request")
					if surprise: finals[c.request] = true
					g.advance(125)
					check(g.phase == "guess" and not g.settled,"no guess timeout")
					if stage == 1:
						g.small_hint()
						g.advance(1.2)
						check(g.eliminated not in [c.cookies.x,c.cookies.y],"hint excludes only empty cup")
					var answer := g.cup_point(g.treat_cup)
					g.press(answer)
					g.release(answer)
					g.advance(1.4)
					var old := g.slots.duplicate()
					var before := g.treat_cup
					c.toggle_review(g)
					for id in 3:
						check(c.replay_point(id,99)==c.place(old[id]),"replay ends at correct slot")
					c.advance_review(20)
					check(not c.reviewing and g.slots == old and g.treat_cup == before and g.score == stage+1,"read-only replay")
					if stage<2: g.cue()
				check(g.success and g.stars == 2 and c.solo == 2 and c.best_run == 1,"three stages, assisted")
	check(finals.size() == 2,"both requests are possible")

func _timing() -> void:
	for mode in 3:
		for seed_value in range(1,101):
			var g := _game("tug",seed_value,mode)
			var r := g.rope
			var first := 0.0
			var last := INF
			for beat in r.beats:
				first = maxf(first,beat.x)
				last = minf(last,beat.x+beat.y)
			check(first > last, "no fixed winning release time")
			for i in 5:
				var delay := r.beat(g).x
				var window := r.beat(g).y
				g.advance(50)
				check(g.tug_round == i and g.phase == "pull","wait between exchanges")
				g.press(g.tug_handle)
				g.move(Vector2(1.1,0.5))
				g.advance(delay+0.1)
				g.release(Vector2(1.1,0.5),true)
				check(g.tug_round == i and g.phase == "pull" and not g.held,"OS cancellation re-arms")
				var times := [0.26,0.5,0.68,-0.01,window+0.03]
				g.press(g.tug_handle)
				g.move(Vector2(1.2,0.4))
				g.advance(delay+float(times[i]))
				g.release(Vector2(1.2,0.4))
				check(r.outcome == ["hit","hit","hit","early","late"][i],"early and late stay distinct")
				g.advance(2)
			check(g.phase == "result" and g.tug_good == 3 and r.precise == 1 and r.best_run == 3,"precision boundary and streak")
	var taps := _game("tug",4,2)
	taps.rope.tap = true
	for i in 5:
		taps.press(taps.tug_handle)
		taps.release(taps.tug_handle)
		taps.advance(taps.rope.beat(taps).x+0.6)
		taps.press(Vector2(0.2,0.7))
		taps.release(Vector2(0.2,0.7))
		taps.advance(2)
	check(taps.tug_good == 5 and taps.rope.precise == 0,"tapping safely without a perfect response")

func _storage() -> void:
	var s := GameSession.new()
	var path := preload("res://tests/helper_paths.gd").data_root().path_join("rematch-%d/pet.json"%Time.get_ticks_usec())
	s.local_clock = func(): return 100*86400.0+12*3600
	s.start(path)
	s.pet.needs.energy = 99
	s.pet.needs.fullness = 99
	s.pet.needs.hygiene = 99
	s.player_activity()
	var cfg := ConfigFile.new()
	cfg.set_value("cups2","score",5)
	cfg.set_value("cups2","stars",3)
	cfg.set_value("agility","seconds",18.1)
	cfg.save(path+".games.cfg")
	TugRecord.write(path,4,true,true)
	s.pet.life.mood = "playful"
	check(s.start_touch_game("tug") and s.play.difficulty == 1 and s.play.rope.beats.any(func(b):return b.z == 2),"playful suggestion")
	s.cancel_touch_game()
	s.pet.life.mood = "calm"
	check(s.start_touch_game("cups2",{"level":4}) and s.play.difficulty == 0,"calm suggestion")
	var games: int = s.pet.social.games.cups
	for stage in 3:
		if stage > 0: s.play_cue()
		s.play_cue()
		s.play.advance(10)
		var point := s.play.cup_point(s.play.treat_cup)
		s.play_press(point)
		s.play_release(point)
		check(s.pet.social.games.cups==games,"no fractional reward")
		s.play.advance(2)
		s._settle_touch_game()
	var bond := s.pet.bond
	var hash_before := FileAccess.get_sha256(path+".games.cfg")
	s.play.biscuits.toggle_review(s.play)
	s.play.biscuits.advance_review(30)
	s._settle_touch_game()
	check(s.pet.social.games.cups == games+1 and s.pet.bond == bond and FileAccess.get_sha256(path+".games.cfg") == hash_before,"review cannot award again")
	check(SkillRecords.read(path,"cups2").score == 5 and SkillRecords.read(path,"agility").seconds == 18.1 and TugRecord.read(path,true).best == 4,"legacy records survive")
	check(s.play.HomeScores.read(path,"cups2",0).solo == 3 and s.play.HomeScores.read(path,"cups2",1).solo == 0,"per-mode high scores")
	s.free()
