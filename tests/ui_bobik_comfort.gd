extends "res://tests/ui_bobik.gd"

func _run() -> void:
	for device in [Vector2i(390,844),Vector2i(320,640),Vector2i(430,932)]:
		root.size = device
		root.content_scale_size = device
		app = load("res://scenes/Main.tscn").instantiate()
		app.save_path_override = root_dir.path_join("companion-%d/pet.json" % device.x)
		app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
		app.room.ambient_life.life.autoplay = false
		app.safe_area_override = Rect2(0,40,device.x,device.y-74)
		root.add_child(app)
		s = app.session
		s.set_process(false)
		s.initiatives_enabled = false
		s.visitors.wait_left = INF
		s.pet.pet_name = "Gloria"
		s.pet.resting = false
		for field in s.pet.needs: s.pet.needs[field] = 95.0
		s.pet.needs.fullness = 62.0
		s.flush()
		s.player_activity()
		app.music.stop()
		app.effects.stop_all()
		app._fit_room()
		app._refresh()
		await frames()
		for i in 60:
			if app.app_foreground and root.has_focus(): break
			await RenderingServer.frame_post_draw
		app.set_process(false)
		app.room.set_process(false)
		await household()
		await comfort()
		app.queue_free()
		await frames()
	print("BOBIK AND COMFORT UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func household() -> void:
	var r := app.room
	var b := r.bobik
	b._reset(s.pet.pet_id,false)
	b.pending_check = false
	b._rest(80)
	app.bubble_left = 0
	app.bubble.hide()
	r.pet_world = Vector2(615,313)
	r.look_at_world(Vector2(463,300))
	b.update(r,s,0.02,true)
	r._sync_layers()
	await frames()
	var point := r.world_to_screen(RoomArtwork.HAY_RECT.get_center())
	check(r.action_at(point) == "hay", "hay hotspot, got "+r.action_at(point))
	point += r.global_position
	finger(root,point,true)
	finger(root,point,false)
	for i in 510:
		b.update(r,s,1.0/60,true)
		if b.daily.elapsed > 0.53: break
	check(b.daily.action == "hay" and b.position.is_equal_approx(b.daily.HAY), "touch makes Bobik approach hay")
	r._sync_layers()
	await shot("sianko")
	r.pet_world = RoomLayout.START
	r.focus_pet()
	r._update_camera(5)
	for key in ["twirl","lap"]:
		b.daily.start(b,key)
		for i in 600:
			b.update(r,s,1.0/60,true)
			if b.daily.elapsed > (0.795 if key=="twirl" else 1.03): break
		check(b.daily.action==key and b.daily.orbiting,"rabbit in motion "+key)
		r._sync_layers()
		await shot(key)
	b.update(r,s,0.1,false)
	check(b.daily.action.is_empty() and not b.visible,"hides with scene")
	app.set_process(true)
	r.set_process(true)

func mood(which: String) -> void:
	s.pet.care_episode = CareEpisode.prolonged_state(s.pet,which,Time.get_unix_time_from_system(),0)
	s.episode.greeted_sadness_until = s.pet.care_episode.until
	s.episode.present(s)
	app._refresh()
	app._refresh_companion()

func comfort() -> void:
	mood(CareEpisode.SAD)
	await frames()
	check(app.care_buttons.pet.caption=="Pociesz","clear label for comfort")
	await tap(app.care_buttons.feed)
	check(s.last_message.contains("apetytu") and s.pet.needs.fullness==62,"reject optional food")
	await create_timer(0.7).timeout
	await shot("apetyt")
	await tap(app.care_buttons.pet)
	var card := app.comfort_panel
	check(card.visible and not s.attention_available,"menu blocks room")
	check(Rect2i(app.safe_rect).encloses(Rect2i(card.position,card.size)), "card inside safe area")
	await shot("pociesz")
	await tap(card.noses)
	check(card.step==1 and card.noses.disabled,"approach before touching noses")
	await create_timer(0.9).timeout
	await shot("koniczyna")
	card.hide()
	check(CareEpisode.kind(s.pet)=="sad" and s.attention_available,"no relief on exit")
	app._show_wellbeing()
	await frames()
	await shot("smutek")
	check(app.wellbeing_help.text=="Pociesz","open from mood")
	await tap(app.wellbeing_help)
	check(card.visible and card.step==0,"fresh visit")
	await tap(card.noses)
	await create_timer(0.9).timeout
	await tap(card.noses)
	await create_timer(0.6).timeout
	await shot("noski")
	var pt := card.picture.get_global_rect().get_center()
	finger(card,pt,true)
	finger(card,pt,false)
	await frames()
	check(card.step==3 and CareEpisode.kind(s.pet).is_empty() and s.wellbeing.settling_left>0,"touch on picture comforts Gloria")
	await shot("razem")
	card.hide()
	check(not s.episode.noses(s) and s.storage.load_pet().pet.care_episode.kind=="","relief saved only once")
	mood(CareEpisode.SAD)
	await tap(app.care_buttons.pet)
	await tap(card.cuddle)
	check(app.cuddle_dialog.visible and s.cuddle.running(),"open actual cuddles")
	app.cuddle_dialog.hide()
	s.cancel_cuddle()
	app._refresh()
	await frames()
	await tap(app.care_buttons.pet)
	await tap(card.sit)
	check(s.pet.care_episode.helping and not card.visible and not s.comfort_open,"switch to quiet sitting")
	mood(CareEpisode.SAD)
	await tap(app.care_buttons.pet)
	await tap(card.noses)
	s.pet.needs.fullness=22
	await frames()
	check(not card.visible and not s.episode.noses(s) and CareEpisode.kind(s.pet)=="sad","hunger during scene returns to care")
	s.pet.needs.fullness=62
	mood(CareEpisode.SAD)
	await tap(app.care_buttons.pet)
	await tap(card.noses)
	mood(CareEpisode.SICK)
	await frames()
	check(not card.visible and CareEpisode.next_action(s)=="medicine","illness cancels pending gestures")
	app._show_wellbeing()
	await frames()
	check(app.wellbeing_help.text=="Podaj lek","direct access to medicine")
	await shot("choroba")
	await tap(app.wellbeing_help)
	check(s.pet.care_episode.stage==1 and not s.episode.care(s,"medicine"),"no double dose")
	app._show_wellbeing()
	await frames()
	check(app.wellbeing_help.text=="Zostań przy mnie","rest after medicine")
	await tap(app.wellbeing_help)
	s.episode.tick(s,10.0)
	check(CareEpisode.kind(s.pet).is_empty(),"rest helps recovery")
