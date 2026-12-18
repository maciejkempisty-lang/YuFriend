extends SceneTree

var app: GameUI
var passed := 0
var failed := 0
var save: String

func _initialize() -> void:
	create_timer(50).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func settle(shot := "") -> void:
	for i in 5: await process_frame
	var folder := OS.get_environment("YUFRIEND_CARE_SCREENSHOTS")
	if not shot.is_empty() and not folder.is_empty():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join(shot + ".png"))

func tap(button: Button) -> void:
	var viewport := button.get_viewport()
	check(button.is_visible_in_tree() and not button.disabled and viewport.get_visible_rect().encloses(button.get_global_rect()), "touch target available: " + button.text)
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = button.get_global_rect().get_center()
		event.pressed = down
		viewport.push_input(event, true)
	await settle()

func start() -> void:
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = save
	app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	app.room.ambient_life.life.autoplay = false
	root.add_child(app)
	app.session.set_process(false)
	app.session.wake_report_left = 0
	app.session.initiatives_enabled = false
	app.session._brain_left = INF
	app.room.set_process(false)
	app.app_foreground = true
	await settle()

func _run() -> void:
	save = preload("res://tests/helper_paths.gd").data_root().path_join("simple-%s/pet.json" % Time.get_ticks_usec())
	root.size = Vector2i(320, 640)
	root.content_scale_size = root.size
	await start()
	var s := app.session
	s.pet.pet_name = "Gloria"
	s.pet.bond = 205
	s.pet.needs.energy = 80
	s.pet.needs.fullness = 80
	s.pet.needs.hygiene = 80
	s.pet.resting = false
	s.pet.fatigue = 5
	app._refresh()
	await settle("dom-320")
	check(not app.portrait.visible and app.name_label.is_visible_in_tree(), "small screens reserve the header for the name and bond")
	check(not app.yard_bath_button.visible and app.grooming_button.is_visible_in_tree(), "80 percent hides direct bath")
	check(app.care_buttons.clean.is_visible_in_tree() and not app.care_buttons.clean.show_number, "quick brush remains available without numbers")
	check(app.care_buttons.clean.accessibility_name.contains("80 procent"), "screen reader retains actual percentage")
	await tap(app.grooming_button)
	await settle("pielegnacja-320")
	check(app.grooming_dialog.visible and app.grooming_bath.disabled and app.grooming_hint.text.contains("80%"), "requirements visible at threshold")
	check(app.safe_rect.encloses(Rect2(app.grooming_dialog.position, app.grooming_dialog.size)), "grooming detail fits")
	await tap(app.grooming_dialog.get_ok_button())
	s.pet.needs.hygiene = 79.9
	app._refresh()
	check(app.yard_bath_button.visible and not app.grooming_button.visible, "available bath returns automatically")
	s.pet.resting = true
	app._refresh()
	await settle()
	await tap(app.grooming_button)
	check(app.grooming_hint.text.contains("śpi") and app.grooming_bath.disabled and app.grooming_clean.disabled and s.is_sleeping(), "reading care requirements does not wake the dog")
	app.grooming_dialog.hide()
	s.pet.resting = false
	s.pet.needs.energy = 18
	app._refresh()
	await settle("odpoczynek-320")
	check(not app.yard_bath_button.visible and app.care_buttons.rest.caption == "Senność" and app.companion_data.action == "rest", "low energy remains legible")
	s.save_ok = false
	app._refresh()
	check(app.footer_label.visible and app.retry_button.visible, "a save error remains explicit")
	s.save_ok = true
	s.pet.needs.energy = 90
	app._refresh()
	await settle()
	await tap(app.name_label)
	await settle("profil-320")
	check(app.profile_bond.text.contains("♥3") and app.profile_traits.text.contains("Ulubiona"), "identity, heart and likes lead the profile")
	check(not app.profile_dialog.find_children("*", "Button", true, false).any(func(b): return b.text.contains("raport")), "no diagnostics in profile")
	await tap(app.numbers_toggle)
	check(app.care_buttons.values().all(func(b): return b.show_number), "numbers appear for all needs")
	app.profile_dialog.hide()
	await settle("liczby-320")
	app._show_settings()
	await settle("ustawienia-320")
	var help := app.settings_dialog.find_children("*", "Label", true, false).filter(func(l): return l.text == "Pomoc")
	var report := app.settings_dialog.find_children("*", "Button", true, false).filter(func(b): return b.text == "Kopiuj raport diagnostyczny")
	check(help.size() == 1 and report.size() == 1 and help[0].get_index() + 1 == report[0].get_index(), "diagnostics under Help")
	check(not FileAccess.file_exists(save.get_base_dir().path_join("diagnostic-report.json")), "opening settings never generates a report")
	app._hide_settings()
	var records := ConfigFile.new()
	records.set_value("cups2", "score", 4)
	records.set_value("cups2", "stars", 3)
	check(records.save(save + ".games.cfg") == OK, "seed separate nose record")
	var record_hash := FileAccess.get_sha256(save + ".games.cfg")
	s.pet.social.activities = SharedActivities.initial()
	s.pet.social.activities.counts.cups2 = 4
	s.pet.social.activities.counts.cuddle = 10
	s.pet.social.activities.recent = ["cups2"]
	s.pet.social.activities.last_counted_at = Time.get_unix_time_from_system() - 3 * 86400
	for variant in ["cups", "cups2"]:
		await tap(app.care_buttons.play)
		var picker := app.play_menu
		check(picker.suggestions.size() == 4 and picker.hint.text.contains("Sprytne kubki") and not picker.buttons.has("cups_menu"), "favorite remains visible without extra menu")
		var before := s.pet.needs.duplicate()
		await settle("kubki-320")
		check(picker.page == "home" and picker.visible and s.pet.needs == before and not s.play.running(), "browsing costs nothing")
		await tap(picker.home_buttons[variant])
		check(s.play.kind == variant and (app.home_panel.visible if variant == "cups2" else app.play_dialog.visible), "original play variant starts: " + variant)
		if variant == "cups2": check(s.play.best_record.score == 4 and s.play.level == 4, "cup game loads highest unlocked level")
		s.cancel_touch_game()
		await settle()
	check(FileAccess.get_sha256(save + ".games.cfg") == record_hash, "browsing or cancelling cups preserves records")
	s.pet.social.activities.recent = ["cups", "tug"]
	s.pet.social.activities.last_counted_at = Time.get_unix_time_from_system()
	app._show_play_menu()
	check("cups_menu" not in app.play_menu.suggestions and "agility" not in app.play_menu.suggestions, "variety without locked exercises")
	app.play_menu.hide()
	app._select_tab("training")
	app._choose_trick("sit")
	check(not app.marker_gentle.visible and not app.training_steps[0].is_visible_in_tree(), "intro before marker options")
	app.sit_tutorial_seen = true
	app._refresh()
	await settle("siad-320")
	check(app.marker_gentle.is_visible_in_tree() and app.training_steps[0].is_visible_in_tree(), "sit preparation shows click and timing")
	await tap(app.marker_gentle)
	await tap(app.guidance_toggle)
	app._choose_trick("come")
	check(not app.marker_gentle.visible and not app.training_steps[0].is_visible_in_tree(), "non-marker trick avoids click instructions")
	await tap(app.guidance_toggle)
	app._choose_trick("sit")
	check(app.marker_gentle.button_pressed and app.guidance_toggle.button_pressed, "sit settings survive switching tricks")
	for width in [390, 430]:
		root.size = Vector2i(width, 844 if width == 390 else 932)
		root.content_scale_size = root.size
		await settle()
		app._select_tab("care")
		await settle("dom-" + str(width))
		check(app.portrait.is_visible_in_tree() and not app.portrait.get_global_rect().intersects(app.name_label.get_global_rect()), "portrait and name have separate touch targets")
		await tap(app.portrait)
		check(app.profile_dialog.visible and app.profile_dialog.borderless, "portrait opens the profile card")
		await settle("profil-" + str(width))
		check(app.safe_rect.encloses(Rect2(app.profile_dialog.position, app.profile_dialog.size)), "profile fits phone")
		app.name_edit.text = "Mika"
		for control in app.profile_dialog.get_ok_button().get_parent().get_children():
			if control is Button and control.text == "Wróć": await tap(control)
		check(not app.profile_dialog.visible and s.pet.pet_name == "Gloria", "leaving the profile cancels an unconfirmed rename")
		app._show_play_menu()
		await settle("wybor-" + str(width))
		check(app.safe_rect.encloses(Rect2(app.play_menu.position, app.play_menu.size)), "suggestions fit phone")
		app.play_menu.hide()
	check(s.flush(), "save fixture")
	await preload("res://tests/helper_scene.gd").close(app)
	await start()
	check(app.numbers_toggle.button_pressed and app.marker_gentle.button_pressed and not app.guidance_toggle.button_pressed, "display, timing and other guidance persist separately")
	app._choose_trick("sit")
	check(app.guidance_toggle.button_pressed, "sit guidance persisted too")
	await preload("res://tests/helper_scene.gd").close(app)
	print("SIMPLIFIED UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
