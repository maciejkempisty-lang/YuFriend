extends SceneTree
# Drive the actual yard picker, hidden object board and replays with touch.
var app: GameUI
var passed := 0
var failed := 0
var folder := OS.get_environment("YUFRIEND_SEEK_SHOTS")

func _initialize() -> void:
	create_timer(48).timeout.connect(func(): quit(1))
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

func choose(index: int) -> void:
	var field:=app.bobik_panel.garden
	var pos:=field.get_global_transform()*field.area(index).get_center()
	for press in [true,false]: finger(root,pos,press)
	await frames()

func check_pair_scale() -> void:
	var field := app.bobik_panel.garden
	# Compare the same poses throughout. Frame 13 paints 21 rows including
	# ears, and tail_wag_stand paints 181–182 units after alpha cutoff.
	var ratio := (21.0*field.rabbit_pixel_size()) / (182.0*field.pup.scale.y)
	check(ratio>=0.35 and ratio<=0.40, "miniature Bobik during "+field.game.phase)

func _run() -> void:
	var data := preload("res://tests/helper_paths.gd").data_root().path_join("seek-%d" % Time.get_ticks_usec())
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
		app._toggle_yard(false)
		app.room.overview=false
		app._fit_room()
		app._refresh()
		await frames()
		# On macOS an accelerated launch can draw before the window has focus.
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			for i in 90:
				if app.app_foreground and root.has_focus(): break
				await RenderingServer.frame_post_draw
		s.visitors.advance(s,600)
		check(not s.visitors.active() and not s.friends_enabled,"no scheduled visitors")
		check(not app.visitor_album_toggle.visible,"no directory in album")
		for task in ["club","visit_bird","detect","balloon"]:
			app.open_activity(task)
			check(not app.club.visible and not app.yard_transition.pending_activity,"no retired activity "+task)
		await tap(app.care_buttons.play)
		var picker:=app.play_menu
		check(picker.visible and picker.suggestions==["frisbee","agility","seek","leaves"] and not picker.friends.visible,"four yard games")
		check(picker.buttons.seek.accessibility_name.contains("Bobik"),"Bobik accessible name")
		for btn in picker.buttons.values():
			check(picker.scroll.get_global_rect().encloses(btn.get_global_rect()),"fully visible without scrolling "+btn.name)
		await shot("menu")
		await tap(picker.buttons.seek)
		var panel := app.bobik_panel
		var field := panel.garden
		var game := field.game
		check(panel.visible and field.visible and game.phase=="search" and not app.club.visible,"direct search")
		if not panel.visible:
			print("Entry: ",s.last_issue," ",s.last_message," focus ",app.app_foreground)
			quit(1)
			return
		panel.set_process(false)
		var old:=s.pet.to_dict()
		for level in [false,true]:
			check(game.hard==level,"difficulty")
			for stage in 3:
				if stage==1:
					check(game.phase=="watch","hops start")
					panel._process(0.52*game.interval())
					check_pair_scale()
					await shot("hops"+("-hard" if level else ""))
					var route:=game.route.duplicate()
					await choose(game.target())
					check(game.phase=="watch","cannot skip motion")
					panel._process(7)
					await frames()
					await tap(panel.buttons.review)
					check(game.phase=="watch" and game.route==route,"same path on replay")
					panel._process(7)
				panel._process(1.45 if stage==2 else 0.62)
				await frames()
				if not panel.visible:
					check(false,"board closed before choice, focus %s" % app.app_foreground)
					quit(1)
					return
				check(game.phase=="search" and game.stage==stage,"waiting for choice")
				if stage==0:
					check(is_equal_approx(field.rabbit_pixel_size(),1.07*field.scale_px),"ears remain easy to spot")
				check(app.safe_rect.encloses(panel.card.get_global_rect()),"safe panel")
				for i in 6:
					var r:=field.area(i)
					check(r.size.x>=44 and r.size.y>=44 and field.get_rect().size.x>=r.end.x,"large touch target")
					for j in i: check(not field.area(j).intersects(r),"separate spots")
				await shot(["ears","landed","tracks"][stage]+("-hard" if level else ""))
				var win:=game.target()
				var other:=(win+1)%6
				var a:=field.get_global_transform()*field.area(win).get_center()
				var b:=field.get_global_transform()*field.area(other).get_center()
				finger(root,a,true)
				finger(root,b,true,1)
				finger(root,b,false,1)
				finger(root,a,false,0,true)
				finger(root,b,true)
				finger(root,a,false)
				check(game.phase=="search" and game.checked.is_empty(),"cancel, drag and second pointer")
				if not level and stage==0:
					await choose(other)
					check(game.phase=="miss","miss")
					panel._process(1.2)
					await frames()
					await choose(other)
					check(game.checked==[other] and game.phase=="search","no repeat miss")
				if not level and stage==2:
					await tap(panel.buttons.sniff)
					panel._process(1.5)
					await frames()
					check(game.helped and panel.buttons.sniff.disabled and panel.hint.text.contains(game.SPOTS[game.layout[win]]),"Gloria's help")
					await shot("sniff")
				await choose(win)
				check(game.phase=="found","found")
				panel._process(0.58)
				check_pair_scale()
				if stage==0:
					await shot("found")
					panel._process(0.48)
					await shot("pair")
				panel._process(1.5)
				await frames()
			check(game.phase=="result" and game.score()==(3 if level else 1),"first tries")
			check_pair_scale()
			check(SkillRecords.read(s.storage.path,game.section()).score==game.score(),"record written")
			check(app.safe_rect.encloses(panel.card.get_global_rect()),"result fits")
			await shot("celebrate")
			panel._process(1.15)
			await shot("result"+("-hard" if level else ""))
			await tap(panel.buttons.level)
			check(game.stage==0 and game.phase=="search","rematch")
		check(s.pet.to_dict()==old,"no changes to care or existing memories")
		await tap(panel.leave)
		check(not panel.visible and not s.bobik_play and s.attention_available,"clean exit")
		panel.set_process(true)
		if app.sniff_button.is_visible_in_tree(): await tap(app.sniff_button)
		else: app._show_yard_games()
		await frames()
		check(panel.visible and field.visible,"yard shortcut")
		app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not panel.visible and not s.bobik_play,"interruption closes")
		app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		panel.open()
		await frames()
		check(app.safe_rect.encloses(panel.card.get_global_rect()),"Bobik yard choices fit")
		await tap(panel.buttons.seek)
		check(field.is_visible_in_tree() and game.phase=="search","choice from Bobik")
		panel.close()
		app._toggle_yard(false)
		app._select_tab("training")
		app.club.open(true)
		await frames()
		var club:=app.club
		club.buttons.advanced.pressed.emit()
		await frames()
		club.buttons.learn_sit.pressed.emit()
		await frames()
		check(club.visible and club.run.phase=="lesson" and club.hint.text==club.run.lesson.SOLO.sit,"academy independent instructions")
		check(not club.field.guest.visible and not club.field.buddy.visible and not club.field.cat.visible,"solo academy hides neighbours")
		club.close()
		await preload("res://tests/helper_scene.gd").close(app)
	print("BOBIK SEEK UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
