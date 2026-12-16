extends SceneTree

const G := preload("res://scripts/systems/social_growth.gd")
const S := preload("res://scripts/systems/character_style.gd")
const F := preload("res://scripts/systems/friend_memories.gd")
const N := preload("res://scripts/systems/neighborhood.gd")
const T := preload("res://scripts/systems/pack_round.gd")
const TEAMS := [["figa","bruno"],["figa","luna"],["bruno","luna"]]

class FailedStorage extends SaveSystem:
	func save_pet(_pet: PetState) -> bool: return false

var s := GameSession.new()
var r := s.club
var day := 100
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func fresh() -> void:
	r.abort(s)
	s.pet.fatigue = 0.0
	s.pet.social.last_reward_at = 0.0
	for k in s.pet.needs: s.pet.needs[k] = 92.0

func verify() -> void:
	var doc := s.storage._read(s.storage.path)
	check(doc.status=="ok","writable save")
	if doc.status == "ok":
		for key in ["style","friends_memory","neighborhood","growth"]:
			check(doc.pet.social.get(key)==s.pet.social.get(key),key+" after JSON")
		# Godot writes timestamps with fewer fractional digits than the live clock.
		check(absf(doc.pet.social.last_reward_at-s.pet.social.last_reward_at)<0.001,"reward cooldown")
		check(absf(doc.pet.social.activities.quiet_until-s.pet.social.activities.quiet_until)<0.001,"quiet time")
		check(doc.pet.milestones==s.pet.milestones, "achievements after JSON")
	var before := s.pet.to_dict()
	check(not r.praise(s) and s.pet.to_dict()==before,"no double reward")

func character() -> void:
	var p := PetState.create(802)
	var before := p.to_dict()
	check(S.favorites(p)==[] and F.reply(p,"luna").is_empty() and p.to_dict()==before,"lazy extension")
	for k in S.STYLES:
		p = PetState.create(803)
		for i in 12: S.note(p,k,"figa",day)
		check(p.social.style.size()==2 and S.dominant(p).is_empty(),"one-day limit")
		S.note(p,k,"figa",day+1)
		check(S.dominant(p)==k and G.profile(p).contains(S.STYLES[k][0]),"emerging "+k)
		check(S.greeting(k).clip in PetAnimator.CLIPS,"greeting "+k)
		check(S.choose_game(p,"figa","",0) in S.PLAY[k],"personal game")
		for i in 30: S.note(p,"lead" if k!="lead" else "care","luna",day+20+i)
		check(p.social.style.size()==24 and S.dominant(p)!=k,"flexible "+k)
	for field in [{"friends_memory":{"paths":{"bird":0}}},{"friends_memory":{"garden":{"day":3,"stage":3,"seed":1}}},{"friends_memory":{"gestures":{"figa":"bad"}}},{"style":[{"style":"unknown","day":2,"friend":""}]},{"style":{}},{"friends_memory":{"paths":{"cat":-1}}}]:
		check(not PetState.valid_social(p.social.merged(field,true)),"invalid optional data")
	p = PetState.create(804)
	for i in 5:
		S.note(p,"sport","figa",i)
		S.note(p,"explore","bruno",i)
	check(S.dominant(p,"figa")=="sport" and S.dominant(p,"bruno")=="explore","individual preferences")
	p.skills.roll.mastery = 100
	p.skills.roll.successes = 4
	check(S.best_trick(p)=="roll","best demonstrated trick")
	F.keep(p,"bruno","help")
	for i in 15:
		N.meet(p,"figa",(i+1)*86400.0,"race")
		G.record(p,"figa",(i+1)*86400.0,"race","turn",false,0)
	check(G.data(p).album.size()==8 and F.gesture(p,"bruno")=="help","gestures outlive album")

func tale(branch: int) -> bool:
	for i in 60:
		if r.phase=="praise": return true
		if r.phase!="adventure": return false
		var a := r.pair
		if a.effect>0 or not a.ready():
			r.advance(s,1.1)
			continue
		match a.action:
			"fork": r.choose("a" if branch==0 else "b")
			"parcel","door","track","route": r.choose(str(a.target))
			_: r.choose(a.action)
	return false

func stories() -> void:
	for who in F.TALES:
		for branch in 2:
			fresh()
			check(r.start(s,"outing",who) and tale(branch),"play through "+who)
			check(r.praise(s) and F.path(s.pet,who)==branch,"save ending")
			check("ending_%s_%d"%[who,branch] in s.pet.milestones,"permanent ending")
			check(not F.reply(s.pet,who).is_empty(),"visitor remembers")
			verify()
			if who=="figa":
				fresh()
				check(r.start(s,"race","figa") and r.limit==3+int(branch==0),"Figa remembers the race")
			if who=="cat":
				fresh()
				check(r.start(s,"meet",who),"cat returns")
				r.advance(s,2)
				check(r.phase==("yarn_back" if branch==0 else "rest"),"different cat responses")
			if who=="post":
				fresh()
				check(r.start(s,"meet",who) and tale(0) and r.praise(s),"new delivery")
	for i in 4:
		if i>=2: day+=1
		fresh()
		check(r.start(s,"plant","gardener",true,"2"),"new seed")
		r.choose("water")
		r.advance(s,2)
		check(r.praise(s) and F.garden(s.pet).stage==maxi(i-1,0),"water on distinct days")
		verify()
	check(s.pet.milestones.has("garden_friend_2"),"bloom")
	fresh()
	F.keep(s.pet,"figa","turn")
	check(r.start(s,"relay","figa") and r.motion=="return_ball","reciprocal first turn")
	r.advance(s,2)
	check(r.phase=="free","actual change of order")
	fresh()
	F.keep(s.pet,"bruno","help")
	check(r.start(s,"meet","bruno") and r.phase=="scent","Bruno returns a favor")
	fresh()
	check(r.start(s,"lesson","luna",true,"together"),"together lesson")
	var pts := r.lesson.points
	r.touch("down",pts.front())
	r.touch("move",pts[1])
	r.touch("up",pts.back())
	r.advance(s,2)
	check(r.praise(s) and N.stage(s.pet,"together")==1,"together learned")
	verify()

func solve() -> bool:
	var a := r.trio
	for i in 250:
		if r.phase=="praise": return true
		if r.phase!="group": return false
		if a.effect>0 or a.show>=0 or not a.ready():
			r.advance(s,0.28)
			continue
		check(not a.prompt().is_empty(),"active prompt")
		match a.action:
			"pass":
				var origin := a.ball_origin()
				var dest: Vector2 = a.VERTICES[a.target]
				r.touch("down",origin)
				r.touch("up",dest)
			"track","place": r.choose(str(a.stamps.find(a.target)))
			"song": r.choose(str(a.rhythm[a.echo]))
			"basket": r.choose(str(a.target))
			"spread":
				r.touch("down",a.START)
				r.touch("move",a.END)
				r.touch("up",a.END)
			"balance":
				var point := Vector2(0.20 if a.target==0 else 0.80,0.80)
				r.touch("down",point)
				r.touch("up",point-Vector2(0,0.22))
			_: r.choose(a.action)
	return false

func games() -> void:
	for game in G.GROUP:
		for team in TEAMS:
			for casual in [false,true]:
				fresh()
				var p := s.pet
				var n := int(N.record(p,game).plays)
				var first := int(N.friend(p,team[0]).get("rounds",0))
				var second := int(N.friend(p,team[1]).get("rounds",0))
				var academy: Dictionary = N.data(p).academy.duplicate(true)
				var skills := p.skills.duplicate(true)
				var bond := p.bond
				check(r.start(s,game,team[0],casual,"",false,n+26,casual,team[1]),"start "+game)
				check(solve(),"play "+game)
				check(r.praise(s) and r.saved,"commit "+game)
				check(N.record(p,game).plays==n+int(not casual),"one score")
				check(p.social.style.any(func(e): return e.friend==team[0] and e.get("other")==team[1]),"both friends shape preferences")
				check(N.friend(p,team[0]).rounds==first+1 and N.friend(p,team[1]).rounds==second+1,"both friendships")
				if casual:
					check(N.data(p).academy==academy and p.skills==skills and p.bond==bond,"no rewards when casual")
				else: check(N.record(p,game).best==5 and r.mistakes==0,"flawless challenge")
				verify()
	for team in TEAMS:
		fresh()
		s.pet.life.mood = "sleepy"
		check(r.start(s,"pack",team[0],true,"",false,33,false,team[1]),"quiet play")
		check(r.trio.action=="rest","sleepy dogs choose rest")
		for i in 10:
			r.advance(s,6)
			check(r.trio.action not in ["ball","tag"],"no forced exertion")
		fresh()
		s.pet.life.mood = "playful"
		check(r.start(s,"pack",team[0],true,"",false,27,false,team[1]),"invited")
		r.choose("finish")
		check(r.phase=="group","no empty meeting")
		r.advance(s,3)
		r.advance(s,6)
		check(r.trio.action=="observe" and r.trio.watched,"friends play independently")
		r.choose("ball")
		check(r.trio.action=="ball","join the pass")
		var actions := []
		for i in 20:
			r.advance(s,6)
			if not r.trio.action in actions: actions.append(r.trio.action)
		check(actions.size()>=4,"autonomous interaction")
		for k in T.COMMANDS:
			r.choose(k)
			check(r.trio.action==k,"command "+k)
		r.advance(s,6)
		check(r.trio.action not in T.COMMANDS,"resumes play")
		r.choose("finish")
		check(r.praise(s) and not r.trophy,"free session")
		verify()

func safety() -> void:
	fresh()
	check(not r.start(s,"band","figa"),"no phantom guest")
	check(not r.start(s,"band","figa",true,"",false,0,false,"figa"),"no twins")
	check(not r.start(s,"pack","cat",true,"",false,0,false,"bruno"),"dogs only")
	check(not r.start(s,"outing","bird") and not r.start(s,"plant","gardener",true,"4"),"reject invalid encounters")
	var before := s.pet.to_dict()
	check(r.start(s,"triangle","bruno",false,"",false,99,false,"luna"),"timed passes")
	var a := r.trio
	r.touch("down",a.ball_origin())
	r.touch("cancel",Vector2.ZERO)
	r.touch("up",a.VERTICES[a.target])
	check(not a.held and a.index==0 and a.mistakes==0 and a.effect==0,"cancel drag")
	r.choose(str(a.target))
	check(a.mistakes==1 and a.index==0,"early pass")
	r.choose("slow")
	check(solve() and a.assisted,"help still playable")
	var old := s.storage
	s.storage = FailedStorage.new(old.path)
	check(not r.praise(s) and s.pet.to_dict()==before,"atomic rollback of both friendships")
	s.storage = old
	fresh()
	check(r.start(s,"band","figa",true,"",false,41,false,"luna"),"listen")
	r.advance(s,2)
	r.advance(s,2)
	r.choose(str((r.trio.rhythm[0]+1)%3))
	check(r.trio.show==0 and r.mistakes==1,"listen again after missed cue")
	s.suspend_session()
	check(not r.active() and not r.praise(s),"suspended round discarded")

func _initialize() -> void:
	s.pet = PetState.create(81)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root() + "/yuf-pack-%s/pet.json" % Time.get_ticks_usec())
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
	print("PACK: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
