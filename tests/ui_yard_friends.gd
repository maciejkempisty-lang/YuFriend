extends SceneTree
const Activity := preload("res://scripts/systems/yard_adventure.gd")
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
	root.get_texture().get_image().save_png("/tmp/yuf-adventure-%s-%d.png" % [label, width])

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
	for w in [320, 390, 430]:
		width = w
		root.size = Vector2i(w, 640 if w == 320 else 844)
		root.content_scale_size = root.size
		app = load("res://scenes/Main.tscn").instantiate()
		app.session.friends_enabled = true
		app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-adventure-%s/pet.json" % Time.get_ticks_usec()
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
		s.pet.pet_name = "Gloria"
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
		await press("mika")
		await shot("mika")
		fits("friend")
		await press("episode_arrival")
		r.advance(s,1.8)
		await press("hold")
		r.advance(s,1)
		await frames()
		await press("a")
		check(r.pair.story_id=="arrival" and r.pair.branch==0,"episode choice")
		c.close()
		for key in r.Dev.PLAY:
			c.open()
			await archived("adventures")
			await press(key)
			await press("team_4")
			await press("casual")
			await press("start")
			check(r.phase=="group" and r.casual,"round for "+key)
			fits(key)
			await shot(key)
			var a: Activity = r.trio
			a.surprise = ""
			for i in 42:
				if r.phase!="group": break
				if a.effect>0 or a.training=="try" or not a.ready():
					r.advance(s,1.16)
				elif a.training=="show": await press(a.action)
				elif a.training=="judge": await press("yes" if a.mimic==a.action else "again")
				elif a.action=="trace": swipe(c.field,a.track[a.index],a.track[a.index+1])
				elif a.action=="identify": await press(str(a.clue_color))
				elif a.action=="place": swipe(c.field,a.source(),a.goal_pos())
				elif a.action=="inside": await press("inside")
				elif a.action=="sneak": await press("tip")
				else: swipe(c.field,Vector2(0.55,0.86),a.LINE[a.target])
				await frames()
			check(r.phase=="praise","ended "+key)
			await press("praise")
			check(r.saved and r.phase=="result","saved "+key)
			fits("result "+key)
			c.close()
		c.open()
		await archived("neighbors")
		await press("team_5")
		fits("neighbors")
		await press("help")
		await shot("luna")
		c.close()
		c.open()
		await archived("party")
		await press("four_1")
		await press("rope")
		await shot("party")
		check(c.field.cat.visible and c.field.cat.kind=="mika","fourth dog visible")
		r.advance(s,2.4)
		await frames()
		await press("finish")
		await press("praise")
		await press("photo")
		await frames()
		check(c.shot_taken and s.pet.photos[0].caption.contains("Mika"),"four dog photo")
		c.close()
		c.open()
		await archived("tracks")
		await press("slot_1")
		await press("tool_ring")
		swipe(c.field,c.design.center(2),c.design.center(2))
		check(c.design.items.size()==1,"touch grid")
		await press("random_track")
		await press("save_track")
		check(r.Dev.data(s.pet).courses.has("1"),"save layout")
		await shot("editor")
		fits("editor")
		await press("test_track")
		await shot("solo")
		check(c.field.guest.kind.is_empty(),"solo")
		c._back()
		await frames()
		await press("invite_track")
		await press("relay_luna")
		check(not c.field.buddy.visible and c.field.guest.kind=="luna","relay")
		r.advance(s,1.1)
		r.choose(r.trio.action)
		r.advance(s,1)
		check(r.trio.index==1,"first obstacle")
		await shot("relay")
		c.close()
		await preload("res://tests/helper_scene.gd").close(app)
		await frames()
	print("ADVENTURE UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func swipe(field: Control,start: Vector2,end: Vector2) -> void:
	field._down(start*field.size,1)
	field._move(start.lerp(end,0.5)*field.size,1)
	field._up(end*field.size,1,false)
