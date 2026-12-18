extends "res://tests/ui_bobik.gd"

# Touch controls, a captured swipe and records on a disposable household.
func _run() -> void:
	root.size=Vector2i(390,844)
	root.content_scale_size=root.size
	app=load("res://scenes/Main.tscn").instantiate()
	app.save_path_override=root_dir.path_join("blanket/pet.json")
	app.session.local_clock=func(): return 100 * 86400.0 + 12 * 3600
	app.room.ambient_life.life.autoplay=false
	app.safe_area_override=Rect2(0,40,390,770)
	root.add_child(app)
	s=app.session
	s.set_process(false)
	s.initiatives_enabled=false
	s.visitors.wait_left=INF
	s.pet.pet_name="Gloria"
	s.pet.resting=false
	for k in s.pet.needs: s.pet.needs[k]=95.0
	s.flush()
	s.player_activity()
	app.music.volume_db=-65
	app.effects.stop_all()
	app._fit_room()
	app._refresh()
	await frames()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		for i in 90:
			if app.app_foreground and root.has_focus(): break
			await RenderingServer.frame_post_draw
	panel=app.bobik_panel
	await tap(app.care_buttons.play)
	await tap(app.play_menu.find_child("BobikShortcut",true,false))
	if not panel.visible:
		check(false, "menu state %s" % [[app.app_foreground,app.selected_tab,s.active,s.busy(),s.activity,s.is_sleeping(),s.wellbeing.misses_company(),app._dialog_open()]])
		quit(1)
		return
	var before:=s.pet.to_dict()
	await shot("blanket-menu")
	await press("blanket")
	var b:=panel.blanket
	var g:=b.game
	check(b.visible and g.index==0 and g.day==-1 and s.bobik_play,"first board")
	check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"safe play area")
	await shot("blanket-first")
	var area:=b.field.get_global_rect()
	var pt:=area.get_center()
	finger(root,pt,true)
	finger(root,pt+Vector2.UP*60,false,0,true)
	finger(root,pt,true)
	finger(root,pt+Vector2(1,3),false)
	finger(root,pt,true)
	finger(root,pt,true,1)
	finger(root,pt+Vector2.RIGHT*45,false,1)
	check(g.history.is_empty(),"ignore cancel, tap and second finger")
	drag(root,pt+Vector2.UP*70)
	finger(root,Vector2(pt.x,area.position.y-12),false)
	await frames()
	check(g.history.size()==1 and g.state.x==11 and g.state.y==12,"one move after releasing off board")
	await tap(b.controls.undo)
	check(g.state==g.start and b.controls.undo.disabled,"undo both")
	await tap(b.controls.hint)
	check(g.tip==0 and g.state==g.start,"hint without playing")
	await tap(b.arrows[0])
	await tap(b.controls.reset)
	check(g.tip<0 and g.history.is_empty(),"reset")
	await tap(b.arrows[0])
	await tap(b.arrows[0])
	await create_timer(1.14).timeout
	await shot("blanket-nap")
	check(g.won() and g.best==2 and b.controls.next.visible,"first star")
	await tap(b.controls.undo)
	check(g.best==2 and not g.won(),"undo after winning does not remove a record")
	await tap(b.arrows[0])
	await tap(b.controls.next)
	check(g.index==1 and not g.won(),"next")
	await tap(b.controls.picker)
	check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"safe level selector")
	await shot("blanket-levels")
	await tap(b.levels[2])
	await shot("blanket-third")
	await tap(b.controls.picker)
	await tap(b.levels[1])
	var stars:=1
	for level in range(1,g.count()):
		check(g.index==level and g.day==-1,"campaign level %d"%(level+1))
		check(app.safe_rect.grow(1).encloses(panel.card.get_global_rect()),"board fits %d"%(level+1))
		if level in [5,10,15,29]: await shot("blanket-%d"%(level+1))
		for d in g.solution():
			await tap(b.arrows[d])
			if not panel.visible:
				check(false,"interrupted")
				quit(1)
				return
		check(g.won() and g.best==g.par,"minimal route %d"%(level+1))
		if g.won() and g.best==g.par: stars+=1
		else: break
		await tap(b.controls.next)
	check(b.selector.visible and stars==30,"finish opens selector")
	await shot("blanket-stars")
	await tap(b.controls.daily)
	check(g.day==100 and g.best==0,"separate daily key")
	await shot("blanket-daily")
	for d in g.solution(): await tap(b.arrows[d])
	check(g.won() and g.best==g.par,"daily star")
	await tap(b.controls.next)
	check(g.day==100 and g.best==g.par and not g.won(),"replay daily")
	await tap(b.controls.leave)
	check(panel.visible and not b.visible and panel.buttons.has("detective"),"back to existing games")
	await tap(panel.switch_button)
	await press("blanket")
	check(g.day==100 and g.best==g.par,"variant menu restores daily")
	await tap(b.controls.picker)
	await tap(b.levels[29])
	check(g.best==16 and g.day==-1,"restored from game records")
	app._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await frames()
	check(not panel.visible and not s.bobik_play,"pause discards only the unfinished board")
	app._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await frames()
	check(before.skills==s.pet.skills and before.needs==s.pet.needs and before.bond==s.pet.bond and before.social.games==s.pet.social.games,"no care or reward effects")
	await preload("res://tests/helper_scene.gd").close(app)
	print("BLANKET UI ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
