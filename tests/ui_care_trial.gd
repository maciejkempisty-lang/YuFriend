extends SceneTree

var app: GameUI
var passed := 0
var failed := 0
var folder := ""

func _initialize() -> void:
	# Each save switch creates a fresh session. Start at wake-up so a random
	# episode in the host's current hour cannot preempt the simulated absence.
	node_added.connect(func(node: Node):
		if node is GameSession:
			node.local_clock = func(): return 100 * 86400.0 + 12 * 3600.0)
	create_timer(60).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func button(parent: Node, title: String) -> Button:
	for control in parent.find_children("*", "Button", true, false):
		var candidate := control as Button
		if candidate.text == title or candidate.accessibility_name == title: return candidate
	return null

func frames() -> void:
	for i in 4: await process_frame

func tap(control: Button) -> void:
	var center := control.get_global_rect().get_center()
	check(root.get_visible_rect().has_point(center), "touch target on screen: " + control.text)
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = center
		event.pressed = pressed
		root.push_input(event, true)

func refresh() -> void:
	app.app_foreground = true
	app.session.emotional_foreground = true
	app._update_attention()
	app._refresh()
	app._refresh_companion()

func reveal_tools() -> void:
	check(app.trial_switch.is_visible_in_tree() and not app.trial_scenarios.is_visible_in_tree(), "switch available without exposing scenarios")
	tap(app.trial_tools)
	await frames()
	check(app.trial_scenarios.is_visible_in_tree() and app.trial_switch.is_visible_in_tree(), "test tools expand separately")
	for control in app.trial_scenarios.get_children():
		check(app.trial_dialog.get_global_rect().encloses(control.get_global_rect()), "scenario fits inside trial panel")

func press_care(label: String) -> void:
	refresh()
	var action: Button = app.home_invite_accept if app.home_invite_actions.is_visible_in_tree() else app.companion_action
	check(action.is_visible_in_tree() and not action.disabled and action.text == label, "visible care action " + label)
	tap(action)

func capture(label: String) -> void:
	await frames()
	await RenderingServer.frame_post_draw
	var location := OS.get_environment("YUFRIEND_CARE_SCREENSHOTS")
	if not location.is_empty(): root.get_texture().get_image().save_png(location.path_join(label + ".png"))

func _run() -> void:
	folder = preload("res://tests/helper_paths.gd").data_root().path_join("ui-care-trial-%d" % Time.get_ticks_usec())
	var live := folder.path_join("pet.json")
	var dog := PetState.create(51)
	dog.pet_name = "Gloria"
	check(SaveSystem.new(live).save_pet(dog), "create live fixture")
	root.size = Vector2i(320, 660)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = live
	root.add_child(app)
	current_scene = app
	await frames()
	button(app, "Ustawienia").pressed.emit()
	button(app.settings_dialog, "Próba opieki na kopii").pressed.emit()
	check(app.trial_dialog.visible and root.get_visible_rect().encloses(app.trial_dialog.get_global_rect()), "selector fits a narrow phone")
	await capture("proba-320")
	await reveal_tools()
	tap(button(app.trial_dialog, "Wywołaj smutek"))
	await frames()
	app = current_scene
	refresh()
	var original := FileAccess.get_sha256(live)
	check(app.session.is_care_trial() and app.today_button.text == "Próba" and app.bond_detail.text.contains("Kopia"), "room clearly marks separate save")
	check(app.wellbeing_button.text == "Smutna", "sad mood in header")
	app.care_buttons.play.pressed.emit()
	check(not app.play_menu.visible and app.session.last_message.contains("piłkę"), "playing elicits refusal")
	await create_timer(1.3).timeout
	app._refresh_companion()
	check((app.companion_card.modulate.a > 0 and app.companion_label.text.contains("piłkę")) or app.care_status.text.contains("piłkę"), "refusal readable on narrow phone")
	await capture("smutek-320")
	press_care("Posiedź ze mną")
	app.session.episode.tick(app.session, 7)
	check(app.session.pose == "sit", "first quiet response")
	refresh()
	check(app.wellbeing_button.text == "Spokojniejsza" and app.wellbeing_button.feeling == 1, "header reacts to the paw")
	var animator := app.room.animator
	var timeout := create_timer(5.0)
	while timeout.time_left > 0 and (animator.current != "give_paw" or animator.sprite.frame < 4):
		await process_frame
	check(animator.current == "give_paw" and animator.real_clip, "the animated paw is visible during relief")
	await capture("lapka-320")
	app.session.pet.life.mood = "playful"
	refresh() # The scripted seven seconds represent time in the foreground.
	app.session.episode.tick(app.session, 7)
	refresh()
	check(app.wellbeing_button.text == "Zadowolona" and app.wellbeing_button.feeling == 2, "calm smile after company")
	app.session.episode.tick(app.session, 0.1)
	check(app.session._sequence_id == "recovery_ball", "Gloria returns to ball")
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	await frames()
	app.today_button.pressed.emit()
	await frames()
	await reveal_tools()
	tap(button(app.trial_dialog, "Wywołaj osłabienie"))
	await frames()
	refresh()
	check(app.wellbeing_button.text == "Osłabiona", "weakness in header")
	app.care_buttons.play.pressed.emit()
	check(not app.play_menu.visible and app.session.last_message.contains("poleżeć"), "weak dog refuses play")
	press_care("Podaj wodę")
	check(app.session.home_drink.phase == "walk", "real water destination")
	app.room.destination_reached.emit()
	app.session.home_drink.advance(app.session, 4.3)
	press_care("Otul kocykiem")
	for i in 45: app.room.animator._process(0.1)
	app.room._sync_care_blanket()
	check(app.room.care_blanket and app.room.blanket.visible and app.room.blanket.polygon.size() > 2, "visible blanket on resting dog")
	await capture("kocyk-390")
	press_care("Zostań przy mnie")
	app.session.episode.tick(app.session, 10)
	refresh()
	check(not app.room.care_blanket and app.session.play_readiness().is_empty(), "blanket removed and games available")
	app.today_button.pressed.emit()
	await frames()
	await reveal_tools()
	tap(button(app.trial_dialog, "Wywołaj chorobę"))
	await frames()
	refresh()
	check(app.wellbeing_button.text == "Chora", "illness in header")
	await capture("choroba-390")
	app.care_buttons.play.pressed.emit()
	check(not app.play_menu.visible and app.session.last_message.contains("lek"), "sick dog asks for medicine when offered play")
	press_care("Podaj lek")
	check(app.session.pet.care_episode.stage == 1, "touch delivers one dose")
	await capture("lek-390")
	press_care("Zostań przy mnie")
	app.session.episode.tick(app.session, 10)
	check(app.session.play_readiness().is_empty(), "medicine and shared rest restore play")
	check(original == FileAccess.get_sha256(live), "all three scenarios left the live save byte-identical")
	app.today_button.pressed.emit()
	await frames()
	tap(button(app.trial_dialog, "Wróć do swojego psa"))
	await frames()
	app = current_scene
	check(app.session.storage.path == live and app.session.pet.pet_id == dog.pet_id and app.today_button.text == "Dziś" and app.session.pet.care_episode.is_empty(), "return to original dog")
	await _normal_return()
	app.music.stop()
	app.effects.stop_all()
	app.queue_free()
	await create_timer(0.25).timeout
	print("CARE TRIAL UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _normal_return() -> void:
	var game := app.session
	var now := Time.get_unix_time_from_system()
	var day := floorf(now / 86400) * 86400
	var local := day + 12 * 3600 + 900
	game.local_clock = func(): return local
	app._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	# Model closing the test save at 06:00 and returning at 12:15 on the same day.
	var seen := now - (local - day - 6 * 3600)
	game.pet.last_seen_at = seen
	game.wellbeing.saved_at = seen
	game.pet.emotion.merge({"at": seen, "zone": local - now, "offset": 0, "awake_until": 0, "pause_until": seen}, true)
	game.pet.rhythm.offset_minutes = 0
	game.pet.rhythm.awake_until = 0
	for key in game.pet.needs: game.pet.needs[key] = 100
	app._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await frames()
	check(not app.reunion_dialog.visible and app.reunion_text.text.begins_with("Tęskniłam") and app.companion_data.action == "care:sit", "ordinary return offers company without covering Gloria")
	await capture("powrot-390")
	check(app.album_reunion.visible, "full story available in Album")
	await frames()
	app.room.focus_pet(false)
	refresh()
	check(app.today_button.text == "Dziś" and app.wellbeing_button.text == "Stęskniona", "ordinary absence uses a distinct label")
	app.care_buttons.play.pressed.emit()
	check(app.play_menu.visible and game.play_readiness().is_empty(), "ordinary absence still permits play")
	app.play_menu.hide()
	await frames()
	refresh()
	press_care("Posiedź ze mną")
	game.episode.tick(game, 7)
	refresh()
	app._show_wellbeing()
	check(app.wellbeing_dialog.title.contains("Spokojniejsza") and app.wellbeing_dialog.dialog_text.contains("łapkę"), "mood details agree with the paw")
	app.wellbeing_dialog.hide()
	await frames()
	game.episode.tick(game, 7)
	check(CareEpisode.kind(game.pet).is_empty() and game.play_readiness().is_empty(), "sitting together in the normal room restores play")
	refresh()
	await frames()
	check(app.reunion_link.is_visible_in_tree() and app.care_actions.get_global_rect().end.y <= app.navigation.position.y, "story link after care fits above navigation")
	await capture("chwila-390")
	app.reunion_link.pressed.emit()
	check(app.selected_tab == "journal" and app.reunion_dialog.visible and app.reunion_text.text.contains("Albumie"), "optional return story opens in Album")
