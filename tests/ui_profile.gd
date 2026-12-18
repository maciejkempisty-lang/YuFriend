extends SceneTree

const Dev := preload("res://scripts/systems/development.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	create_timer(45).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func frames() -> void:
	for i in 4: await process_frame

func _run() -> void:
	for width in [320,430]:
		root.size = Vector2i(width,640 if width==320 else 930)
		root.content_scale_size = root.size
		var app: GameUI = load("res://scenes/Main.tscn").instantiate()
		app.save_path_override = preload("res://tests/helper_paths.gd").data_root()+"/yuf-profile-%s/pet.json" % Time.get_ticks_usec()
		var s := app.session
		s.local_clock = func(): return 100*86400.0+12*3600
		root.add_child(app)
		await frames()
		s.set_process(false)
		s.initiatives_enabled = false
		s.pet.resting = false
		s.pet.fatigue = 0.0
		for k in s.pet.needs: s.pet.needs[k] = 92.0
		app._select_tab("care")
		app._fit_room()
		# The desktop window can lose focus briefly during a resize.
		for i in 12:
			if app.app_foreground and root.has_focus(): break
			await create_timer(0.1).timeout
		await frames()
		s._cancel_invitation()
		s._cancel_motion()
		s.activity = "idle"
		s._sequence_id = "own_hide"
		s._advance_behavior()
		await frames()
		app._refresh_companion()
		check(s.can_answer_idea(), "idea available after hiding the ball")
		s.wake_report_left = 5
		app._refresh_companion()
		check(app.companion_data.kind == "wake", "waking needs have priority")
		s.wake_report_left = 0
		app.bubble_left = 0
		app._refresh_companion()
		await frames()
		check(app.companion_data.action == "idea" and app.companion_card.visible and app.companion_card.modulate.a > 0, "optional idea displayed at %s" % width)
		app.companion_action.pressed.emit()
		await frames()
		var count := 0
		for dialog in app.get_children():
			if dialog is AcceptDialog and dialog.title=="Gdzie jest piłka?" and dialog.visible:
				var all := dialog.find_children("*","Button",true,false)
				for button in all:
					if button.text in ["Poszukajmy razem","Pokaż, gdzie jest","Pozwól jej się pobawić"]:
						count += 1
						check(button.size.y>=44,"tap target")
						if button.text=="Pozwól jej się pobawić": button.pressed.emit()
		check(count==3 and Dev.recent(s.pet,"mischief"),"three choices and response")
		await frames()
		s._cancel_motion()
		s.activity = "idle"
		for i in 3: Dev.observe(s.pet,100+i,["trail","help","teach","beat","copy","pass"])
		app._show_profile()
		await frames()
		check(app.profile_social.is_visible_in_tree() and app.profile_social.text.contains("Zauważone zachowania"),"diary")
		for id in Dev.TALENTS:
			check(app.profile_social.text.contains(Dev.TALENTS[id][1]),"talent in profile "+id)
		check(app.profile_social.size.x<=app.profile_dialog.size.x,"profile width")
		app.profile_dialog.hide()
		await preload("res://tests/helper_scene.gd").close(app)
		await frames()
	print("PROFILE UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed>0 else 0)
