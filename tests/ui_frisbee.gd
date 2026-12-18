extends SceneTree
# Drive the actual Controls with touch events and an isolated progress file.
var app: GameUI
var s: GameSession
var passed := 0
var failed := 0
var root_dir := preload("res://tests/helper_paths.gd").data_root().path_join("frisbee-%d" % Time.get_ticks_usec())

func _initialize() -> void:
	create_timer(95).timeout.connect(func(): quit(1))
	call_deferred("_run")

func frames() -> void:
	for i in 4: await process_frame

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("%d · %s" % [root.size.x,label])

func shot(label: String) -> void:
	var folder := OS.get_environment("YUFRIEND_DISC_SHOTS")
	if folder.is_empty(): return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join("%s-%d.png" % [label,root.size.x]))

func finger(view: Viewport, pt: Vector2, down: bool, id := 0, cancel := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.pressed = down
	event.canceled = cancel
	event.position = pt
	view.push_input(event,true)

func drag(view: Viewport, pt: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = pt
	view.push_input(event,true)

func mouse(view: Viewport, pt: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = pt
	event.global_position = pt
	view.push_input(event, true)

func _run() -> void:
	for device in [Vector2i(320,640), Vector2i(390,844), Vector2i(430,932)]:
		root.size = device
		root.content_scale_size = device
		app = load("res://scenes/Main.tscn").instantiate()
		app.save_path_override = root_dir.path_join("%d/pet.json" % device.x)
		app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
		app.room.ambient_life.life.autoplay = false
		app.safe_area_override = Rect2(0,40,device.x,device.y-74)
		root.add_child(app)
		s = app.session
		s.set_process(false)
		s.initiatives_enabled = false
		s.visitors.wait_left = INF
		s.weather.override_kind = "sun"
		s.pet.pet_name = "Gloria"
		s.pet.resting = false
		s.pet.skills.sit.mastery = 100.0
		for field in s.pet.needs: s.pet.needs[field] = 95.0
		s.flush()
		s.player_activity()
		app.music.stop()
		app.effects.stop_all()
		app._fit_room()
		app._refresh()
		await frames()

		app._toggle_yard(false)
		app.room.overview = false
		s.start_touch_game("frisbee")
		await frames()
		await _series()
		await preload("res://tests/helper_scene.gd").close(app)
	print("FRISBEE UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func hold_during_refresh(button: Button) -> void:
	var pos := Vector2(app.play_dialog.position) + button.get_global_rect().get_center()
	finger(root, pos, true)
	await frames()
	app._refresh()
	await frames()
	check(button.is_pressed(), "refresh keeps press on " + button.text)
	finger(root, pos, false)
	await frames()

func _series() -> void:
	var g := s.play
	var view := app.play_dialog
	var field := app.play_view
	var rect := field.get_global_rect()
	var origin := Vector2(view.position) + rect.position
	var at := origin + rect.size * Vector2(0.18, 0.435)
	var far := Vector2(root.size.x - 4, 8)
	check(view.visible and app.play_cue.text == "Rzuć prosto", "stationary launch")
	check(app.safe_rect.encloses(Rect2(Vector2(view.position), Vector2(view.size))), "fits screen")
	var sounds: Array[String] = []
	field.effect.connect(func(key): sounds.append(key))
	g.wind = -0.22
	await shot("ready")
	finger(root, at, true)
	drag(root, far)
	finger(root, at, true, 1)
	finger(root, at, false, 1)
	check(g.throw_preview and g.held, "another finger cannot launch the disc")
	finger(root, far, false, 0, true)
	check(g.phase == "aim" and not g.held and not g.throw_preview, "iOS cancellation outside")
	finger(root, at, true)
	drag(root, far)
	field.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	finger(root, far, false)
	check(g.phase == "aim" and not g.held and field._pointer == -1, "interruption drops capture")
	finger(root, at, true)
	drag(root, far)
	field.resized.emit()
	finger(root, far, false)
	check(g.phase == "aim" and not g.held and field._pointer == -1, "resize disarms throw")
	var close := view.get_ok_button().get_global_rect().get_center() + Vector2(view.position)
	var edges := [far, Vector2(3, at.y), Vector2(root.size.x - 3, at.y), Vector2(at.x, root.size.y - 6), close]
	for i in 5:
		var end: Vector2 = edges[i]
		g.wind = [-0.22, 0.43, -0.55, -0.9, 0.94][i]
		check(g.phase == "aim" and rect == field.get_global_rect(), "stable field before throw %d" % i)
		finger(root, at, true)
		drag(root, end)
		if i == 0: await shot("aim")
		check(g.throw_preview, "preview beyond edge %d" % i)
		var guide := g.disk_position_at(g.catch_progress())
		finger(root, end, false)
		await frames()
		check(view.visible and g.phase == "flight" and not g.jumped and not g.held and field._pointer == -1, "release outside launches once %d" % i)
		check(app.play_cue.text == "Skacz!" and not app.play_cue.disabled, "jump immediately available")
		check(g.disk_position_at(g.catch_progress()) == guide, "captured trajectory")
		s._process(g.jump_target() if i > 0 else 0.18)
		await frames()
		check(rect == field.get_global_rect(), "field stable during flight")
		if i == 2:
			await shot("jump")
			check(app.play_hint.text.contains("Teraz"), "live timing prompt")
		finger(root, at, true)
		finger(root, at, false)
		var grade := 2 if i > 0 else 0
		check(g.jumped and g.shot_score == grade, "tap on field %d" % i)
		if i == 2:
			s._process(0.15)
			await shot("leap")
			s._process(0.15)
		else: s._process(0.30)
		s._process(0.001)
		await frames()
		check(g.disk_attached() == (i > 0), "catch only after a successful jump")
		if i > 0:
			var puppy := field.puppy
			var grip := puppy.transform * puppy.ball_grip_point() + Vector2(8, 0)
			check(grip.distance_to(g.disk_point() * field.size) < 2, "visible mouth meets disc at apex")
		if i == 2: await shot("catch")
		if i == 4:
			field.night = true
			await shot("night")
			field.night = false
		s._process(g.flight_duration() - g.elapsed + 0.2)
		app._refresh()
		await frames()
		if i == 0: await shot("miss")
		s._process(0.9)
		app._refresh()
		await frames()
	check(g.settled and g.score == 8 and g.throws == [0, 2, 2, 2, 2], "series settled once")
	check(sounds.count("disc") == 5 and sounds.count("happy") == 4, "one sound per release and catch")
	await shot("score")
	await hold_during_refresh(app.play_option)
	check(g.drill and g.phase == "practice" and g.disk_loft == 1 and g.prior_tap > 0, "same throw, previous tap")
	await shot("practice")
	await hold_during_refresh(app.play_cue)
	s._process(g.jump_target())
	await hold_during_refresh(app.play_cue)
	s._process(4.0)
	app._refresh()
	await frames()
	check(g.score == 2 and g.settled, "button in practice")
	app.play_again.pressed.emit()
	await frames()
	await hold_during_refresh(app.play_cue)
	check(g.phase == "flight" and is_equal_approx(g.disk_power, 0.5) and g.disk_loft == 0, "one-handed throw")
	s._process(4.0)
	app._refresh()
	await frames()
	mouse(view, at - Vector2(view.position), true)
	mouse(view, far - Vector2(view.position), false)
	check(g.phase == "flight" and not g.held and g.rounds == 1, "mouse release off board")
	view.hide()
	await frames()
