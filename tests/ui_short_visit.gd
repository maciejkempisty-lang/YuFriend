extends SceneTree
var app: GameUI
var passed := 0
var failed := 0
var local := 102 * 86400.0 + 12 * 3600

func _initialize() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func arrive() -> void:
	for i in 400:
		app.room.animator._process(0.05)
		app.room._process(0.05)
		app.yard_transition._process(0.05)
		if app.yard_transition.phase.is_empty(): return

func dialog(title: String) -> AcceptDialog:
	for panel in app.get_children():
		if panel is AcceptDialog and panel.title == title and panel.visible: return panel
	return null

func shot(label: String) -> void:
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var folder := OS.get_environment("YUFRIEND_CARE_SCREENSHOTS")
	if not folder.is_empty(): root.get_texture().get_image().save_png(folder.path_join(label + ".png"))

func run() -> void:
	root.size = Vector2i(320, 640)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = preload("res://tests/helper_paths.gd").data_root().path_join("visit-ui-%d/pet.json" % Time.get_ticks_usec())
	app.session.local_clock = func(): return local
	app.room.ambient_life.life.autoplay = false
	root.add_child(app)
	var s := app.session
	s.pet.pet_name = "Luna"
	s.set_process(false)
	app.room.set_process(false)
	app.room.animator.set_process(false)
	app.yard_transition.set_process(false)
	s.player_activity()
	var original_index := app.today_button.get_index()
	app._select_tab("journal")
	app._select_tab("care")
	check(original_index == app.today_button.get_index(), "Today retains order")
	app._show_play_menu()
	await shot("zabawy-320")
	check(app.play_menu.suggestions == ActivityAccess.HOME_GAMES and not app.play_menu.buttons.agility.visible, "five indoor games")
	check(not app.play_menu.more.visible and not app.play_menu.extras.visible and not app.play_menu.friends.visible, "no extra home games")
	app.play_menu.home_buttons.freestyle.pressed.emit()
	check(s.play.phase == "ready" and "wag" in s.play.dance_skills, "a new puppy can dance without training")
	app.play_dialog.hide()
	app._toggle_yard(false)
	app._show_play_menu()
	app.play_menu.more.pressed.emit()
	check(app.play_menu.buttons.freestyle.text.contains("50%") and app.play_menu.buttons.agility.text.contains("100%"), "yard requirements visible before selection")
	app.play_menu.buttons.freestyle.pressed.emit()
	await shot("cwiczenia-320")
	check(app.selected_tab == "training" and app.selected_trick == "sit" and app.practice_back.is_visible_in_tree(), "direct route to skill")
	check(app.training_actions.get_global_rect().end.y <= app.navigation.position.y, "training actions clear the navigation")
	app.practice_back.pressed.emit()
	check(app.play_menu.visible and app.play_menu.page == "home", "return to play")
	app.play_menu.hide()
	app.open_activity("bubbles")
	check(app.yard_transition.pending_activity == "bubbles", "remember intended activity")
	app.yard_transition.cancel()
	check(not s.in_yard and app.yard_transition.pending_activity.is_empty(), "cancel clears intention")
	app.open_activity("bubbles")
	arrive()
	check(s.in_yard and s.play.kind == "bubbles" and app.play_dialog.visible, "arrive directly at bubbles")
	s.cancel_touch_game()
	app._toggle_yard(false)
	AdventurePanel.open_activity(app, "garden")
	arrive()
	check(s.in_yard and dialog("Ogródek") != null, "garden dialog on arrival")
	if dialog("Ogródek") != null: dialog("Ogródek").hide()
	app._toggle_yard(false)
	app.open_activity("frisbee")
	local += 3600
	arrive()
	check(not s.in_yard and s.play.kind.is_empty() and s.last_message.contains("sen"), "sleep crossing cancels before charge")
	s._sync_rhythm_on_return()
	app.today_button.pressed.emit()
	await shot("drzemka-320")
	var choices := dialog("Dziś").find_children("*", "Button", true, false)
	check(choices.any(func(button): return button.text == "Obudź") and choices.all(func(button): return button.text != "Do ogródka"), "sleep UI")
	dialog("Dziś").hide()
	await shot("sen-320")
	check(s.is_sleeping() and not app.bubble.visible, "no duplicate sleep bubble")
	check(DiagnosticReport.make(s).last_issue == "door_blocked", "anonymous category of last blocked action")
	local -= 3600
	s._sync_rhythm_on_return()
	var long_name := "ŁapkaŻółćŚnieżynkaŁapkaŻ"
	check(long_name.length() == 24 and s.rename_pet(long_name), "24-letter name with Polish characters")
	s.start_touch_game("cups2")
	s.play_cue()
	s.play.advance(10)
	app._refresh()
	await shot("podpowiedz-320")
	check(app.play_cue.text == "Podpowiedz" and app.name_label.text == long_name and app.today_button.get_global_rect().end.x < root.size.x, "long name does not displace hint or Today")
	s.cancel_touch_game()
	var now := floorf(Time.get_unix_time_from_system())
	s.place_visit_at = now
	for offset in [2400, 1800, 1200]: SharedActivities.record_place(s.pet, "bush_1", now - offset)
	s.weather.override_kind = "sun"
	s.pet.needs.energy = 85
	s.pet.needs.fullness = 85
	s.pet.needs.hygiene = 85
	s.change_yard(true)
	app._refresh()
	check(s.offer_initiative("yard_bush_1", now), "known place invitation")
	s.destination_reached()
	app.room.pet_world = YardInvitations.POINTS.yard_bush_1
	app.room.look_at_world(app.room.pet_world)
	app.room.update_placement()
	app._refresh()
	await shot("ulubione-320")
	check(app.yard_invite_accept.is_visible_in_tree() and app.yard_invite_accept.text == "Powąchaj" and app.yard_invite_later.is_visible_in_tree(), "accept or skip the known place")
	app._on_room_care_requested("yard_bush_1")
	check(s.activity == "sniff_walk" and s.sniff_spot == 1 and not s.learn_sniff and s.invitation.is_empty(), "touching the invited bush goes straight to sniff without training preference")
	s.destination_reached()
	s._finish_sniff()
	s.change_yard(false)
	s.pet.care_episode = CareEpisode._new_state(s.pet, CareEpisode.SICK, Time.get_unix_time_from_system(), 0)
	AdventurePanel.show_plan(app)
	await process_frame
	var meds := dialog("Dziś").find_children("*", "Button", true, false).filter(func(b): return b.text == "Podaj lek")
	check(meds.size() == 1, "specific care button")
	if meds.size() == 1: meds[0].pressed.emit()
	check(s.pet.care_episode.stage == 1 and not AdventurePanel.care_reason(s, "medicine").is_empty(), "medicine once and stale action rejected")
	app.music.stop()
	app.queue_free()
	await create_timer(0.25).timeout
	print("SHORT VISIT UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
