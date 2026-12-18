extends SceneTree
var app: GameUI
var passed := 0
var failed := 0
var width := 390

func _initialize() -> void:
	create_timer(65).timeout.connect(func(): quit(1))
	call_deferred("_run")

func frames() -> void:
	for i in 4: await process_frame

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func shot(label: String) -> void:
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/yuf-club-%s-%d.png" % [label, width])

# Retired pages still render old rounds and records, but have no visible shortcut.
func archived(key: String) -> void:
	var c := app.club
	check(not c.buttons.has(key), "retired shortcut hidden " + key)
	c._pick(key,c.revision)
	await frames()

func press(key: String) -> void:
	var c := app.club
	if not c.buttons.has(key):
		check(false, "unknown choice " +key + " on " + c.page)
		return
	var button: Button = c.buttons[key]
	check(button.is_visible_in_tree() and not button.disabled and button.size.y >= 44, "tap target " + key)
	button.pressed.emit()
	await frames()

func fits(label: String) -> void:
	var c := app.club
	check(app.safe_rect.grow(1).encloses(c.panel.get_global_rect()), "safe panel " + label + " %d" % width)
	check(c.scroll.size.y >= 44 and c.scroll.size.x + 1 >= c.grid.size.x, "scroll " + label)
	check(c.field.size.y >= 120 and not c.field.get_global_rect().intersects(c.hint.get_global_rect()), "field " + label)
	if c.page == "round":
		check(c.scroll.size.y + 1 >= c.grid.size.y, "all game controls fit " + label + " %s %s" % [c.scroll.size, c.grid.size])

func _run() -> void:
	for w in [320, 390]:
		width = w
		root.size = Vector2i(w, 640 if w == 320 else 844)
		root.content_scale_size = root.size
		app = load("res://scenes/Main.tscn").instantiate()
		app.session.friends_enabled = true
		app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-club-%s/pet.json" % Time.get_ticks_usec()
		app.room.ambient_life.life.autoplay = false
		app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
		root.add_child(app)
		await frames()
		var s := app.session
		var c := app.club
		var r := s.club
		s.set_process(false)
		s.pet.needs.energy = 90
		s.pet.needs.fullness = 95
		s.pet.resting = false
		for k in s.pet.skills: s.pet.skills[k].mastery = 100
		s.flush()
		app.safe_area_override = Rect2(0, 40, width, root.size.y - 74)
		app._fit_room()
		app._select_tab("training")
		# A focus change automatically closes the club. Let macOS activate
		# the resized window before opening the first lesson.
		for i in 12:
			if app.app_foreground and root.has_focus(): break
			await create_timer(0.1).timeout
		await shot("training")
		check(app.academy_button.is_visible_in_tree() and app.safe_rect.encloses(app.academy_button.get_global_rect()), "academy shortcut")
		app.academy_button.pressed.emit()
		await shot("academy")
		fits("academy")
		await press("learn_weave")
		await shot("weave")
		fits("weave")
		var points := r.lesson.points
		if points.is_empty():
			check(false, "weave lesson missing after the tap")
			quit(1)
			return
		c.field._down(c.field.size * points[0], 0)
		for p in points: c.field._move(p * c.field.size, 0)
		c.field._up(c.field.size * points.back(), 0, false)
		check(r.phase == "movie", "gesture on real field")
		r.advance(s, 2.0)
		await frames()
		await press("praise")
		check(r.phase == "result", "first lesson saved")
		c._back()
		await frames()
		await press("advanced")
		await press("learn_stay")
		await shot("situation")
		fits("situation")
		c.close()
		app._select_tab("care")
		app._show_play_menu()
		await frames()
		check(not app.play_menu.friends.is_visible_in_tree(), "home games stay indoors")
		app.play_menu.hide()
		app.open_activity("club")
		await frames()
		var portal := app.yard_transition
		check(portal.pending_activity == "club", "friends from home walks to yard")
		for i in 5:
			app.room.moving = false
			portal._process(0.5)
		await frames()
		check(s.in_yard and c.visible and c.page == "hub", "friends open on arrival")
		c.close()
		app._show_play_menu()
		await shot("menu")
		app.play_menu.friends.pressed.emit()
		await shot("hub")
		check(c.visible and c.page == "hub", "picker opens friends")
		fits("hub")
		for dog in c.N.DOGS:
			var b: Button = c.buttons[dog]
			check(c.panel.get_global_rect().encloses(b.get_global_rect()) and b.size.x >= 44 and b.size.y >= 44, "visible dog shortcut " + dog)
			check(b.get_global_rect().end.y <= c.scroll.get_global_rect().position.y and b.accessibility_name.contains(c.N.NAMES[dog]), "dog and relationship accessible before scroll " + dog)
		for down in [true, false]:
			var event := InputEventScreenTouch.new()
			event.position = c.buttons.figa.get_global_rect().get_center()
			event.pressed = down
			root.push_input(event, true)
		await frames()
		check(c.page == "friend" and c.who == "figa" and not c.dogs.visible, "tap dog portrait to open its own profile")
		await shot("figa")
		await archived("relay")
		await press("start")
		await shot("ball")
		fits("ball")
		await press("bow")
		r.advance(s, 2)
		await frames()
		await press("stay")
		r.advance(s, 2)
		await frames()
		await press("go")
		r.advance(s, 2)
		await frames()
		await press("come")
		r.advance(s, 2)
		await shot("throw")
		c.field._down(c.field.size * r.ORIGIN, 1)
		c.field._move(c.field.size * r.GOAL, 1)
		c.field._up(c.field.size * r.GOAL, 1, false)
		r.advance(s, 2)
		await frames()
		await press("praise")
		await shot("success")
		fits("success")
		check(r.phase == "result" and r.trophy, "record set")
		await press("swap")
		check(r.swapped and r.phase == "greet", "rematch")
		c.close()
		for key in ["mirror", "trail", "race", "seek", "rope"]:
			c.open()
			await archived("games")
			await press(key)
			await press("bruno")
			await press("start")
			if key == "mirror":
				await shot("watch")
				for i in r.sequence.size(): r.advance(s, 2)
			await shot(key)
			fits(key)
			if key == "mirror":
				c._back()
				await press("turn")
				await press("start")
				fits("lead")
				await press("bow")
				r.advance(s, 2.0)
				check(r.motion == "copy_bow", "guest copies trick")
				r.advance(s, 2.0)
				await frames()
				check(not c.buttons.has("bow") and c.buttons.has("lie"), "second trick must differ")
			c.close()
		for key in ["post", "gardener", "luna", "bruno", "figa", "cat", "bird", "butterfly"]:
			s.visitors.begin_visit()
			check(s.visitors.start(s, key), "guest arrives " + key)
			s.visitors.arrived(s)
			app._show_visitor_interactions()
			await shot("visit-" + key)
			var found := app.visitor_dialog.find_children("*", "Button", true, false)
			for button in found:
				if button.text == "Spotkanie i zabawy": button.pressed.emit()
			await frames()
			check(c.visible and c.who == key, "correct visitor")
			await press("meet")
			await shot("meet-" + key)
			fits("meet-" + key)
			c.close()
		c.open()
		await press("figa")
		await archived("relay")
		await press("start")
		var before := s.pet.skills.duplicate(true)
		app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not c.visible and not r.active() and before == s.pet.skills, "interruption safe")
		app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		await preload("res://tests/helper_scene.gd").close(app)
		await frames()
	print("CLUB UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
