extends SceneTree

# Input passes through the embedded Window and its actual Control tree.
# The simulation clock is stepped explicitly so taps can land on exact beats.
var app: GameUI
var s: GameSession
var g: SkillPlaySystem
var passed := 0
var failed := 0
var root_dir := preload("res://tests/helper_paths.gd").data_root().path_join("five-ui-%d" % Time.get_ticks_usec())

func _initialize() -> void:
	create_timer(95).timeout.connect(func():
		printerr("HOME UI TIMEOUT")
		quit(1))
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("%d · %s · %s/%s" % [root.size.x, label, g.kind, g.phase])

func frames() -> void:
	for i in 4: await process_frame

func shot(name: String) -> void:
	var folder := OS.get_environment("YUFRIEND_HOME_SHOTS")
	if folder.is_empty(): return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join("%s-%d.png" % [name, root.size.x]))

func finger(viewport: Viewport, point: Vector2, down: bool, id := 0, cancel := false) -> void:
	var touch := InputEventScreenTouch.new()
	touch.position = point
	touch.pressed = down
	touch.index = id
	touch.canceled = cancel
	viewport.push_input(touch, true)

func tap(button: Button) -> void:
	var area := button.get_global_rect()
	var viewport := button.get_viewport()
	check(button.is_visible_in_tree() and not button.disabled and area.size.y >= 44 and viewport.get_visible_rect().encloses(area), "button reachable " + button.text)
	finger(viewport, area.get_center(), true)
	finger(viewport, area.get_center(), false)
	await frames()

func guitar() -> void:
	var room := app.room
	var instrument := RoomArtwork.GUITAR_RECT
	room.look_at_world(instrument.get_center())
	await frames()
	var body := room.world_to_screen(instrument.get_center() + Vector2(0, 51))
	var neck := room.world_to_screen(instrument.get_center() - Vector2(0, 60))
	var door := room.world_to_screen(room.station_bounds("door").get_center())
	check(app.header.get_rect().end.y < body.y and (not app.companion_card.visible or not app.companion_card.get_rect().has_point(body)), "guitar visible after panning")
	check(room.action_at(body) == "guitar" and room.action_at(neck) == "guitar", "guitar body and neck")
	check(room.action_at(door) == "door", "door beside guitar stays usable")
	var point := room.get_global_transform() * body
	finger(root, point, true)
	finger(root, point, false, 0, true)
	check(not room.guitar_notes.visible, "cancelled touch is silent")
	var needs := s.pet.needs.duplicate(true)
	var bond := s.pet.bond
	for i in 2:
		finger(root, point, true)
		finger(root, point, false)
	var voices := app.effects.players.filter(func(p): return p.playing and p.stream in app.effects.recordings.guitar)
	check(room.guitar_notes.is_visible_in_tree() and voices.size() == 1, "two taps play one guitar phrase")
	check(not s.in_yard and not s.busy() and s.pet.needs == needs and s.pet.bond == bond, "guitar leaves Gloria and door alone")
	await shot("guitar")
	room.focus_pet()
	await frames()

func board(point: Vector2, down: bool, id := 0, cancel := false) -> void:
	var field := app.play_view.get_global_rect()
	finger(app.play_dialog, field.position + point * field.size, down, id, cancel)

func drag(from: Vector2, to: Vector2, id := 0) -> void:
	var field := app.play_view.get_global_rect()
	var motion := InputEventScreenDrag.new()
	motion.position = field.position + to * field.size
	motion.relative = (to - from) * field.size
	motion.index = id
	app.play_dialog.push_input(motion, true)

func touch(point: Vector2) -> void:
	board(point, true)
	board(point, false)
	app._refresh()

func step(seconds: float) -> void:
	s._process(seconds)
	app._refresh()
	await frames()

func fit() -> void:
	var dialog := app.play_dialog
	check(app.safe_rect.encloses(Rect2(dialog.position, dialog.size)), "dialog inside safe area")
	var field := app.play_view.get_global_rect()
	check(field.size.x >= 240 and field.size.y >= 210 and dialog.get_visible_rect().encloses(field), "board fits")
	check(not app.play_hint.get_global_rect().intersects(field) and app.play_hint.get_visible_line_count() == app.play_hint.get_line_count(), "hint clear")
	for button in [app.play_cue, app.play_again, app.play_option, app.dance_length, app.dance_finale, dialog.get_ok_button()]:
		if button.is_visible_in_tree():
			var area: Rect2 = button.get_global_rect()
			check(not area.intersects(field) and area.size.y >= 44 and dialog.get_visible_rect().encloses(area), "control fits " + button.text)

func _run() -> void:
	for device in [Vector2i(320, 640), Vector2i(390, 844), Vector2i(430, 932)]:
		root.size = device
		root.content_scale_size = device
		app = load("res://scenes/Main.tscn").instantiate()
		app.save_path_override = root_dir.path_join("%d/pet.json" % device.x)
		app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
		app.room.ambient_life.life.autoplay = false
		app.safe_area_override = Rect2(0, 40, device.x, device.y - 74)
		root.add_child(app)
		s = app.session
		s.set_process(false)
		s.player_activity()
		s.initiatives_enabled = false
		s.pet.resting = false
		s.pet.pet_name = "Gloria"
		s.pet.needs.energy = 95
		s.pet.needs.fullness = 95
		s.pet.needs.hygiene = 95
		for key in s.pet.skills: s.pet.skills[key].mastery = 100.0
		var initial_skills := s.pet.skills.duplicate(true)
		g = s.play
		s.flush()
		app._fit_room()
		app._refresh()
		await frames()
		await guitar()
		for key in ActivityAccess.HOME_GAMES:
			await tap(app.care_buttons.play)
			var menu := app.play_menu
			check(menu.visible and menu.page == "home" and menu.suggestions == ActivityAccess.HOME_GAMES and not menu.friends.visible, "single home page")
			check(menu.grid.get_children().filter(func(b): return b.visible).size() == 5, "exactly five games")
			for button in menu.home_buttons.values():
				check(menu.scroll.get_global_rect().encloses(button.get_global_rect()), "five choices without scrolling")
				var row: Control = menu.rows[button]
				check(row.is_visible_in_tree() and button.get_global_rect().encloses(row.get_global_rect()), "illustrated row inside tap area")
				check(button.accessibility_name.contains(row.detail.text) and not row.detail.text.is_empty(), "description or record available to screen readers")
			if key == "passes": await shot("menu")
			await tap(menu.home_buttons[key])
			check(app.play_dialog.visible and g.kind == key and not s.in_yard, "direct home launch " + key)
			if g.kind != key:
				quit(1)
				return
			fit()
			match key:
				"passes": await passes()
				"tug": await tug()
				"cups": await trail()
				"cups2": await cups()
				"freestyle": await dance()
			await frames()
			check(g.phase == "result" and g.success and g.settled and app.play_again.visible, "success through gestures")
			fit()
			await shot(key + "-result")
			var before: Dictionary = s.pet.social.games.duplicate()
			await tap(app.play_again)
			check(g.kind == key and g.running() and not g.settled, "new round")
			if key == "cups2":
				check(g.level == 1 and g.phase == "ready", "next level after a win")
				await tap(app.play_option)
				check(g.level == 0, "return to easier level")
			await tap(app.play_dialog.get_ok_button())
			check(not app.play_dialog.visible and g.kind.is_empty() and not s.busy() and s.pet.social.games == before, "exit without duplicate settlement")
		await tap(app.care_buttons.play)
		await tap(app.play_menu.home_buttons.cups2)
		check(g.level == 1, "resume from menu")
		await tap(app.play_cue)
		await step(6)
		touch(g.cup_point((g.treat_cup + 1) % 3))
		await frames()
		check(g.phase == "result" and not g.success and g.stars == 0, "real miss reveals the treat")
		await tap(app.play_option)
		check(app.play_menu.visible and not app.play_dialog.visible and g.kind.is_empty(), "return to the five games")
		await tap(app.play_menu.get_ok_button())
		var loaded := s.storage.load_pet()
		check(loaded.writable and loaded.status == "loaded" and loaded.pet.pet_name == "Gloria", "primary save loads")
		check(loaded.pet.social.games == s.pet.social.games and loaded.pet.social.games == {"ball": 2, "cups": 3, "tug": 1}, "five completed games plus an intentional wrong guess survive reload")
		check(loaded.pet.skills == initial_skills and s.pet.skills == initial_skills, "skills unchanged in memory and on disk")
		check(SkillRecords.read(s.storage.path, "passes").score == 3 and SkillRecords.read(s.storage.path, "cups").score == 3 and SkillRecords.read(s.storage.path, "cups2").score == 1 and SkillRecords.read(s.storage.path, "freestyle_20").score == 8 and TugRecord.read(s.storage.path).best == 5, "five independent records")
		await preload("res://tests/helper_scene.gd").close(app)
	print("HOME UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func passes() -> void:
	for i in 3:
		var start := g.passes.ORIGIN
		var goal := g.passes.target()
		board(start, true)
		board(goal, true, 1)
		drag(goal, start, 1)
		board(goal, false, 1)
		check(g.held and g.phase == "aim", "second finger ignored")
		drag(start, goal)
		if i == 0: await shot("passes")
		board(goal, false, 0, true)
		check(not g.held and g.phase == "aim", "cancelled drag")
		board(start, true)
		drag(start, goal)
		board(goal, false)
		check(g.phase == "return" and g.passes.hit, "accurate pass")
		await step(1.75)

func tug() -> void:
	var end := Vector2(0.84, 0.54)
	board(g.tug_handle, true)
	drag(g.tug_handle, end)
	board(end, false)
	app._refresh()
	await frames()
	check(g.phase == "demo_done", "successful demonstration")
	await tap(app.play_cue)
	for i in 5:
		board(g.tug_handle, true)
		drag(g.tug_handle, end)
		await step(2)
		check(g.phase == "warning" and g.held, "release cue with real drag")
		if i == 0: await shot("tug")
		board(end, false)
		await step(2)

func trail() -> void:
	touch(g.trail.pad(2))
	await frames()
	await tap(app.play_cue)
	for stage in 3:
		if stage > 0: await step(1)
		await step(0.7)
		if stage == 0: await shot("cups")
		await step(4)
		check(g.phase == "repeat" and g.trail.route.size() == stage + 2, "visible repeat stage")
		for id in g.trail.route:
			touch(g.trail.pad(id))
			await frames()
	check(g.phase == "found" and not g.settled, "praise before settlement")
	await tap(app.play_cue)

func cups() -> void:
	await shot("cups2")
	await tap(app.play_cue)
	await step(6)
	fit()
	check(g.phase == "guess" and g.eliminated < 0, "two hints available")
	await tap(app.play_option)
	touch(g.cup_point(g.eliminated) - Vector2(0, 0.1))
	check(g.phase == "guess", "excluded choice ignored")
	await tap(app.play_cue)
	await step(1.25)
	await shot("hint")
	touch(g.cup_point(g.treat_cup) - Vector2(0, 0.1))
	check(g.stars == 2, "assisted choice")

func dance() -> void:
	await tap(app.play_cue)
	for i in 4:
		await step(g.dance_note_time(i) - g.total)
		if i == 0: await shot("freestyle")
		if i % 2 == 0: touch(Vector2(0.5, 0.70))
		else: await tap(app.play_cue)
		check(g.dance_index == i + 1 and g.score == 2 * (i + 1), "tap and cue use the same beat")
	await step(1.1)
