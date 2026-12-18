extends SceneTree
var passed := 0
var failed := 0
var app: GameUI

func _initialize() -> void:
	create_timer(35).timeout.connect(func(): quit(1))
	call_deferred("_run")

func frames() -> void:
	for i in 4: await process_frame

func shot(name: String) -> void:
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/yuf-variants-%s.png" % name)

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _run() -> void:
	for width in [320, 390]:
		root.size = Vector2i(width, 640 if width == 320 else 844)
		root.content_scale_size = root.size
		app = load("res://scenes/Main.tscn").instantiate()
		app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-variants-ui-%s/pet.json" % Time.get_ticks_usec()
		app.room.ambient_life.life.autoplay = false
		app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
		root.add_child(app)
		var s := app.session
		s.set_process(false)
		s.pet.needs.energy = 95
		s.pet.needs.fullness = 95
		s.pet.resting = false
		for key in s.pet.skills: s.pet.skills[key].mastery = 100
		s.flush()
		app.safe_area_override = Rect2(0, 40, width, root.size.y - 74)
		app._fit_room()
		app._toggle_yard(false)
		await frames()
		var picker := app.play_menu
		var g := s.play
		s.in_yard = false
		s.pet.yard_record = 6.0
		check(picker._suggest() == ActivityAccess.HOME_GAMES, "same five indoor games even after reaching maximum distance")
		s.pet.needs.energy = 36
		picker.open()
		check(picker.hint.text.contains("Trop smakołyka") and picker.home_buttons.cups.visible, "tired dog suggests a quiet indoor game")
		picker.hide()
		s.pet.needs.energy = 95
		s.in_yard = true
		app._show_play_menu()
		await shot("suggest-%d" % width)
		picker.more.pressed.emit()
		await shot("all-%d" % width)
		check(picker.extras.is_visible_in_tree() and picker.scroll.get_global_rect().encloses(picker.extras.get_global_rect()), "variant choice reachable")
		picker.extras.pressed.emit()
		await shot("extras-%d" % width)
		check(picker.page == "extras" and picker.buttons.passes.visible, "passes visible")
		picker.buttons.passes.pressed.emit()
		await shot("passes-%d" % width)
		check(g.kind == "passes" and app.play_view.puppy.visible, "passes with dog")
		check(app.play_dialog.title == picker.CAPTIONS["passes"], "passes title matches picker")
		for i in 3:
			app.play_view._down(g.passes.ORIGIN * app.play_view.size, 0)
			app.play_view._move(g.passes.target() * app.play_view.size, 0)
			app.play_view._up(g.passes.target() * app.play_view.size, 0)
			s._process(1.8)
			app._refresh()
		check(g.settled and g.score == 3 and app.play_again.visible, "three touches score three points")
		app.play_dialog.hide()
		for variant in ["tag_alt", "bubbles_alt", "tug_alt", "freestyle", "cups2", "frisbee"]:
			app._choose_play(variant)
			await frames()
			check(app.play_dialog.visible and app.safe_rect.encloses(Rect2(Vector2(app.play_dialog.position), Vector2(app.play_dialog.size))), "play window fits " + variant)
			if variant in picker.EXTRAS:
				check(app.play_dialog.title == picker.CAPTIONS[variant], "title matches picker " + variant)
			match variant:
				"tug_alt":
					check(g.playful, "playful rope")
				"tag_alt":
					g.advance(1.85)
					check(g.alternate and g.phase == "bow", "tag invitation")
				"bubbles_alt":
					app.play_cue.pressed.emit()
					check(g.bubbles.sides, "alternating bubbles")
				"freestyle":
					check(app.dance_length.visible and app.dance_finale.visible and g.dance_duration() == 20, "short dance offered")
					app.dance_length.pressed.emit()
					app.dance_length.pressed.emit()
					check(g.dance_duration() == 60, "extended dance selectable")
					var end := g.dance_notes[-1]
					app.dance_finale.pressed.emit()
					check(end != g.dance_notes[-1], "change finale")
				"cups2":
					g.advance(6)
					app._refresh()
					app.play_option.pressed.emit()
					check(g.eliminated != -1 and app.play_cue.visible, "soft hint and full help")
				"frisbee":
					for i in 5:
						s.play_press(Vector2(0.25, 0.5))
						s.play_release(Vector2(0.75, 0.50))
						g.advance(3.5)
					s._settle_touch_game()
					app._refresh()
					check(app.play_option.visible, "practice button appears")
					app.play_option.pressed.emit()
					await frames()
					check(g.drill and app.play_cue.visible, "single replay waits to launch")
			app._refresh()
			await shot("%s-%d" % [variant, width])
			if app.play_cue.visible: check(app.play_cue.size.y >= 44, "cue target")
			app.play_dialog.hide()
			await frames()
		await preload("res://tests/helper_scene.gd").close(app)
		await frames()
	print("PLAY VARIANTS UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
