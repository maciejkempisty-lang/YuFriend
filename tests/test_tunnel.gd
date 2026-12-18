extends SceneTree

const Game := preload("res://scripts/systems/bobik_games.gd")
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	for fps in [15,30,60,120]:
		for mode in [false,true]:
			for n in range(14): _play(1.0/fps,mode,n)
	_records()
	print("TUNNEL: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _play(dt: float, hard: bool, index: int) -> void:
	var g := Game.new()
	g.begin("tunnel","",hard)
	var last := -1
	for step in 3:
		check(g.phase=="aim" and g.passes.size()==step, "ready after return")
		if step > 0: check(g.origin()==g.spot(last),"caught ball becomes next starting point")
		if step==1: check(g.lane!=last, "two different directions")
		last=g.lane
		var initial := g.gate()
		for frame in range(4+index):
			g.advance(dt)
			check(g.gate().y>=0.54 and g.gate().y<=0.82, "goal inside rug")
		check((g.gate()!=initial)==hard, "moving rematch only")
		var pos:=g.origin()
		var target:=g.gate()
		g.down(pos,Vector2.ONE*0.08)
		g.move(target)
		g.up(target,true)
		check(not g.held and g.phase=="aim" and g.aim==pos and not g.assisted,"cancel")
		g.down(pos,Vector2.ONE*0.08)
		g.up(Vector2(NAN,NAN),false)
		check(g.phase=="aim" and not g.held, "invalid gesture")
		if index==0: g.assist_pass()
		else:
			g.down(pos,Vector2.ONE*0.08)
			g.move(target)
			check(g.aligned(), "aim")
			g.up(target,false)
		check(g.phase=="through", "pass")
		for frame in ceili(1.7/dt):
			g.advance(dt)
			check(g.gate()==target, "stopped on release")
		check(g.phase=="catch", "return")
		if index==1:
			g.catch_lane(1-g.lane)
			check(g.error and g.passes.size()==step, "one wrong choice")
			g.advance(2.0)
			check(g.phase=="catch" and g.coached and g.lane==last and g.catch_time()>2.2, "same cue slower")
		if index==2: g.advance(80)
		elif index!=3: g.advance(g.catch_time()-g.time)
		if index!=3: check(g.ball().is_equal_approx(g.spot(last)), "unhurried catch")
		var before := g.ball()
		g.catch_lane(last)
		check(g.phase=="caught" and g.ball().is_equal_approx(before),"continuous motion")
		g.catch_lane(1-last)
		check(g.passes.size()==step+1 and g.passes[step]==(index>1), "one result per turn")
		g.advance(2.4)
	check(g.phase=="result" and g.clean==(index>1), "finished")
	check(g.perfect==(3 if index>=4 else 0), "precision")
	g.begin("tunnel","",not hard)
	check(g.passes.is_empty() and g.perfect==0 and g.clean and not g.assisted, "replay clean")

func _records() -> void:
	var dir:=preload("res://tests/helper_paths.gd").data_root().path_join("tunnel-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(dir)
	var path:=dir.path_join("pet.json")
	check(SkillRecords.write_duo(path,"tunnel",3) and SkillRecords.write_duo(path,"tunnel_moving",1),"save both modes")
	check(SkillRecords.write_duo(path,"tunnel",0) and not SkillRecords.write_duo(path,"tunnel_moving",4),"score limits")
	check(SkillRecords.read(path,"tunnel").score==3 and SkillRecords.read(path,"tunnel_moving").score==1,"independent bests")
