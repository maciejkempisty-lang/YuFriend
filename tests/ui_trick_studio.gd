extends "res://tests/ui_bobik.gd"

# Touch controls, actual gestures and persistence on a disposable household.
func _run() -> void:
	root.size=Vector2i(390,844)
	root.content_scale_size=root.size
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=root_dir.path_join("studio/pet.json")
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
	s.pet.skills.stay.mastery=92.0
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
	await shot("studio-entry")
	await tap(t.shortcut)
	if not t.visible or not t.buttons.has("paw"):
		check(false, "menu state %s" % [[app.app_foreground,app.selected_tab,s.active,s.busy(),s.activity,s.is_sleeping(),app._dialog_open(),t.buttons.keys()]])
		quit(1)
		return
	await shot("studio-home")
	var before:=s.pet.to_dict()
	await tap(t.buttons.paw)
	check(f.mode=="auto","known request plays at once")
	await until("reward")
	check(s.pet.skills==before.skills,"no training for asking")
	await tap(t.tabs.get_child(1))
	await tap(t.buttons.paw)
	await shot("studio-paw")
	finger(root,f.place(f.PALM),true)
	await create_timer(0.48).timeout
	await shot("studio-contact")
	await create_timer(0.34).timeout
	finger(root,f.place(f.PALM),false)
	await frames()
	check(f.mode=="reward" and s.pet.skills==before.skills,"hold a paw without retraining")
	await shot("studio-reward")
	finger(root,f.place(Vector2(201,165)),true)
	finger(root,f.place(Vector2(201,165)),false)
	await frames()
	check(t.run.reward=="pet" and f.mode=="after","touch head")
	await shot("studio-pet")
	await tap(t.leave)
	app._select_tab("training")
	await frames()
	await shot("studio-training")
	await tap(t.tiles.stay)
	await shot("studio-stay")
	var pt:=f.place(f.STOP)
	finger(root,pt,true)
	await create_timer(0.3).timeout
	finger(root,pt,false)
	check(f.mode=="gesture" and s.pet.skills==before.skills,"early release just retries")
	await tap(t.buttons.demo)
	await create_timer(1.0).timeout
	await shot("studio-demo")
	await until("gesture")
	check(s.pet.skills==before.skills and s.pet.fatigue==before.fatigue,"demo free")
	finger(root,pt,true)
	await create_timer(0.77).timeout
	await shot("studio-hop")
	await create_timer(1.55).timeout
	await shot("studio-release")
	finger(root,Vector2(12,4),false)
	await frames()
	check(f.mode=="reward" and s.pet.skills.stay.mastery==100 and t.run.mastered,"release outside 92 to 100")
	await shot("studio-mastered")
	await tap(t.leave)
	var stored:=s.storage.load_pet()
	check(stored.status=="loaded" and stored.pet.skills.stay.mastery==100,"close before reward persists")
	app._select_tab("care")
	await frames()
	await tap(t.shortcut)
	await tap(t.buttons.all)
	await shot("studio-all")
	t.scroll.ensure_control_visible(t.buttons.pin_sit)
	await frames()
	await tap(t.buttons.pin_sit)
	check(t.Studio.favorites(s)==["sit","paw","spin"],"custom home shortcuts")
	await tap(t.buttons.sit)
	await until("reward")
	await tap(t.tabs.get_child(1))
	await tap(t.buttons.spin)
	await shot("studio-spin")
	circle(-1,2)
	await frames()
	check(t.run.finished and f.double_spin,"two counterclockwise turns")
	await tap(t.buttons.treat)
	check(t.run.reward=="treat" and not t.run.give(s,"pet"),"reward consumed once")
	await tap(t.tabs.get_child(2))
	await shot("studio-scenes")
	await tap(t.buttons.hello)
	circle(1,1)
	await until("gesture")
	check(t.run.step==1 and f.key=="paw","clockwise into second beat")
	finger(root,f.place(f.PALM),true)
	finger(root,f.place(f.PALM),false,0,true)
	check(t.run.step==1 and f.mode=="gesture","cancel keeps same step")
	await tap(t.buttons.assist)
	await until("reward")
	await tap(t.buttons.praise)
	await tap(t.buttons.remember)
	check(t.Studio.greeting(s)=="hello","remember on disk")
	await shot("studio-hello")
	var after:=s.pet.to_dict()
	await tap(t.buttons.watch)
	await until("salute")
	check(s.pet.to_dict()==after,"preview has no effect")
	await tap(t.leave)
	t.pending_visit=true
	t.visit_wait=0.56
	await frames()
	check(t.visible and t.auto_greeting and f.mode=="auto","welcome on a fresh visit")
	await tap(t.leave)
	await frames()
	check(not t.visible and not t.pending_visit and after==s.pet.to_dict(),"skip welcome once")
	await tap(t.shortcut)
	await tap(t.tabs.get_child(2))
	t.scroll.ensure_control_visible(t.buttons.photo)
	await frames()
	await tap(t.buttons.photo)
	await until("gesture")
	check(f.key=="stay","family photo waits for rabbit")
	await tap(t.buttons.assist)
	await create_timer(2.85).timeout
	await until("gesture")
	check(f.key=="paw","pose")
	await tap(t.buttons.assist)
	await until("reward")
	t.scroll.ensure_control_visible(t.buttons.photo)
	await frames()
	await tap(t.buttons.photo)
	await frames()
	check(t.photo_saved and s.pet.photos.size()==before.photos.size()+1,"save a single portrait")
	await tap(t.leave)
	await tap(t.shortcut)
	await tap(t.tabs.get_child(1))
	await tap(t.buttons.stay)
	finger(root,f.place(f.STOP),true)
	app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await frames()
	check(not t.visible and f.finger==-1 and not s.studio_open,"pause releases pointer")
	app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await frames()
	stored=s.storage.load_pet()
	check(stored.status=="loaded" and stored.writable and stored.pet.skills==after.skills and stored.pet.bond==after.bond,"isolated game reload")
	await preload("res://tests/helper_scene.gd").close(app)
	print("STUDIO UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func circle(dir: int, turns: int) -> void:
	var f:=app.tricks.field
	var start:=f.place(f.CENTER+Vector2.UP*f.ORBIT)
	finger(root,start,true)
	for i in range(1,turns*18+1):
		drag(root,f.place(f.CENTER+Vector2.UP.rotated(dir*i*TAU/18)*f.ORBIT))
	finger(root,start,false)

func until(target: String) -> void:
	var timeout := create_timer(10.0)
	while app.tricks.field.mode!=target and timeout.time_left>0:
		await process_frame
	check(app.tricks.field.mode==target,"expected "+target+" inside "+app.tricks.field.mode)
	await frames()
