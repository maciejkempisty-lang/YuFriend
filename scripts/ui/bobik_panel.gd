extends Control

const Games := preload("res://scripts/systems/bobik_games.gd")
const Memory := preload("res://scripts/systems/bobik_memory.gd")
const ICONS := {"tunnel":"ball","detective":"detect","music":"music"}
var app: GameUI
var run := Games.new()
var field := preload("res://scripts/ui/bobik_field.gd").new()
var blanket := preload("res://scripts/ui/blanket_panel.gd").new()
var garden := preload("res://scripts/ui/seek_garden.gd").new()
var seek_revision := -1
var seek_best := 0
var tunnel_best := 0
var music_best := 0
var card := PanelContainer.new()
var rows := VBoxContainer.new()
var actions := GridContainer.new()
var title: Label
var ribbon: Label
var hint: Label
var leave: Button
var switch_button: Button
var variants:=false
var turn:=-1
var chosen: Array=[]
var buttons := {}
var last_safe := Rect2()
var owner_id := ""
var file := ""
var settled := false
var old_revision := -1
var photo: Image
var caption := ""
var moment := ""
var photo_owner := ""
var photo_pet := ""
var pending := false
var shot_token := 0
var offer: Button
var notice := ""
var last_notice := ""
var notice_left := 0.0

func setup(ui: GameUI) -> void:
	app=ui
	hide()
	mouse_filter=MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(card)
	card.add_theme_stylebox_override("panel",app._surface(24,12))
	card.add_child(rows)
	blanket.hide()
	card.add_child(blanket)
	blanket.setup(app,_blanket_ready)
	blanket.back.connect(_home)
	card.minimum_size_changed.connect(_fit, CONNECT_DEFERRED)
	rows.add_theme_constant_override("separation",7)
	var head := HBoxContainer.new()
	rows.add_child(head)
	title=app._label("",18,app.INK,true)
	title.size_flags_horizontal=SIZE_EXPAND_FILL
	title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	head.add_child(title)
	switch_button=app._button("Warianty",_switch,true)
	switch_button.add_theme_font_size_override("font_size",13)
	switch_button.size_flags_horizontal=SIZE_SHRINK_END
	head.add_child(switch_button)
	leave=app._button("Wróć",_back)
	leave.size_flags_horizontal=SIZE_SHRINK_END
	head.add_child(leave)
	field.run=run
	field.caption_font=app.bold_font
	rows.add_child(field)
	field.note_pressed.connect(_play_note)
	garden.caption_font = app.bold_font
	garden.hide()
	rows.add_child(garden)
	ribbon=app._label("",14,app.ACCENT,true)
	ribbon.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(ribbon)
	hint=app._label("",14)
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.y=41
	rows.add_child(hint)
	actions.add_theme_constant_override("h_separation",6)
	actions.add_theme_constant_override("v_separation",6)
	rows.add_child(actions)
	offer=app._button("",_accept_offer)
	offer.hide()
	offer.add_theme_font_size_override("font_size",13)
	app.add_child(offer)
	app.room.bobik.asked.connect(open)
	app.room.bobik.moment.connect(_remember_scene)
	app.resized.connect(_fit,CONNECT_DEFERRED)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("241e3b91"))

func _fit() -> void:
	if not visible: return
	var safe:=app.safe_rect
	last_safe=safe
	var w:=minf(468,safe.size.x-16)
	if blanket.visible: blanket.fit(w-24,safe.size.y)
	var extra := 50 if buttons.size()>4 and buttons.has("photo") else 0
	field.custom_minimum_size.y=clampf(minf((w-24)*0.74,safe.size.y-368-extra),130,280)
	if run.game in ["tunnel","music"]:
		var controls_height := 345 if run.phase=="result" and run.game=="tunnel" else 238
		field.custom_minimum_size.y = maxf(176,minf(w-24,safe.size.y-controls_height))
	if garden.visible:
		garden.custom_minimum_size.y = maxf(176,minf((w-24)*1.12,safe.size.y-224))
	card.size=Vector2(w,0)
	card.position=(safe.get_center()-card.size*0.5).round()

func _can_play() -> bool:
	var s:=app.session
	return app.app_foreground and app.selected_tab=="care" and s.active and s.pet!=null and s.writable and not s.suspended and not s.is_sleeping() and not s.busy() and not s.in_bath and not s.wellbeing.misses_company() and CareEpisode.priority(s.pet).is_empty() and not DailyRhythm.should_sleep(s.pet,s._local_now())

func _blanket_ready() -> bool:
	return visible and blanket.visible and _same_pet() and _can_play() and not app.session.in_yard

func _same_pet() -> bool:
	var s:=app.session
	return s.pet!=null and s.pet.pet_id==owner_id and s.storage.path==file

func open(key: String="") -> void:
	var s:=app.session
	if visible or app._dialog_open() or not _can_play():
		if s.active and s.pet!=null and not s.suspended:
			var reason:=CareEpisode.play_issue(s.pet)
			s.say(reason if not reason.is_empty() else "Najpierw spokojna chwila z pieskiem.")
		return
	app.yard_menu.close()
	s.player_activity()
	s._cancel_invitation()
	owner_id=s.pet.pet_id
	file=s.storage.path
	s.bobik_play=true
	variants=false
	turn+=1
	chosen.clear()
	field.outside=s.in_yard
	app.room.bobik.invitation_left=0
	offer.hide()
	show()
	app._update_attention()
	if key=="seek" and s.in_yard: _start_seek(false)
	elif key in Games.TITLES: _start(key)
	else: _home()

func close() -> void:
	if not visible: return
	shot_token+=1
	garden.stop()
	blanket.hide()
	rows.show()
	field.show()
	pending=false
	field.reset_input()
	run.game=""
	run.phase=""
	hide()
	app.session.bobik_play=false
	app._update_attention()

func _back() -> void:
	if run.game.is_empty(): close()
	else: _home()

func _switch() -> void:
	if not visible or pending or not run.game.is_empty(): return
	variants=not variants
	_home()

func _home() -> void:
	blanket.hide()
	rows.show()
	field.reset_input()
	run.game=""
	run.phase=""
	run.rev+=1
	notice=""
	_render()

func _start(key: String) -> void:
	if not _same_pet() or not _can_play():
		close()
		return
	field.reset_input()
	settled=false
	notice=""
	run.begin(key,Memory.of(app.session.pet).get("rhythm",""),variants)
	if key=="music": music_best=mini(3,SkillRecords.read(file,"bobik_rhythm").score)
	if key=="tunnel": tunnel_best=mini(3,SkillRecords.read(file,run.tunnel_record()).score)
	_render()

func _action(id: String, text: String, primary:=false, icon:="") -> Button:
	var btn:=app._button(text,_pick.bind(id,run.rev),primary)
	btn.add_theme_font_size_override("font_size",14)
	btn.accessibility_name=text
	btn.name="Bobik_"+id
	if not icon.is_empty():
		btn.icon=GameIcons.illustration(icon)
		btn.expand_icon=true
		btn.add_theme_constant_override("icon_max_width",27)
		btn.add_theme_constant_override("h_separation",8)
		btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
	actions.add_child(btn)
	buttons[id]=btn
	return btn

func _clear_actions() -> void:
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	buttons.clear()
	actions.columns=1

func _render() -> void:
	old_revision=run.rev
	_clear_actions()
	field.reset_input()
	field.sync_drums()
	var pet:=app.session.pet
	var home:=run.game.is_empty()
	var titles:=Games.VARIANTS if variants else Games.TITLES
	switch_button.visible=home
	switch_button.text="Klasyczne" if variants else "Warianty"
	switch_button.accessibility_name="Pokaż klasyczne zabawy" if variants else "Pokaż nowe warianty zabaw"
	title.text="Z Bobikiem" if home else titles[run.game]
	leave.text="Zamknij" if home else "Wróć"
	if home:
		var favorite:=Memory.favourite(pet,turn)
		ribbon.text=pet.pet_name+" i Bobik"
		hint.text="Wybierz wspólną zabawę. Możesz ją przerwać w każdej chwili." if favorite.is_empty() else "Lubimy razem grać w „%s”." % Games.TITLES[favorite]
		if variants: hint.text="Odbierz piłkę, złap listek lub zagraj z nami na zmianę."
		if not app.session.in_yard:
			var puzzle:=_action("blanket","Zagadka dnia" if variants else "Razem na kocyk!",false,"blanket")
			puzzle.accessibility_name+=". Przesuń oboje na kocyk."
		for k in Memory.GAMES:
			var btn:=_action(k,titles[k],false,ICONS[k])
			btn.accessibility_name+=". "+(Games.TITLES[k] if variants else Games.INTRO[k])
		if app.session.in_yard and not variants:
			_action("seek","Chowany z Bobikiem",false,"seek")
		if photo!=null and photo_owner==file and photo_pet==pet.pet_id and pet.photos.size()<KeepsakeSystem.MAX_PHOTOS:
			_action("photo","Zachowaj zdjęcie",true)
			hint.text=caption
	elif run.phase=="result":
		ribbon.text="Brawo, cała trójka!" if run.clean else "Udało się razem!"
		hint.text=run.message
		_action("again","Zamień role" if variants and run.game=="music" else "Jeszcze raz",true)
		if run.game=="tunnel":
			var points:=run.passes.count(true)
			ribbon.text = "★ %d/3  ·  W punkt %d  ·  Rekord %d/3" % [points,run.perfect,tunnel_best]
			hint.text = "Świetne zgranie całej trójki!" if points==3 else "Trzy piłki odebrane! Serce za wspólną próbę."
			if run.perfect==3: hint.text="Trzy razy w punkt! Obrót i podskok na bis!"
			_action("variant","Spokojny tunel" if variants else "Rewanż na kółkach")
		elif run.game=="music":
			actions.columns=2
			ribbon.text="Zgrany duet!" if variants else "★ Za tempo %d/3  ·  Rekord %d/3" % [run.perfect,music_best]
			hint.text="Wasz rytm, po jednej nucie na zmianę!" if variants else "Zagrajcie tę melodię na zmianę w Duecie."
			if not variants and run.perfect==3: hint.text="Trzy gwiazdki! Teraz spróbujcie na zmianę."
			_action("variant","Zagraj klasycznie" if variants else "Duet",true)
			_action("bis","Bis!")
		elif not variants: _action("variant",Games.VARIANTS[run.game])
		if settled and not run.game in Memory.of(pet).get("pictures",[]) and pet.photos.size()<KeepsakeSystem.MAX_PHOTOS:
			_action("picture","Zachowaj zdjęcie")
	else:
		ribbon.text=("Wasz rytm" if run.step==3 else "Runda  %d / 3" % (run.step+1))
		hint.text=run.message
		if variants and run.game=="detective" and run.phase=="show" and run.step==0 and Memory.of(pet).get("leaf_seen",false):
			hint.text="Nasz listek! Ucho wskazuje stronę, nos wskazuje rząd."
		match run.game:
			"tunnel":
				ribbon.text = "Podanie %d/3  ·  ★ %d  ·  Rekord %d/3" % [run.step+1,run.passes.count(true),tunnel_best]
				if run.phase in ["catch","caught","miss"]:
					actions.columns=2
					for i in 2:
						_action("lane"+str(i),"Górą" if i==0 else "Dołem",run.coached and run.lane==i).disabled=run.phase!="catch"
				else: _action("assist","Podaj z pomocą Glorii").disabled=run.phase!="aim"
			"detective":
				actions.columns=2
				for i in 4:
					_action(str(i),["Lewo · daleko","Prawo · daleko","Lewo · blisko","Prawo · blisko"][i]).disabled=run.phase!="search"
				if variants:
					_action("wind","Powtórz wiatr").disabled=run.phase!="search"
					_action("help","Pokaż trop").disabled=run.phase!="search"
			"music": _music_buttons()
	if not notice.is_empty(): hint.text=notice
	_fit()
	_fit.call_deferred()

func _music_buttons() -> void:
	actions.columns=2
	if run.phase=="part":
		ribbon.text="Kto zaczyna?"
		_action("first","Zaczynam",true)
		_action("second","Wy zacznijcie")
		return
	for key in field.drums: buttons[key]=field.drums[key]
	if run.phase in ["compose","lead_in","echo"]:
		ribbon.text="Wasz koncert" if run.phase!="compose" else "Wasza melodia  ·  %d/4" % run.composition.length()
		if not variants:
			_action("undo","Cofnij nutę").disabled=run.phase!="compose" or run.composition.is_empty()
			_action("echo","Zagraj",true).disabled=run.phase!="compose" or run.composition.length()<2
			return
	else:
		var prompt: String = {"listen":"Posłuchaj","repeat":"Twoja kolej","retry":"Jeszcze raz","matched":"Brawo!","solo":"Twoja kolej","partner":"Nasza kolej","interval":"Na zmianę"}.get(run.phase,"Duet")
		ribbon.text=prompt+"  ·  "+("Duet" if variants else "%d/3  ·  ★ %d" % [run.step+1,run.perfect])
	_action("listen","Posłuchaj znów").disabled=run.phase not in ["repeat","solo"]
	_action("help","Podpowiedź").disabled=run.phase not in ["repeat","solo"]

func _play_note(key: String) -> void:
	if run.game=="music": _pick(key,run.rev)

func _play_sound() -> void:
	if not run.sound.is_empty():
		app.effects.play_effect(run.sound)
		run.sound=""

func _start_seek(hard: bool) -> void:
	field.hide()
	switch_button.hide()
	leave.text = "Wyjdź"
	title.text = "Chowany z Bobikiem"
	notice = ""
	settled = false
	garden.start(hard)
	seek_best = mini(3,SkillRecords.read(file,garden.game.section()).score)
	_render_seek()

func _render_seek() -> void:
	var game := garden.game
	seek_revision = game.revision
	run.rev += 1
	_clear_actions()
	hint.text = game.message()
	ribbon.text = ["Wypatrz uszy", "Śledź skoki", "Rozpoznaj ślady"][game.stage]
	if game.phase=="result":
		if not settled:
			settled = true
			if not game.save_best(file): notice="Nie udało się zapisać wyniku."
		ribbon.text = "★ %d/3  ·  Rekord %d/3" % [game.score(), seek_best]
		if not notice.is_empty(): hint.text = notice
		elif game.score()>seek_best: ribbon.text = "Nowy rekord!  ★ %d/3" % game.score()
		actions.columns=2
		_action("rematch","Jeszcze raz",true)
		_action("level","Łatwiej" if game.hard else "Trudniej")
	else:
		if game.phase=="found": ribbon.text = "★ Za pierwszym razem" if game.marks.back() else "Razem się udało!"
		elif game.phase=="miss": ribbon.text = "Inna kryjówka"
		if game.stage>0:
			actions.columns=2
			_action("review","Powtórz skoki" if game.stage==1 else "Powtórz ślady").disabled=game.phase!="search"
		_action("sniff","Dobry nos!" if game.helped else "Pomóż, Glorio!",true).disabled=game.phase!="search" or game.helped
	_fit()
	_fit.call_deferred()

func _seek_action(id: String) -> void:
	var game := garden.game
	if game.revision!=seek_revision: return
	if game.phase=="result" and id in ["rematch","level"]:
		_start_seek(game.hard if id=="rematch" else not game.hard)
		return
	if id=="review": game.replay()
	elif id=="sniff": game.sniff()
	if game.revision!=seek_revision: _render_seek()

func _pick(id: String, rev: int) -> void:
	if not visible or rev!=run.rev or pending: return
	if not _same_pet() or not _can_play():
		close()
		return
	if garden.visible:
		_seek_action(id)
		return
	if id=="seek" and run.game.is_empty() and app.session.in_yard:
		_start_seek(false)
		return
	if id=="blanket" and run.game.is_empty() and not app.session.in_yard:
		run.rev+=1
		rows.hide()
		blanket.open(file,variants)
		_fit()
		_fit.call_deferred()
		return
	if id in Memory.GAMES:
		_start(id)
		return
	match id:
		"variant":
			variants=not variants
			_start(run.game)
		"again":
			var swap:=variants and run.game=="music"
			var next_role:="b" if run.role=="p" else "p"
			_start(run.game)
			if visible and swap: run.pick_role(next_role)
		"lane0","lane1": run.catch_lane(0 if id=="lane0" else 1)
		"wind": run.replay_wind()
		"first": run.pick_role(run.score[0])
		"second": run.pick_role("p" if run.score[0]=="b" else "b")
		"help":
			if run.game=="music": run.music_hint()
			else:
				run.coached=true
				run.message="Poszukaj listka w oznaczonej kępce."
				run.rev+=1
		"p","b":
			run.beat(id)
			_play_sound()
		"echo": run.play_custom()
		"undo": run.undo_note()
		"listen","bis": run.replay_music()
		"assist": run.assist_pass()
		"photo": _store(moment,photo,caption)
		"picture": _capture_result()
		_: run.choose(int(id))
	if visible and run.rev!=old_revision: _render()

func _capture_result() -> void:
	if run.phase!="result" or pending or app.taking_photo: return
	pending=true
	var stamp:=shot_token
	var key:=run.game
	var rev:=run.rev
	await RenderingServer.frame_post_draw
	if stamp!=shot_token: return
	pending=false
	if not visible or run.rev!=rev or not _same_pet() or not _can_play(): return
	var texture:=get_viewport().get_texture().get_image()
	if texture==null: return
	var scale_px:=Vector2(texture.get_size())/get_viewport().get_visible_rect().size
	var area:=field.get_global_rect()
	_store(key,texture.get_region(Rect2i(area.position*scale_px,area.size*scale_px)),run.message)

func _store(key: String, image: Image, text: String) -> void:
	var s:=app.session
	if image==null or s.pet.photos.size()>=KeepsakeSystem.MAX_PHOTOS or key not in Memory.MOMENTS: return
	var m:=Memory.ensure(s.pet)
	if key in m.get("pictures",[]): return
	var had:=m.has("pictures")
	if not had: m.pictures=[]
	m.pictures.append(key)
	if KeepsakeSystem.save_photo(s,image,text):
		notice="Zdjęcie czeka w Albumie."
		if key==moment:
			photo=null
			notice_left=0
	else:
		m.pictures.erase(key)
		if not had: m.erase("pictures")
		notice="Nie udało się zapisać. Spróbuj ponownie."
	_render()

func _remember_scene(id: String, text: String) -> void:
	var s:=app.session
	if visible or not app.app_foreground or s.suspended or not s.writable or s.pet.photos.size()>=KeepsakeSystem.MAX_PHOTOS or id in Memory.of(s.pet).get("pictures",[]): return
	var room:=app.room
	if not room.render_rect.has_point(room.world_to_screen(room.bobik.position)) or not room.render_rect.has_point(room.world_to_screen(room.pet_world)): return
	if DisplayServer.get_name()=="headless": return
	var src:=s.storage.path
	var pet_id:=s.pet.pet_id
	room.bobik.include_in_photo()
	await RenderingServer.frame_post_draw
	if not is_inside_tree() or not app.app_foreground or visible or s.suspended or src!=s.storage.path or s.pet==null or s.pet.pet_id!=pet_id or not room.bobik.visible: return
	var image:=room.viewport.get_texture().get_image()
	if image==null or image.is_empty(): return
	photo=image
	photo_owner=src
	photo_pet=pet_id
	caption=text
	moment=id
	notice_left=7.0

func _accept_offer() -> void:
	if offer.visible: open("music" if last_notice=="music" else "")

func _offer(delta: float) -> bool:
	var s:=app.session
	notice_left=maxf(0,notice_left-delta)
	if not s.active or s.pet==null: return false
	if photo!=null and (photo_owner!=s.storage.path or photo_pet!=s.pet.pet_id):
		photo=null
		notice_left=0
	var b:=app.room.bobik
	var song:=b.invitation_left>0 and b.invitation=="music"
	if not song and (notice_left<=0 or photo==null): return false
	if not _can_play() or app._dialog_open() or app.yard_menu.visible or app.room.overview or app.room.camera_manual or app.room._pointer_id!=-1: return false
	if app.companion_card.visible and app.companion_card.modulate.a>0: return false
	last_notice="music" if song else "scene"
	offer.text="Zagraj z Bobikiem" if song else "Wspólne zdjęcie"
	offer.size=Vector2(148,44)
	offer.position=Vector2(app.safe_rect.end.x-158,app.room.global_position.y+app.room.hud_bottom+6)
	return offer.get_rect().end.y<app.sheet.global_position.y

func _process(delta: float) -> void:
	if not visible:
		offer.visible=_offer(delta)
		return
	if not _same_pet() or not _can_play():
		close()
		return
	if app.safe_rect!=last_safe: _fit()
	if blanket.visible:
		if app.session.in_yard: close()
		return
	if garden.visible:
		if not app.session.in_yard:
			close()
			return
		var game := garden.game
		game.advance(delta)
		if not game.sound.is_empty():
			app.session.sound_requested.emit(game.sound)
			game.sound = ""
		if game.revision!=seek_revision: _render_seek()
		garden.update_view(delta)
		return
	if run.game.is_empty(): return
	run.advance(delta)
	if run.game=="tunnel" and run.rev==old_revision:
		if run.phase=="aim":
			if not run.held: hint.text=run.message
			elif run.aim_distance()<=0.49: hint.text="Środek! Puść i spróbuj złapać w punkt."
			elif run.aligned(): hint.text="Puść teraz albo celuj bliżej środka."
			else: hint.text="Przesuń kółko na gwiazdę w tunelu."
		elif run.phase=="catch" and run.centered and not run.assisted:
			if run.time <= run.catch_time()+0.36:
				hint.text="Złap, gdy złoty krąg dotknie łapki."
			else: hint.text="Piłka czeka! Stuknij w nią lub wybierz tor."
	_play_sound()
	if run.phase=="result" and not settled and notice.is_empty():
		settled=Memory.finish(app.session,run.game,run.composition,run.game not in chosen,run.variant)
		if settled and run.game not in chosen: chosen.append(run.game)
		if settled and run.game=="tunnel" and run.passes.size()==3:
			var points:=run.passes.count(true)
			if SkillRecords.write_duo(file,run.tunnel_record(),points): tunnel_best=maxi(tunnel_best,points)
			else: notice="Nie udało się zapisać wyniku."
		if settled and run.game=="music" and not variants:
			if SkillRecords.write_duo(file,"bobik_rhythm",run.perfect): music_best=maxi(music_best,run.perfect)
			else: notice="Nie udało się zapisać wyniku."
		if not settled: notice="Zabawa skończona. Nie udało się zapisać wspomnienia."
	if run.rev!=old_revision: _render()
