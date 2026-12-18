extends SceneTree
# Drive the actual Controls with touch events and an isolated progress file.
const Trip := preload("res://scripts/systems/yard_adventure.gd")
var app: GameUI
var s: GameSession
var passed := 0
var failed := 0
var root_dir := preload("res://tests/helper_paths.gd").data_root().path_join("yard-five-%d" % Time.get_ticks_usec())

func _initialize() -> void:
	create_timer(95).timeout.connect(func(): quit(1))
	call_deferred("_run")

func frames() -> void:
	for i in 4: await process_frame

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("%d · %s" % [root.size.x,label])

func shot(label: String) -> void:
	var folder := OS.get_environment("YUFRIEND_YARD_SHOTS")
	if folder.is_empty(): return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join("%s-%d.png" % [label,root.size.x]))

func finger(view: Viewport, pt: Vector2, down: bool, id := 0, cancel := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.pressed = down
	event.canceled = cancel
	event.position = pt
	view.push_input(event,true)

func drag(view: Viewport, pt: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = pt
	view.push_input(event,true)

func tap(button: Button) -> void:
	var view := button.get_viewport()
	var rect := button.get_global_rect()
	check(button.is_visible_in_tree() and not button.disabled and rect.size.y>=44 and view.get_visible_rect().encloses(rect),"reachable button "+button.accessibility_name)
	finger(view,rect.get_center(),true)
	finger(view,rect.get_center(),false)
	await frames()

func menu(key: String) -> bool:
	await tap(app.care_buttons.play)
	var p := app.play_menu
	check(p.visible and p.suggestions==ActivityAccess.YARD_GAMES,"exactly five games")
	if not p.visible: return false
	for button in p.buttons.values():
		check(p.scroll.get_global_rect().encloses(button.get_global_rect()),"fully visible game "+button.name)
	check(p.scroll.get_global_rect().encloses(p.friends.get_global_rect()),"directory fits on screen")
	if key=="frisbee": await shot("menu")
	await tap(p.buttons[key])
	return true

func press(key: String) -> void:
	var c := app.club
	check(c.buttons.has(key),"choice "+key+" on "+c.page)
	if not c.buttons.has(key): return
	var button: Button = c.buttons[key]
	if button.get_parent()==c.grid:
		c.scroll.ensure_control_visible(button)
		await frames()
	await tap(button)

func _run() -> void:
	for device in [Vector2i(320,640),Vector2i(390,844),Vector2i(430,932)]:
		root.size = device
		root.content_scale_size = device
		app = load("res://scenes/Main.tscn").instantiate()
		app.session.friends_enabled = true
		app.save_path_override = root_dir.path_join("%d/pet.json" % device.x)
		app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600
		app.room.ambient_life.life.autoplay = false
		app.safe_area_override = Rect2(0,40,device.x,device.y-74)
		root.add_child(app)
		s = app.session
		s.set_process(false)
		s.initiatives_enabled = false
		s.visitors.wait_left = INF
		s.weather.override_kind = "sun"
		s.pet.pet_name = "Gloria"
		s.pet.resting = false
		s.pet.skills.sit.mastery = 100.0
		for field in s.pet.needs: s.pet.needs[field] = 95.0
		s.flush()
		s.player_activity()
		app.music.stop()
		app.effects.stop_all()
		app._fit_room()
		app._refresh()
		await frames()
		await companion()
		app._toggle_yard(false)
		app.room.overview = false
		app.room.focus_pet()
		app._refresh()
		await frames()
		await shot("garden")
		await disc()
		await course()
		for key in ActivityAccess.SOCIAL_GAMES:
			await group(key)
		var loaded := s.storage.load_pet()
		check(loaded.writable and loaded.status=="loaded" and loaded.pet.pet_name=="Gloria","primary save loads")
		check(loaded.pet.social.has("bobik") and loaded.pet.skills==s.pet.skills,"Bobik remembers, skills intact")
		check(SkillRecords.read(s.storage.path,"frisbee").score==8 and SkillRecords.read(s.storage.path,"agility_87").stars==3,"two solo records persist")
		for key in ActivityAccess.SOCIAL_GAMES:
			check(app.club.N.record(loaded.pet,key).plays==1,"one result "+key)
		await preload("res://tests/helper_scene.gd").close(app)
	print("YARD FIVE UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func companion() -> void:
	var room := app.room
	var b := room.bobik
	var before := s.pet.to_dict()
	app.set_process(false)
	room.set_process(false)
	room.animator.set_process(false)
	for i in 83:
		room.animator._process(0.05)
		b.update(room,s,0.05,true)
		room._process(0.05)
		if i==46: await shot("nose")
	await shot("bobik")
	check(b.visible and b.waiting and b.sprite.hframes==36,"Bobik pushed the ball")
	var rect := b.touch_rect(room)
	check(room.render_rect.encloses(rect),"Bobik fits during the exchange")
	check(rect.size.x>=44 and rect.size.y>=44 and room.action_at(room.ball_center())=="play","ball priority and target size")
	var ball := room.ball_target
	check(b.gentle_return(room,ball+Vector2(70,0)),"gentle return")
	for i in 40:
		b.update(room,s,0.05,true)
		room._process(0.05)
	check(room.ball_target==ball and s.pet.social.get("bobik",{}).get("wait",false),"learns to wait")
	check(before.needs==s.pet.needs and before.bond==s.pet.bond and before.skills==s.pet.skills and before.social.games==s.pet.social.games,"no extra care, bonus or game")
	b.music(1.0)
	b.update(room,s,0.1,true)
	check(b.sprite.frame==2,"listens to the guitar")
	b.update(room,s,0.05,false)
	check(not b.visible and not b.can_interact,"interrupted")
	app.set_process(true)
	room.set_process(true)
	room.animator.set_process(true)
	await frames()

func disc() -> void:
	if not await menu("frisbee"): return
	var g := s.play
	var view := app.play_dialog
	var rect := app.play_view.get_global_rect()
	var start := rect.position+rect.size*Vector2(0.18,0.40)
	var end := rect.position+rect.size*Vector2(0.67,0.25)
	finger(view,start,true)
	finger(view,end,true,1)
	finger(view,end,false,1)
	finger(view,start,false,0,true)
	check(not g.held and g.phase=="aim","second finger and cancel")
	for i in 5:
		finger(view,start,true)
		drag(view,end)
		if i==0: await shot("arc")
		check(g.throw_preview,"trajectory preview")
		finger(view,end,false)
		check(g.phase=="flight","disc flies")
		s._process(g.jump_target() if i>0 else 0.06)
		app._refresh()
		await frames()
		await tap(app.play_cue)
		s._process(3.0)
		app._refresh()
		await frames()
		if g.phase=="land": s._process(1.0)
		app._refresh()
		await frames()
	check(g.settled and g.score==8,"four catches, one miss")
	await shot("frisbee")
	var wind: float = g.last_miss.get("wind",-100)
	await tap(app.play_option)
	check(g.drill and g.phase=="practice" and g.wind==wind,"repeat missed wind")
	app.play_dialog.hide()
	s._process(2)
	app._refresh()
	await frames()

func course() -> void:
	if not await menu("agility"): return
	var meter := app.course_meter
	var t := s.timed_course
	var room := app.room
	check(meter.hud.visible and not room.overview_button.visible and not app.yard_button.visible, "race owns the playfield")
	await shot("ready-course")
	room.set_process(false)
	room.animator.set_process(false)
	for segment in 4:
		for i in 800:
			if not t.active() or (t.can_cue() and t.segment==segment): break
			room.animator._process(0.04)
			room._process(0.04)
			s._process(0.04)
		app._refresh()
		await frames()
		if not t.active(): break
		check(segment<3 and t.can_cue() and meter.visible,"visible course meter")
		var r := meter.get_global_rect()
		s._process(t.contact()-t.phase_time-0.42)
		var start := r.position+r.size*meter.GATES[0] if segment==0 else r.get_center()
		finger(root,start,true)
		if segment==0:
			drag(root,r.position+r.size*meter.GATES[1])
			drag(root,r.position+r.size*meter.GATES[2])
			await shot("slalom")
		s._process(0.42)
		await frames()
		check(t.in_target() and app.course_action.text.contains("Teraz"), "timing signal matches window")
		if segment == 0: await shot("go-course")
		finger(root,r.position+r.size*Vector2(0.85,0.5),false)
		check(t.judged and not t.missed,"gesture "+str(segment))
	await frames()
	check(t.settled and t.stars==3 and t.grades == [2,2,2],"real course complete")
	check(not meter.hud.visible and not room.timed_run and room.overview_button.visible and room.ball_art.visible, "restore yard after course")
	await shot("agility")
	for child in app.get_children():
		if child is AcceptDialog and child.title=="Tor na czas":
			var best := FileAccess.get_sha256(s.storage.path + ".games.cfg")
			var games: Dictionary = s.pet.social.games.duplicate()
			for btn in child.find_children("*","Button",true,false):
				if btn.text.begins_with("Poćwicz"):
					await tap(btn)
					break
			check(t.practice >= 0 and t.active(), "repeat hardest obstacle")
			await _until_course_cue()
			var point := meter.get_global_rect().get_center()
			finger(root, point, true)
			finger(root, point, true, 1)
			finger(root, point, false, 1)
			finger(root, point, false, 0, true)
			check(t.inputs == 0 and t.can_cue(), "cancel and second finger")
			s._process(t.contact()-t.phase_time)
			finger(root, point, true)
			finger(root, point, false)
			s._process(0.45)
			await frames()
			check(not t.active() and t.grades == [2], "single tap also works on slalom")
			check(best == FileAccess.get_sha256(s.storage.path + ".games.cfg") and games == s.pet.social.games, "practice without reward or changed record")
	for child in app.get_children():
		if child is AcceptDialog and child.title=="Tor na czas":
			for btn in child.find_children("*","Button",true,false):
				if btn.text=="Dłuższy slalom":
					await tap(btn)
					break
			check(t.longer and t.active(), "long challenge from results")
			await _until_course_cue()
			s._process(t.contact()-t.phase_time)
			var on_field := room.get_global_transform() * room.pet_position()
			finger(root, on_field, true)
			finger(root, on_field, false)
			check(t.inputs==1 and not t.missed,"single tap directly in yard")
			await tap(app.course_stop)
			check(not t.active() and room.overview_button.visible and not room.timed_run, "exit long course")
	room.set_process(true)
	room.animator.set_process(true)
	await frames()

func _until_course_cue() -> void:
	for i in 800:
		if not s.timed_course.active() or s.timed_course.can_cue(): break
		app.room.animator._process(0.04)
		app.room._process(0.04)
		s._process(0.04)
	app._refresh()
	await frames()

func group(key: String) -> void:
	if not await menu(key): return
	var c := app.club
	var r := s.club
	check(c.visible and c.page==("partner" if key=="seek" else "team"),"direct partner page "+key)
	await press("mika" if key=="seek" else "team_3")
	await press("start")
	await shot(key+"-start")
	var rect := c.field.get_global_rect()
	for i in 32:
		if r.phase in ["praise","","result"]: break
		if r.phase=="movie": r.advance(s,1.3)
		elif r.phase in ["search","cover"]:
			var point := rect.position+rect.size*Vector2(((r.clue if r.phase=="search" else 1)+0.5)/3,0.79)
			finger(root,point,true)
			finger(root,point,false)
		elif r.phase=="group":
			var a: Trip = r.trio
			if a.effect>0: r.advance(s,1.0)
			elif a.action=="trace":
				finger(root,rect.position+a.track[a.index]*rect.size,true)
				drag(root,rect.position+a.track[a.index+1]*rect.size)
				finger(root,rect.position+a.track[a.index+1]*rect.size,false)
			elif a.action=="identify": await press(str(a.clue_color))
			elif a.action=="balloon":
				r.advance(s,1.4)
				if i==0: await shot("balloon-pass")
				await press(str(a.target))
		await frames()
	check(r.phase=="praise","completed "+key)
	if r.phase=="praise":
		await press("praise")
		check(r.saved and r.phase=="result","saved "+key)
		await shot(key)
		var previous := [c.who,c.second]
		if "--change-team" in OS.get_cmdline_user_args():
			var relation := s.pet.social.duplicate(true)
			await press("change")
			check(c.visible and c.page==("partner" if key=="seek" else "team") and c.invited.is_empty(),"change team menu")
			await press("bruno" if key=="seek" else "team_0")
			check(c.page=="ready" and [c.who,c.second]!=previous,"other team ready")
			check(s.pet.social==relation,"changing selection preserves friends and records")
			await press("casual")
			await press("start")
			check(r.active() and r.casual and [c.who,c.second]!=previous,"new team playing without points")
		else:
			await press("again")
			check(r.active() and [c.who,c.second]==previous,"same team")
	c.close()
	await frames()
