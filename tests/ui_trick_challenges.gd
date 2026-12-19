extends "res://tests/ui_trick_studio.gd"

const Challenge := preload("res://scripts/systems/trick_challenge.gd")

func tap_visible(button: Button) -> void:
	var viewport := app.tricks.scroll
	if viewport.is_ancestor_of(button):
		viewport.ensure_control_visible(button)
		await frames()
	await tap(button)

func wait_butterfly() -> void:
	var f := app.tricks.field
	# Count in simulation time so the same gesture runs at 30/60/120 fps.
	var timeout := create_timer(2*f.challenge.flight_time()+0.5)
	while f.mode=="gesture" and timeout.time_left>0 and f.challenge.score_bow(Challenge.FLOWER,f.flight)!=3:
		await process_frame
	check(f.mode=="gesture" and f.in_target and f.challenge.score_bow(Challenge.FLOWER,f.flight)==3,"flower enters its bright centre")

func sweep() -> void:
	var f := app.tricks.field
	finger(root,f.place(f.challenge.track(0)),true)
	for i in 25:
		drag(root,f.place(f.challenge.track(i/24.0)))
	finger(root,f.place(f.challenge.track(1)),false)

func _run() -> void:
	root.size=Vector2i(390,844)
	root.content_scale_size=root.size
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=root_dir.path_join("challenges/pet.json")
	app.session.local_clock=func(): return 100 * 86400.0 + 12 * 3600
	app.room.ambient_life.life.autoplay=false
	app.safe_area_override=Rect2(0,40,390,770)
	root.add_child(app)
	s=app.session
	s.set_process(false)
	s.initiatives_enabled=false
	s.visitors.wait_left=INF
	s.pet.pet_name="Gloria"
	s.pet.resting=false
	for k in s.pet.needs: s.pet.needs[k]=95.0
	for k in s.pet.skills: s.pet.skills[k].mastery=100.0
	s.pet.skills.roll.mastery=92.0
	s.pet.skills.bow.mastery=92.0
	s.flush()
	s.player_activity()
	app.music.volume_db=-65
	app.effects.stop_all()
	app._fit_room()
	app._refresh()
	await frames()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		for i in 90:
			if app.app_foreground and root.has_focus(): break
			await RenderingServer.frame_post_draw
	var t:=app.tricks
	var f:=t.field
	app._select_tab("training")
	await frames()
	await shot("training")
	check(t.tiles.size()==5 and t.Studio.favorites(s)==["paw","spin","stay"],"five lessons and three shortcuts")
	for tile in t.tiles.values():
		check(app.sheet.get_global_rect().encloses(tile.get_global_rect()) and tile.size.y>=44,"every training card fits")
	await tap(t.tiles.roll)
	var before := s.pet.to_dict()
	check(not t.buttons.has("encore"),"encore is unlocked at mastery")
	await shot("roll-start")
	await tap_visible(t.buttons.demo)
	await create_timer(1.05).timeout
	await shot("roll-demo")
	await until("gesture")
	var from_point := f.place(f.challenge.track(0))
	var to_point := f.place(f.challenge.track(1))
	finger(root,to_point,true)
	finger(root,to_point,false)
	check(f.finger==-1,"begin at the big star")
	finger(root,from_point,true)
	drag(root,f.place(f.challenge.track(0.35)))
	finger(root,to_point,false,0,true)
	check(f.mode=="gesture" and f.challenge.stars==0,"cancel does not award")
	finger(root,from_point,true)
	finger(root,f.place(f.challenge.track(0.4)),false)
	check(f.finger==-1 and f.mode=="gesture" and before==s.pet.to_dict(),"demo and interrupted strokes are free")
	finger(root,from_point,true)
	finger(root,to_point,true,1)
	finger(root,to_point,false,1)
	check(f.finger==0 and f.challenge.progress==0,"second finger cannot steal a roll")
	drag(root,f.place(f.challenge.track(0.52)))
	await create_timer(0.39).timeout
	await shot("roll")
	drag(root,f.place(f.challenge.track(0.94)))
	finger(root,f.place(Vector2(433,284)),false)
	await until("reward")
	check(t.run.mastered and t.run.stars==3 and t.run.saved,"release outside, mastery and three stars")
	check(s.storage.load_pet().pet.skills.roll.mastery==100 and t.Studio.challenge(s,"roll").best==[3,0,0],"mastery and best on disk before reward")
	await shot("roll-win")
	finger(root,f.place(f._head()),true)
	finger(root,f.place(f._head()),false)
	await frames()
	check(t.run.reward=="pet","head moves with the roll")
	await tap_visible(t.buttons.again)
	check(f.challenge.route==1 and f.challenge.track(0).x>300,"the trail reverses on repeat")
	await shot("roll-return")
	sweep()
	await until("reward")
	check(t.run.stars==3 and s.pet.skills.roll.attempts==before.skills.roll.attempts+1,"fast swipe keeps all stars without extra costs")
	await tap_visible(t.buttons.again)
	await shot("roll-slalom")
	await tap_visible(t.buttons.route0)
	check(f.challenge.route==0,"pick a route")
	await tap_visible(t.buttons.route2)
	await tap_visible(t.buttons.assist)
	await until("reward")
	check(t.run.stars<0 and t.Studio.challenge(s,"roll").best==[3,3,0],"assist has no high score")
	await tap_visible(t.buttons.again)
	await tap_visible(t.buttons.encore)
	var start_fatigue:=s.pet.fatigue
	for i in 3:
		check(not t.buttons.has("assist") and f.challenge.from_right==(i==1),"encore alternates sides")
		if i==2: await shot("encore")
		sweep()
		if i<2:
			await until("gesture")
			check(t.Studio.daily_best(s,"roll",100)==0 and t.run.total==(i+1)*3,"unsettled encore")
	await until("reward")
	check(t.run.total==9 and t.Studio.daily_best(s,"roll",100)==9 and s.pet.fatigue==start_fatigue,"one complete encore")
	await shot("encore-win")
	await tap_visible(t.buttons.again)
	check(t.run.step==0 and t.run.total==0 and t.run.encore_day==100,"repeat the same day")
	await tap_visible(t.buttons.practice)
	check(t.run.practicing and t.buttons.has("assist"),"leave the encore for regular assisted practice")
	await tap(t.leave)
	await tap(t.tiles.bow)
	var flower := f.place(Challenge.FLOWER)
	await shot("bow")
	before=s.pet.to_dict()
	finger(root,flower,true)
	finger(root,flower,false)
	check(f.finger==-1 and not t.run.finished,"early flower tap continues")
	await tap_visible(t.buttons.demo)
	await until("gesture")
	await wait_butterfly()
	finger(root,flower,true)
	finger(root,flower,false,0,true)
	check(before==s.pet.to_dict() and f.finger==-1 and f.mode=="gesture","butterfly preview and cancelled tap are free")
	await wait_butterfly()
	await shot("bow-ready")
	finger(root,flower,true)
	finger(root,flower,false)
	await create_timer(0.31).timeout
	await shot("bow-land")
	await until("reward")
	check(t.run.stars==3 and t.run.mastered and t.Studio.challenge(s,"bow").best==[3,0,0],"centre tap and mastery")
	await shot("bow-win")
	await tap_visible(t.buttons.again)
	check(f.challenge.route==1,"new flight on replay")
	await tap_visible(t.buttons.route2)
	await wait_butterfly()
	finger(root,flower,true)
	finger(root,flower,false)
	await until("reward")
	await tap_visible(t.buttons.praise)
	await shot("bow-after")
	var best := t.Studio.challenge(s,"bow")
	check(best.best==[3,0,3],"selected flight on disk")
	await tap(t.tabs.get_child(2))
	await tap_visible(t.buttons.star)
	circle(1,1)
	await until("gesture")
	check(f.key=="roll","star scene waits for the roll")
	sweep()
	await create_timer(0.78).timeout
	await until("gesture")
	check(f.key=="bow","star scene waits for the bow")
	await wait_butterfly()
	finger(root,flower,true)
	finger(root,flower,false)
	await until("reward")
	check(t.run.stars<0 and t.Studio.challenge(s,"bow")==best,"scene keeps personal records separate")
	await tap_visible(t.buttons.watch)
	before=s.pet.to_dict()
	await until("salute")
	check(s.pet.to_dict()==before and t.Studio.challenge(s,"bow")==best,"preview is read-only")
	await tap(t.tabs.get_child(0))
	await tap_visible(t.buttons.all)
	await tap_visible(t.buttons.pin_bow)
	await tap_visible(t.buttons.bow)
	check(f.mode=="auto","home shortcut still works hands-free")
	await until("reward")
	check(t.run.stars<0 and t.Studio.challenge(s,"bow")==best,"watching a home trick never scores")
	await tap_visible(t.buttons.again)
	check(f.mode=="gesture" and f.key=="bow","home to rehearsal")
	await tap_visible(t.buttons.encore)
	for i in 3:
		await wait_butterfly()
		finger(root,flower,true)
		finger(root,flower,false)
		if i<2: await until("gesture")
	await until("reward")
	check(t.run.total==9 and t.Studio.daily_best(s,"bow",100)==9 and t.Studio.challenge(s,"bow")==best,"three butterflies, independent record")
	await shot("bow-encore")
	await tap(t.tabs.get_child(1))
	await shot("training-menu")
	await tap_visible(t.buttons.roll)
	finger(root,f.place(f.challenge.track(0)),true)
	app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await frames()
	check(not t.visible and f.finger==-1,"background cancels a held star")
	app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await frames()
	var stored:=s.storage.load_pet()
	check(stored.status=="loaded" and stored.pet.skills==s.pet.skills and stored.pet.skills.bow.mastery==100,"reload retains both mastered tricks")
	await preload("res://tests/helper_scene.gd").close(app)
	print("CHALLENGES UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
