extends SceneTree

# Input passes through the embedded Window and its actual Control tree.
# The simulation clock is stepped explicitly so taps can land on exact beats.
var app: GameUI
var s: GameSession
var g: SkillPlaySystem
var passed := 0
var failed := 0
var root_dir := preload("res://tests/helper_paths.gd").data_root().path_join("four-ui-%d" % Time.get_ticks_usec())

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
	if app.home_panel.visible: await process_frame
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
	if g.is_home_match():
		var surface := app.home_panel.field
		finger(root, surface.get_global_transform() * (point*surface.size), down, id, cancel)
		return
	var field := app.play_view.get_global_rect()
	finger(app.play_dialog, field.position + point * field.size, down, id, cancel)

func drag(from: Vector2, to: Vector2, id := 0) -> void:
	var field := app.play_view.get_global_rect()
	var motion := InputEventScreenDrag.new()
	motion.position = field.position + to * field.size
	motion.relative = (to - from) * field.size
	motion.index = id
	if g.is_home_match():
		var surface := app.home_panel.field
		motion.position = surface.get_global_transform() * (to*surface.size)
		root.push_input(motion, true)
	else: app.play_dialog.push_input(motion, true)

func touch(point: Vector2) -> void:
	board(point, true)
	board(point, false)
	app._refresh()

func step(seconds: float) -> void:
	s._process(seconds)
	app._refresh()
	await frames()

func fit() -> void:
	if g.is_home_match():
		var panel := app.home_panel
		var bounds := panel.card.get_global_rect()
		check(app.safe_rect.encloses(bounds), "safe area")
		var board_rect := panel.field.get_global_rect()
		check(bounds.encloses(board_rect) and board_rect.size.x >= 241,"board fits")
		for btn: Button in [panel.primary,panel.extra,panel.help,panel.leave,panel.review]+panel.modes:
			if btn.visible:
				var area := btn.get_global_rect()
				check(bounds.encloses(area) and area.size.y >= 44 and not area.intersects(board_rect),"target fits " + btn.text)
		for text: Label in [panel.tip,panel.record,panel.title,panel.heading]:
			if text.visible: check(text.get_line_count() == text.get_visible_line_count(),"visible text " + text.text)
		return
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
		s.pet.life.mood = "calm"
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
			check(menu.grid.get_children().filter(func(b): return b.visible).size() == 4 and not menu.home_buttons.has("freestyle") and not menu.home_buttons.has("passes"), "four active games")
			for button in menu.home_buttons.values():
				check(menu.scroll.get_global_rect().encloses(button.get_global_rect()), "four choices without scrolling")
				var row: Control = menu.rows[button]
				check(row.is_visible_in_tree() and button.get_global_rect().encloses(row.get_global_rect()), "illustrated row inside tap area")
				check(button.accessibility_name.contains(row.detail.text) and not row.detail.text.is_empty(), "description or record available to screen readers")
			if key == "cups2": await shot("menu")
			await tap(menu.home_buttons[key])
			check((app.home_panel.visible if g.is_home_match() else app.play_dialog.visible) and g.kind == key and not s.in_yard, "direct home launch " + key)
			if g.kind != key:
				quit(1)
				return
			fit()
			match key:
				"socks": await socks()
				"tug": await tug()
				"cups": await trail()
				"cups2": await cups()
			await frames()
			check(g.phase == "result" and g.success and g.settled and (app.home_panel.primary.visible if g.is_home_match() else app.play_again.visible), "success through gestures")
			fit()
			await shot(key + "-result")
			var before: Dictionary = s.pet.social.games.duplicate()
			await tap(app.home_panel.primary if g.is_home_match() else app.play_again)
			check(g.kind == key and g.running() and not g.settled, "new round")
			if key == "cups2":
				check(g.level == 1 and g.phase == "ready", "next level after a win")
				await tap(app.home_panel.extra)
				check(g.level == 0, "return to easier level")
			await tap(app.home_panel.leave if g.is_home_match() else app.play_dialog.get_ok_button())
			check(not app.play_dialog.visible and g.kind.is_empty() and not s.busy() and s.pet.social.games == before, "exit without duplicate settlement")
		await tap(app.care_buttons.play)
		await tap(app.play_menu.home_buttons.cups2)
		check(g.level == 1, "resume from menu")
		var panel := app.home_panel
		for i in 3:
			await tap(panel.primary)
			await step(8)
			touch(g.cup_point((g.treat_cup+1)%3))
			await step(1.5)
			if i != 2:
				check(not g.settled and g.phase == "between", "continue with no early reward")
				await tap(panel.primary)
		check(g.phase == "result" and not g.success and g.stars == 0, "real misses reveal the treats")
		await shot("miss")
		await tap(panel.review)
		await step(1)
		check(g.biscuits.reviewing and g.settled, "review after settlement")
		await tap(panel.review)
		await tap(panel.extra)
		check(g.difficulty == 1 and g.phase == "ready","harder rematch")
		await tap(panel.leave)
		check(not panel.visible and g.kind.is_empty(),"return to room")
		var loaded := s.storage.load_pet()
		check(loaded.writable and loaded.status == "loaded" and loaded.pet.pet_name == "Gloria", "primary save loads")
		check(loaded.pet.social.games == s.pet.social.games and loaded.pet.social.games == {"ball": 0, "cups": 3, "tug": 1} and SharedActivities.count(loaded.pet, "socks") == 1, "four completed games plus an intentional wrong guess survive reload")
		check(loaded.pet.skills == initial_skills and s.pet.skills == initial_skills, "skills unchanged in memory and on disk")
		check(SkillRecords.read(s.storage.path, "socks").score == 12 and SkillRecords.read(s.storage.path, "cups").score == 3 and SkillRecords.read(s.storage.path, "cups2").score == 1 and TugRecord.read(s.storage.path).best == 5, "four independent records")
		await preload("res://tests/helper_scene.gd").close(app)
	print("HOME UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func tug() -> void:
	var panel := app.home_panel
	var end := g.rope.END / g.rope.FIELD
	await tap(panel.modes[0])
	await shot("grip")
	board(g.tug_handle,true)
	drag(g.tug_handle,end)
	board(end,false)
	await step(2)
	check(g.phase == "pull" and g.tug_round == 0 and g.rope.retries == 1,"free first attempt")
	for i in 5:
		if i == 2: await tap(panel.extra)
		if i == 3: await tap(panel.extra)
		var start := g.tug_handle
		if i == 2: touch(start)
		else:
			board(start,true)
			board(end,true,1)
			drag(start,end,1)
			board(end,false,1)
			check(g.phase == "drag","ignore second finger")
			drag(start,end)
		check(g.phase == "hold","tension")
		if g.rope.beat(g).z:
			await step(0.75)
			await shot("tension")
		await step(g.rope.beat(g).x - g.elapsed + 0.21)
		check(g.phase == "warning","bow")
		if i == 0: await shot("tug")
		if i == 2: touch(Vector2(0.5,0.5))
		else: board(Vector2(1.05,0.6),false)
		await step(1.5)
		check(g.tug_good == i+1 and g.rope.precise == i+1,"accurate exchange")
	check(g.home_best.precise == 5 and g.home_best.run == 5, "tug records")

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
	var panel := app.home_panel
	await tap(panel.modes[1])
	await tap(panel.help)
	check(panel.instructions.visible and not panel.field.visible,"rules")
	check(panel.instructions.get_visible_line_count()==panel.instructions.get_line_count(),"rules fit")
	await tap(panel.help)
	for i in 3:
		if i > 0: await tap(panel.primary)
		await shot(["cups2","heart","final"][i])
		var b := g.biscuits
		if i == 2:
			check(b.request == -1 and g.treat_cup == -1,"hidden until the last swap")
			touch(g.cup_point(b.cookies.y))
		else: await tap(panel.primary)
		await step(1)
		check(g.phase == "shuffle","shuffling")
		if i == 2: await shot("swap")
		await step(8)
		fit()
		check(g.phase == "guess" and g.treat_cup >= 0,"valid request")
		if i == 0:
			await tap(panel.extra)
			await step(1.2)
			await shot("hint")
			touch(g.cup_point(g.eliminated))
			check(g.phase == "guess" and g.eliminated not in [b.cookies.x,b.cookies.y],"empty choice ignored")
		if i == 2: await shot("wish")
		touch(g.cup_point(g.treat_cup) - Vector2(0,0.09))
		await step(1.6)
		check(g.score == i+1,"correct choice")
		if i == 1:
			await tap(panel.extra)
			await step(1)
			await shot("review")
			await step(12)
			check(not b.reviewing and g.score == 2 and not g.settled,"review without double count")
	check(g.stars == 2 and g.home_best.solo == 2 and g.home_best.run == 2,"assisted round and saved record")

func socks() -> void:
	var panel := app.home_panel
	await shot("socks")
	await tap(panel.help)
	check(panel.instructions.get_visible_line_count()==panel.instructions.get_line_count(),"sock instructions fit")
	await tap(panel.help)
	await tap(panel.modes[2])
	var pair := g.socks
	for stage in 3:
		if stage > 0:
			await tap(panel.primary)
			check(pair.carried >= 0 and pair.at(pair.MUZZLE/pair.FIELD) == pair.carried, "Gloria holds one sock")
		if stage == 2: await shot("socks-full")
		await tap(panel.primary)
		check(g.phase == "match" and pair.memory, "memory mode")
		if stage == 0:
			await tap(panel.extra)
			check(g.phase == "peek" and pair.peeks == 1, "memory aid")
			await step(1.9)
		if stage == 1: await shot("socks-memory")
		for i in pair.types.size():
			if i in pair.cleared: continue
			var j := pair.types.rfind(pair.types[i])
			var a := pair.place(i)/pair.FIELD
			var b := pair.place(j)/pair.FIELD
			if i == 0:
				board(a,true)
				drag(a,b)
				board(b,false,0,true)
				check(g.phase == "match" and not g.held and pair.selected == -1, "cancel drag")
			if pair.made%2 == 0:
				touch(a)
				check(pair.selected == i, "pick first")
				touch(b)
			else:
				board(a,true)
				board(b,true,1)
				board(b,false,1)
				drag(a,b)
				board(b,false)
			check(g.phase == "roll" and not g.settled, "pair before settlement")
			await step(0.8)
		check(g.rounds == stage+1 and not g.held, "basket cleared")
	check(pair.made == 12 and g.stars == 2 and g.home_best.run == 12, "one peek and a clean streak")
	await shot("socks-hat")
	touch(preload("res://scripts/ui/sock_art.gd").HAT/pair.FIELD)
	check(not pair.hat and g.settled and SharedActivities.count(s.pet,"socks")==1, "hat has no reward")
