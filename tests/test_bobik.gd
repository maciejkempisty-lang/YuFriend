extends SceneTree

const Memory := preload("res://scripts/systems/bobik_memory.gd")
const Games := preload("res://scripts/systems/bobik_games.gd")
var passed:=0
var failed:=0
var app: GameUI
var s: GameSession
var dt:=1.0/60

func check(ok: bool, line: String) -> void:
	if ok: passed+=1
	else:
		failed+=1
		push_error(line)

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	for fps in [30,60,120]:
		dt=1.0/fps
		mechanics()
		await household(fps)
	print("BOBIK ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func tick(seconds: float) -> void:
	var room:=app.room
	for i in ceili(seconds/dt):
		room.animator._process(dt)
		room.bobik.update(room,s,dt,true)
		room._process(dt)

func household(fps: int) -> void:
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=preload("res://tests/helper_paths.gd").data_root().path_join("rabbit-%s-%s/pet.json" % [fps,Time.get_ticks_usec()])
	s=app.session
	s.local_clock=func(): return 100*86400.0+12*3600
	app.room.ambient_life.life.autoplay=false
	root.add_child(app)
	app.music.stop()
	app.effects.stop_all()
	s.set_process(false)
	app.set_process(false)
	s.initiatives_enabled=false
	s.pet.resting=false
	for k in s.pet.needs: s.pet.needs[k]=96.0
	s.activity="idle"
	s.pet.social.erase("bobik")
	var b:=app.room.bobik
	var r:=app.room
	r.animator.set_process(false)
	r.set_process(false)
	var old:=s.pet.to_dict()
	check(PetState.valid_social(s.pet.social),"old save without rabbit")
	var legacy:={"first":"gloria","spot":"window","wait":true}
	var soc:=s.pet.social.duplicate(true)
	soc.bobik=legacy.duplicate()
	check(PetState.valid_social(soc),"v89 memory")
	for inval in [{"rhythm":"bbbbb"},{"rhythm":"xx"},{"tunnel":-1},{"music":13},{"last":"figa"},{"pictures":["paw","paw"]},{"left":"yes"},{"first":12}]:
		soc.bobik=legacy.merged(inval,true)
		check(not PetState.valid_social(soc),"reject bad companion field "+str(inval.keys()[0]))
	s.pet.social.bobik=legacy.duplicate()
	Memory.note(s.pet,"rug")
	check(s.pet.social.bobik.spot=="window","one event preserves favourite")
	Memory.note(s.pet,"rug")
	check(s.pet.social.bobik.spot=="rug","repeated memory")
	for i in 50: Memory.note(s.pet,"window")
	check(s.pet.social.bobik.window==12 and s.pet.social.bobik.spot=="window","bounded memory")
	s.pet.social.erase("bobik")
	s.pet.social.growth={"traits":{"empathy":85,"playful":36,"independent":33}}
	check(Memory.approach(s.pet)=="gentle","empathy")
	s.pet.social.growth.traits.playful=90
	check(Memory.approach(s.pet)=="feint","mischief")
	s.pet.social.growth.traits.independent=93
	check(Memory.approach(s.pet)=="bring","initiative")
	s.pet.social.erase("growth")
	tick(4.0)
	check(b.state=="return" and not Memory.of(s.pet).wait,"wait for response")
	tick(14.5)
	var m:=Memory.of(s.pet)
	check(m.get("reply")=="paw" and not m.wait and m.get("rounds")==1,"actual paw, no human credit at %d, state %s %s" % [fps,b.state,str(m)])
	r.pet_world=RoomLayout.START
	r.ball_world=RoomLayout.STATIONS.ball.position
	r.ball_target=r.ball_world
	b._enter_state("invite")
	tick(9.2)
	check(not r.moving and r.animator.current!="walk","finished retreat")
	check(m.get("left",false) and m.last=="gloria" and m.reply=="later","leave one ball at the tunnel "+str(m))
	check(r.ball_world.distance_to(b.LEFT)<2,"ball physically at tunnel "+str(r.ball_world))
	check(s.flush(),"save pending invitation")
	var loaded:=s.storage.load_pet()
	check(loaded.writable and loaded.pet.social.bobik.get("left",false),"pending visit survives")
	b.pet_key=""
	r.pet_world=RoomLayout.START
	r.ball_world=RoomLayout.STATIONS.ball.position
	r.ball_target=r.ball_world
	tick(0.1)
	check(r.ball_world.distance_to(b.LEFT)<2,"one restored ball")
	tick(4.3)
	check(not m.has("left") and m.last=="bobik","delayed response")
	m.left=true
	r.ball_target=Vector2(661,300)
	tick(0.2)
	check(not m.has("left") and r.ball_target.x==661,"new throw takes precedence")
	b._rest()
	b.had_rest=true
	r.pet_world=RoomLayout.START
	r.ball_world=RoomLayout.STATIONS.ball.position
	r.ball_target=r.ball_world
	b._enter_state("invite")
	tick(10)
	check(m.last=="gloria" and m.get("reply")=="nose" and not m.wait,"invitation accepted by rabbit")
	var previous:=s.pet.social.duplicate(true)
	s.suspended=true
	b.update(r,s,120,true)
	check(not b.visible and previous==s.pet.social,"no offline credit")
	s.suspended=false
	s.pet.resting=true
	s.activity="sleep"
	r.pet_world=Vector2(205,306)
	tick(9.0)
	check(b.position.distance_to(b.BED)<3 and b.sprite.frame==22 and m.get("nap")==1,"sleeping together")
	tick(8.0)
	check(m.get("nap")==1,"no duplicate nap")
	s.pet.resting=false
	s.activity="idle"
	tick(0.1)
	check(b.sprite.frame==23,"yawn after nap")
	check(s.pet.needs==old.needs and s.pet.skills==old.skills and s.pet.bond==old.bond and s.pet.social.games==old.social.games,"does not spend needs or grant rewards")
	var before:=s.pet.social.duplicate(true)
	check(not Memory.finish(s,"music","xyz") and before==s.pet.social,"bad tune rolls back")
	s.suspended=true
	check(not Memory.finish(s,"tunnel",""),"suspended reward rejected")
	s.suspended=false
	check(Memory.finish(s,"music","pbpp"),"remember custom song")
	var latest:=s.storage.load_pet()
	check(latest.status=="loaded" and latest.pet.social.bobik.rhythm=="pbpp","composition persisted")
	var original:=s.pet.photos.duplicate(true)
	for i in KeepsakeSystem.MAX_PHOTOS: s.pet.photos.append({"id":"%024x"%i,"at":1000,"caption":"Album"})
	var full:=s.pet.photos.duplicate(true)
	var unchanged:=s.pet.social.duplicate(true)
	var preview:=Image.create_empty(8,8,false,Image.FORMAT_RGBA8)
	app.bobik_panel._store("nap",preview,"Drzemka")
	check(s.pet.photos==full and s.pet.social==unchanged,"a full album preserves all photos and unused memory")
	s.pet.photos.assign(original)
	for condition in [CareEpisode.SAD,CareEpisode.WEAK,CareEpisode.SICK]:
		s.pet.care_episode=CareEpisode.prolonged_state(s.pet,condition,Time.get_unix_time_from_system(),0)
		var status:=s.pet.care_episode.duplicate(true)
		var needs:=s.pet.needs.duplicate(true)
		tick(7.0)
		app.bobik_panel.open("tunnel")
		check(not app.bobik_panel.visible and not b.can_interact and not s.bobik_play and not Memory.finish(s,"tunnel",""),"care ahead of game "+condition)
		check(b.sprite.frame==22 and b.position.distance_to(r.pet_world)<150 and s.pet.care_episode==status and s.pet.needs==needs and unchanged==s.pet.social,"rabbit stays near without healing "+condition)
	await preload("res://tests/helper_scene.gd").close(app)

func wait_for(g: Games, phase: String, timeout:=7.0) -> void:
	for i in ceili(timeout/dt):
		if g.phase==phase: return
		g.advance(dt)
	check(g.phase==phase,"expected "+phase+" got "+g.phase)

func mechanics() -> void:
	var g:=Games.new()
	g.begin("tunnel")
	for i in 3:
		var zero:=g.origin()
		var target:=g.gate()
		for j in 8:
			g.down(zero,Vector2.ONE*0.1)
			g.up(target,true)
			check(g.phase=="aim" and not g.held and g.step==i,"cancel")
		g.down(zero,Vector2.ONE*0.1)
		g.up(Vector2(0.92,0.65),false)
		check(g.phase=="retrieve","too hard")
		wait_for(g,"aim")
		g.down(zero,Vector2.ONE*0.1)
		g.move(target)
		check(g.aligned(),"guide")
		g.up(target,false)
		check(g.phase=="through","shoot")
		wait_for(g,"result" if i==2 else "aim")
	for n in 12:
		g.begin("detective")
		var last:=-1
		for i in 3:
			wait_for(g,"search")
			var clues:=[g.clue(0),g.clue(1)]
			var answer:=(1 if "Prawo" in clues else 0)+(2 if "Blisko" in clues else 0)
			check(g.target!=last and g.target==answer,"exactly one spot")
			last=answer
			g.choose((answer+1)%4)
			check(g.phase=="show" and g.step==i and g.target==answer,"retry without reroll")
			wait_for(g,"search")
			g.choose(answer)
			check(g.phase=="found","found")
		wait_for(g,"result")
	g.begin("music","bppb")
	check(g.patterns[0]=="bp","known melody")
	for i in 3:
		wait_for(g,"repeat")
		g.beat("p" if g.patterns[i][0]=="b" else "b")
		check(g.phase=="retry","wrong note")
		wait_for(g,"repeat")
		for c in g.patterns[i]: g.beat(c)
		check(g.phase=="matched","played")
	wait_for(g,"compose")
	g.beat("b")
	g.play_custom()
	check(g.phase=="compose","at least two beats")
	for c in "ppbp": g.beat(c)
	check(g.composition=="bppb","four-beat bound")
	wait_for(g,"result")
