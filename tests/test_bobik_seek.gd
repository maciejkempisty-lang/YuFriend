extends SceneTree
const Seek := preload("res://scripts/systems/bobik_seek.gd")
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		if failed < 8: push_error(label)

func _initialize() -> void:
	var game := Seek.new()
	var path := preload("res://tests/helper_paths.gd").data_root().path_join("seek-%d.json" % Time.get_ticks_usec())
	var config := ConfigFile.new()
	config.set_value("frisbee","score",7)
	check(config.save(path+".games.cfg")==OK,"existing record")
	var covers := {}
	for seed_id in range(1,501):
		var last := game.previous
		game.begin(seed_id%2==0,seed_id)
		var unique := {}
		for key in game.layout: unique[key]=true
		check(unique.size()==6 and game.goals.size()==3 and last!=game.target(),"new opening and six props")
		check(game.goals[0]!=game.goals[1] and game.goals[2] not in [game.goals[0],game.goals[1]],"unique goals")
		var fps: int = [15,30,60,120][seed_id%4]
		var expected := 0
		for i in 3:
			var goal:=game.target()
			covers[goal]=true
			if i==1:
				check(game.phase=="watch" and not game.pick(goal),"wait for the rabbit")
				var route:=game.route.duplicate()
				check(route.back()==goal and route.count(goal)==1 and route.size()==(6 if game.hard else 4),"last hop is unambiguous")
				for j in range(1,route.size()):
					check(route[j]!=route[j-1] and absi(route[j]%3-route[j-1]%3)<=1,"no teleport")
				for frame in 6*fps:
					game.advance(1.0/fps)
					if game.phase=="search": break
				game.replay()
				check(game.phase=="watch" and game.route==route,"exact repeat")
				game.advance(8)
			if i==2:
				check(game.trails.size()==3 and game.trails[goal%3]==goal,"one true scent")
				for j in 3: check(game.trails[j]%3==j,"one trail per lane")
			game.advance(INF)
			game.advance(-2)
			game.advance(3600)
			check(game.phase=="search" and game.target()==goal,"no timeout")
			check(not game.pick(-1) and not game.pick(6),"bounds")
			if (seed_id+i)%5==0:
				var miss := (goal+1)%6
				check(game.pick(miss) and not game.pick(goal),"one attempt at a time")
				game.advance(2)
				check(not game.pick(miss) and game.target()==goal,"wrong answers stay crossed out")
			elif (seed_id+i)%4==0:
				game.sniff()
				check(game.phase=="sniff" and not game.pick(goal),"wait for help")
				game.advance(2)
				check(game.helped and game.message().contains(Seek.SPOTS[game.layout[goal]]),"help names the right cover")
			else: expected+=1
			check(game.pick(goal) and not game.pick(goal),"single reveal")
			check(not game.save_best(path),"no score before finish")
			game.advance(2)
		check(game.phase=="result" and game.score()==expected and not game.pick(0),"only independent first tries score")
		if seed_id<20: check(game.save_best(path),"write result")
	check(covers.size()==6,"all hides reachable")
	for hard in [true,false]:
		game.begin(hard)
		for i in 3:
			game.advance(6)
			game.pick(game.target())
			game.advance(2)
		check(game.score()==3 and game.save_best(path),"perfect score")
		game.begin(hard)
		for i in 3:
			game.advance(6)
			game.sniff()
			game.advance(2)
			game.pick(game.target())
			game.advance(2)
		check(game.score()==0 and game.save_best(path),"assisted score")
		check(SkillRecords.read(path,game.section()).score==3,"best never decreases")
	check(SkillRecords.read(path,"frisbee").score==7,"other games unchanged")
	check(not FileAccess.file_exists(path),"record never creates a pet file")
	print("BOBIK SEEK ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
