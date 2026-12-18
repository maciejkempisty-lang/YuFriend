extends "res://tests/ui_bobik.gd"

# Unlike the stepped scenes, leave the panel clock and both animators running.
func _run() -> void:
	root.size=Vector2i(390,844)
	root.content_scale_size=root.size
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=root_dir.path_join("tunnel/pet.json")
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
	app.music.stop()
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
	await press("tunnel")
	var before:=s.pet.to_dict()
	for hard in [false,true]:
		if hard: await press("variant")
		var r:=panel.run
		var field:=panel.field
		check(r.variant==hard and panel.tunnel_best==0,"separate records")
		for stage in 3:
			var box:=field.get_global_rect()
			check(app.safe_rect.encloses(box),"safe field")
			check(is_equal_approx(field.rabbit.scale.x,field.Bobik.SCALE*field.pup.scale.y/RoomLayout.PUPPY_DISPLAY_SCALE*1.12),"same miniature scale as hide and seek")
			var origin:=box.position+box.size*r.origin()
			if stage==0:
				finger(root,origin,true)
				drag(root,box.end+Vector2(3,10))
				finger(root,box.end+Vector2(3,10),false)
				check(not r.held and field.finger==-1 and r.phase=="aim" and not r.assisted,"outside release resets")
				await shot("live-moving" if hard else "live-tunnel")
			finger(root,origin,true)
			for i in 18:
				drag(root,box.position+box.size*r.origin().lerp(r.gate(),(i+1)/18.0))
				await process_frame
			if stage==0 and not hard: await shot("live-aim")
			finger(root,box.position+box.size*r.gate(),false)
			check(r.phase=="through" and r.centered,"launched through center")
			if stage==0:
				await create_timer(0.82).timeout
				await shot("live-roll" if not hard else "live-fast")
			if not await _until("catch"): return
			if not hard and stage==0:
				await create_timer(0.58).timeout
				await shot("live-return")
			while r.phase=="catch" and r.time<r.catch_time()-0.12: await process_frame
			if not hard and stage==1: await shot("live-time")
			var hit:=box.position+box.size*r.spot(r.lane)
			finger(root,hit,true)
			finger(root,hit,false)
			check(r.on_beat and r.phase=="caught" and r.perfect==stage+1,"timed catch")
			if not await _until("aim" if stage<2 else "result"): return
		await frames()
		check(r.passes.count(true)==3 and panel.settled and panel.tunnel_best==3,"perfect round")
		await shot("live-final-hard" if hard else "live-final")
		check(SkillRecords.read(s.storage.path,r.tunnel_record()).score==3,"saved clean passes")
	check(SkillRecords.read(s.storage.path,"tunnel").score==3,"first record preserved")
	check(Memory.of(s.pet).tunnel==2 and Memory.of(s.pet).recent==["tunnel"] and s.pet.social.games==before.social.games and s.pet.bond==before.bond,"two games, one preference vote and no extra care")
	await press("variant")
	check(not panel.run.variant and panel.tunnel_best==3, "return to calm mode")
	panel.close()
	await preload("res://tests/helper_scene.gd").close(app)
	print("TUNNEL UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func _until(phase: String) -> bool:
	var start:=Time.get_ticks_msec()
	while panel.run.phase!=phase:
		if Time.get_ticks_msec()-start>4500:
			check(false,"waiting for "+phase+" in "+panel.run.phase)
			quit(1)
			return false
		await process_frame
	return true
