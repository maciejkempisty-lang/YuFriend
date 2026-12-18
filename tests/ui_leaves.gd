extends SceneTree
# Test the leaves through the real menu, transformed board and captured touch.
var app: GameUI
var passed := 0
var failed := 0
var folder := OS.get_environment("YUFRIEND_LEAF_SHOTS")

func _initialize() -> void:
	create_timer(85).timeout.connect(func(): quit(1))
	call_deferred("_run")

func frames() -> void:
	for i in 5: await process_frame

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("%d: %s" % [root.size.x,label])

func shot(label: String) -> void:
	if folder.is_empty(): return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join("%s-%d.png" % [label,root.size.x]))

func finger(view: Viewport, at: Vector2, down: bool, id:=0, cancel:=false) -> void:
	var event:=InputEventScreenTouch.new()
	event.position=at
	event.index=id
	event.pressed=down
	event.canceled=cancel
	view.push_input(event,true)

func tap(btn: Button) -> void:
	var rect := btn.get_global_rect()
	check(btn.is_visible_in_tree() and not btn.disabled and rect.size.y>=44 and btn.get_viewport().get_visible_rect().encloses(rect),"button "+btn.name)
	for press in [true,false]: finger(btn.get_viewport(),rect.get_center(),press)
	await frames()

func drag(at: Vector2, id := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = at
	root.push_input(event,true)

func _run() -> void:
	var data := preload("res://tests/helper_paths.gd").data_root().path_join("leaves-%d" % Time.get_ticks_usec())
	for device in [Vector2i(320,640),Vector2i(390,844),Vector2i(430,932)]:
		root.size=device
		root.content_scale_size=device
		app=load("res://scenes/Main.tscn").instantiate()
		app.save_path_override=data.path_join("%d/pet.json" % device.x)
		app.session.local_clock=func():return 100*86400.0+12*3600
		app.safe_area_override=Rect2(0,40,device.x,device.y-74)
		root.add_child(app)
		var s:=app.session
		s.set_process(false)
		s.initiatives_enabled=false
		s.weather.override_kind="sun"
		s.pet.pet_name="Gloria"
		s.pet.resting=false
		for k in s.pet.needs: s.pet.needs[k]=96.0
		s.flush()
		app._fit_room()
		app._refresh()
		await frames()
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			for i in 90:
				if app.app_foreground and root.has_focus(): break
				await RenderingServer.frame_post_draw
		var picker := app.play_menu
		await tap(app.care_buttons.play)
		check(picker.suggestions == ActivityAccess.HOME_GAMES and "leaves" not in picker.suggestions, "five indoor games")
		for kind in ["cups2","tug"]:
			await tap(picker.home_buttons[kind])
			check(app.play_dialog.visible and s.play.kind==kind,"home game "+kind)
			await tap(app.play_dialog.get_ok_button())
			await tap(app.care_buttons.play)
		await tap(picker.get_ok_button())
		app._toggle_yard(false)
		app.room.overview=false
		app._fit_room()
		app._refresh()
		await frames()
		await tap(app.care_buttons.play)
		check(picker.suggestions==["frisbee","agility","seek","leaves"], "yard menu")
		for btn in picker.buttons.values():
			check(picker.scroll.get_global_rect().encloses(btn.get_global_rect()),"fully visible without scrolling "+btn.name)
		await shot("menu")
		await tap(picker.buttons.leaves)
		var panel := app.leaf_panel
		var field := panel.field
		var game := field.game
		check(panel.visible and field.visible and s.play.kind=="leaves" and app._dialog_open(), "opens solo board")
		if not panel.visible:
			quit(1)
			return
		check(app.safe_rect.encloses(panel.card.get_global_rect()),"inside safe area")
		var transform := field.get_global_transform()
		var layout := game.layout_seed
		var first := transform*game.items[0].pos
		var toys: Dictionary = s.pet.social.games.duplicate()
		var skills := s.pet.skills.duplicate(true)
		await shot("start")
		await tap(panel.help)
		check(panel.instructions.visible and not field.visible,"rules open")
		check(panel.card.get_global_rect().encloses(panel.instructions.get_global_rect()) and panel.instructions.get_visible_line_count() >= panel.instructions.get_line_count(),"rules fit")
		await shot("help")
		await tap(panel.help)
		for press in [true,false]: finger(root,first,press)
		check(game.phase=="ready" and game.retry and game.earned.is_empty(),"tap still has first jump")
		finger(root,first,true,4)
		drag(transform*game.items[1].pos,4)
		finger(root,first,false,4,true)
		check(game.phase=="ready" and game.score==0 and not s.play.held,"cancel")
		for turn in 3:
			check(game.stage==turn and game.phase=="ready","start jump %d"%turn)
			await shot("round%d"%turn)
			finger(root,transform*game.items[0].pos,true)
			finger(root,first,true,3)
			finger(root,first,false,3)
			check(game.phase=="drag" and field.finger==0,"ignore other fingers")
			for i in range(1,game.ROUTES[turn].size()):
				drag(transform*game.items[i].pos)
			await frames()
			check(game.score>=game.goal() and panel.meter.value < game.REACH,"earned star")
			if turn == 0: await shot("drag")
			var up: Vector2 = transform*game.pile
			if turn == 0: up = transform*Vector2(game.pile.x,555)
			finger(root,up,false)
			check(game.phase=="rush" and not s.play.held and field.finger==-1,"release even off board")
			s._process(game.launch+0.26)
			await frames()
			check(field.jump>0.95 and field.clip=="run","airborne")
			if turn == 0: await shot("air")
			s._process(0.52)
			await frames()
			if turn == 0: await shot("burst")
			s._process(0.30)
			await frames()
			check(field.clip=="roll","roll in the leaves")
			s._process(1.0)
			s._process(0.36)
			await frames()
			check(game.phase=="done" and panel.again.visible,"jump completed")
			check(s.play.settled==(turn==2),"reward after final jump")
			await shot("done%d"%turn)
			var before := s.pet.to_dict()
			for press in [true,false]: finger(root,transform*(game.pile-Vector2(0,79)),press)
			await frames()
			check(field.extra>=0 and s.pet.to_dict()==before,"head leaf is cosmetic")
			if turn<2: await tap(panel.again)
		var points := game.points
		check(s.play.success and s.play.stars==3 and points>=21,"all three stars")
		check(s.pet.social.games==toys and s.pet.skills==skills,"legacy toy counters and training intact")
		check(SkillRecords.read(s.storage.path,"leaves").score==points,"record on disk")
		var saved := s.storage.load_pet()
		check(saved.writable and saved.status=="loaded" and saved.pet.pet_name=="Gloria","save reload")
		await tap(panel.again)
		check(game.layout_seed==layout and transform*game.items[0].pos==first and game.stage==0 and game.points==0,"replay same layout")
		for turn in 3:
			finger(root,transform*game.items[0].pos,true)
			finger(root,transform*game.items[1].pos,false)
			s._process(3.1)
			await frames()
			check(game.phase=="done" and not game.earned.back(),"two leaves also valid")
			if turn<2: await tap(panel.again)
		check(game.points<points and SkillRecords.read(s.storage.path,"leaves").score==points,"record retained")
		await tap(panel.fresh)
		check(game.layout_seed!=layout and game.stage==0 and game.phase=="ready","fresh layout")
		await tap(panel.exit_button)
		check(not panel.visible and not s.busy() and s.play.kind.is_empty(),"exit")
		await tap(app.care_buttons.play)
		check(picker.buttons.leaves.accessibility_name.contains("%d pkt"%points),"record in menu")
		await tap(picker.get_ok_button())
		await preload("res://tests/helper_scene.gd").close(app)
	print("LEAVES UI: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
