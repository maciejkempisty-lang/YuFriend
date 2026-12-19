extends Control

const Studio := preload("res://scripts/systems/trick_studio.gd")
const Field := preload("res://scripts/ui/trick_field.gd")
const Routine := preload("res://scripts/systems/duet_routine.gd")
const COLOURS := {"paw":"ffe5b9","spin":"e6d9fc","stay":"d3f0e5","roll":"ffedab","bow":"ffdcd9"}
const INSTRUCTIONS := {
	"paw":"Przytrzymaj palec na dłoni, aż spocznie na niej łapka.",
	"spin":"Zatocz palcem koło wokół pieska. W lewo albo w prawo.",
	"stay":"Przytrzymaj dłoń. Gdy Bobik przejdzie na drugą stronę, puść palec.",
	"roll":"Przeciągnij dużą gwiazdkę do strzałki. Zbierz po drodze trzy małe gwiazdki.",
	"bow":"Dotknij kwiatka, gdy wleci w niego motyl. Im bliżej środka, tym więcej gwiazdek."
}
const CUES := {"paw":"Podaj mi dłoń!","spin":"Zakręcimy się?","stay":"Przepuścimy Bobika?","roll":"Złap dużą gwiazdkę!","bow":"Czekaj na motylka…"}
const ENDINGS := {"paw":"Łapka w dłoni!", "spin":"Ale obrót!", "stay":"Brawo, Bobiku!", "roll":"Piękny fikołek!", "bow":"Motylek na nosku!"}
const TYPES := {"pet":"Głaski", "treat":"Ciastko", "praise":"Brawo!", "play":"Zabawa"}
const REPLIES := {"pet":"Jeszcze za uszkiem…", "treat":"Mniam!", "praise":"Ale radość!", "play":"Jeszcze raz?"}
var app: GameUI
var run := Studio.new()
var field := Field.new()
var shortcut: Button
var landing := VBoxContainer.new()
var legacy: VBoxContainer
var proposal: Button
var landing_row: HBoxContainer
var classic_row: HBoxContainer
var tiles := {}
var buttons := {}
var title: Label
var cue: Label
var balloon := PanelContainer.new()
var leave: Button
var contents := VBoxContainer.new()
var scroll := ScrollContainer.new()
var tabs := HBoxContainer.new()
var page := ""
var owner_id := ""
var file := ""
var greeting := ""
var auto_greeting := false
var pending_visit := true
var visit_wait := 0.0
var paused_at := -1
var variants := 0
var star_round := 0
var lesson := false
var photo_saved := false
var revision := 0
var prompt_left := 0.0
var prompt_wait := 30.0
var prompt := ""
var offer_stay := false
var prior_focus: Control

func _button(text: String, action: Callable, strong := false) -> Button:
	var b := app._button(text,action,strong)
	b.add_theme_font_size_override("font_size",14)
	b.accessibility_name = text
	b.clip_text = true
	return b

func _card(key: String, action: Callable, compact := false, wide := false) -> Button:
	var b := _button("",action)
	b.texture_filter = TEXTURE_FILTER_NEAREST
	b.custom_minimum_size.y = 54 if wide else (92 if compact else 111)
	var bg := Color(COLOURS.get(key,"ffe3cf"))
	for state in ["normal","hover","pressed"]:
		var shape := app._style(bg.darkened(0.10) if state=="pressed" else bg,18,0)
		shape.border_width_bottom = 3
		shape.border_color = bg.darkened(0.14)
		b.add_theme_stylebox_override(state,shape)
	for i in 2:
		var label := app._label(TrainingSystem.LABELS[key] if i==0 else "",14-i*2,app.INK,true)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.set_anchors_preset(Control.PRESET_TOP_WIDE)
		label.offset_top = (6 if wide else (47 if compact else 65))+i*20
		if wide: label.offset_left = 46
		b.add_child(label)
	b.draw.connect(func():
		var scale_px := minf(0.73 if compact else 1.0,b.size.x/94)
		var feet := Vector2(b.size.x/2-(12 if key=="stay" else 0),44 if compact else 60)
		if wide: scale_px = minf(0.78,b.size.x/205)
		Field.thumbnail(b,app.room.animator,key,Vector2(28,42) if wide else feet,scale_px))
	return b

func _cards(parent: VBoxContainer, training: bool, embedded := false) -> void:
	var groups := [Studio.DEFAULTS, Studio.Challenges.NAMES.keys()] if training else [Studio.favorites(app.session)]
	for group in groups:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",6)
		parent.add_child(row)
		for key in group:
			var action := _from_training.bind(key) if embedded else choose.bind(key,training)
			var b := _card(key,action,embedded,group.size()==2)
			row.add_child(b)
			if embedded: tiles[key] = b
			else:
				buttons[key] = b
				_status(b,key,training)

func _status(b: Button, key: String, training: bool) -> void:
	var pet := app.session.pet
	var value := float(pet.skills[key].mastery)
	var text := ("Powtórz" if training else "Pokaż") if value>=100 else ("%d%% · Ćwicz" % int(value))
	if training and value>=100 and key in Studio.Challenges.NAMES: text = "Graj o gwiazdki"
	if TrainingSystem.unlock_reason(pet,key)!="": text = "Jak zacząć?"
	var label := b.get_child(1) as Label
	label.text = text
	label.add_theme_font_size_override("font_size",11 if text.length()>12 else 12)
	b.accessibility_name = TrainingSystem.LABELS[key]+", "+text

# The normal training sheet stays in the room. Keep the clicker and existing
# lessons reachable without exposing their controls during a rug lesson.
func training_sheet(ui: GameUI, original: VBoxContainer) -> VBoxContainer:
	app = ui
	var wrap := VBoxContainer.new()
	legacy = original
	wrap.add_child(landing)
	wrap.add_child(legacy)
	legacy.hide()
	landing.add_theme_constant_override("separation",5)
	proposal = _button("",_suggest,true)
	landing.add_child(proposal)
	_cards(landing,true,true)
	var row := HBoxContainer.new()
	landing.add_child(row)
	row.add_child(_button("Wszystkie",open.bind("all_training")))
	row.add_child(_button("Pokaz",open.bind("scenes")))
	landing_row = row
	classic_row = app.academy_button.get_parent()
	app.academy_button.reparent(landing_row,false)
	return wrap

func show_legacy(value: bool) -> void:
	var target := classic_row if value else landing_row
	if app.academy_button.get_parent()!=target:
		app.academy_button.reparent(target,false)
		target.move_child(app.academy_button,2)
	legacy.visible = value
	landing.visible = not value

func _suggest() -> void:
	var key := Studio.next_lesson(app.session.pet)
	if key=="": open("scenes")
	else: _from_training(key)

func _from_training(key: String) -> void:
	open("training")
	if visible: choose(key,true)

func setup(ui: GameUI) -> void:
	app = ui
	hide()
	mouse_filter = MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shortcut = _button("Sztuczki",_home)
	shortcut.icon = GameIcons.texture("spark",app.ACCENT)
	shortcut.expand_icon = true
	shortcut.add_theme_constant_override("icon_max_width",18)
	shortcut.add_theme_stylebox_override("normal",app._surface(18,9,Color("fff9ed")))
	app.add_child(shortcut)
	app.room.return_button.visibility_changed.connect(func():
		if app.room.return_button.visible: shortcut.hide())
	app.move_child(shortcut,app.header.get_index()+1)
	shortcut.hide()
	title = app._label("",21,app.INK,true)
	title.clip_text = true
	add_child(title)
	leave = _button("Wróć",close)
	add_child(leave)
	add_child(field)
	field.setup(app)
	field.performed.connect(_performed)
	field.hint.connect(func(text: String): cue.text = text)
	field.stroked.connect(_reward.bind("pet"))
	balloon.add_theme_stylebox_override("panel",app._surface(16,6,Color("fffcf3")))
	balloon.mouse_filter = MOUSE_FILTER_IGNORE
	cue = app._label("",14,app.INK,true)
	cue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cue.clip_text = true
	balloon.add_child(cue)
	add_child(balloon)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	contents.size_flags_horizontal = SIZE_EXPAND_FILL
	contents.add_theme_constant_override("separation",9)
	scroll.add_child(contents)
	add_child(tabs)
	tabs.add_theme_constant_override("separation",5)
	for id in ["home","training","scenes"]:
		var label: String = {"home":"Dom","training":"Trening","scenes":"Scenki"}[id]
		var b := _button(label,menu.bind(id))
		b.icon = GameIcons.texture({"home":"home","training":"spark","scenes":"friends"}[id],Color.WHITE)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",17)
		b.add_theme_color_override("icon_normal_color",app.INK)
		b.add_theme_color_override("icon_hover_color",app.INK)
		b.add_theme_color_override("icon_pressed_color",Color.WHITE)
		b.toggle_mode = true
		tabs.add_child(b)
	resized.connect(layout)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("fff9ef"))

func layout() -> void:
	if not visible or not is_instance_valid(leave): return
	var safe := app.safe_rect.grow(-12)
	var wide := safe.size.x>safe.size.y*1.25
	var w := minf(484,safe.size.x)
	var x := safe.get_center().x-w/2
	var top := safe.position.y
	var h := minf(w*0.81,maxf(152,safe.size.y-365))
	var stage := Rect2(x,top+53,w,h)
	var body_y := stage.end.y+14
	if wide:
		w = minf(430,safe.size.x*0.46)
		x = safe.end.x-w
		stage = Rect2(safe.position,Vector2(safe.size.x-w-16,safe.size.y))
		body_y = top+54
	app._place(title,Rect2(x,top,w-89,44))
	app._place(leave,Rect2(x+w-82,top,82,44))
	app._place(field,stage)
	field.fit()
	var banner_width := minf(235,stage.size.x-6)
	app._place(balloon,Rect2(stage.get_center().x-banner_width/2,stage.position.y+field.canvas.position.y+7,banner_width,32))
	for item in tabs.get_children():
		item.add_theme_constant_override("icon_max_width",17 if w>325 else 0)
		item.add_theme_font_size_override("font_size",14 if w>325 else 13)
		if w<=325: item.icon=null
		elif not item.icon: item.icon=GameIcons.texture(["home","spark","friends"][item.get_index()],Color.WHITE)
	app._place(tabs,Rect2(x,safe.end.y-44,w,44))
	app._place(scroll,Rect2(x,body_y,w,maxf(62,safe.end.y-body_y-(55 if tabs.visible else 0))))

func _home() -> void:
	var offer := prompt
	open("home")
	if visible and offer!="": choose(offer,true)

func sync() -> void:
	if app==null or app.session.pet==null or not is_instance_valid(shortcut): return
	var pet := app.session.pet
	if visible and (owner_id!=pet.pet_id or file!=app.session.storage.path or app.session.suspended or app.session.in_yard):
		close()
	if landing.visible and app.selected_tab=="training":
		var key := Studio.next_lesson(pet)
		var text := "Wszystko umiem! Zagrajmy scenkę"
		if key!="":
			var value := int(pet.skills[key].mastery)
			var verb := "Dokończ" if value>=92 and key in Studio.PILOTS else ("Poćwicz" if value>0 else "Poznaj")
			text = "%s „%s”" % [verb,TrainingSystem.LABELS[key]]
			if key=="sit": text = "Siad z klikerem"
		proposal.text = text
		proposal.accessibility_name = text
		for k in tiles: _status(tiles[k],k,true)

func _process(delta: float) -> void:
	if not is_instance_valid(shortcut) or not app.session.active: return
	var s := app.session
	var home := app.selected_tab=="care" and not s.in_yard and not s.in_bath and not app.room.overview and not app.room.camera_manual and not app.room.return_button.visible and not s.portal_active and s.training.phase=="idle" and not app.yard_menu.visible and not app._dialog_open()
	shortcut.visible = home
	if home:
		fit_shortcut()
	_visit(delta,home)
	if not visible: return
	if owner_id!=s.pet.pet_id or file!=s.storage.path or s.suspended or not app.app_foreground:
		close()
		return
	if auto_greeting and (not Studio.reason(s).is_empty() or s.wellbeing.misses_company()):
		close()
		return
	if field.mode=="bridge" and field.age>=0.62: _step()
	if field.mode=="reward" and (s.is_sleeping() or not CareEpisode.kind(s.pet).is_empty()): _blocked(Studio.reason(s))
	if field.mode=="salute" and auto_greeting and field.age>=1.8: close()
	if field.mode in ["gesture","assist","demo","auto","landing"] and (s.is_sleeping() or CareEpisode.priority(s.pet)!=""):
		_blocked(Studio.reason(s))

# Speech and care always have priority. On a short screen the same action
# can fit beside the dog under a two-line speech bubble.
func fit_shortcut() -> void:
	if not is_instance_valid(shortcut) or not shortcut.visible: return
	var right := app.room.overlay_right
	var y := app.room.hud_bottom
	var target := Rect2(right-112,y,112,44)
	var dog := app.room.pet_screen_bounds().grow(6)
	var obstacles := [dog,app.room.ball_touch_rect(),app.room.bowl_rect()]
	for note in [app.bubble,app.companion_card,app.gain_label]:
		if note and note.visible and note.modulate.a>0: obstacles.append(note.get_rect().grow(5))
	var available := app.room.content_bottom-48
	for rect in obstacles:
		if target.intersects(rect):
			target.position.y = rect.end.y
	if target.position.y>available or obstacles.any(func(box): return target.intersects(box)):
		target = Rect2(right-44,y,44,44)
		for rect in obstacles:
			if target.intersects(rect): target.position.y=rect.end.y
		if target.position.y>available or obstacles.any(func(box): return target.intersects(box)):
			shortcut.hide()
			return
	shortcut.text = "" if target.size.x<80 else shortcut.accessibility_name if prompt=="" else ("Łapka?" if prompt=="paw" else "Bobik?")
	app._place(shortcut,target)

func pause_visit() -> void:
	paused_at = Time.get_ticks_msec()
	close()

func resume_visit() -> void:
	if paused_at>=0 and Time.get_ticks_msec()-paused_at>=60000:
		pending_visit = true
		visit_wait = 0
	paused_at = -1

func _visit(delta: float, home: bool) -> void:
	var s := app.session
	if not app.app_foreground or s.suspended: return
	if pending_visit:
		visit_wait += delta
		if visit_wait < 0.55: return
		pending_visit = false
		if not home or app.naming_pending or s.wellbeing.misses_company() or s.wake_report_left>0 or not Studio.reason(s).is_empty(): return
		var id := Studio.greeting(s)
		if id!="":
			open("scenes")
			auto_greeting = true
			_scene(id,true)
			return
	if prompt_left>0:
		prompt_left = maxf(0,prompt_left-delta)
		if not home or prompt_left==0 or not Studio.reason(s).is_empty():
			prompt_left = 0
			prompt = ""
			shortcut.text = "Sztuczki"
			shortcut.accessibility_name = shortcut.text
	elif home and s.attention_available and s.activity=="idle" and not app.room.moving and s.invitation.is_empty():
		prompt_wait -= delta
		if prompt_wait<=0:
			prompt_wait = 130
			if not Studio.reason(s).is_empty() or DailyRhythm.quiet(s.pet,s._local_now()) or not Studio.known(s.pet,"paw"): return
			prompt_left = 5
			var with_bobik := offer_stay and Studio.known(s.pet,"stay")
			prompt = "stay" if with_bobik else "paw"
			shortcut.text = "Bobik?" if with_bobik else "Łapka?"
			shortcut.accessibility_name = "Poczekaj na Bobika" if with_bobik else "Podaj łapkę"
			app.room.play_clip("head_tilt_stand" if with_bobik else "give_paw")
			offer_stay = not offer_stay

func open(which := "home") -> void:
	var s := app.session
	if not s.active or s.suspended or app._dialog_open() or app.duet.visible or s.in_yard: return
	prior_focus = get_viewport().gui_get_focus_owner()
	if prior_focus: prior_focus.release_focus()
	owner_id = s.pet.pet_id
	file = s.storage.path
	pending_visit = false
	shortcut.hide()
	auto_greeting = false
	greeting = Studio.greeting(s)
	show()
	app._update_attention()
	menu(which)

func close() -> void:
	if not visible: return
	revision += 1
	hide()
	field.show_mode("")
	auto_greeting = false
	app._update_attention()
	if is_instance_valid(prior_focus) and prior_focus.is_visible_in_tree(): prior_focus.grab_focus()
	prior_focus = null
	app._refresh()

func _clear() -> void:
	revision += 1
	for child in contents.get_children():
		contents.remove_child(child)
		child.queue_free()
	buttons.clear()
	balloon.show()
	tabs.visible = not auto_greeting
	leave.text = "Pomiń" if auto_greeting else "Wróć"
	leave.accessibility_name = leave.text
	scroll.scroll_vertical = 0
	for i in 3:
		tabs.get_child(i).set_pressed_no_signal(page.trim_prefix("all_")==["home","training","scenes"][i])
	layout()

func _text(content: String, bold := false) -> Label:
	var label := app._label(content,19 if bold else 14,app.INK if bold else app.MUTED,true)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contents.add_child(label)
	return label

func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	contents.add_child(row)
	return row

func _add(id: String, text: String, action: Callable, strong := false, row: Container = contents) -> Button:
	var b := _button(text,action,strong)
	row.add_child(b)
	buttons[id] = b
	return b

func _blocked(why: String) -> void:
	_clear()
	title.text = "Chwila przerwy"
	cue.text = "Później też zdążymy"
	field.key = ""
	field.scene = ""
	field.show_mode("rest")
	_text(why,true)
	_add("care","Wróć do opieki",func(): close(); app._select_tab("care"),true)

func menu(which: String) -> void:
	page = which
	_clear()
	field.key = ""
	field.scene = ""
	field.crossed = false
	field.night = DailyRhythm.quiet(app.session.pet,app.session._local_now())
	field.show_mode(which)
	var why := Studio.reason(app.session)
	if not why.is_empty():
		_blocked(why)
		return
	var pet := app.session.pet
	cue.text = "Co dziś pokażemy?"
	if page=="scenes":
		title.text = "Nasze scenki"
		cue.text = "Bobik też ma swoją rolę!"
		var row := _row()
		_add("edit","Własny układ",_editor,false,row)
		if greeting!="":
			_add("off","Wyłącz powitanie",_forget,false,row)
			_text("Wita Cię „%s”." % Studio.SCENES[greeting][0])
		for id in Studio.SCENES: _scene_button(id)
		return
	var training := page.ends_with("training")
	var favorites := Studio.favorites(app.session)
	if page.begins_with("all_"):
		title.text = "Wszystkie sztuczki"
		_text("Wybierz ruch do ćwiczenia." if training else "Dotknij serca, żeby przypiąć sztuczkę w Domu.")
		for key in Studio.PILOTS + ["sit","come","lie","bark"]:
			var why_locked := TrainingSystem.unlock_reason(pet,key)
			var value := int(pet.skills[key].mastery)
			var action := ("Powtórz" if training else "Pokaż") if value>=100 else "Ćwicz · %d%%" % value
			if training and key=="sit": action = "Kliker"
			if why_locked!="": action = "Najpierw "+why_locked
			var row := _row()
			_add(key,TrainingSystem.LABELS[key]+"   ·   "+action,choose.bind(key,training),false,row)
			if not training:
				var pin := _add("pin_"+key,"",_pin.bind(key),false,row)
				pin.custom_minimum_size.x = 44
				pin.size_flags_horizontal = SIZE_SHRINK_END
				pin.accessibility_name = "Przypnij na początku · "+TrainingSystem.LABELS[key]
				pin.icon = GameIcons.texture("heart",Color("b12b55") if key in favorites else app.MUTED)
				pin.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				pin.expand_icon = true
				pin.add_theme_constant_override("icon_max_width",21)
				if key in favorites: pin.add_theme_stylebox_override("normal",app._style(Color("ffdadc"),14,6))
		return
	title.text = "Trening" if training else pet.pet_name+", pokaż!"
	if training: cue.text = "Poćwiczymy razem?"
	var bar := _row()
	var heading := app._label("Na dywanie",19,app.INK,true)
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.add_child(heading)
	_add("all","Wszystkie",menu.bind("all_"+page),false,bar)
	_cards(contents,training)
	var pick := Studio.suggestion(pet,app.session._local_now())
	if training or pick=="":
		var key := Studio.next_lesson(pet)
		if key!="": _add("next","Poćwicz „%s”" % TrainingSystem.LABELS[key],choose.bind(key,true),true)
		else: _add("next","Zagrajmy scenkę",menu.bind("scenes"),true)
	else:
		_scene_button(pick,true)

func _pin(key: String) -> void:
	if not Studio.pin(app.session,key):
		cue.text = "Zapis się nie udał."
		return
	menu("home")
	cue.text = "Na pierwszym miejscu!"

func _editor() -> void:
	var why := Routine.reason(app.session) if app.session.training_view_active else ""
	if Routine.known(app.session.pet).size()<3: why="Do pokazu poznaj trzy sztuczki na 50%."
	if why!="":
		cue.text = why
		return
	close()
	app._select_tab("training")
	app.duet.open_show()

func _forget() -> void:
	run.owner = owner_id
	run.file = file
	if run.remember(app.session,true):
		greeting = ""
		menu("scenes")
	else: cue.text = "Nie udało się zapisać."

func _scene_button(id: String, daily := false) -> void:
	var pet := app.session.pet
	var missing := Studio.missing(pet,id)
	var scene_name: String = Studio.SCENES[id][0]
	var moves := PackedStringArray()
	for key in Studio.SCENES[id][1]: moves.append(Studio.SHORT[key])
	var subtitle := "  →  ".join(moves)
	if missing!="": subtitle = "Dokończ „%s”" % TrainingSystem.LABELS[missing]
	if daily: subtitle = "Na dziś   ·   "+subtitle
	var b := _add(id,"",_scene.bind(id))
	b.custom_minimum_size.y = 61
	b.accessibility_name = scene_name+", "+subtitle
	var bg := Color("f1e9db") if missing!="" else Color("e9deff")
	if greeting==id: bg=Color("c9f3e5")
	b.add_theme_stylebox_override("normal",app._style(bg,16,2))
	b.texture_filter = TEXTURE_FILTER_NEAREST
	b.draw.connect(func(): Field.thumbnail(b,app.room.animator,Studio.SCENES[id][1][0],Vector2(29,51),0.72))
	for i in 2:
		var line := app._label(scene_name if i==0 else subtitle,15 if i==0 else 12,app.INK if i==0 else app.MUTED,true)
		line.clip_text = true
		line.set_anchors_preset(Control.PRESET_TOP_WIDE)
		line.offset_left = 64
		line.offset_top = 9+22*i
		b.add_child(line)

func choose(key: String, training: bool) -> void:
	var pet := app.session.pet
	var why := Studio.reason(app.session)
	if why!="":
		_blocked(why)
		return
	var required := TrainingSystem.unlock_reason(pet,key)
	if required!="":
		_clear()
		field.key = ""
		field.scene = ""
		field.show_mode("home")
		title.text = TrainingSystem.LABELS[key]
		cue.text = "Po kolei!"
		var first: String = TrainingSystem.PREREQUISITES.get(key,"sit")
		_text("Najpierw poćwiczmy „%s”." % TrainingSystem.LABELS[first],true)
		_text("Potrzebne opanowanie · "+required)
		_add("prerequisite","Ćwicz „%s”" % TrainingSystem.LABELS[first],choose.bind(first,true),true)
		_add("back","Wróć do wyboru",menu.bind(page))
		return
	lesson = training or not Studio.known(pet,key)
	if lesson: page="training"
	if lesson and key not in Studio.PILOTS:
		close()
		app._select_tab("training")
		app._choose_trick(key)
		return
	if not run.begin(app.session,key,lesson): return
	_begin()

func _scene(id: String, preview := false) -> void:
	var first := Studio.missing(app.session.pet,id)
	if first!="":
		choose(first,true)
		return
	lesson = false
	page = "scenes"
	if not run.begin(app.session,"",false,id,preview):
		_blocked(Studio.reason(app.session))
		return
	_begin()

func _encore() -> void:
	if field.finger!=-1 or field.mode not in ["gesture","reward","after"]: return
	if not run.begin_encore(app.session,field.key):
		_blocked(Studio.reason(app.session))
		return
	lesson = true
	_begin()

func _begin() -> void:
	photo_saved = false
	field.scene = run.scene
	field.crossed = false
	field.double_spin = false
	field.night = run.scene=="night" or DailyRhythm.quiet(app.session.pet,app.session._local_now())
	if run.scene=="star": app.session.sound_requested.emit("duo_chord_p")
	_step()

func _step(chosen := -1) -> void:
	_clear()
	var pet := app.session.pet
	var key: String = run.moves[run.step]
	var label: String = TrainingSystem.LABELS[key]
	var value := float(pet.skills[key].mastery)
	field.key = key
	var card := {}
	field.challenge.mirrored = false
	if run.encore_day>=0:
		field.challenge.route = run.encore_route()
		# Each roll starts at the end of the previous one.
		field.challenge.mirrored = (field.challenge.route==1)!=(run.step==1)
	elif run.practicing:
		card = Studio.challenge(app.session,key)
		field.challenge.route = card.next if chosen<0 else chosen
	elif key in Studio.Challenges.NAMES:
		field.challenge.route = star_round%3 if run.scene=="star" else 0
	field.trail = clampf((97.0-value)/50.0,0.0,1.0)
	field.crossing = 0 if value<50 else (1 if value<80 else variants%3)
	title.text = label
	if run.scene!="": title.text = Studio.SCENES[run.scene][0]
	if run.watching or (not lesson and run.scene=="") or key not in Studio.PILOTS:
		cue.text = label+"!"
		field.show_mode("auto")
		if key=="bark": app.session.sound_requested.emit("bark")
		_text(("Witaj w domu!" if auto_greeting else "Oglądasz naszą scenkę") if run.watching else "Popatrz na ten ruch!",true)
		_text("%s   ·   %d z %d" % [label,run.step+1,run.moves.size()] if run.scene!="" else "Za chwilę możesz pogłaskać pieska.")
		if not auto_greeting: _add("back","Wróć do wyboru",menu.bind(page))
		return
	field.show_mode("gesture")
	cue.text = CUES[key]
	if run.encore_day>=0:
		var variant_name: String = Studio.Challenges.NAMES[key][field.challenge.route]
		_text("Bis dnia   ·   %d z 3   ·   %s" % [run.step+1,variant_name],true)
		var best := Studio.daily_best(app.session,key,run.encore_day)
		_text("Gwiazdki   %d/9      Rekord dzisiaj   %d/9" % [run.total,best])
	elif run.scene!="": _text("%d z %d   ·   %s" % [run.step+1,run.moves.size(),label],true)
	elif run.learning:
		_text("Nauka   ·   %d%%" % int(value),true)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.value = value
		bar.custom_minimum_size.y = 8
		bar.add_theme_stylebox_override("fill",app._style(Color("178672"),6,0))
		bar.add_theme_stylebox_override("background",app._style(Color("e9decd"),6,0))
		contents.add_child(bar)
	elif run.practicing:
		var options := _row()
		var label_choice := app._label("Wybierz trasę" if key=="roll" else "Wybierz lot",18,app.INK,true)
		label_choice.size_flags_horizontal = SIZE_EXPAND_FILL
		options.add_child(label_choice)
		var button := _add("encore","Bis dnia ×3",_encore,true,options)
		button.accessibility_name = "Bis dnia, trzy ruchy z rzędu"
	else: _text("Powtórka" if lesson else "Zróbmy to razem!",true)
	if run.practicing: _routes(key,card.best)
	_text(INSTRUCTIONS[key])
	var row := _row()
	_add("demo","Zobacz jak",_demonstrate.bind(false),false,row)
	if run.encore_day>=0:
		_add("practice","Wróć do ćwiczeń",choose.bind(key,true),false,row)
	else:
		_add("assist","Z pomocą",_demonstrate.bind(true),true,row)
		if not run.practicing: _add("back","Wróć do wyboru",menu.bind(page))

func _routes(key: String, best: Array) -> void:
	var row := _row()
	for i in 3:
		var selected := field.challenge.route==i
		var b := _add("route%d"%i,"",_switch_route.bind(i),false,row)
		b.custom_minimum_size.y = 58
		var label: String = Studio.Challenges.NAMES[key][i]
		b.accessibility_name = "%s, rekord %d z 3%s" % [label,best[i],", wybrano" if selected else ""]
		b.texture_filter = TEXTURE_FILTER_NEAREST
		var style := app._style(Color(COLOURS[key]) if selected else Color("eeebf7"),14,0)
		if selected:
			style.set_border_width_all(2)
			style.border_color = Field.VIOLET
		for state in ["normal","hover"]: b.add_theme_stylebox_override(state,style)
		var name_label := app._label(label,14,app.INK,true)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
		name_label.offset_top = 6
		b.add_child(name_label)
		b.draw.connect(func(): Field.Props.rating(b,Vector2(b.size.x/2,39),best[i],21))

func _switch_route(idx: int) -> void:
	if field.mode!="gesture" or field.finger!=-1 or not run.practicing or idx==field.challenge.route: return
	_step(idx)

func _demonstrate(assist: bool) -> void:
	if field.mode not in ["gesture","demo"] or field.finger != -1: return
	if assist and run.encore_day>=0: return
	field.show_mode("assist" if assist else "demo")
	cue.text = "Razem!" if assist else "Śledź biały punkt"

func _performed() -> void:
	if not visible or field.mode!="bridge": return
	var s := app.session
	if not run.accept(s,run.step,field.key,field.challenge.route,field.score):
		if auto_greeting: close()
		else: _blocked(run.error if run.error!="" else "Spróbujmy jeszcze raz.")
		return
	if field.key=="stay":
		field.crossed = true
		if not run.watching: variants += 1
	if not run.finished:
		cue.text = "Wolna!" if field.key=="stay" else "Pięknie!"
		if run.encore_day>=0: cue.text = "Już %d z 9!" % run.total
		s.sound_requested.emit("duo_b" if run.step==1 else "duo_p")
		return
	if run.watching: _salute()
	else:
		if run.scene=="star": star_round += 1
		s.sound_requested.emit("duo_final" if run.scene=="star" or run.stars==3 or run.total==9 else "success")
		field.show_mode("reward")
		_rewards()

func _salute() -> void:
	_clear()
	field.show_mode("salute")
	cue.text = "Dobrze, że jesteś!" if auto_greeting else "Brawo!"
	_text("Witaj w domu!" if auto_greeting else "Tak Cię przywitamy.",true)
	if not auto_greeting:
		_add("replay","Obejrzyj ponownie",_scene.bind(run.scene,true))
		_add("back","Wróć do scenek",menu.bind("scenes"),true)

func _result() -> String:
	if run.encore_day>=0: return "Bis dnia   ·   %d/9" % run.total
	if run.scene!="": return "Dobranoc!" if run.scene=="night" else "Brawa dla duetu!"
	if run.mastered: return "Umiem „%s”!" % TrainingSystem.LABELS[field.key]
	if run.learning: return "Udało się!   ·   %d%%" % int(app.session.pet.skills[field.key].mastery)
	if field.double_spin: return "Podwójny obrót!"
	return ENDINGS.get(field.key,"Brawo!")

func _score_line() -> void:
	if run.encore_day>=0:
		if not run.saved: _text("Nie udało się zapisać wyniku bisu.")
		elif run.total==9: _text("Wszystkie gwiazdki! Bobik skacze z radości.")
		elif run.record: _text("Nowy rekord dnia!")
		else: _text("Twój rekord dzisiaj   ·   %d/9" % Studio.daily_best(app.session,field.key,run.encore_day))
		return
	if run.stars<0: return
	var bar := _row()
	var symbols := Control.new()
	symbols.texture_filter = TEXTURE_FILTER_NEAREST
	symbols.custom_minimum_size = Vector2(90,31)
	symbols.draw.connect(func(): Field.Props.rating(symbols,Vector2(45,15),run.stars,29))
	bar.add_child(symbols)
	var message := "Nowy rekord!" if run.record else "Ale frajda!"
	if run.stars==0: message = "Spróbuj po śladzie."
	if run.stars==3: message = "Wszystkie gwiazdki!"
	if not run.saved: message = "Nie zapisano wyniku."
	var text := app._label(message,14,app.INK,true)
	text.accessibility_name = "%d z 3. "%run.stars+message
	bar.add_child(text)

func _rewards() -> void:
	_clear()
	cue.text = "Wolna!" if field.key=="stay" and run.scene=="" else "Udało się!"
	_text(_result(),true)
	_score_line()
	_text("Dotknij głowy pieska lub wybierz nagrodę. Masz czas.")
	var row := _row()
	for kind in TYPES:
		var b := _add(kind,TYPES[kind],_reward.bind(kind),false,row)
		b.add_theme_font_size_override("font_size",13)
		for state in ["normal","hover","pressed"]:
			var shape := b.get_theme_stylebox(state)
			shape.content_margin_left = 2
			shape.content_margin_right = 2
		if kind=="pet": b.add_theme_stylebox_override("normal",app._style(Color("cef1e5"),14,2))
		elif app.session.pet.milestones.has("favorite_reward") and app.session.pet.favorite_reward==kind:
			b.add_theme_stylebox_override("normal",app._style(Color("ffe3ae"),14,2))
			b.accessibility_name += ", ulubiona nagroda"
	if run.scene!="": _finish_buttons()
	elif field.key in Studio.Challenges.NAMES:
		var actions := _row()
		_add("again",_again_label(),_again,true,actions)
		_add("back","Wybór sztuczek",menu.bind(page),false,actions)
	else: _add("back","Wróć do wyboru",menu.bind(page))

func _finish_buttons() -> void:
	var row := _row()
	var same := greeting==run.scene
	_add("remember","Wyłącz powitanie" if same else "Ustaw na powitanie",_remember,true,row)
	_add("watch","Obejrzyj",_scene.bind(run.scene,true),false,row)
	if run.scene=="photo" and not photo_saved: _add("photo","Zapisz w Albumie",_photo)

func _reward(kind: String) -> void:
	if field.mode!="reward": return
	if not run.give(app.session,kind):
		cue.text = "Nagroda musi poczekać."
		return
	field.answer = kind
	field.show_mode("after")
	_after()

func _after() -> void:
	_clear()
	cue.text = REPLIES[run.reward]
	_text(_result(),true)
	_score_line()
	if run.scene!="": _finish_buttons()
	else:
		var matched := ""
		for id in Studio.SCENES:
			if field.key in Studio.SCENES[id][1] and Studio.missing(app.session.pet,id)=="": matched = id; break
		if matched!="": _scene_button(matched)
		elif run.learning: _text("Postęp zapisany. Dokończymy, kiedy zechcesz.")
		else: _text("Miło spędzić chwilę razem.")
	var row := _row()
	_add("again",_again_label(),_again,false,row)
	_add("back","Scenki" if page=="scenes" else "Sztuczki",menu.bind(page),true,row)
	if run.reward=="play": _add("play_menu","Wybierz zabawę",_play)

func _again_label() -> String:
	if run.encore_day>=0: return "Powtórz bis"
	if run.scene=="" and field.key in Studio.Challenges.NAMES:
		if not lesson: return "Ćwicz palcem"
		if run.saved: return "Dalej · "+Studio.Challenges.NAMES[field.key][(field.challenge.route+1)%3]
	return "Jeszcze raz"

func _again() -> void:
	if run.encore_day>=0: _encore()
	elif run.scene!="": _scene(run.scene)
	elif field.key in Studio.Challenges.NAMES: choose(field.key,true)
	else: choose(field.key,lesson)

func _play() -> void:
	close()
	app._select_tab("care")
	app._show_play_menu()

func _remember() -> void:
	var clear := greeting==run.scene
	if not run.remember(app.session,clear):
		cue.text = "Nie udało się zapisać."
		return
	greeting = "" if clear else run.scene
	cue.text = "Powitanie wyłączone" if clear else "Tak Cię powitamy!"
	buttons.remember.text = "Ustaw na powitanie" if clear else "Wyłącz powitanie"
	buttons.remember.accessibility_name = buttons.remember.text

func _photo() -> void:
	if photo_saved or field.clean_photo or not run.finished or run.scene!="photo": return
	var attempt := revision
	field.clean_photo = true
	balloon.hide()
	field.canvas.queue_redraw()
	await RenderingServer.frame_post_draw
	if attempt!=revision or not visible or not run.belongs(app.session): return
	var image := get_viewport().get_texture().get_image()
	var viewport_box := field.canvas.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,Field.BASE)
	field.clean_photo = false
	balloon.show()
	if image==null or image.is_empty(): return
	var pixels := Vector2(image.get_size())/get_viewport().get_visible_rect().size
	var box := Rect2i(viewport_box.position*pixels,viewport_box.size*pixels).intersection(Rect2i(Vector2i.ZERO,image.get_size()))
	if not box.has_area(): return
	photo_saved = KeepsakeSystem.save_photo(app.session,image.get_region(box),app.session.pet.pet_name+" i Bobik · Rodzinne zdjęcie")
	if photo_saved: buttons.photo.hide()
	cue.text = "Zdjęcie w Albumie!" if photo_saved else "Sprawdź miejsce w Albumie."
