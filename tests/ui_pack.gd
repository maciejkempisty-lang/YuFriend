extends SceneTree
var app: GameUI
var passed := 0
var failed := 0
var width := 390

func _initialize() -> void:
	create_timer(110).timeout.connect(func(): quit(1))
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
	root.get_texture().get_image().save_png("/tmp/yuf-pack-%s-%d.png" % [label, width])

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
		app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-pack-%s/pet.json" % Time.get_ticks_usec()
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
		s.pet.life.mood = "playful"
		for k in s.pet.skills: s.pet.skills[k].mastery = 100
		s.flush()
		app.safe_area_override = Rect2(0, 40, width, root.size.y - 74)
		app._fit_room()
		app._select_tab("care")
		app._toggle_yard(false)
		await frames()
		# macOS may still be activating the test window after a resize.
		for i in 12:
			if app.app_foreground and root.has_focus(): break
			await create_timer(0.1).timeout
		await frames()
		c.open()
		await press("stories")
		await shot("stories")
		await press("outing_figa")
		await press("bow")
		r.advance(s,1)
		await shot("fork")
		fits("fork")
		await press("b")
		r.advance(s,1.8)
		await frames()
		for key in ["hold","jump","pass"]:
			await press(key)
			r.advance(s,1)
			await frames()
		await press("praise")
		check(r.saved and r.Friends.path(s.pet,"figa")==1,"remember branch")
		fits("ending")
		c.close()
		c.open()
		await press("gardener")
		await press("garden")
		await press("seed_1")
		await press("water")
		r.advance(s,1)
		await frames()
		await press("praise")
		check(r.Friends.garden(s.pet).seed==1,"selected seed")
		c.close()
		for game in r.Trio.INTRO:
			s.pet.fatigue = 0.0
			s.pet.needs.energy = 90.0
			s.pet.social.last_reward_at = 0.0
			c.open()
			await archived("trios")
			if game=="triangle":
				await shot("trios")
				fits("trios")
				check(c.field.buddy.visible and c.field.cat.visible,"active playground")
			await press(game)
			await press("team_0")
			if game!="pack":
				if game=="course":
					c.tempo.pressed.emit()
					await frames()
				if game=="picnic": await press("casual")
				await press("start")
			var a := r.trio
			check(r.phase=="group" and c.field.buddy.visible and c.field.guest.visible,"two real guests "+game)
			if r.phase!="group":
				quit(1)
				return
			check(c.field.buddy.kind=="bruno" and c.field.guest.kind=="figa","selected team "+game)
			await shot(game)
			fits(game)
			if game=="pack":
				r.advance(s,2.7)
				await frames()
				check(a.action=="tag","dogs play together")
				r.advance(s,5.5)
				await shot("observe")
				check(c.buttons.ball.text=="Dołącz" and a.action=="observe","join friends")
				await press("ball")
				check(a.action=="ball","three dogs pass")
				for k in a.COMMANDS:
					await press(k)
					check(a.action==k,"command "+k)
				var buddy := c.field.buddy.position
				c.field._down(buddy,4)
				c.field._up(buddy,4,false)
				await frames()
				check(a.action=="pet" and a.actor==2,"pet Bruno")
				await press("finish")
			else:
				for i in 120:
					if r.phase!="group": break
					if a.show>=0 or a.effect>0:
						r.advance(s,1.1)
						await frames()
						continue
					if not a.ready():
						r.advance(s,a.tempo*1.6)
						await frames()
					fits(game+" "+a.action)
					match a.action:
						"pass":
							var start := a.ball_origin()*c.field.size
							var end: Vector2 = a.VERTICES[a.target]*c.field.size
							c.field._down(start,3)
							c.field._move(end,3)
							c.field._up(end,3,false)
						"track","place": await press(str(a.stamps.find(a.target)))
						"balance","basket": await press(str(a.target))
						"song": await press(str(a.rhythm[a.echo]))
						"spread":
							await shot("spread")
							c.field._down(a.START*c.field.size,3)
							c.field._move(a.END*c.field.size,3)
							c.field._up(a.END*c.field.size,3,false)
						_: await press(a.action)
					r.advance(s,1.1)
					await frames()
			check(r.phase=="praise","ready for praise "+game)
			await press("praise")
			check(r.saved and r.mistakes==0,"saved "+game)
			fits(game+" result")
			if game=="picnic" or game=="pack":
				await shot("end-"+game)
				await press("photo")
				await frames()
				check(c.shot_taken and s.pet.photos[0].caption.contains("Figa i Bruno"),"group photo with caption")
				check(s.pet.photos[0].caption.contains(a.keepsake),"caption based on event")
			c.close()
			check(not c.dancing and not c.field.buddy.visible,"closed")
		c.open()
		await archived("trios")
		await press("band")
		await press("team_2")
		await press("start")
		check(c.field.guest.kind=="bruno" and c.field.buddy.kind=="luna","other team")
		c.back.pressed.emit()
		await frames()
		check(c.page=="ready" and not r.active() and not c.dancing,"cancel")
		c.close()
		await preload("res://tests/helper_scene.gd").close(app)
		await frames()
	print("PACK UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
