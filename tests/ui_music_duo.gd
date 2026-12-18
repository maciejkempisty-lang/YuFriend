extends "res://tests/ui_bobik.gd"

# Unlike the stepped scenes, leave the panel clock and both animators running.
func _run() -> void:
	root.size=Vector2i(390,844)
	root.content_scale_size=root.size
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=root_dir.path_join("concert/pet.json")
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
	panel=app.bobik_panel
	await tap(app.care_buttons.play)
	await tap(app.play_menu.find_child("BobikShortcut",true,false))
	if not panel.visible:
		check(false, "menu state %s" % [[app.app_foreground,app.selected_tab,s.active,s.busy(),s.activity,s.is_sleeping(),s.wellbeing.misses_company(),app._dialog_open()]])
		quit(1)
		return
	var r:=panel.run
	var field:=panel.field
	var before:=s.pet.to_dict()
	await press("music")
	check(app.music.backgrounded and app.music.enabled,"room track pauses without changing preference")
	check(r.phase=="listen" and field.drums.p.disabled,"demonstration is protected")
	check(is_equal_approx(field.rabbit.scale.x,field.Bobik.SCALE*field.pup.scale.y/RoomLayout.PUPPY_DISPLAY_SCALE*1.12),"miniature scale")
	for stage in 3:
		if not await _until("listen"): return
		if stage==0:
			await create_timer(0.61).timeout
			await shot("concert-paw")
			check(app.effects._last_played.has("duo_p"),"paw sample plays")
			await create_timer(0.55).timeout
			await shot("concert-bunny")
			check(app.effects._last_played.has("duo_b"),"bunny sample plays")
		if not await _until("repeat"): return
		check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"safe concert")
		var pattern:=r.phrase()
		if stage==0:
			await shot("concert-coach")
			var pt:Vector2=field.drums.p.get_global_rect().get_center()
			finger(root,pt,true,0,true)
			finger(root,pt,false,0,true)
			check(r.entered.is_empty(),"cancelled event")
		if stage==1: await shot("concert-memory")
		await create_timer(0.32).timeout
		for i in pattern.length():
			if i:
				while r.phase=="repeat" and r.beat_progress()<0.99: await process_frame
			var key:=pattern[i]
			var box:Rect2=field.drums[key].get_global_rect()
			check(box.size.y>=44 and box.size.x>100 and app.safe_rect.encloses(box),"large hit area")
			finger(root,box.get_center(),true)
			check(r.entered.length()==i+1 and r.pulse==key,"a single strike on touch down")
			drag(root,box.end+Vector2(12,9))
			finger(root,box.end+Vector2(12,9),false)
			if i==0: await shot("concert-tempo"+str(stage))
		check(r.phase=="matched" and r.perfect==stage+1,"star for a whole phrase")
		if stage==2: await shot("concert-match")
	if not await _until("compose"): return
	check(Memory.of(s.pet).get("rhythm","")=="","no early commit")
	for key in "pbbp":
		await create_timer(0.3).timeout
		await press(key)
	check(field.drums.b.disabled and panel.buttons.undo.disabled==false,"editable limit")
	await press("undo")
	check(r.composition=="pbb" and not field.drums.p.disabled,"undo reopens instruments")
	await press("p")
	await shot("concert-compose")
	await press("echo")
	if not await _until("echo"): return
	await create_timer(0.67).timeout
	await shot("concert-echo")
	if not await _until("result"): return
	await create_timer(0.38).timeout
	await shot("concert-final")
	check(panel.settled and panel.music_best==3,"result and record")
	var pet:=s.storage.load_pet()
	check(pet.status=="loaded" and pet.writable and Memory.of(pet.pet).rhythm=="pbbp","saved motif reloaded")
	check(SkillRecords.read(panel.file,"bobik_rhythm").score==3,"local best")
	var after:=Memory.of(s.pet).duplicate(true)
	await press("bis")
	if not await _until("result"): return
	check(after==Memory.of(s.pet) and panel.settled,"encore has no duplicate settlement")
	await press("variant")
	await shot("concert-lead")
	await press("second")
	if not await _until("solo"): return
	check(r.entered=="p" and r.role=="b","second player waited for opening note")
	await press("p")
	check(r.entered=="p" and r.coached,"wrong solo note doesn't advance")
	await shot("concert-solo")
	await press("b")
	if not await _until("solo"): return
	check(r.entered=="pbb","partner adds exactly one note")
	await press("p")
	if not await _until("result"): return
	check(panel.settled and Memory.of(s.pet).rhythm=="pbbp","duet preserves the original")
	await shot("concert-duet")
	await press("again")
	check(r.role=="p","role exchange")
	if not await _until("solo"): return
	await press("p")
	if not await _until("solo"): return
	await press("b")
	if not await _until("result"): return
	check(Memory.of(s.pet).recent==["music"],"one vote per visit")
	await press("variant")
	check(not r.variant and panel.music_best==3,"best survives rematch")
	var played:=Memory.of(s.pet).duplicate(true)
	app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await frames()
	check(not panel.visible and not s.bobik_play and played==Memory.of(s.pet),"interrupted run is discarded")
	app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await frames()
	check(not app.music.backgrounded and app.music.enabled,"room music back")
	check(before.skills==s.pet.skills and before.needs==s.pet.needs and before.bond==s.pet.bond and before.social.games==s.pet.social.games,"no care or reward effects")
	await preload("res://tests/helper_scene.gd").close(app)
	print("MUSIC DUO UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func _until(phase: String) -> bool:
	var start:=Time.get_ticks_msec()
	while panel.run.phase!=phase:
		if not panel.visible or Time.get_ticks_msec()-start>6000:
			check(false,"waiting for "+phase+" in "+panel.run.phase)
			quit(1)
			return false
		await process_frame
	return true
