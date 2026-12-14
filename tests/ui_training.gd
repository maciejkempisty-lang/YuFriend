extends SceneTree
var failures := 0
func _initialize() -> void:
	create_timer(20).timeout.connect(func(): quit(1))
	call_deferred("run")
func check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		push_error(text)
	else: print("PASS " + text)
# Losing OS window focus (common while other suites open windows) closes the
# gesture dialog by design. Reopen it instead of reading a freed window.
func open_gesture(app) -> TrainingGesture:
	for attempt in 3:
		if not (is_instance_valid(app.gesture_dialog) and app.gesture_dialog.visible): app._train(true)
		await process_frame
		await RenderingServer.frame_post_draw
		if is_instance_valid(app.gesture_dialog) and app.gesture_dialog.visible:
			return app.gesture_dialog.get_child(0)
	return null
func run() -> void:
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	var app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-training-%s/pet.json" % Time.get_ticks_usec()
	app.room.ambient_life.life.autoplay = false
	app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600.0
	root.add_child(app)
	app.session.set_process(false)
	app.session.pet.skills.sit.mastery = 100
	app._select_tab("training")
	for key in ["lie", "stay"]:
		app._choose_trick(key)
		var gesture: TrainingGesture = await open_gesture(app)
		check(gesture != null, "%s gesture dialog opens" % key)
		if gesture == null: continue
		check(app.session.training.phase == "idle", "gesture waits before charging energy")
		root.get_texture().get_image().save_png("/tmp/yuf-gesture-%s.png" % key)
		var start := gesture.point(0.5 if key == "stay" else 0.0)
		gesture.press(start, 0)
		if key == "stay":
			for i in 22: gesture._process(0.1)
		else: gesture.move(gesture.point(1), 0)
		gesture.release(start if key == "stay" else gesture.point(1), 0)
		check(app.session.training.phase == "attempt" and app.session.training.will_succeed, "successful gesture begins guaranteed guided performance")
		app.session.training.cancel()
		app.session.activity = "idle"
		await process_frame
	app.session.pet.practice = PracticeSystem.initial()
	app._show_tricks(true)
	await process_frame
	for child in app.get_children():
		if child is AcceptDialog and child.title == "Dziś":
			check(child.find_children("*", "Button", true, false).size() >= 3, "training opens the shared Today suggestions")
			child.hide()
	await process_frame
	app._choose_trick("sit")
	app.session.pet.practice.forms.sit.value = 75
	app.session.training.begin(app.session.pet, "sit", true)
	app.session.training.advance(app.session.training.time_left)
	app._reward("praise")
	check(app.training_feedback.contains("Forma +25") and not app.training_feedback.contains("Dziś"), "mastered trick reports form without daily counters")
	for width in [390, 320]:
		root.size = Vector2i(width, 844 if width == 390 else 640)
		root.content_scale_size = root.size
		await process_frame
		await process_frame
		check(app.practice_label.get_global_rect().end.x <= width, "practice indicator fits %d points" % width)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/yuf-practice-ui-%d.png" % width)
	await check_training_camera(app)
	await preload("res://tests/helper_scene.gd").close(app)
	await process_frame
	print("Training UI failures: ", failures)
	quit(1 if failures else 0)

func check_training_camera(app: GameUI) -> void:
	root.size = Vector2i(1080, 2340)
	root.content_scale_size = Vector2i(390, 844)
	await process_frame
	await process_frame
	app.safe_area_override = root.get_final_transform() * Rect2(0, 47, app.size.x, app.size.y - 81)
	app._select_tab("care")
	app.room.show_overview()
	app._select_tab("training")
	var room := app.room
	check(not room.overview and not room.camera_manual, "training follows the dog when opened from the room overview")
	room.set_interaction_focus(true)
	room.update_placement()
	room.look_at_world(room.pet_world)
	var clear := Rect2(0, app.header.get_rect().end.y, room.size.x, app.sheet.position.y - app.header.get_rect().end.y).intersection(app.safe_rect).grow(-12)
	var camera := room.camera_center()
	var scale_before := room.pixel_scale
	for clip in ["sit_down", "give_paw", "roll", "treat_take_stand"]:
		room.animator._start(clip)
		var fits := true
		for index in room.animator.sprite.sprite_frames.get_frame_count(clip):
			room.animator.sprite.frame = index
			room._update_camera(0.1)
			fits = fits and clear.encloses(room.pet_screen_bounds())
		check(fits, "every frame fits between the header and the training controls: " + clip)
		check(room.pixel_scale == scale_before and room.camera_center().is_equal_approx(camera), "the camera stays steady throughout " + clip)
