extends SceneTree
const N := preload("res://scripts/systems/neighborhood.gd")
const Rabbit := preload("res://scripts/systems/bobik_memory.gd")
const Trip := preload("res://scripts/systems/yard_adventure.gd")
const ClubScreen := preload("res://scripts/ui/club_panel.gd")
var s := GameSession.new()
var r := s.club
var passed := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func ready_round() -> void:
	r.abort(s)
	Rabbit.set_story(s.pet,"")
	s.pet.fatigue = 0
	for key in s.pet.needs: s.pet.needs[key] = 92

func finish(key: String) -> void:
	check(r.phase=="praise",key + " complete")
	var count: int = N.record(s.pet,key).plays
	check(r.praise(s) and not r.praise(s),key+" settles once")
	check(N.record(s.pet,key).plays==count+1,key+" single record")

func _initialize() -> void:
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root().path_join("five-%s/pet.json" % Time.get_ticks_usec()))
	s.local_clock = func(): return 100*86400.0 + 12*3600
	s.pet = PetState.create(51)
	s.pet.skills.sit.mastery = 100
	s.pet.pet_name = "Gloria"
	s.active = true
	s.in_yard = true
	ready_round()
	s.flush()
	for fps in [30,60,120]:
		var dt: float = 1.0/fps
		test_disc(dt)
		test_course(dt)
		for guest in N.DOGS:
			ready_round()
			check(r.start(s,"seek",guest,false,"",false,17),"start "+guest)
			for i in 12:
				if r.phase=="praise": break
				if r.phase=="movie": r.advance(s,1.3)
				elif r.phase=="cover": r.choose(str(i%3))
				elif r.phase=="search":
					var blank := Vector2(0.33,0.42)
					r.touch("down",blank)
					r.touch("up",blank)
					check(r.phase=="search" and r.mistakes==0,"empty space ignored")
					var hit := Vector2((r.clue+0.5)/3,0.79)
					r.touch("down",hit)
					r.touch("cancel",hit)
					r.touch("up",hit)
					check(r.phase=="search","cancelled touch")
					r.touch("down",hit)
					r.touch("up",hit)
			finish("seek")
			check((Rabbit.of(s.pet).get("story")=="trick")==(guest=="figa"),"show after finding Figa")
			check(guest in r.hiding_memory,"remembers last hiding place")
		for pair in ClubScreen.TEAMS:
			for game in ["detect","balloon"]:
				for calm in [false,true]:
					ready_round()
					check(r.start(s,game,pair[0],calm,"",calm,13,false,pair[1]),game+" team "+str(pair))
					var a: Trip = r.trio
					if game=="detect":
						check(a.guide != a.clue_color and a.guide==(2 if calm else 1),"different roles")
						check(a.mark_at(0)!=a.mark_at(1) and a.mark_at(1)!=a.mark_at(2) and a.mark_at(2)!=a.mark_at(0),"distinguishable in grayscale")
						var wrong := "up" if a.forks[0].y<a.track[1].y else "down"
						r.choose(wrong)
						check(a.index==0 and a.wrong_turn and a.effect==0,"wrong branch can be retried")
					else:
						r.advance(s,3.8)
						check(a.index==0 and a.longest==0 and not a.finished,"idle has no score")
					for i in range(fps*35):
						if r.phase!="group": break
						if a.effect<=0 and a.ready():
							if a.action=="trace": r.choose("up" if a.track[a.index+1].y<a.forks[a.index].y else "down")
							elif a.action=="identify": r.choose(str(a.clue_color))
							else: r.choose(str(a.target))
						r.advance(s,dt)
					finish(game)
					check((Rabbit.of(s.pet).get("story")=="trick")==("figa" in pair),"show after team with Figa")
					if game=="balloon": check(a.longest==a.plan.size(),"entire exchange")
	ready_round()
	s.pet.needs.energy = 2
	check(not r.start(s,"seek","luna") and not s.timed_course.start(s) and not s.start_touch_game("frisbee"),"tiredness gate")
	ready_round()
	s.pet.resting = true
	check(not r.start(s,"balloon","figa",true,"",false,5,false,"mika") and not s.timed_course.start(s) and not s.start_touch_game("frisbee"),"sleep gate")
	s.free()
	print("YARD FIVE ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func test_disc(dt: float) -> void:
	var g := SkillPlaySystem.new()
	g.start("frisbee",12)
	g.press(Vector2(0.2,0.4))
	g.move(Vector2(0.5,0.2))
	g.release(Vector2(0.5,0.2),true)
	check(not g.held and not g.throw_preview and g.phase=="aim","throw cancel")
	for shot in 5:
		g.press(Vector2(0.2,0.4))
		g.move(Vector2(0.5+0.06*shot,0.2))
		var goal := g.disk_position_at(g.catch_progress())
		g.release(Vector2(0.81,0.25))
		check(g.phase=="flight" and goal==g.disk_position_at(g.catch_progress()),"same preview and actual")
		for frame in range(ceili(5/dt)):
			if g.phase=="flight" and g.elapsed>=g.jump_target(): g.cue()
			g.advance(dt)
			if g.phase in ["aim","result"]: break
	check(g.score==10 and g.phase=="result","frame-rate independent disc")

func test_course(dt: float) -> void:
	ready_round()
	var t := s.timed_course
	check(t.start(s),"new course")
	for frame in range(ceili(30/dt)):
		if not t.active(): break
		if t.phase in ["approach","slalom","jump","podium"]: s.destination_reached()
		if t.can_cue() and t.phase_time>=t.contact(): check(t.cue(s), "one command")
		t.advance(s,dt)
	check(t.stars==3 and t.splits.size()==3 and t.mistakes==0,"three split times")
	var before: Dictionary = s.pet.social.games.duplicate()
	var hash_value := FileAccess.get_sha256(s.storage.path+".games.cfg")
	check(t.start(s,false,1) and t.ghost.size()==3,"ghost and drill")
	t.advance(s,3.15)
	s.destination_reached()
	t.advance(s,t.contact())
	t.cue(s)
	t.advance(s,1.0)
	check(not t.active() and s.pet.social.games==before and hash_value==FileAccess.get_sha256(s.storage.path+".games.cfg"),"drill earns nothing")
