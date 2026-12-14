extends SceneTree
var passed := 0
var failed := 0
var app: Control
var directory: String

func _initialize() -> void:
	create_timer(100).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func _run() -> void:
	directory = preload("res://tests/helper_paths.gd").data_root().path_join("ui-wellbeing-%d" % Time.get_ticks_usec())
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = directory.path_join("pet.json")
	app.room.ambient_life.life.autoplay = false
	app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	root.add_child(app)
	app.session.player_activity()
	app.session.set_process(false)
	app.session._brain_left = INF
	app.room.set_process(false)
	app.set_process(false)
	app.session.pet.pet_name = "Gloria"
	app.session.wellbeing.begin(app.session.pet)
	app._refresh()
	await process_frame
	await capture("header-390")
	check(app.wellbeing_button.visible and app.wellbeing_button.text == "Radosna", "header has readable emotional face")
	app.wellbeing_button.pressed.emit()
	check(app.wellbeing_dialog.visible and app.wellbeing_dialog.dialog_text.contains("przytulić"), "face explains what player can do")
	check(app.wellbeing_dialog.ok_button_text == "Zamknij" and not app.text_dialog.visible, "emotion explanation is independent of training commands")
	app.wellbeing_dialog.hide()
	await process_frame
	await process_frame
	# Native dialog focus returns asynchronously; the test disables the UI tick.
	app.app_foreground = true
	app._update_attention()
	step(0.01)
	app.session.wellbeing.lonely_seconds = 14400
	for key in app.session.wellbeing.parts: app.session.wellbeing.parts[key] = 30.0
	app.session.wellbeing.parts.contact = 10.0
	app.session.wellbeing.joy = 0
	app._refresh()
	app._refresh_companion()
	check(app.companion_action.text == "Przytul" and app.companion_label.text.contains("Brakuje"), "sad dog asks for concrete soothing action")
	app.companion_action.pressed.emit()
	await process_frame
	await process_frame
	check(app.cuddle_dialog.visible and app.session.cuddle.running(), "request opens cuddle scene")
	check(app.cuddle_dialog.position.y >= 0 and app.cuddle_dialog.position.y + app.cuddle_dialog.size.y <= root.size.y, "first opening leaves both hint and finish button on screen")
	await capture("cuddle-390")
	var view: CuddleView = app.cuddle_view
	var model: CuddleSystem = app.session.cuddle
	var fur := fur_patch(view)
	check(fur.x > 0, "find an opaque patch on the actual puppy sprite")
	press(view, Vector2(0.02, 0.02), true, 0)
	move(view, Vector2(0.30, 0.02), 0)
	press(view, Vector2(0.30, 0.02), false, 0)
	check(model.distance == 0, "stroking the background does nothing")
	press(view, fur / view.size, true, 0)
	move(view, (fur + Vector2(0, 7)) / view.size, 1)
	check(model.distance == 0, "second finger cannot take over")
	for offset in [Vector2(0, 8), Vector2(8, 8), Vector2(0, 0), Vector2(0, 8)]:
		move(view, (fur + offset) / view.size, 0)
	press(view, (fur + Vector2(0, 8)) / view.size, false, 0)
	step(0.01)
	check(model.phase == "result" and model.settled, "vertical, sideways and diagonal touch on fur settles the cuddle")
	check(WellbeingSystem.state(app.session.wellbeing.score()) >= 2, "sadness visibly improves within one ritual")
	await capture("result-390")
	app.cuddle_dialog.hide()
	app._show_profile()
	var description := WellbeingSystem.favorite_label(app.session.pet) if app.session.pet.milestones.has("cuddle_favorite") else "odkryjecie"
	check(app.profile_traits.text.contains("Ulubione głaski: " + description) and app.profile_traits.is_visible_in_tree(), "favorite strokes appear among the profile highlights")
	app.profile_dialog.hide()
	for viewport_size in [Vector2i(320, 640), Vector2i(1100, 720)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await process_frame
		app._fit_room()
		app._care_action("pet")
		await process_frame
		await process_frame
		await capture("cuddle-%d" % viewport_size.x)
		check(app.cuddle_dialog.position.x >= 0 and app.cuddle_dialog.position.y >= 0 and app.cuddle_dialog.position.x + app.cuddle_dialog.size.x <= root.size.x and app.cuddle_dialog.position.y + app.cuddle_dialog.size.y <= root.size.y, "cuddle fits viewport " + str(viewport_size))
		check(view.size.x >= 240 and view.size.y >= 240, "touch area remains usable")
		app._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		check(not app.cuddle_dialog.visible and model.phase == "idle", "background closes and cancels ritual")
		app._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		app.session.player_activity()
	await test_room_strokes()
	app.session.active = false
	await preload("res://tests/helper_scene.gd").close(app)
	print("WELLBEING UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func test_room_strokes() -> void:
	var room: RoomView = app.room
	app.app_foreground = true
	app._select_tab("care")
	room.focus_pet(false)
	room.animator.set_process(false)
	app._update_attention()
	await process_frame
	var patch := Vector2.INF
	var bounds := room.pet_screen_bounds()
	for y in range(ceili(bounds.position.y), floori(bounds.end.y), 2):
		for x in range(ceili(bounds.position.x), floori(bounds.end.x), 2):
			var pos := Vector2(x, y)
			if room.action_at(pos) != "pet": continue
			if room._hits_pet(room.screen_to_world(pos)) and room._hits_pet(room.screen_to_world(pos + Vector2(4, 4))):
				patch = pos
				break
		if patch.is_finite(): break
	check(patch.is_finite(), "visible fur receives direct room gestures")
	if not patch.is_finite(): return
	var camera := room.camera_center()
	var sounds: Array[String] = []
	app.session.sound_requested.connect(func(id: String): sounds.append(id))
	press(room, patch / room.size, true, 0)
	move(room, (patch + Vector2(4, 4)) / room.size, 1)
	check(sounds.is_empty(), "another finger cannot pet or pan")
	for i in 12:
		var pos := patch + (Vector2(4, 4) if i % 2 == 0 else Vector2.ZERO)
		move(room, pos / room.size, 0)
	check(app.session.room_cuddle and not app.cuddle_dialog.visible, "petting works directly in the room")
	check(app.session.cuddle.phase == "result" and sounds.count("purr") == 1, "short diagonal strokes make the dog purr once and wag")
	check(room.camera_center().is_equal_approx(camera), "stroking fur does not move the camera")
	press(room, patch / room.size, false, 0)
	check(not app.session.room_cuddle and app.session.cuddle.phase == "idle", "lifting the room finger releases the puppy")
	test_spots(room.animator)

func test_spots(animator: PetAnimator) -> void:
	var sounds: Array[String] = []
	app.room.sound_requested.connect(func(id: String): sounds.append(id))
	for clip in ["idle", "idle_lie"]:
		animator._start(clip)
		animator.sprite.pause()
		var sprite := animator.sprite
		var frame := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
		var spots := [Vector2(0.53, 0.32), Vector2(0.73, 0.42), Vector2(0.38, 0.56)]
		if clip == "idle_lie": spots = [Vector2(0.54, 0.46), Vector2(0.76, 0.56), Vector2(0.32, 0.66)]
		for mirrored in [true, false]:
			animator.facing_left = mirrored
			animator._apply_transform()
			for index in spots.size():
				var uv: Vector2 = spots[index]
				if mirrored: uv.x = 1.0 - uv.x
				var target := uv * frame.get_size()
				var sample := animator.sample_stroke(sprite.to_global(target - Vector2(5, 0)), sprite.to_global(target + Vector2(5, 0)))
				check(sample.fraction == 1.0 and sample.spot == index, "visible ear, chin and back match %s mirrored=%s spot=%d" % [clip, mirrored, index])
	animator._start("chin_lift")
	check(animator.real_clip and not sounds.has("bark"), "chin lift plays without a bark")
	animator._start("nuzzle")
	check(animator.real_clip and sounds.is_empty(), "nuzzling has a real, quiet animation")

func step(seconds: float) -> void:
	app.app_foreground = true
	app._update_attention()
	app.session._process(seconds)
	app._refresh()
	app.cuddle_view._process(seconds)

func fur_patch(view: CuddleView) -> Vector2:
	for y in range(5, int(view.size.y) - 10, 4):
		for x in range(5, int(view.size.x) - 10, 4):
			var point := Vector2(x, y)
			var solid := true
			for offset in [Vector2.ZERO, Vector2(8, 8), Vector2(0, 8), Vector2(4, 4)]:
				if not view.puppy.hits_sprite(view.get_global_transform() * (point + offset)): solid = false
			if solid: return point
	return Vector2.ZERO

func press(view: Control, point: Vector2, down: bool, index: int) -> void:
	var event := InputEventScreenTouch.new()
	event.position = view.get_global_transform_with_canvas() * (point * view.size)
	event.index = index
	event.pressed = down
	view.get_viewport().push_input(event, true)

func move(view: Control, point: Vector2, index: int) -> void:
	var event := InputEventScreenDrag.new()
	event.position = view.get_global_transform_with_canvas() * (point * view.size)
	event.index = index
	view.get_viewport().push_input(event, true)

func capture(label: String) -> void:
	app._refresh()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/private/tmp/wellbeing-" + label + ".png")
