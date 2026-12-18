extends SceneTree

const G := preload("res://scripts/systems/social_growth.gd")
const N := preload("res://scripts/systems/neighborhood.gd")

class FailedStorage extends SaveSystem:
	func save_pet(_pet: PetState) -> bool:
		return false

var passed := 0
var failed := 0
var day := 100
var s := GameSession.new()
var r := s.club

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func fresh() -> void:
	r.abort(s)
	s.pet.fatigue = 0.0
	for k in s.pet.needs: s.pet.needs[k] = 95.0

func character() -> void:
	var p := PetState.create(77)
	var before := p.to_dict()
	var traits := G.values(p)
	check(traits.size() == 6 and G.profile(p).contains(p.pet_name), "six traits")
	check(N.favorite(p).is_empty() and G.chapter(p,"cat") == 0 and G.relation(p,"luna").is_empty(), "old social state")
	check(before == p.to_dict() and not p.social.has("growth"), "reads have no side effects")
	for invalid in [[], {"traits":{"brave":96}}, {"gains":{"unknown":1}}, {"gains":{"playful":4}}, {"bonds":{"figa":{"trust":-1}}}, {"bonds":{"bird":{"chapter":1}}}, {"bonds":{"post":{"chapter":4}}}, {"album":[{}]}, {"habits":["gift","gift"]}, {"habits":["unknown"]}]:
		check(not G.valid(invalid),"invalid social data: "+str(invalid))
	for i in 8: G.grow(p,day,traits.keys())
	G.grow(p,day-1,traits.keys())
	for k in traits:
		check(G.values(p)[k] == traits[k]+3, "daily limit "+k)
	G.grow(p,day+90,["empathy"])
	check(G.values(p).empathy == traits.empathy+5 and G.values(p).brave == traits.brave+3, "no loss after absence")
	for id in G.QUIRKS:
		var steps := G.home_sequence(p,id,"luna",RoomLayout.START)
		check(steps.size() >= 3, "sequence "+id)
		for step in steps:
			if "clip" in step: check(step.clip in PetAnimator.CLIPS, "clip "+step.clip)
			elif "carry" in step: check(step.carry in ["ball","tug",""],"toy "+id)
			else: check(RoomLayout.clamp_walk(step.point)==step.point,"walk "+id)
		for i in 2: G.notice(p,id)
		check(G.profile(p).contains(G.QUIRKS[id]),"new habit "+id)
	check(G.data(p).habits.size() == 12 and G.valid(G.data(p)), "all habits once")
	check(G.habit_choice(p,"",0,"",true)=="stretch","morning")
	p.fatigue = 65
	check(G.habit_choice(p,"figa",3,"",false)=="rest" and G.preference(p,"figa")=="roam","listen to tired dog")
	var reactions := {}
	for guest in N.ALL:
		for i in 5:
			var reaction := YardVisitors.reaction_for({"curiosity":0.926,"patience":0.731,"sensitivity":0.432,"sociability":0.95},guest,i)
			check(not reaction.is_empty(),"greeting "+guest)
			reactions[reaction] = true
	check(reactions.size() >= 9,"distinct greetings")
	for i in 6: N.meet(p,"figa",s._local_now(),"relay")
	for i in 5: N.meet(p,"luna",s._local_now()+86400*i,"mirror")
	N.meet(p,"luna",s._local_now(),"mirror")
	check(N.level(p,"figa")==1 and N.level(p,"luna")==4 and N.favorite(p)=="luna", "consistent shared days matter")
	var b := G.relation(p,"luna")
	check(b.trust==25 and b.team==25 and b.affinity==50,"time reversal and shared interests")
	check(G.relation(p,"figa").trust==8, "three weighted interactions")
	check(G.valid(G.data(p)) and N.valid(N.data(p)), "valid social state")

func solve() -> bool:
	var a := r.pair
	var last_parcel := -1
	var stamp := -1
	for i in 400:
		if r.phase=="praise": return true
		if r.phase!="adventure": return false
		if a.effect>0:
			r.advance(s,1.0)
			continue
		if a.action=="help":
			r.choose("rescue")
			continue
		if not a.ready():
			r.advance(s,0.07)
			continue
		match a.action:
			"parcel", "door":
				check(a.signs.has(0) and a.signs.has(1) and a.signs.has(2),"unique symbols")
				if a.action=="parcel":
					stamp = a.stamp
					last_parcel = a.signs.find(stamp)
				else:
					check(a.stamp==stamp and a.signs.find(stamp)!=last_parcel,"rotate doors without changing the address")
				var expected := "parcel" if a.action == "parcel" else "door"
				r.choose(str(a.signs.find(stamp)))
				check(r.cue_sound == expected and a.sound.is_empty(), "correct sound "+expected)
			"route", "track": r.choose(str(a.target))
			"throw":
				r.touch("down",a.throw_from)
				r.touch("up",a.goal())
				check(r.cue_sound=="disc" and a.sound.is_empty(),"disc swish")
			"dig":
				r.choose(a.action)
				check(r.cue_sound=="earth","earth sound")
			_: r.choose(a.action)
	return false

func finish(label: String) -> void:
	check(solve(),"solve "+label)
	check(r.praise(s),"praise "+label)
	var committed := s.pet.to_dict()
	check(not r.praise(s) and committed==s.pet.to_dict(),"one transaction "+label)
	var p: PetState = s.storage.load_pet().pet
	check(p != null and G.data(p) == G.data(s.pet) and N.data(p) == N.data(s.pet), "reload "+label)
	if p != null: s.pet = p

func stories() -> void:
	check(not r.start(s,"story","bird"),"unknown story")
	for who in G.STORIES:
		for chapter in 3:
			fresh()
			check(r.start(s,"story",who),"start "+who)
			check(r.pair.chapter==chapter,"resume "+who)
			r.abort(s)
			check(G.chapter(s.pet,who)==chapter,"abort before praise")
			check(r.start(s,"story",who),"restart "+who)
			finish(who)
			check(G.chapter(s.pet,who)==chapter+1,"next chapter "+who)
		check(not r.start(s,"story",who) and "story_"+who in s.pet.milestones,"single ending "+who)
	check(G.data(s.pet).album.size()==G.LIMIT, "bounded memories")
	var flower_id := -1
	for who in ["bird","butterfly","gardener"]:
		fresh()
		check(r.start(s,"meet",who),"yard visitor")
		if who=="bird":
			for i in r.clue+1: r.choose("beat")
			check(r.cue_sound=="chirp","bird responds")
		else:
			if who=="butterfly": flower_id = r.clue
			r.choose(str(r.clue))
		r.advance(s,2.1)
		if who=="gardener":
			r.choose("water")
			r.advance(s,2.1)
		check(r.praise(s),"yard memory "+who)
	check("bird_feather" in s.pet.milestones and "butterfly_flower_"+str(flower_id) in s.pet.milestones,"garden souvenirs")
	check(G.relation(s.pet,"gardener").flower == 0,"first flower")

func games() -> void:
	check(N.games().size()==12 and not r.start(s,"disc","cat"), "twelve valid team games")
	for game in G.EXTRAS:
		var played := 0
		for who in N.DOGS:
			fresh()
			check(r.start(s,game,who,false,"",false,12+played), "challenge "+game)
			if game == "disc":
				var count := r.cue_event
				r.touch("down",r.pair.throw_from)
				r.touch("cancel",r.pair.goal())
				r.touch("up",r.pair.goal())
				check(not r.pair.down and r.pair.effect==0 and count == r.cue_event,"silent cancelled drag")
			if game == "dig":
				r.choose(str((r.pair.target+1)%3))
				check(r.mistakes==1 and r.pair.slot==0,"wrong area stays playable")
			finish(game+" "+who)
			played+=1
			check(N.record(s.pet,game).plays==played,"completed games")
		fresh()
		var rec := N.record(s.pet,game).duplicate(true)
		var skills := s.pet.skills.duplicate(true)
		var bond := s.pet.bond
		check(r.start(s,game,"figa",true,"",false,5,true),"unscored "+game)
		finish("unscored "+game)
		check(N.record(s.pet,game)==rec and not r.trophy and s.pet.skills==skills and s.pet.bond==bond, "no points or records")
	fresh()
	check(r.start(s,"baton","figa",false),"help in relay")
	r.pair.slip_at = 1
	r.choose("slow")
	r.choose(r.pair.action)
	r.advance(s,1.0)
	check(r.pair.action=="help" and r.helper,"slowed to assist")
	r.choose("rescue")
	check(r.pair.action=="pass" and r.pair.helped,"back on track")
	finish("help a friend")
	check(G.data(s.pet).album.front().event == "help","memory about helping")
	for who in N.DOGS:
		fresh()
		check(r.start(s,"roam",who),"sandbox")
		r.choose("finish")
		check(r.phase=="adventure","ignore instant finish")
		r.advance(s,3.8)
		check(r.pair.action=={"figa":"invite","luna":"nap","bruno":"watch","mika":"watch"}[who],"autonomous "+who)
		r.choose("star")
		check(r.pair.action=="star","use parcel")
		r.touch("down",Vector2(0.2,0.7))
		r.touch("up",Vector2(0.2,0.7))
		check(r.pair.action=="pet","pet the dog")
		r.advance(s,6)
		check(r.pair.action!="pet","resume play")
		r.choose("finish")
		check(r.praise(s) and not r.trophy,"sandbox praise")

func safety() -> void:
	fresh()
	var snapshot := s.pet.to_dict()
	check(r.start(s,"disc","bruno") and solve(),"approach save")
	var storage := s.storage
	s.storage = FailedStorage.new(storage.path)
	check(not r.praise(s) and not r.saved and not r.trophy and s.pet.to_dict()==snapshot,"failed write rolls back")
	s.storage = storage
	fresh()
	s.pet.care_episode = {"kind":CareEpisode.SICK,"stage":0}
	check(not r.start(s,"roam","luna"),"illness first")
	s.pet.care_episode = {}
	check(r.start(s,"mail","bruno"),"start before suspend")
	s.suspend_session()
	check(not r.active() and not r.praise(s),"suspension cancels unconfirmed progress")

func _initialize() -> void:
	s.pet = PetState.create(77)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root() + "/yuf-test-park-%s/pet.json" % Time.get_ticks_usec())
	s.local_clock = func(): return day * 86400.0 + 12 * 3600
	s.active = true
	s.in_yard = true
	s.wellbeing.begin(s.pet)
	fresh()
	for k in s.pet.skills: s.pet.skills[k].mastery = 100.0
	check(s.flush(),"initial save")
	character()
	stories()
	games()
	safety()
	s.free()
	print("DUO PARK: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
