extends SceneTree
var passed := 0
var failed := 0
var app: GameUI

func _initialize() -> void:
	create_timer(38).timeout.connect(func(): quit(1))
	call_deferred("_run")

func frames() -> void:
	for i in 4: await process_frame

func shot(name: String) -> void:
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/yuf-duet-%s.png" % name)

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _run() -> void:
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-duet-ui-%s/pet.json" % Time.get_ticks_usec()
	app.room.ambient_life.life.autoplay = false
	app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	root.add_child(app)
	var s := app.session
	s.set_process(false)
	s.pet.needs.energy = 95
	s.pet.needs.fullness = 95
	s.pet.resting = false
	for key in s.pet.skills: s.pet.skills[key].mastery = 100
	s.pet.skills.stay.mastery = 92
	s.flush()
	app._select_tab("training")
	app._choose_trick("stay")
	await create_timer(0.55).timeout
	var stage := app.duet
	for width in [320, 390]:
		root.size = Vector2i(width, 640 if width == 320 else 844)
		root.content_scale_size = root.size
		app.safe_area_override = Rect2(0, 40, width, root.size.y - 72)
		app._fit_room()
		await shot("screen-%d" % width)
		check(app.duet_button.size.y >= 44 and app.safe_rect.encloses(app.duet_button.get_global_rect()), "show button fits %d" % width)
		app.duet_button.pressed.emit()
		await shot("edit-%d" % width)
		check(stage.visible and stage.mode == "edit" and stage.sequence == ["stay", "come", "paw"], "initial choreography")
		check(app.safe_rect.encloses(stage.panel.get_global_rect()), "editor fits safe area")
		stage.slots[3].pressed.emit()
		check(stage.sequence.size() == 4, "fourth move editable")
		stage.close()
		app.duet_button.pressed.emit()
		stage.action.pressed.emit()
		await shot("stay-%d" % width)
		check(stage.gesture.visible and stage.key == "stay" and stage.gesture.get_global_rect().encloses(app.room.pet_screen_bounds()), "dog and gesture visible")
		var before := s.pet.skills.duplicate(true)
		var gesture := stage.gesture
		gesture.press(gesture.point(0), 0)
		gesture.release(gesture.point(0), 0)
		check(stage.show_run.index == 0 and stage.mode == "duet", "early release does not skip")
		stage.alt.pressed.emit()
		gesture.press(gesture.point(0), 0)
		for j in 22: gesture._process(0.1)
		gesture.release(gesture.point(0), 0)
		check(stage.mode == "perform", "perform successful gesture")
		if width == 320:
			app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			check(not stage.visible and s.pet.skills == before, "focus loss closes the show without reward")
			app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
			continue
		await wait_step("come")
		await shot("come")
		var point := gesture.point(1)
		gesture.press(point, 0)
		gesture.release(point, 0)
		await frames()
		gesture.press(gesture.point(0), 0)
		gesture.release(gesture.point(0), 0)
		await wait_step("paw")
		for i in 230:
			if gesture.cue_open: break
			await process_frame
		check(gesture.cue_open, "actual lifted paw opens cue")
		await shot("paw")
		gesture.press(gesture.point(0), 0)
		gesture.release(gesture.point(0), 0)
		for i in 380:
			if stage.mode == "finish": break
			await process_frame
		check(stage.mode == "finish" and s.pet.skills == before, "full show without awarding mastery")
		await shot("finish")
		stage.action.pressed.emit()
		check(stage.action.disabled, "saved successfully")
		stage.close()
		stage.open_show()
		check(stage.sequence == ["stay", "come", "paw"], "saved sequence returns")
		stage.close()
		app._select_tab("care")
		s.pet.social.activities.last_counted_at -= SharedActivities.RETURN_AFTER + 5
		app._show_play_menu()
		await frames()
		check("duet" not in app.play_menu.suggestions, "saved show stays in training")
		app.play_menu.hide()
		app._select_tab("training")
		app.duet_button.pressed.emit()
		await frames()
		check(stage.visible and stage.mode == "edit" and app.selected_tab == "training", "training opens the remembered show without starting")
		stage.close()
		for key in ["paw", "spin", "come", "bark", "roll", "bow", "lie", "stay"]:
			app._choose_trick(key)
			app._train(true)
			await frames()
			check(stage.visible and stage.key == key and s.training.phase == "idle", "guided waiting " + key)
			if key == "spin": await shot("spin")
			stage.action.pressed.emit()
			check(not stage.visible and s.training.phase == "attempt" and s.training.will_succeed, "single tap alternative " + key)
			s.training.cancel()
			s.pet.fatigue = 0
			app.room.cancel_activity()
			s.activity = "idle"
			await frames()
	await preload("res://tests/helper_scene.gd").close(app)
	await process_frame
	print("DUET UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func wait_step(key: String) -> void:
	for i in 360:
		if app.duet.key == key: break
		await process_frame
	check(app.duet.key == key and app.duet.mode == "duet", "step " + key)
