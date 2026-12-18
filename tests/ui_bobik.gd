extends SceneTree
# Drive the actual Controls with touch events and an isolated progress file.
const Memory := preload("res://scripts/systems/bobik_memory.gd")
const BobikPanel := preload("res://scripts/ui/bobik_panel.gd")
var panel: BobikPanel
var app: GameUI
var s: GameSession
var passed := 0
var failed := 0
var root_dir := preload("res://tests/helper_paths.gd").data_root().path_join("bobik-%d" % Time.get_ticks_usec())

func _initialize() -> void:
	root.focus_exited.connect(_focus_exited)
	create_timer(95).timeout.connect(func(): quit(1))
	call_deferred("_run")

func _focus_exited() -> void:
	if is_instance_valid(panel) and panel.visible:
		print("Game interrupted by window focus loss: ",panel.run.game," ",panel.run.phase)

func frames() -> void:
	for i in 4: await process_frame

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("%d · %s" % [root.size.x,label])

func shot(label: String) -> void:
	var folder := OS.get_environment("YUFRIEND_BOBIK_SHOTS")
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

func _run() -> void:
	for device in [Vector2i(320,640),Vector2i(390,844),Vector2i(430,932)]:
		root.size = device
		root.content_scale_size = device
		app = load("res://scenes/Main.tscn").instantiate()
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
		# A fixed-FPS run can advance several frames before macOS has drawn
		# its first window. Scene photographs must start with a live viewport.
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			for i in 60:
				if app.app_foreground and root.has_focus(): break
				await RenderingServer.frame_post_draw
		panel=app.bobik_panel
		panel.set_process(false)
		app.set_process(false)
		app.room.set_process(false)
		app.room.animator.set_process(false)
		var before:=s.pet.to_dict()
		await together()
		await play()
		check(before.skills==s.pet.skills and before.needs==s.pet.needs and before.bond==s.pet.bond and before.social.games==s.pet.social.games,"no care, game reward or training side effects")
		check(s.flush(),"flush shared memories")
		var loaded:=s.storage.load_pet()
		check(loaded.status=="loaded" and loaded.writable,"v19 loaded")
		var saved:=Memory.of(loaded.pet)
		check(saved.get("wait",false) and saved.get("rhythm","")=="bp","gesture and composition restored")
		for game in Memory.GAMES:
			check(saved.get(game,0)==1,"one memory "+game)
		if DisplayServer.get_name()!="headless":
			check(loaded.pet.photos.size()==1 and saved.get("pictures",[]).has("tunnel"),"optional keepsake persists")
		await variants()
		await visits()
		await preload("res://tests/helper_scene.gd").close(app)
	print("BOBIK UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)

func live(dt: float) -> void:
	var room:=app.room
	for i in ceili(dt*40):
		room.animator._process(0.025)
		room.bobik.update(room,s,0.025,true)
		room._process(0.025)

func together() -> void:
	var room:=app.room
	var b:=room.bobik
	live(4.0)
	check(b.state=="return" and b.waiting and b.sprite.hframes==36,"Bobik offers a ball")
	if DisplayServer.get_name()!="headless":
		b.include_in_photo()
		room._sync_layers()
		check(b.sprite.visible and not b.detail.visible,"rabbit in album viewport through layer sync")
		await RenderingServer.frame_post_draw
		await frames()
		check(not b.photo_pending and panel.photo!=null and panel.moment=="ball" and s.pet.photos.is_empty(),"album preview is optional (pending %s, ready %s, moment %s, photos %s, foreground %s)"%[b.photo_pending,panel.photo!=null,panel.moment,s.pet.photos.size(),app.app_foreground])
	await shot("bobik")
	var pt:=room.ball_center()
	var dest:=pt+Vector2(36,0)
	room._pointer_down(pt,0)
	room._pointer_move(dest,0)
	live(0.12)
	room._pointer_up(dest,0)
	live(1.7)
	check(Memory.of(s.pet).get("reply")=="player" and Memory.of(s.pet).get("wait",false),"real gentle swipe recorded")
	check(s.pet.social.bobik.first=="bobik","initiator recorded")
	live(3.1)
	b.stay_pending=true
	live(3.7)
	check(Memory.of(s.pet).get("paw",0)==1,"sniff paw")
	room._play_guitar()
	live(3.2)
	check(b.invitation=="music" and b.invitation_left>0,"tapping guitar invites a duet")
	live(7)
	app._toggle_yard(false)
	live(1)
	check(b.outside and b.visible,"rabbit in garden")
	await shot("garden")
	app._toggle_yard(false)
	live(3.7)
	check(Memory.of(s.pet).get("hello",0)==1,"welcome after return")
	await shot("hello")
	live(3)
	b.position=b.RUG+Vector2(5,0)
	b.hop=0
	b._pose(0)
	b.can_interact=true
	var at:=b.touch_rect(room).get_center()
	check(room.action_at(at)=="bobik","rabbit receives tap")
	room._interact(at)
	await frames()
	check(panel.visible and panel.buttons.has("tunnel"),"choose a game by touching Bobik")
	if not panel.visible: panel.open()

func press(id: String) -> void:
	check(panel.buttons.has(id),"has button "+id)
	if panel.buttons.has(id):
		var btn:Button=panel.buttons[id]
		check(app.safe_rect.grow(1).encloses(btn.get_global_rect()),"safe button "+id)
		await tap(btn)

func advance(dt: float) -> void:
	for i in ceili(dt*30):
		panel._process(1.0/30)
	await frames()

func play() -> void:
	var r:=panel.run
	var f:=panel.field
	await frames()
	await shot("menu")
	check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"panel fits %s in %s" % [panel.card.get_global_rect(),app.safe_rect])
	for key in Memory.GAMES:
		await press(key)
		var start:=f.get_global_rect()
		check(r.game==key,"selected "+key)
		if not panel.visible or r.game!=key: return
		await shot(key)
		for index in 3:
			if key=="tunnel":
				var origin:=start.position+start.size*r.origin()
				var dest:=start.position+start.size*r.gate()
				if index==0:
					finger(root,origin,true)
					finger(root,dest,true,1)
					finger(root,dest,false,1)
					check(r.phase=="aim" and r.held,"second finger ignored")
					finger(root,dest,false,0,true)
					check(not r.held and r.phase=="aim","cancelled")
					finger(root,origin,true)
					finger(root,start.position+start.size*Vector2(0.89,0.56),false)
					check(r.phase=="retrieve","Gloria retrieves overthrown ball")
					await advance(2.9)
				finger(root,origin,true)
				drag(root,dest)
				check(r.held and r.aligned(),"aligned")
				if index==0: await shot("aim")
				finger(root,dest,false)
				check(r.phase=="through","tunnel accepted")
				await advance(1.7)
				check(r.phase=="catch","first return cue")
				await advance(r.catch_time()-r.time)
				if index==0: await shot("receive")
				var pad:=f.get_global_rect().position+f.size*r.spot(r.lane)
				finger(root,pad,true)
				finger(root,pad,false)
				check(r.phase=="caught" and r.passes[index]==(index!=0),"clean return or retry")
				await advance(1.45)
			elif key=="detective":
				await advance(3)
				var solution:=r.target
				if index==0:
					await shot("clues")
					var miss:=f.global_position+f.grass((solution+1)%4)
					finger(root,miss,true)
					finger(root,miss,false)
					check(r.target==solution and r.phase=="show","retry same clues")
					await advance(3)
				var point:=f.global_position+f.grass(solution)
				finger(root,point,true)
				finger(root,point,false)
				check(r.phase=="found","found cricket")
				if index==0: await shot("cricket")
				await advance(1.9)
			else:
				await advance(4.0)
				check(r.phase=="repeat","rhythm input")
				if index==0:
					await press("b")
					check(r.phase=="retry","wrong beat")
					await advance(4.0)
				for k in r.patterns[index]: await press(k)
				check(r.phase=="matched","pattern repeated")
				await advance(1.3)
		if key=="music":
			await press("b")
			await press("p")
			await shot("compose")
			await press("echo")
			await advance(2.3)
		check(r.phase=="result" and panel.settled,"finished "+key)
		check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"result fits "+key)
		if key=="tunnel" and DisplayServer.get_name()!="headless":
			await shot("together")
			await press("picture")
			await frames()
			check(s.pet.photos.size()==1 and not panel.buttons.has("picture"),"saved once")
		await press("again")
		check(r.game==key and r.step==0 and not panel.settled,"replay")
		await tap(panel.leave)
		check(r.game.is_empty(),"return to menu")
	await tap(panel.leave)
	check(not panel.visible and not s.bobik_play,"leave")
	app._show_play_menu()
	await frames()
	var shortcut:Button=app.play_menu.find_child("BobikShortcut",true,false)
	check(shortcut!=null and app.play_menu.suggestions==ActivityAccess.HOME_GAMES,"four games and separate shortcut")
	if shortcut:
		await tap(shortcut)
		check(panel.visible,"open shortcut")
		await press("tunnel")
		app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not panel.visible and not s.bobik_play and Memory.of(s.pet).tunnel==1,"interruption has no result")
		app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)

func variants() -> void:
	panel.open()
	await frames()
	if not panel.visible:
		check(false,"reopen menu for variations")
		return
	await tap(panel.switch_button)
	check(panel.variants and panel.buttons.has("tunnel"),"variant switch")
	await shot("variants")
	for game in Memory.GAMES:
		await press(game)
		var r:=panel.run
		var field:=panel.field
		var box:=field.get_global_rect()
		check(r.variant and r.game==game,"opened variant "+game)
		if r.game!=game: return
		match game:
			"tunnel":
				for i in 3:
					await press("assist")
					await advance(1.7)
					check(r.phase=="catch","await paw")
					var hit:=box.position+box.size*r.spot(r.lane)
					if i==0:
						await shot("catch")
						finger(root,hit,true)
						finger(root,hit,false,0,true)
						check(r.phase=="catch","cancel catch")
						await press("lane"+str(1-r.lane))
						await advance(2.1)
						check(r.phase=="catch" and r.coached and r.step==0,"slower return")
					var at:=box.position+box.size*Vector2(0.24,0.70)
					finger(root,at,true)
					finger(root,hit,true,1)
					finger(root,hit,false,1)
					drag(root,hit)
					finger(root,hit,false)
					check(r.phase=="caught","drag paw")
					await advance(2.1)
			"detective":
				for i in 3:
					await advance(3.55)
					check(r.phase=="wind" and r.wind().length_squared()==1,"adjacent tuft")
					if i==0: await shot("wind")
					await advance(1.4)
					if i==0:
						var target:=r.target
						await press(str(r.start_patch))
						check(r.phase=="wind" and r.target==target,"retry same gust")
						await advance(2)
						await press("wind")
						await advance(2)
						await press("help")
						await shot("leaf-help")
					await press(str(r.target))
					check(r.phase=="found","leaf found")
					await advance(1.9)
			"music":
				await press("rabbit")
				check(r.score=="bp" and r.role=="b","whole saved rhythm")
				await advance(2.4)
				check(r.phase=="solo","my beat")
				await press("p")
				check(r.entered.is_empty(),"wrong note holds place")
				await press("help")
				await shot("duet")
				await press("b")
				await advance(5.5)
		check(r.phase=="result" and panel.settled,"variant complete "+game)
		check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"variant result fits")
		if r.phase!="result": return
		if game=="music":
			await press("again")
			await advance(3.4)
			check(r.role=="p" and r.phase=="solo" and r.entered=="b","partner starts on swap")
			await press("p")
			await advance(5.5)
			check(r.phase=="result","replay duet")
		await tap(panel.leave)
	await tap(panel.leave)
	var saved:=Memory.of(s.storage.load_pet().pet)
	check(saved.rhythm=="bp" and saved.recent==["tunnel","detective","music","tunnel","detective","music"],"replays keep one vote per visit and preserve rhythm")

func visits() -> void:
	var room:=app.room
	var story:=room.bobik.story
	s.weather.override_kind="sun"
	app._toggle_yard(false)
	live(5.1)
	await shot("found")
	live(3)
	check(Memory.of(s.pet).get("story")=="leaf","yard leaf found")
	app._toggle_yard(false)
	live(7.5)
	check(story.scene=="choose","choose destination "+story.scene)
	await shot("choose")
	var pt:=room.world_to_screen(story.PLACE)
	var to:=room.world_to_screen(story.SILL)
	check(room.render_rect.has_point(to) and room.render_rect.has_point(room.world_to_screen(story.TUNNEL)),"both choices in view")
	room._pointer_down(pt,0)
	room._pointer_move(to,0)
	room._pointer_up(to,0,true)
	check(not story.dragging and story.scene=="choose","cancel leaf")
	room._pointer_down(pt,0)
	room._pointer_down(to,1)
	room._pointer_up(to,1)
	check(story.dragging and story.scene=="choose","single leaf touch")
	room._pointer_move(to,0)
	room._pointer_up(to,0)
	live(2)
	check(s.flush() and Memory.of(s.storage.load_pet().pet).get("story")=="sill","choice persisted")
	app._toggle_yard(false)
	live(4)
	app._toggle_yard(false)
	live(7.0)
	check(story.scene=="sill","shadow on next visit")
	await shot("sill")
	live(7)
	check(not Memory.of(s.pet).has("story"),"story finished")
	s.weather.override_kind="after_rain"
	app._toggle_yard()
	for i in 720:
		if app.yard_transition.phase.is_empty(): break
		live(0.025)
		app.yard_transition._process(0.025)
	check(s.in_yard and not s.portal_active,"entered through gate")
	live(7.5)
	await shot("rain")
	live(15)
	check(Memory.of(s.pet).get("story")=="wet","puddle route %s %d %s" % [story.scene,story.step,room.pet_world])
	app._toggle_yard(false)
	live(7.6)
	check(story.tracks>0,"two kinds of tracks")
	await shot("tracks")
	live(7)
	check(not Memory.of(s.pet).has("story") and story.tracks==0,"tracks fade")
