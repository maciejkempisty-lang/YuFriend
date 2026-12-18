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
	check_art()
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
	for inval in [{"rhythm":"bbbbb"},{"rhythm":"xx"},{"tunnel":-1},{"music":13},{"last":"figa"},{"pictures":["paw","paw"]},{"left":"yes"},{"first":12},{"confidence":3},{"asleep":"false"},{"story":"bad"},{"recent":["foo"]},{"recent":["music","music","music","music","music","music","music"]}]:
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
	check(b.position.distance_to(b.BED)<3 and b.sprite.frame in range(31,36) and m.get("nap")==1,"sleeping together")
	var poses: Array[int]=[]
	var before_sleep:=s.pet.social.duplicate(true)
	for i in ceili(8/dt):
		tick(dt)
		if poses.is_empty() or poses.back()!=b.sprite.frame: poses.append(b.sprite.frame)
	check(poses.has(31) and poses.has(32) and poses.has(33),"gentle breathing")
	var flick:=poses.find(35)
	check(flick>0 and poses.slice(flick-1,flick+2)==[34,35,34] and poses.count(35)==1,"one ear twitch between breaths")
	check(b.position==b.BED and b.sprite.position==Vector2.ZERO,"sleep stays on the cushion")
	var elapsed:=b.age
	var resting_pose:=b.sprite.frame
	s.suspended=true
	tick(1.7)
	s.suspended=false
	check(b.age==elapsed and b.sprite.frame==resting_pose,"nap animation pauses in background")
	check(m.get("nap")==1 and s.pet.social==before_sleep,"no duplicate nap")
	check(s.flush() and not Memory.share_nap(s.storage.load_pet().pet),"same nap after cold load")
	var v92:PetState=s.storage.load_pet().pet
	Memory.of(v92).erase("asleep")
	Memory.restore_sleep(v92)
	check(not Memory.share_nap(v92) and Memory.of(v92).nap==1,"do not recount a legacy sleep")
	v92.rhythm.offset_minutes=0
	v92.rhythm.awake_until=0
	var later:=v92.last_seen_at+86400
	NeedsSystem.catch_up_rhythm(v92,later,102*86400.0)
	check(v92.resting and Memory.share_nap(v92) and Memory.of(v92).nap==2,"wake while app was closed")
	b.pet_key=""
	tick(9.0)
	check(m.nap==1 and b.sprite.frame in range(31,36),"same nap, new approach")
	s.pet.resting=false
	s.activity="idle"
	tick(0.1)
	check(b.sprite.frame==23 and not m.get("asleep",false),"yawn after nap")
	s.pet.resting=true
	s.activity="sleep"
	tick(5)
	check(m.nap==2,"next nap after waking")
	s.pet.resting=false
	s.activity="idle"
	tick(3)
	check(s.pet.needs==old.needs and s.pet.skills==old.skills and s.pet.bond==old.bond and s.pet.social.games==old.social.games,"does not spend needs or grant rewards")
	var before:=s.pet.social.duplicate(true)
	check(not Memory.finish(s,"music","xyz") and before==s.pet.social,"bad tune rolls back")
	s.suspended=true
	check(not Memory.finish(s,"tunnel",""),"suspended reward rejected")
	s.suspended=false
	check(Memory.finish(s,"music","pbpp"),"remember custom song")
	var latest:=s.storage.load_pet()
	check(latest.status=="loaded" and latest.pet.social.bobik.rhythm=="pbpp","composition persisted")
	m=Memory.of(s.pet)
	for game in ["tunnel","detective","music","music","detective","tunnel"]: Memory.remember_choice(s.pet,game)
	check(m.recent.size()==6 and Memory.favourite(s.pet)=="music","last winner holds tie")
	m.erase("favourite")
	check(Memory.favourite(s.pet,0)!=Memory.favourite(s.pet,1),"alternate on a tie")
	var original:=s.pet.photos.duplicate(true)
	for i in KeepsakeSystem.MAX_PHOTOS: s.pet.photos.append({"id":"%024x"%i,"at":1000,"caption":"Album"})
	var full:=s.pet.photos.duplicate(true)
	var unchanged:=s.pet.social.duplicate(true)
	var preview:=Image.create_empty(8,8,false,Image.FORMAT_RGBA8)
	app.bobik_panel._store("nap",preview,"Drzemka")
	check(s.pet.photos==full and s.pet.social==unchanged,"a full album preserves all photos and unused memory")
	s.pet.photos.assign(original)
	ball_signals()
	adventures()
	Memory.set_story(s.pet,"leaf")
	unchanged=s.pet.social.duplicate(true)
	for condition in [CareEpisode.SAD,CareEpisode.WEAK,CareEpisode.SICK]:
		s.pet.care_episode=CareEpisode.prolonged_state(s.pet,condition,Time.get_unix_time_from_system(),0)
		var status:=s.pet.care_episode.duplicate(true)
		var needs:=s.pet.needs.duplicate(true)
		tick(7.0)
		app.bobik_panel.open("tunnel")
		check(not app.bobik_panel.visible and not b.can_interact and not s.bobik_play and not Memory.finish(s,"tunnel",""),"care ahead of game "+condition)
		check(b.story.carried!=Vector2.INF,"quiet leaf by bed")
		check(b.sprite.frame==22 and b.position.distance_to(r.pet_world)<150 and s.pet.care_episode==status and s.pet.needs==needs and unchanged==s.pet.social,"rabbit stays near without healing "+condition)
	await preload("res://tests/helper_scene.gd").close(app)

func ball_signals() -> void:
	var r:=app.room
	var b:=r.bobik
	var m:=Memory.of(s.pet)
	var energy:float=s.pet.needs.energy
	m.erase("confidence")
	m.erase("left")
	for round_index in 3:
		r.cancel_activity()
		r.pet_world=RoomLayout.START
		r.ball_world=RoomLayout.STATIONS.ball.position
		r.ball_target=r.ball_world
		b._reset(s.pet.pet_id,false)
		b.pending_check=false
		s.pet.needs.energy=40.0 if round_index==2 else 95.0
		for i in ceili(7/dt):
			tick(dt)
			if b.state=="return": break
		check(b.cautious==(round_index==2),"learn after two answers")
		if round_index==0:
			check(b.stop_pass(r) and b.state=="pause_ball","stop moving ball")
			tick(1.45)
			check(r.ball_target==r.ball_world and not m.has("confidence"),"pause has no credit")
			tick(2)
		tick(1.2)
		check(b.gentle_return(r,r.ball_world+Vector2(82,0)),"return offered ball")
		tick(1.55)
		check(m.get("confidence")==mini(2,round_index+1),"answer recognised")
		if round_index==0:
			check(b.gentle_return(r,r.ball_world+Vector2(82,0)),"same encounter")
			tick(1.45)
			check(m.get("confidence")==1,"no second credit")
		if round_index==1:
			for i in ceili(6/dt):
				tick(dt)
				if b.state=="again" and b.touches==2: break
			check(b.state=="again" and b.touches==2,"two taps for encore %s %d" % [b.state,b.touches])
		if round_index==2:
			var start:=r.ball_target
			tick(4.5)
			check(b.state=="enough" and b.touches==1 and r.ball_target.x>start.x,"tired, nose ball away")
			tick(4)
			check(b.state=="rest" and b.next_meeting-b.clock>60,"undisturbed rest")
	s.pet.needs.energy=energy

func through_door() -> void:
	var from:=s.in_yard
	app._toggle_yard()
	for i in ceili(17/dt):
		if app.yard_transition.phase.is_empty(): break
		tick(dt)
		app.yard_transition._process(dt)
	check(from!=s.in_yard and not s.portal_active,"real gate and door")

func adventures() -> void:
	var r:=app.room
	var b:=r.bobik
	var m:=Memory.of(s.pet)
	var story:=b.story
	s.weather.override_kind="sun"
	m.erase("left")
	m.spot="rug"
	through_door()
	tick(15)
	check(m.get("story")=="leaf","walk from gate to leaf %s %s" % [story.scene,r.pet_world])
	through_door()
	tick(27)
	check(m.get("story")=="den" and story.placed_here,"autonomous den %s %s %s" % [story.scene,r.pet_world,m.get("story")])
	through_door()
	tick(1)
	through_door()
	tick(24)
	check(not m.has("story"),"den scene finished")
	for i in 2:
		s.weather.override_kind="after_rain"
		through_door()
		tick(26)
		check(m.get("shortcut",false) and m.get("story")=="wet","puddle %s %s %s %s %s %s %s"%[i,dt,r.pet_world,b.position,story.scene,story.step,r.animator.current])
		through_door()
		tick(26)
		check(not m.has("story") and story.tracks==0,"dry floor")
	for i in 2:
		through_door()
		Memory.set_story(s.pet,"trick")
		tick(1.0)
		check(story.scene.is_empty(),"show only at home")
		through_door()
		var lifted:=false
		for j in ceili(20/dt):
			tick(dt)
			if story.lift>0: lifted=true
		check(lifted==(i==1) and m.get("imitated",false) and not m.has("story"),"show roles switch")
	Memory.set_story(s.pet,"leaf")
	r.pet_world=RoomLayout.START
	b._rest()
	tick(1.0)
	check(story.scene=="choose","can resume")
	s.suspended=true
	tick(0.5)
	check(not story.visible and m.get("story")=="choose","trace survives suspension")
	s.suspended=false
	tick(1.0)
	check(story.down(r,r.world_to_screen(story.TUNNEL)),"select tunnel")
	story.release(r,r.world_to_screen(story.TUNNEL),false)
	check(m.get("story")=="den","tap instead of drag %s %s %s %s %s" % [r.render_rect,r.world_to_screen(story.TUNNEL),story.scene,r._pointer_id,story.visible])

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
		wait_for(g,"catch")
		g.catch_lane(g.lane)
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
	check(g.composition=="bppb" and g.phase=="compose","four-beat bound, editable until confirmed")
	g.play_custom()
	wait_for(g,"result")

	for rhythm in ["pp","bb","bbb","pbbp","pppp","bppb"]:
		for role in ["b","p"]:
			g.begin("music",rhythm,true)
			g.pick_role(role)
			var played:=0
			for i in ceili(24/dt):
				g.advance(dt)
				if g.phase=="result": break
				if g.phase=="solo":
					g.advance(75.0)
					check(g.phase=="solo","no time limit")
					g.beat(rhythm[g.entered.length()])
					played+=1
			check(g.phase=="result" and g.composition==rhythm and played>0 and played<rhythm.length(),"full duet %s %s" % [role,rhythm])
	for i in 12:
		g.begin("detective","",true)
		for j in 3:
			wait_for(g,"search")
			var c:=(1 if "Prawo" in [g.clue(0),g.clue(1)] else 0)+(2 if "Blisko" in [g.clue(0),g.clue(1)] else 0)
			check(c==g.start_patch and g.wind().length_squared()==1 and c+g.wind().x+2*g.wind().y==g.target,"one solution after wind")
			g.choose(g.target)
		wait_for(g,"result")

func check_art() -> void:
	# Pixel hashes of the two approved 25 px B drawings. Ignore RGB in
	# transparent margins, which Godot may bleed during texture import.
	var expected := {
		0: "143e8d493c31ccdec92bd3b0cfaf2cfc6c0c8a1a8a97668e06d6ec639b632d03",
		31: "e25742c8a263993fe1188cc1b72fc72202e84a7934c9a85f1bf75e899d6ffce4"
	}
	var image := preload("res://assets/sprites/bobik/bobik.png").get_image()
	check(image.get_size() == Vector2i(25*36,25), "Bobik B grid")
	var seen := {}
	var paws := PackedByteArray()
	for i in 36:
		var frame := image.get_region(Rect2i(i*25,0,25,25))
		check(frame.get_used_rect().has_area(), "painted frame %d" % i)
		for y in 25:
			for x in 25:
				if frame.get_pixel(x,y).a == 0: frame.set_pixel(x,y,Color(0,0,0,0))
		var digest := HashingContext.new()
		digest.start(HashingContext.HASH_SHA256)
		digest.update(frame.get_data())
		var key := digest.finish().hex_encode()
		check(not seen.has(key), "distinct frame %d" % i)
		seen[key] = true
		if expected.has(i): check(expected[i]==key, "selected B reference %d" % i)
		if i >= 31:
			var bottom := frame.get_region(Rect2i(0,16,25,9)).get_data()
			if i == 31: paws = bottom
			else: check(bottom==paws, "breathing leaves chin and paws still")
