extends SceneTree

const Dev := preload("res://scripts/systems/development.gd")
const C := preload("res://scripts/systems/course_design.gd")
const Adventure := preload("res://scripts/systems/yard_adventure.gd")
const N := preload("res://scripts/systems/neighborhood.gd")
const F := preload("res://scripts/systems/friend_memories.gd")
class Broken extends SaveSystem:
	func save_pet(_pet: PetState) -> bool: return false
var s := GameSession.new()
var r := s.club
var passed := 0
var failed := 0
var day := 20123

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func reset() -> void:
	r.abort(s)
	s.pet.fatigue = 0.0
	s.pet.social.last_reward_at = 0.0
	for k in s.pet.needs: s.pet.needs[k] = 92.0
	s.in_yard = true

func drag(a: Vector2,b: Vector2) -> void:
	r.touch("down",a)
	r.touch("move",a.lerp(b,0.5))
	r.touch("up",b)

func solve(branch := 0) -> bool:
	for i in 180:
		if r.phase=="praise": return true
		if r.phase=="adventure":
			var pair := r.pair
			if pair.effect>0 or not pair.ready(): r.advance(s,1.5)
			elif pair.action=="fork": r.choose("a" if branch==0 else "b")
			elif pair.action in ["track","route","parcel","door"]: r.choose(str(pair.target))
			else: r.choose(pair.action)
		elif r.phase=="group":
			var a: Adventure = r.trio
			check(not a.prompt().is_empty(),"prompt for "+a.action)
			if not a.event.is_empty():
				r.choose("skip" if branch==0 else "event")
			elif a.effect>0 or not a.ready() or a.training=="try": r.advance(s,0.4)
			elif a.kind=="custom": r.choose(a.action)
			elif a.kind=="coach":
				r.choose(a.action if a.training=="show" else ("yes" if a.mimic==a.action else "again"))
			else:
				match a.action:
					"waterjet","balloon": drag(Vector2(0.5,0.88),a.LINE[a.target])
					"trace": drag(a.track[a.index],a.track[a.index+1])
					"identify": r.choose(str(a.clue_color))
					"sneak": r.choose("tip")
					"place": drag(a.source(),a.goal_pos())
					"inside": r.choose("inside")
					_: return false
		else: return false
	return false

func persist() -> void:
	check(r.praise(s),"praise "+r.game)
	var before := s.pet.to_dict()
	check(not r.praise(s) and before==s.pet.to_dict(),"one commit")
	var saved := s.storage._read(s.storage.path)
	check(saved.status=="ok","round trip "+r.game)
	if saved.status=="ok":
		var saved_activities: Dictionary = saved.pet.social.get("activities", {})
		var activities: Dictionary = s.pet.social.get("activities", {})
		for field in ["counts", "recent"]:
			check(saved_activities.get(field) == activities.get(field), "persist activities "+field)
		for key in ["growth","development","neighborhood","style","friends_memory"]:
			check(s.pet.social.get(key)==saved.pet.social.get(key),"persist "+key)

func character() -> void:
	var p := PetState.create(512)
	var prior := p.to_dict()
	check(Dev.mentor(p)==0 and not Dev.journal(p).is_empty() and prior==p.to_dict(),"old save unchanged")
	for k in Dev.TALENTS:
		var action := ""
		for id in Dev.DEEDS:
			if Dev.DEEDS[id][3]==k: action = id
		for i in 2: Dev.observe(p,day+i,[action,action])
		check(not Dev.has(p,k),"one mark per activity")
		Dev.observe(p,day+2,[action])
		check(Dev.has(p,k) and p.milestones.has("talent_"+k),"earned "+k)
	for i in 20: Dev.observe(p,day+i,["wait"])
	check(Dev.data(p).log.size()==12 and Dev.has(p,"nose"),"journal bound")
	for invalid in [{"mentor":6},{"log":[{"deed":"bad","day":12}]},{"talents":{"oops":2}},{"talents":{"nose":4}},{"friends":{"figa":{"first":-1}}},{"courses":{"0":{"name":"x","items":[{"cell":9,"type":"mat"}]}}}]:
		check(not PetState.valid_social(p.social.merged({"development":invalid},true)),"bad extension")
	reset()
	s.in_yard = false
	s._sequence_id = "own_hide"
	s._advance_behavior()
	check(s.can_answer_idea(),"personal idea")
	var old := s.pet.to_dict()
	s.cooldowns.idea = 0
	check(not s.answer_idea("lead") and old==s.pet.to_dict(),"no penalty")
	s.cooldowns.idea = 10
	check(s.answer_idea("mischief") and Dev.recent(s.pet,"mischief"),"response")
	s._cancel_motion()
	s.activity = "idle"

func stories() -> void:
	for id in F.EPISODES:
		var who: String = F.EPISODES[id].who
		for branch in 2:
			reset()
			check(r.start(s,"outing",who,true,id) and solve(branch),"story "+id)
			persist()
			check(F.path(s.pet,id)==branch and s.pet.milestones.has("ending_%s_%d"%[id,branch]),"ending")
			check(F.latest(s.pet,who)==id and Dev.memory(s.pet,who).has("adventure"),"long memory")
	check(Dev.mentor(s.pet)>=3,"Mika learns")
	reset()
	check(not r.start(s,"outing","figa",true,"arrival"),"wrong friend")

func games() -> void:
	for key in Dev.PLAY:
		for variant in 3:
			reset()
			var casual := variant==1
			var rec := int(N.record(s.pet,key).plays)
			var before := s.pet.to_dict()
			check(r.start(s,key,"bruno",variant==0,"",false,30+variant,casual,"mika"),"start "+key)
			check(solve(variant),"finish "+key)
			check(s.pet.to_dict()==before,"no early changes")
			persist()
			check(N.record(s.pet,key).plays==rec+int(not casual),"score mode")
			if not casual:
				check(s.pet.social.activities.counts.has(key), "distinct shared activity "+key)
	check(Dev.mentor(s.pet)==5,"Mika clears a jump and meets the pack")
	reset()
	check(r.start(s,"waterjet","figa",true,"",false,4,false,"luna"),"waterjet gesture")
	var water: Adventure = r.trio
	var target: Vector2 = water.LINE[water.target]
	drag(target,target)
	drag(Vector2(0.1,0.12),target)
	drag(Vector2(0.5,0.92),Vector2(target.x,0.99))
	check(water.effect==0 and water.index==0, "no score from taps, wrong start or empty floor")
	r.abort(s)
	reset()
	s.pet.social.last_reward_at = Time.get_unix_time_from_system()
	s.wellbeing.lonely_seconds = 5000
	var bond := s.pet.bond
	check(r.start(s,"balloon","figa",true,"",false,4,false,"luna"),"balloon on cooldown")
	var balloon: Adventure = r.trio
	var sky := Vector2(balloon.LINE[balloon.target].x,0.02)
	drag(sky,sky)
	check(balloon.effect==0 and balloon.index==0 and s.wellbeing.lonely_seconds==5000, "empty sky does not complete a balloon")
	check(solve(),"complete despite reward cooldown")
	persist()
	check(s.wellbeing.lonely_seconds==0 and s.pet.bond==bond, "companionship without a second reward")
	reset()
	check(not r.start(s,"coach","bruno",true,"",false,4,false,"luna"),"coach requires Mika")
	check(not r.start(s,"party","mika",true,"bruno",false,4,false,"bruno"),"unique dogs")
	for key in Adventure.PAIRS:
		reset()
		check(r.start(s,"neighbors",key.get_slice("+",0),true,"",false,2,true,key.get_slice("+",1)),"meet "+key)
		var a: Adventure = r.trio
		check(a.pair_key==key and a.watch_only,"scene")
		r.choose("watch")
		r.advance(s,3.8)
		check(a.watch_only,"observation")
		r.choose("help")
		r.choose("finish")
		check(not a.watch_only and not a.deeds.is_empty(),"response")
		persist()
	reset()
	check(r.start(s,"party","figa",true,"mika",false,5,true,"bruno"),"four")
	r.choose("finish")
	check(r.phase=="group","prevent instant finish")
	r.choose("rope")
	drag(Vector2(0.20,0.8),Adventure.FRIENDS[3])
	check(r.trio.leader==3 and r.trio.action=="rope","fourth dog gets rope")
	r.choose("rest")
	r.advance(s,2.1)
	r.choose("finish")
	persist()
	for dog in ["mika","figa","bruno"]:
		check(N.friend(s.pet,dog).last=="party" and Dev.memory(s.pet,dog).played.party==1,"all three remembered")
	reset()
	check(r.start(s,"sneak","figa",false,"",false,4,false,"luna"),"stealth")
	drag(Vector2(0.13,0.84),Vector2(0.9,0.84))
	check(r.mistakes==1,"reject fast swipe")
	r.touch("down",Vector2(0.13,0.84))
	r.advance(s,0.6)
	r.touch("move",Vector2(0.30,0.84))
	r.touch("cancel",Vector2.ZERO)
	check(not r.trio.held and r.trio.progress>0,"slow progress")
	for id in Adventure.EVENTS:
		var a: Adventure = r.trio
		a.event = id
		r.choose("event")
		check(a.event.is_empty(),"optional event "+id)

func routes() -> void:
	reset()
	var c := C.new()
	for i in 3:
		c.open(s.pet,i)
		c.label = "Ścieżka %d" % i
		c.generate(r.rng,s.pet,i==1)
		check(Dev.valid_course(c.items),"generated")
		var pos := C.center(c.items[0].cell)
		var pos2 := C.center(c.items[1].cell)
		c.touch("down",pos)
		c.touch("up",pos2)
		c.order(1)
		check(C.center(c.items[1].cell)==pos2,"move and reorder")
		check(c.store(s),"explicit slot save")
		var loaded := s.storage._read(s.storage.path)
		check(loaded.status=="ok" and Dev.data(loaded.pet).courses[str(i)].items==c.items,"course round trip")
		for mode in ["solo","relay","race"]:
			reset()
			var config := {"mode":mode,"items":c.items}
			var prev := N.friend(s.pet,"mika").duplicate()
			check(r.start(s,"custom","" if mode=="solo" else "mika",true,"",false,92,true,"",config),"route "+mode)
			check(solve(),"complete track")
			persist()
			if mode=="solo": check(prev==N.friend(s.pet,"mika"),"solo no companion")
	check(Dev.data(s.pet).courses.size()==3,"three slots")
	check(not Dev.valid_course([{"cell":2,"type":"ring"},{"cell":2,"type":"stand"}]),"overlap rejected")

func safety() -> void:
	reset()
	var before := s.pet.to_dict()
	check(r.start(s,"coach","luna",true,"",false,3,false,"mika") and solve(),"finish before failure")
	var storage := s.storage
	s.storage = Broken.new(storage.path)
	check(not r.praise(s) and s.pet.to_dict()==before,"rollback")
	s.storage = storage
	reset()
	before = s.pet.to_dict()
	check(r.start(s,"balloon","figa",true,"",false,1,false,"mika"),"interrupt")
	s.suspend_session()
	check(not r.active() and not r.praise(s) and s.pet.social==before.social and s.pet.milestones==before.milestones,"cancel background round")

func _initialize() -> void:
	s.pet = PetState.create(84)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root()+"/yuf-adventures-%s/pet.json"%Time.get_ticks_usec())
	s.local_clock = func(): return day*86400.0+12*3600
	s.active = true
	s.wellbeing.begin(s.pet)
	reset()
	check(s.flush(),"initial save")
	character()
	stories()
	games()
	routes()
	safety()
	s.free()
	print("ADVENTURES: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
