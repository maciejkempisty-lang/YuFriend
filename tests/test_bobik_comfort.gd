extends "res://tests/test_bobik.gd"

class FailedStorage extends SaveSystem:
	func save_pet(_pet: PetState) -> bool:
		return false

func _test() -> void:
	for fps in [30,60,120]:
		dt=1.0/fps
		await visit(fps)
	print("DAILY AND COMFORT ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func visit(fps: int) -> void:
	root.size=Vector2i(390,844)
	root.content_scale_size=root.size
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=preload("res://tests/helper_paths.gd").data_root().path_join("daily-%s-%s/pet.json" % [fps,Time.get_ticks_usec()])
	s=app.session
	s.local_clock=func(): return 100*86400.0+12*3600
	app.room.ambient_life.life.autoplay=false
	root.add_child(app)
	app.music.stop()
	app.effects.stop_all()
	app.effects.enabled=false
	s.set_process(false)
	app.set_process(false)
	s.initiatives_enabled=false
	s.pet.resting=false
	for k in s.pet.needs: s.pet.needs[k]=92.0
	s.activity="idle"
	s.pet.social.erase("bobik")
	app.room.animator.set_process(false)
	app.room.set_process(false)
	app._fit_room()
	app._refresh()
	await process_frame
	var before:=s.pet.to_dict()
	movement()
	check(s.pet.needs==before.needs and s.pet.skills==before.skills and s.pet.bond==before.bond and s.pet.social==before.social,"ambient life has no cost or rewards")
	refusals()
	relief()
	app.queue_free()
	await process_frame

func movement() -> void:
	var r := app.room
	var b := r.bobik
	var daily := b.daily
	b._reset(s.pet.pet_id,false)
	b.pending_check=false
	b.position=b.RUG
	b.daily.next=9
	b.clock=4
	b._rest(0)
	r.look_at_world(Vector2(400,317))
	r.focus_pet()
	tick(1)
	check(absf(r.camera_center().x-r.pet_world.x)<3,"manual return outranks a due pass, got %s %s" % [r.camera_center(),b.state])
	tick(2.2)
	check(not b.sharing() and absf(r.camera_center().x-r.pet_world.x)<3,"keep bowl and ball framed when returning")
	b._reset(s.pet.pet_id,false)
	b.pending_check=false
	b._rest(60)
	r.focus_pet()
	r._update_camera(5)
	daily.rng.seed = 83
	daily.next = dt
	b.update(r,s,dt,true)
	check(not daily.action.is_empty(),"idle choice")
	daily.stop(b)
	for key in ["twirl","lap","hay"]:
		daily.start(b,key)
		var frames := {}
		var jumps := 0
		var airborne := false
		var close := false
		var reached := false
		for i in ceili(17/dt):
			b.update(r,s,dt,true)
			if daily.action.is_empty(): break
			if key=="hay":
				if b.position.is_equal_approx(daily.HAY): reached=true
				if daily.elapsed>1: daily.visit()
			elif daily.orbiting:
				if absf(b.position.x-r.pet_world.x)<90: close=true
				if b.sprite.position.y < -2 and not airborne: jumps+=1
				airborne=b.sprite.position.y < -2
			if b.sprite.texture==daily.STRIP: frames[b.sprite.frame]=true
		check(daily.action.is_empty() and not close and b.sprite.texture==b.STRIP,"end "+key)
		match key:
			"twirl": check(frames.has_all([0,2,3,4]),"front, profile, back and turn")
			"lap": check(jumps==6 and frames.has_all([5,6,7]),"six leaps including front and rear")
			"hay": check(reached and daily.hay_wait>0 and frames.has_all([8,9,10,11,12]),"two bites, short stem, clean cheeks")
	var joined:=0
	var followed:=false
	for i in 28:
		b.position=Vector2(490,300)
		b.hop=0
		r.pet_world=Vector2(700,300)
		r.target_world=Vector2(1010,300)
		r.moving=true
		s.activity="walk"
		b.update(r,s,dt,true)
		var decision := daily.action=="follow"
		if decision:
			joined+=1
			check(b.position.x==490 and daily.lag>0.3,"Bobik notices Gloria first")
		for n in ceili(1.6/dt):
			r.pet_world.x+=dt*100
			b.update(r,s,dt,true)
		check((daily.action=="follow")==decision,"one draw per walk")
		if decision and not followed:
			followed=true
			check(b.position.x>530 and b.position.x<r.pet_world.x-70,"follows behind the moving dog")
			s.activity="idle"
			r.moving=false
			for n in ceili(2.6/dt): b.update(r,s,dt,true)
			check(daily.greeted,"looks at Gloria when she stops")
		r.moving=false
		s.activity="idle"
		b.update(r,s,dt,false)
		check(not b.visible and daily.action.is_empty(),"interrupt on modal")
	check(joined in range(5,24),"sometimes walks alone, sometimes follows")
	daily.start(b,"lap")
	s.pet.resting=true
	b.update(r,s,dt,true)
	check(daily.action.is_empty() and not daily.can_visit,"no dancing at bedtime")
	s.pet.resting=false
	s.activity="idle"

func episode(which: String) -> void:
	s.pet.care_episode=CareEpisode.prolonged_state(s.pet,which,Time.get_unix_time_from_system(),0)
	s.episode.greeted_sadness_until=s.pet.care_episode.until

func refusals() -> void:
	episode(CareEpisode.SAD)
	s.episode.greeted_sadness_until = -1
	s.episode.present(s)
	s.destination_reached()
	s.episode.tick(s,1.4)
	check(s.pose=="sit","offers a stroke and sits quietly")
	s.pet.needs.fullness=51.0
	for key in ["feed","play","toys"]:
		s.pet.care_episode={}
		check(s.act(key),"go to "+key)
		var before:=s.pet.needs.duplicate()
		episode(CareEpisode.SAD)
		s.arrive_at(s._approach_token)
		check(s.activity=="idle" and s.pet.needs==before and not s.cooldowns.get(key,0),"recheck on arrival "+key)
	check(not s.act("feed") and s.last_message.contains("apetytu"),"refuse bowl")
	check(not s.act("play") and not s.throw_ball(RoomLayout.START),"refuse games")
	s.pet.needs.fullness=25.01
	check(not s.act("feed"),"optional meal")
	s.pet.needs.fullness=25.0
	check(not CareEpisode.can_soothe(s) and s.act("feed"),"urgent food always allowed")
	s.arrive_at(s._approach_token)
	check(s.pet.needs.fullness>25 and CareEpisode.kind(s.pet)=="sad","food is not comfort")
	s.activity="idle"
	s.activity_left=0
	s.cooldowns.feed=0
	check(s.episode.care(s,"sit"),"begin sitting")
	s.episode.tick(s,6.99)
	check(not s.act("feed"),"first moments")
	s.episode.tick(s,0.02)
	check(s.pet.care_episode.stage==1 and not s.act("play") and s.act("feed"),"appetite returns before play")
	s._cancel_motion()
	s.activity="idle"

func relief() -> void:
	for which in [CareEpisode.WEAK,CareEpisode.SICK]:
		episode(which)
		check(not s.episode.noses(s) and CareEpisode.kind(s.pet)==which,"no shortcut for "+which)
	episode(CareEpisode.SAD)
	s.wellbeing.care_gap=12345.0
	s.wellbeing.lonely_seconds=13000.0
	check(s.flush(),"sad checkpoint")
	var before:=s.pet.to_dict()
	var old:=s.storage
	s.storage=FailedStorage.new(old.path)
	check(not s.episode.noses(s) and s.pet.care_episode==before.care_episode and s.wellbeing.lonely_seconds==13000,"rollback failed comfort")
	s.storage=old
	check(s.episode.noses(s),"retry")
	var saved:=s.storage.load_pet()
	check(saved.status=="loaded" and saved.pet.care_episode.kind=="" and saved.pet.emotion.lonely==0 and saved.pet.emotion.settling_left>0,"relief survives reload")
	check(s.pet.needs==before.needs and s.pet.skills==before.skills and s.pet.bond==before.bond and saved.pet.emotion.care_gap==12345,"no gameplay reward or physical care")
	check(not s.episode.noses(s) and s.act("feed"),"no duplicate joy and appetite restored")
	s._cancel_motion()
	s.activity="idle"
	s.wellbeing.settling_left=0
	s.wellbeing.lonely_seconds=4500.0
	check(CareEpisode.can_soothe(s) and s.episode.noses(s),"optional company for longing")
