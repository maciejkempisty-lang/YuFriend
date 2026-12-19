extends SceneTree

const Studio := preload("res://scripts/systems/trick_studio.gd")
const Routine := preload("res://scripts/systems/duet_routine.gd")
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
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root().path_join("studio-%d/pet.json" % Time.get_ticks_usec()))
	s.active = true
	s.local_clock = func(): return 100*86400.0+12*3600
	s.wellbeing.begin(s.pet)
	for key in s.pet.needs: s.pet.needs[key]=95.0
	s.pet.resting = false
	s.flush()
	var r := Studio.new()
	check(not r.begin(s,"spin",true) and not r.begin(s,"paw"),"respect prerequisites and missing mastery")
	check(not r.begin(s,"",false,"hello") and Studio.suggestion(s.pet,s._local_now())=="","no invitation to locked scenes")
	for key in s.pet.skills: s.pet.skills[key].mastery=100.0
	s.pet.skills.stay.mastery=92.0
	PracticeSystem.sync(s.pet,s._local_now())
	var before := s.pet.to_dict()
	check(Studio.next_lesson(s.pet)=="stay","finish the existing 92 percent lesson")
	check(not r.begin(s,"",false,"bobik"),"no premature unlock")
	check(r.begin(s,"stay",true) and not r.accept(s,1,"stay") and not r.accept(s,0,"paw"),"order guard")
	check(s.pet.to_dict()==before and not r.give(s,"treat"),"no costs until success")
	check(r.accept(s,0,"stay") and r.mastered and r.gain==8.0 and not r.accept(s,0,"stay"),"one settlement")
	var stored := s.storage.load_pet()
	check(stored.status=="loaded" and stored.pet.skills.stay.mastery==100 and stored.pet.milestones.has("mastered_stay"),"durable before reward")
	check(s.pet.skills.stay.attempts==before.skills.stay.attempts+1 and s.pet.skills.stay.successes==before.skills.stay.successes+1,"one attempt")
	check(s.pet.fatigue==before.fatigue+12 and s.pet.needs.energy==before.needs.energy-2,"one lesson cost")
	check(r.give(s,"treat") and not r.give(s,"pet") and not r.give(s,"treat"),"one optional reward")
	var bond := s.pet.bond
	var needs := s.pet.needs.duplicate(true)
	var skills := s.pet.skills.duplicate(true)
	var journal := s.pet.journal.duplicate(true)
	var done: Array = s.pet.practice.done.duplicate()
	for key in PetState.TRICK_KEYS:
		s.pet.practice.forms[key].value=50.0
		check(r.begin(s,key) and r.accept(s,0,key),"known even at 50 form "+key)
		check(PracticeSystem.form(s.pet,key)==75.0 and r.give(s,"pet"),"reward animation and +25 form "+key)
	check(s.pet.skills==skills and done==s.pet.practice.done and s.pet.journal==journal,"not counted as more training")
	check(s.pet.bond==bond and s.pet.needs==needs,"shared cooldown includes requests")
	check(Studio.suggestion(s.pet,100*86400+19*3600)=="night","bedtime suggestion")
	var show := Routine.new()
	s.set_training_view(true)
	var seq := ["stay","come","paw"]
	check(show.begin(s,seq),"editor available")
	for i in 3: check(show.acknowledge(s,i,seq[i]),"editor accepts")
	check(show.remember(s),"retain free show")
	SkillRecords.write_course(s.storage.path,14.74,1)
	s.set_training_view(false)
	for id in Studio.SCENES:
		check(r.begin(s,"",false,id) and not r.remember(s),"scene start "+id)
		for index in r.moves.size():
			check(not r.accept(s,index,"bad") and r.step==index,"wrong gesture does not skip")
			check(r.accept(s,index,r.moves[index]),"correct scene gesture")
		check(r.finished and r.remember(s) and Studio.greeting(s)==id,"set "+id)
		check(Routine.favorite(s)==seq and SkillRecords.read(s.storage.path,"agility").stars==1,"preserves editor and scores")
		before=s.pet.to_dict()
		check(r.begin(s,"",false,id,true),"watch "+id)
		for index in r.moves.size(): check(r.accept(s,index,r.moves[index]),"auto playback")
		check(r.finished and not r.give(s,"play") and not r.remember(s) and before==s.pet.to_dict(),"watching free")
	check(Studio.pin(s,"sit") and Studio.pin(s,"paw") and not Studio.pin(s,"bogus"),"safe quick slot updates")
	check(Studio.favorites(s)==["paw","sit","spin"] and Studio.greeting(s)!="","quick slots and greeting coexist")
	var file := s.storage.path
	s.storage.path=file+".trial"
	check(Studio.greeting(s)=="" and not r.remember(s,true),"trial profile isolated")
	s.storage.path=file
	var old:=s.pet
	s.pet=PetState.create(88)
	check(Studio.greeting(s)=="" and not r.remember(s,true),"other pet isolated")
	s.pet=old
	check(r.remember(s,true) and Studio.greeting(s)=="" and Routine.favorite(s)==seq,"opt out")
	s.pet.resting=true
	check(not r.begin(s,"sit"),"sleep")
	s.pet.resting=false
	s.pet.needs.fullness=10.0
	check(not r.begin(s,"paw"),"urgent care")
	s.pet.needs.fullness=90.0
	check(r.begin(s,"paw"),"recover")
	s.suspended=true
	check(not r.accept(s,0,"paw") and not r.give(s,"pet"),"suspension")
	s.suspended=false
	s.pet.skills.paw.mastery=72.0
	check(r.begin(s,"paw",true) and r.accept(s,0,"paw") and s.pet.skills.paw.mastery==80 and s.pet.milestones.has("learned_paw"),"learning milestone")
	var broken := ConfigFile.new()
	var path := file+".games.cfg"
	var handle := FileAccess.open(path,FileAccess.WRITE)
	handle.store_string("[duet]\nmoves=Array(")
	handle.close()
	check(broken.load(path)!=OK and not r.remember(s,true) and FileAccess.get_file_as_string(path)=="[duet]\nmoves=Array(","corrupt settings retained")
	s.free()
	print("STUDIO ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
