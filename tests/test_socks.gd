extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	check(ActivityAccess.HOME_GAMES == ["cups2","tug","cups","socks"], "current games")
	for mode in 3:
		for seed_value in range(1,65):
			_match_pairs(mode, seed_value)
	var pet := PetState.new()
	for i in 3: SharedActivities.record(pet,"socks",2000.0*(i+1))
	check(SharedActivities.favorite(pet,ActivityAccess.HOME_GAMES) == "socks", "new favorite")
	check(not pet.social.activities.counts.has("socks") and not pet.social.activities.recent.has("socks"),"v19 legacy lists unchanged")
	check(SharedActivities.valid(pet.social.activities), "activity memory accepts optional counter")
	var corrupt: Dictionary = pet.social.activities.duplicate(true)
	corrupt.socks.count = -1
	check(not SharedActivities.valid(corrupt), "invalid count")
	print("SOCKS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _match_pairs(mode: int, seed_value: int) -> void:
	var g := SkillPlaySystem.new()
	g.start("socks",seed_value)
	g.prepare_home(mode)
	var s := g.socks
	var imperfect := seed_value % 2 == 0
	for stage in 3:
		if stage > 0: g.cue()
		check(g.phase=="ready" and s.types.size()==6+stage*2 and s.cleared.is_empty(), "fresh basket")
		check((s.carried >= 0)==(stage>0), "Gloria helps after tutorial")
		check(s.memory == (mode==2 or (stage==2 and mode==1)), "memory curve")
		check(s.at(Vector2(NAN,NAN)) == -1, "invalid position")
		for i in s.types.size():
			check(s.types.count(s.types[i])==2 and s.at(s.place(i)/s.FIELD)==i,"unique reachable mate")
		var pos := s.place(0)/s.FIELD
		g.press(pos)
		g.release(Vector2(1.05,0.65))
		if s.memory: check(g.phase=="ready", "preview does not reveal via tap")
		if g.phase=="ready": g.cue()
		g.set_mode((mode+1)%3)
		check(g.phase=="match" and g.difficulty==mode and s.selected==-1,"locked level, safe cancel")
		g.advance(70)
		check(g.phase=="match" and not g.held, "no forced guess")
		if imperfect:
			var wrong := 1 if s.types[1]!=s.types[0] else 2
			var other := s.place(wrong)/s.FIELD
			g.press(pos)
			g.release(pos)
			g.press(other)
			g.release(other)
			check(g.phase=="mismatch" and s.combo==0 and s.mistakes==1, "mismatch")
			g.advance(1.0)
			check(g.phase=="match" and s.selected<0 and s.cleared.is_empty(), "retry")
		for i in s.types.size():
			if i in s.cleared: continue
			var j := s.types.rfind(s.types[i])
			var a := s.place(i)/s.FIELD
			var b := s.place(j)/s.FIELD
			g.press(a)
			g.move(b)
			g.release(b,true)
			check(not g.held and s.selected==-1, "drag interruption")
			g.press(a)
			g.move(b)
			g.release(b)
			check(g.phase=="roll" and not g.settled, "rolling")
			g.advance(1.0)
			check(i in s.cleared and j in s.cleared and s.at(a)==-1, "only new pairs")
			if imperfect and s.memory and i==0:
				g.cue()
				check(g.phase=="peek" and s.combo==0, "assisted streak")
				g.advance(2.0)
				check(g.phase=="match" and s.made>0,"peek retains pairs")
		check(g.rounds==stage+1 and s.carried==-1 and g.phase==("result" if stage==2 else "between"), "all pairs")
	check(g.success and g.stars==(0 if imperfect else 3) and s.made==12, "completed three baskets")
	check(g.score==(5 if imperfect and mode==0 else 4 if imperfect else 12), "best streak")
	g.advance(30)
	g.cue()
	check(s.made==12 and g.phase=="result", "end is final")
