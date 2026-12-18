extends SceneTree
var app: GameUI
var passed := 0
var failed := 0
var width := 390

func _initialize() -> void:
	create_timer(95).timeout.connect(func(): quit(1))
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
	root.get_texture().get_image().save_png("/tmp/yuf-park-%s-%d.png" % [label, width])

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
		app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-park-%s/pet.json" % Time.get_ticks_usec()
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

		app._select_tab("care")
		app._show_profile()
		await shot("profile")
		check(app.profile_social.text.contains("Pewność siebie"),"personality profile")
		app.profile_dialog.hide()
		app._toggle_yard(false)
		await frames()
		c.open()
		await shot("hub")
		if not c.visible:
			check(false,"club closed, foreground=%s yard=%s suspended=%s status=%s" % [app.app_foreground,s.in_yard,s.suspended,s.activity])
			quit(1)
			return
		fits("hub")
		await press("stories")
		await shot("stories")
		fits("stories")
		await press("story_figa")
		await shot("chapter")
		await press("start")
		await press("bow")
		r.advance(s,1.0)
		await shot("trail")
		fits("trail")
		await press(str(r.pair.target))
		r.advance(s,1.0)
		await frames()
		await press("praise")
		fits("saved")
		await press("photo")
		await frames()
		check(s.pet.photos.size()==1 and not app.taking_photo,"photo attached to main")
		if not s.pet.photos.is_empty():
			var image := Image.load_from_file(KeepsakeSystem.photo_path(s.storage.path, s.pet.photos[0].id))
			check(image.get_width()>=265 and image.get_height()>120 and image.get_height()<image.get_width(),"yard cropped")
		await press("next")
		check(c.page=="chapter" and c.subtitle.text.contains("2/3"),"next chapter")
		c.close()
		c.open()
		await press("figa")
		await shot("figa")
		await press("bond")
		await shot("bond")
		fits("friendship")
		var note := c.grid.get_child(0) as Label
		check(note != null and note.size.x > 220 and note.get_line_count()<6, "readable shared memory")
		c.close()
		c.open()
		await archived("yard")
		await press("free_luna")
		r.advance(s,3.8)
		await shot("rest")
		fits("quiet")
		for action in ["ball","pet","sit","paw"]:
			await press(action)
			check(r.pair.action==action,"joining free play")
		await press("finish")
		await press("praise")
		check(r.saved and not r.trophy,"free session")
		c.close()
		for game in r.Growth.EXTRAS:
			c.open()
			await archived("games")
			if game=="baton": await shot("games")
			await press(game)
			await press("bruno")
			if game=="dance": await press("casual")
			await press("start")
			check(r.phase=="adventure" and r.game==game, "start "+game)
			var a:=r.pair
			r.advance(s,0.42)
			await shot(game)
			fits(game)
			if game=="dance":
				check(c.dancing==app.music.enabled,"sound respects settings")
			var seen := []
			for i in 15:
				if r.phase!="adventure": break
				var act:=a.action
				if act not in seen:
					await shot("step-"+act)
					fits(act)
					seen.append(act)
				if act=="throw":
					c.field._down(c.field.size*a.throw_from,1)
					c.field._move(c.field.size*a.goal(),1)
					c.field._up(c.field.size*a.goal(),1,false)
				elif act=="dig":
					for k in 3: await press(act)
				elif act in ["track","parcel","door","route"]:
					await press(str(a.target))
				else: await press(act)
				r.advance(s,1.1)
				await frames()
			check(r.phase=="praise","solved "+game)
			await press("praise")
			check(r.saved, "saved "+game)
			check(r.trophy==(game!="dance"),"casual mode vs score")
			await shot("result-"+game)
			fits("result-"+game)
			if width == 320 and c.buttons.has("suggest"):
				check(c.buttons.suggest.size.x >= 126, "room for game title "+game)
			c.close()
			check(not c.dancing,"stop melody")
		app._select_tab("journal")
		await frames()
		check(app.visitor_album_status.text.contains("Album przyjaźni"),"shared memories")
		app._select_tab("care")
		await frames()
		if s.pet.social.has("activities"): s.pet.social.activities.quiet_until = 0.0
		s.pet.social.last_offer_at = 0.0
		s.pet.fatigue = 0.0
		s.initiatives_enabled = true
		for k in s.pet.needs: s.pet.needs[k] = 95.0
		s._cancel_motion()
		s.activity = "idle"
		s.activity_left = 0
		app._update_attention()
		var fav := r.N.favorite(s.pet)
		check(s.offer_initiative("friend"),"offer invitation to a known friend")
		await shot("invitation")
		check(app.companion_data.action == "invite:friend", "invitation action visible")
		app._companion_act()
		var portal := app.yard_transition
		check(portal.pending_activity == "visit_" + fav, "door leads to invited guest")
		for i in 5:
			app.room.moving = false
			portal._process(0.5)
			await frames()
		check(c.visible and c.who == fav, "friend shown on arrival")
		await preload("res://tests/helper_scene.gd").close(app)
		await frames()
	print("DUO PARK UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
