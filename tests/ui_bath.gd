extends SceneTree
var failed := 0
var app: Control
func _initialize() -> void:
	create_timer(35).timeout.connect(func(): quit(1))
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		push_error(label)
	else: print("PASS BATH " + label)
func wash_zone(view: BathView, zone: int) -> void:
	var start := view.zone_center(zone)
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.position = start
	press.pressed = true
	view._gui_input(press)
	for i in 12:
		var move := InputEventScreenDrag.new()
		move.index = 0
		move.position = start + Vector2(-10 if i % 2 == 0 else 10, 0)
		view._gui_input(move)
	press.pressed = false
	view._gui_input(press)
func shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/yuf-bath-" + name + ".png")
func check_layout(view: BathView) -> void:
	var bounds := Rect2(Vector2.ZERO, view.size)
	check(bounds.encloses(view.frame.get_rect()) and bounds.encloses(view.hint.get_rect()) and view.hint.is_visible_in_tree() and view.hint.text != "", "the instruction fits below the artwork")
	check(view.frame.get_rect().end.y < view.hint.position.y and view.hint.get_line_count() <= 2, "hint does not overlap the bath")
	for i in 3:
		var point := view.zone_center(i)
		check(view.zone_at(point) == i and view.frame.get_rect().grow(-22).has_point(point), "touch area fits on coat " + str(i))
		check(view.puppy.hits_sprite(view.get_global_transform() * point), "target sits on visible fur " + str(i))

func touch(view: BathView, point: Vector2, down: bool, index := 0) -> void:
	var press := InputEventScreenTouch.new()
	press.index = index
	press.pressed = down
	press.position = view.position + point
	app.bath_dialog.push_input(press, true)

func drag(view: BathView, point: Vector2, index := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = view.position + point
	app.bath_dialog.push_input(event, true)

func scrub(view: BathView, stage: int) -> void:
	var start := view.zone_center(0)
	touch(view, start, true)
	var tool := view.art.tool
	touch(view, view.zone_center(2), true, 1)
	drag(view, view.zone_center(1), 1)
	touch(view, view.zone_center(1), false, 1)
	check(view.bath.pointer == 0 and view.art.tool == tool and view.bath.coverage.max() == 0, "another finger cannot steal a tool or wash")
	for zone in 3:
		var center := view.zone_center(zone)
		for j in 8:
			drag(view, center + Vector2(8 if j % 2 == 0 else -8, 0))
			if j == 2 and zone == 1: await shot("tool-%d" % stage)
	check(view.bath.covered() and view.bath.stage == stage and view.hint.text.begins_with("Puść"), "gesture finishes only on release")
	touch(view, view.zone_center(2), false)
	check(view.bath.stage == stage + 1 and view.bath.pointer == -2, "one finger can finish all three zones")

func retry_test(game: GameSession) -> void:
	root.size = Vector2i(430, 932)
	root.content_scale_size = root.size
	app.safe_area_override = Rect2(0, 60, 430, 835)
	game.local_clock = func(): return 100 * 86400.0 + 20 * 3600.0
	game.pet.rhythm.offset_minutes = 0
	game.pet.needs.hygiene = 70
	game.pet.needs.energy = 80
	game.pet.needs.fullness = 80
	check(game.flush(), "baseline stored before intentional failure")
	await process_frame
	app._fit_room()
	app._show_bath()
	await process_frame
	var view: BathView = app.bath_dialog.get_child(0)
	check_layout(view)
	check(view.art.night and app.safe_rect.encloses(Rect2(app.bath_dialog.position, app.bath_dialog.size)), "evening bath fits a phone with safe areas")
	for stage in 2: await scrub(view, stage)
	var blocked := ProjectSettings.globalize_path(game.storage.path + ".tmp")
	check(DirAccess.make_dir_absolute(blocked) == OK, "block only the temporary test save")
	await scrub(view, 2)
	await shot("save-error")
	check(not game.bath.settled and game.pet.needs.hygiene == 70 and game.pet.needs.energy == 80 and game.storage.load_pet().pet.needs.hygiene == 70, "failed bath rolls back costs and cleanliness")
	check(view.hint.text.contains("Nie zapisano") and view.puppy.current != "shake", "no false success after a failed save")
	check(DirAccess.remove_absolute(blocked) == OK, "unblock temporary save")
	var retry: Button
	for control in app.bath_dialog.find_children("*", "Button", true, false):
		if control.text == "Ponów zapis": retry = control
	check(retry != null and retry.is_visible_in_tree(), "retry available without another bath")
	if retry != null: retry.pressed.emit()
	check(game.bath.settled and game.pet.needs.hygiene == 100 and game.pet.needs.energy == 75 and game.storage.load_pet().pet.needs.hygiene == 100, "retry saves the actual gain and charges once")
	check(view.hint.text.contains("100%") and not game.finish_bath(), "success state is final")
	# Advance the real clip to its transition deterministically. A wall clock
	# wait gives desktop focus changes time to dismiss the modal mid-test.
	view.puppy._process(1.05)
	view.art._process(1.05)
	check(view.puppy.current == "tail_wag_stand", "shake transitions to a tail wag")
	await shot("evening")
	root.size = Vector2i(820, 1024)
	root.content_scale_size = root.size
	app.safe_area_override = Rect2()
	await process_frame
	app._fit_room()
	await process_frame
	check_layout(view)
	await shot("wide")
	app.bath_dialog.hide()
	await process_frame

func run() -> void:
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-bath-%s/pet.json" % Time.get_ticks_usec()
	app.room.ambient_life.life.autoplay = false
	app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600.0
	root.add_child(app)
	var game: GameSession = app.session
	game.set_process(false)
	game.pet.needs.hygiene = 40
	game.pet.skills.sit.mastery = 100
	game.pet.skills.paw.mastery = 57
	game.pet.remember("yard_find_0", "Kamyk", "Pamiątka")
	var identity: String = game.pet.pet_id
	await create_timer(0.5).timeout
	app._show_bath()
	await process_frame
	check(game.in_bath and game.busy(), "bath reserves session")
	check(not game.finish_bath(), "cannot claim cleanliness before gestures")
	var view: BathView = app.bath_dialog.get_child(0)
	wash_zone(view, 0)
	check(game.bath.stage == 0, "one patch cannot skip whole stage")
	app.bath_dialog.hide()
	await process_frame
	check(not game.in_bath and game.pet.needs.hygiene == 40, "cancel preserves hygiene")
	app._show_bath()
	await process_frame
	view = app.bath_dialog.get_child(0)
	await shot("soap")
	check_layout(view)
	for stage in 3:
		for zone in 3: wash_zone(view, zone)
		check(game.bath.stage == stage + 1, "all areas advance exactly one stage")
		if stage < 2:
			check(game.pet.needs.hygiene == 40, "unfinished bath does not grant cleanliness")
			await shot("stage-%d" % (stage + 1))
	check(game.pet.needs.hygiene == 85 and game.pet.milestones.has("first_bath"), "towel completion cleans and records first bath")
	check(not game.finish_bath(), "duplicate completion rejected")
	check(view.puppy.current == "shake", "completion plays generated shake animation")
	await shot("shake")
	app.bath_dialog.hide()
	await process_frame
	var loaded := game.storage.load_pet()
	check(loaded.pet.pet_id == identity and loaded.pet.skills.sit.mastery == 100 and loaded.pet.skills.paw.mastery == 57 and loaded.pet.milestones.has("yard_find_0"), "reload preserves identity skills and finds")
	check(loaded.pet.needs.hygiene == 85, "bath cleanliness survives reload")
	game.change_yard(true)
	check(game.start_sniff(), "outdoor search starts")
	game.destination_reached()
	game._finish_sniff()
	check(game.pet.needs.hygiene == 77, "completed outdoor sniff dirties coat")
	game.change_yard(false)
	app._show_bath()
	await process_frame
	app._notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	check(not game.in_bath and game.suspended and game.pet.needs.hygiene == 77, "background cancels bath without reward")
	game.resume_session()
	root.size = Vector2i(320, 640)
	root.content_scale_size = root.size
	await process_frame
	app._show_bath()
	await process_frame
	await shot("narrow")
	check_layout(app.bath_dialog.get_child(0))
	check(app.bath_dialog.size.x <= 320 and app.bath_dialog.size.y <= 640, "bath fits narrow screen")
	app.bath_dialog.hide()
	await process_frame
	await retry_test(game)
	await preload("res://tests/helper_scene.gd").close(app)
	print("BATH FAILURES: ", failed)
	quit(1 if failed else 0)
