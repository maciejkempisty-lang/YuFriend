extends SceneTree

const Studio := preload("res://scripts/systems/trick_studio.gd")
const Challenge := preload("res://scripts/systems/trick_challenge.gd")
var passed := 0
var failed := 0
var day := 101

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _geometry() -> void:
	var game := Challenge.new()
	for idx in 3:
		game.route = idx
		for mirror in [false,true]:
			game.mirrored = mirror
			game.reset()
			var offset := Vector2(8,-11)
			check(not game.grab(game.track(1)) and game.grab(game.track(0)+offset),"touch offset")
			for i in 41:
				game.drag(game.track(i/40.0)+offset)
			check(game.stars==3 and game.progress==1,"continuous sweep in both directions")
			game.drag(game.track(0)+offset)
			game.drag(game.track(1)+offset)
			check(game.stars==3,"no duplicate stars")
			game.reset()
			game.grab(game.track(0))
			game.drag(game.track(1))
			check(game.progress==1 and (game.stars==3 if idx==0 else game.stars<3),"fast finish keeps precision objective")
			game.drag(game.track(0))
			for target in Challenge.TARGETS: game.drag(game.track(target))
			check(game.stars==3,"recover missed stars")
		var t := game.flight_time()
		var levels := {}
		var window := 0
		var perfect := 0
		var contained := true
		for i in roundi(2*t*100):
			var seconds := i*0.01
			var rate := game.score_bow(game.FLOWER,seconds)
			levels[rate]=true
			if rate>0: window += 1
			if rate==3: perfect += 1
			contained = contained and Rect2(24,56,352,166).has_point(game.flight(seconds))
		check(contained,"butterfly stays clear of edges")
		check(levels.size()==4 and window>=[100,78,70][idx] and perfect>=[50,38,26][idx],"readable reaction window on every flight")
		check(game.score_bow(game.FLOWER,0)==0 and game.score_bow(game.FLOWER,t)==3 and game.score_bow(game.FLOWER,3*t)==3,"wait for the next flyby")
		check(game.score_bow(Vector2(312,261),t)==0,"Bobik is not the target")

func _initialize() -> void:
	_geometry()
	var s := GameSession.new()
	s.pet = PetState.create(77)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root().path_join("challenges-%d/pet.json" % Time.get_ticks_usec()))
	s.active = true
	s.local_clock = func(): return day*86400.0+12*3600
	s.wellbeing.begin(s.pet)
	for key in s.pet.needs: s.pet.needs[key]=95.0
	s.pet.resting = false
	s.flush()
	var r := Studio.new()
	check(not r.begin(s,"roll",true) and not r.begin(s,"bow",true),"lie prerequisite")
	for key in s.pet.skills: s.pet.skills[key].mastery=100.0
	s.pet.skills.roll.mastery=94.0
	s.pet.skills.bow.mastery=92.0
	PracticeSystem.sync(s.pet,s._local_now())
	var before := s.pet.to_dict()
	for command in ["roll","bow"]:
		check(not r.begin_encore(s,command),"requires mastery")
		check(r.begin(s,command,true) and r.accept(s,0,command,1,2) and r.mastered,"master "+command)
		check(r.saved and r.record and Studio.challenge(s,command).best==[0,2,0],"personal best")
		check(not r.accept(s,0,command,1,3),"duplicate ignored")
		check(r.begin(s,command,true) and r.accept(s,0,command,1,1) and not r.record,"lower replay")
		check(Studio.challenge(s,command)=={"next":2,"best":[0,2,0]},"lower score preserves best")
		check(r.begin(s,command) and r.accept(s,0,command,0,3) and r.stars<0,"home never scores")
		check(r.begin(s,command,true) and r.accept(s,0,command,0,-1) and r.stars<0,"no stars with help")
		check(Studio.challenge(s,command).best==[0,2,0],"auto and assisted requests keep board")
	check(s.pet.fatigue==before.fatigue+24 and s.pet.needs.energy==before.needs.energy-4,"only learning has costs")
	check(s.storage.load_pet().pet.skills.bow.mastery==100 and s.storage.load_pet().pet.skills.roll.mastery==100,"both saved")
	check(Studio.pin(s,"bow") and Studio.pin(s,"roll"),"pin favorites")
	check(r.begin(s,"",false,"star"),"full scene")
	for idx in 3: check(r.accept(s,idx,r.moves[idx],1,3),"interactive show")
	check(r.remember(s) and Studio.challenge(s,"bow").best==[0,2,0],"scene has a separate purpose")
	var file := s.storage.path
	SkillRecords.write_course(file,14.74,1)
	var orders := {}
	for i in 6:
		day += 1
		s.pet.practice.forms.roll.value = 50.0
		PracticeSystem.sync(s.pet,s._local_now())
		before = s.pet.to_dict()
		check(r.begin_encore(s,"roll"),"begin daily series")
		var order := []
		for step in 3:
			var route := r.encore_route()
			order.append(route)
			check(not r.accept(s,step,"roll",(route+1)%3,3) and not r.accept(s,step,"roll",route,-1),"wrong route and assist are not an encore")
			check(r.accept(s,step,"roll",route,3),"correct daily step")
			if step<2: check(s.pet.to_dict()==before and Studio.daily_best(s,"roll",day)==0 and not r.give(s,"pet"),"partial encore never settles")
		orders[str(order)] = true
		order.sort()
		check(order==[0,1,2] and r.total==9 and r.saved and r.record and Studio.daily_best(s,"roll",day)==9,"all patterns once")
		check(s.pet.skills==before.skills and s.pet.fatigue==before.fatigue and PracticeSystem.form(s.pet,"roll")==75.0,"one form refresh for three")
		check(Studio.daily_best(s,"roll",day+1)==0 and Studio.daily_best(s,"bow",day)==0,"new day and other trick")
	check(orders.size()==6,"six orders before repeating")
	check(r.begin_encore(s,"roll"),"same-day encore")
	for i in 3: check(r.accept(s,i,"roll",r.encore_route(),1),"lower result")
	check(not r.record and Studio.daily_best(s,"roll",day)==9,"daily high survives")
	check(Studio.greeting(s)=="star" and Studio.favorites(s)==["roll","bow","paw"] and SkillRecords.read(file,"agility").stars==1,"unrelated preferences preserved")
	check(r.begin_encore(s,"bow"),"start before switching profiles")
	s.storage.path=file+".trial"
	check(Studio.challenge(s,"bow").best==[0,0,0] and Studio.daily_best(s,"roll",day)==0 and not r.accept(s,0,"bow",r.encore_route(),3),"isolate trial")
	s.storage.path=file
	var first := s.pet
	s.pet=PetState.create(88)
	check(Studio.challenge(s,"roll").best==[0,0,0] and Studio.daily_best(s,"roll",day)==0,"isolate another pet")
	s.pet=first
	var path := file+".games.cfg"
	var config := ConfigFile.new()
	config.load(path)
	config.set_value("tricks","bow",{"best":[3,"bad",1],"next":5})
	config.save(path)
	check(Studio.challenge(s,"bow")=={"next":0,"best":[0,0,0]},"invalid challenge is ignored")
	var handle := FileAccess.open(path,FileAccess.WRITE)
	handle.store_string("[duet]\nmoves=Array(")
	handle.close()
	check(r.begin(s,"bow",true) and r.accept(s,0,"bow",0,3) and not r.saved,"preference failure is distinct from progress")
	check(FileAccess.get_file_as_string(path)=="[duet]\nmoves=Array(","never overwrite corrupt settings")
	s.free()
	print("CHALLENGES ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
