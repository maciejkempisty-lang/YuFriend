extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func frames() -> void:
	for i in 4: await process_frame

func _run() -> void:
	var folder := preload("res://tests/helper_paths.gd").data_root().path_join("return-ui-%d" % Time.get_ticks_usec())
	for size: Vector2i in [Vector2i(320,640),Vector2i(390,844),Vector2i(430,932)]:
		root.size = size
		root.content_scale_size = size
		for h: int in [16,24,48]:
			await _scenario(folder, size.x, h)
	print("CARE RETURN UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _scenario(folder: String, width: int, h: int) -> void:
	var path := folder.path_join("save-%d-%d.json" % [width,h])
	var now := Time.get_unix_time_from_system()
	var local := floorf(now / 86400) * 86400 + 12 * 3600 + 900
	var seen := now - h * 3600.0
	var pet := PetState.create(51,seen)
	pet.pet_name = "Gloria"
	for key in pet.needs: pet.needs[key] = 96.0
	var model := WellbeingSystem.new()
	model.begin(pet)
	model.save_into(pet)
	pet.emotion.merge({"at":seen,"zone":local-now,"pause_until":seen,"offset":0,"awake_until":0},true)
	check(SaveSystem.new(path).save_pet(pet), "fixture")
	var app: GameUI = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = path
	app.session.local_clock = func(): return local
	root.add_child(app)
	current_scene = app
	await frames()
	app.session.set_process(false)
	var actor := app.room.animator
	for frame in 45: actor._process(0.1)
	if h != 16:
		check(actor.current == ("idle_lie" if h == 48 else "sit_idle"), "posture on return %d: %s" % [h,actor.current])
	app.app_foreground = true
	app.session.emotional_foreground = true
	app._update_attention()
	app._refresh()
	app._refresh_companion()
	await frames()
	var mood: String = {16:"Smutna",24:"Osłabiona",48:"Chora"}[h]
	var label: String = {16:"Posiedź ze mną",24:"Nakarm",48:"Podaj lek"}[h]
	var action: Button = app.home_invite_accept if app.home_invite_actions.is_visible_in_tree() else app.companion_action
	if h == 24:
		var words: String = app.care_status.text if app.companion_card.modulate.a == 0 else app.companion_label.text
		check(words.contains("Opadłam z sił") and words.contains("zjeść"), "weakness and first need both explicit")
		check(words == TodayPlan.suggestions(app.session.pet, local, app.session.wellbeing)[0].detail, "same words in Today")
	check(not app.session.is_care_trial() and app.wellbeing_button.is_visible_in_tree() and app.wellbeing_button.text == mood, "natural mood %s (%s)" % [mood,app.wellbeing_button.text])
	check(action.is_visible_in_tree() and not action.disabled and action.text == label, "first step %s (%s)" % [label,action.text])
	check(root.get_visible_rect().encloses(action.get_global_rect()) and root.get_visible_rect().encloses(app.wellbeing_button.get_global_rect()), "visible action and mood %dh" % h)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/yuf-health-%d-%d.png" % [width,h])
	app.wellbeing_button.pressed.emit()
	await frames()
	check(app.wellbeing_dialog.visible and app.wellbeing_dialog.title.contains(mood) and root.get_visible_rect().encloses(Rect2(app.wellbeing_dialog.position, app.wellbeing_dialog.size)), "mood explanation fits %dh" % h)
	app.wellbeing_dialog.hide()
	await frames()
	if h == 48:
		for pressed: bool in [true, false]:
			var event := InputEventScreenTouch.new()
			event.index = 0
			event.position = action.get_global_rect().get_center()
			event.pressed = pressed
			root.push_input(event,true)
		await frames()
		check(app.session.pet.care_episode.stage == 1 and CareEpisode.priority(app.session.pet) == "fullness", "one tap gives medicine and reveals hunger")
	await preload("res://tests/helper_scene.gd").close(app)
