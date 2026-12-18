extends VBoxContainer

signal back
const Game := preload("res://scripts/systems/blanket_game.gd")
const GREEN := Color("117666")
const GOLD := Color("ffce59")
const INTRO := [
	"Przesuń palcem w górę. Oboje zrobią krok.",
	"Gloria czeka przed poduszką. Bobik może ją przeskoczyć.",
	"Czasem trzeba minąć kocyk, żeby wrócić na niego razem.",
	"Przy brzegu jedno z nich może zaczekać.",
	"Bobik ma daleko. Znajdź skrót przez poduszki."
]
var app: GameUI
var allowed: Callable
var game:=Game.new()
var field:=preload("res://scripts/ui/blanket_field.gd").new()
var play:=VBoxContainer.new()
var selector:=VBoxContainer.new()
var controls: Dictionary={}
var arrows: Array[Button]=[]
var levels: Array[Button]=[]
var heading: Label
var name_line: Label
var moves: Label
var status: Label
var tip: Label
var progress: Label
var pad:=HBoxContainer.new()
var arrow_styles: Dictionary={}
var lit_style: StyleBoxFlat

func _button(container: Container, id: String, caption: String, cb: Callable, primary:=false) -> Button:
	var btn:=app._button(caption,cb,primary)
	btn.accessibility_name=caption
	btn.add_theme_font_size_override("font_size",13)
	btn.name="Blanket_"+id
	controls[id]=btn
	container.add_child(btn)
	return btn

func _label(container: Container, caption: String, px: int, color: Color) -> Label:
	var label:=app._label(caption,px,color,true)
	container.add_child(label)
	return label

func setup(ui: GameUI, guard: Callable) -> void:
	app=ui
	allowed=guard
	add_theme_constant_override("separation",6)
	var header:=HBoxContainer.new()
	add_child(header)
	heading=_label(header,"Razem na kocyk!",17,app.INK)
	heading.size_flags_horizontal=SIZE_EXPAND_FILL
	heading.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	_button(header,"picker","Plansze",_select).size_flags_horizontal=SIZE_SHRINK_END
	_button(header,"leave","Wróć",_back).size_flags_horizontal=SIZE_SHRINK_END
	add_child(play)
	play.add_theme_constant_override("separation",6)
	var line:=HBoxContainer.new()
	play.add_child(line)
	name_line=_label(line,"",15,app.INK)
	name_line.size_flags_horizontal=SIZE_EXPAND_FILL
	name_line.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	moves=_label(line,"",14,app.MUTED)
	play.add_child(field)
	field.setup(app,game)
	field.direction.connect(_move)
	status=_label(play,"",14,GREEN)
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tip=app._label("",14,app.INK)
	tip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tip.custom_minimum_size.y=41
	play.add_child(tip)
	play.add_child(pad)
	pad.add_theme_constant_override("separation",7)
	arrows.resize(4)
	for d in [3,0,2,1]:
		var button:=_button(pad,"arrow"+str(d),"",_move.bind(d),true)
		button.custom_minimum_size.y=50
		button.accessibility_name="Ruch "+Game.WORDS[d]
		button.draw.connect(_arrow.bind(button,d))
		arrows[d]=button
	for mode in ["normal","hover","pressed"]:
		arrow_styles[mode]=arrows[0].get_theme_stylebox(mode)
	lit_style=app._style(GOLD,14,10)
	_button(play,"next","Kolejna plansza",_next,true).custom_minimum_size.y=50
	var tools:=HBoxContainer.new()
	play.add_child(tools)
	_button(tools,"undo","Cofnij",_undo)
	_button(tools,"hint","Podpowiedź",_hint).size_flags_stretch_ratio=1.28
	_button(tools,"reset","Od nowa",_reset)
	_make_selector()

func _make_selector() -> void:
	add_child(selector)
	selector.add_theme_constant_override("separation",9)
	progress=_label(selector,"",15,GREEN)
	progress.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var grid:=GridContainer.new()
	grid.columns=5
	grid.add_theme_constant_override("v_separation",6)
	grid.add_theme_constant_override("h_separation",6)
	selector.add_child(grid)
	for i in Game.count():
		var button:=_button(grid,"level"+str(i+1),str(i+1),_start.bind(i))
		button.add_theme_font_size_override("font_size",14)
		levels.append(button)
	_button(selector,"daily","Zagadka dnia",_daily,true)
	var desc:=_label(selector,"Gwiazdkę daje najkrótsza droga.",13,app.MUTED)
	desc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func _arrow(button: Button, d: int) -> void:
	var center:=button.size*0.5
	var arrow:=Vector2(Game.DIRECTIONS[d])*10
	var edge:=center+arrow
	var color:=app.INK if game.tip==d else Color.WHITE
	button.draw_line(center-arrow,edge,color,3.4,true)
	for side in [-1,1]:
		button.draw_line(edge,center+arrow*0.04+arrow.orthogonal()*side*0.96,color,3.4,true)

func fit(width: float, height: float) -> void:
	field.custom_minimum_size.y=clampf(minf(width,height-294),162,444)
	heading.add_theme_font_size_override("font_size",15 if width<323 else 18)
	name_line.add_theme_font_size_override("font_size",13 if width<323 else 15)
	moves.add_theme_font_size_override("font_size",13 if width<323 else 14)
	tip.add_theme_font_size_override("font_size",13 if width<323 else 14)

func open(path: String, daily: bool) -> void:
	game.file=path
	show()
	if daily: _daily()
	else: _start(maxi(0,Game.records(path).find(0)))

func _back() -> void:
	if selector.visible:
		_selector_visible(false)
		return
	back.emit()

func _selector_visible(showing: bool) -> void:
	selector.visible=showing
	play.visible=not showing
	controls.picker.visible=not showing
	heading.text="Wybierz planszę" if showing else "Razem na kocyk!"

func _select() -> void:
	if not allowed.call(): return
	var saved:=Game.records(game.file)
	var stars:=0
	var solved:=0
	for i in saved.size():
		var done:=saved[i]>0
		var perfect: bool=saved[i]==Game.Boards.CAMPAIGN[i][1]
		var btn:=levels[i]
		var active:=game.day<0 and i==game.index
		btn.text=str(i+1)+(" ★" if perfect else "")
		btn.accessibility_name="Plansza %d. "%(i+1)+Game.Boards.CAMPAIGN[i][0]+(". Rekord %d"%saved[i] if done else "")
		var style:=app._style(GOLD if perfect else (Color("cef1df") if done else app.SOFT),12,4)
		if active:
			style.set_border_width_all(2)
			style.border_color=app.ACCENT
		btn.add_theme_stylebox_override("normal",style)
		stars+=int(perfect)
		solved+=int(done)
	var today:=Game.new()
	today.begin(0,game.file,_today())
	controls.daily.text="Zagadka dnia"
	if today.best>0:
		controls.daily.text+="   ·   Rekord %d"%today.best+(" ★" if today.best==today.par else "")
	controls.daily.accessibility_name=controls.daily.text
	progress.text="Ukończone %d/%d   ·   ★ %d"%[solved,saved.size(),stars]
	_selector_visible(true)

func _today() -> int:
	return floori(app.session._local_now()/86400.0)

func _daily() -> void:
	_start(0,_today())

func _start(level: int, today: int=-1) -> void:
	if not allowed.call(): return
	_selector_visible(false)
	game.begin(level,game.file,today)
	field.start()
	_sync()

func _next() -> void:
	if not game.won(): return
	if game.day>=0: _daily()
	elif game.index+1==Game.count(): _select()
	else: _start(game.index+1)

func _reset() -> void:
	if not allowed.call(): return
	game.restart()
	field.start()
	_sync()

func _undo() -> void:
	if not allowed.call() or not game.undo(): return
	field.show_move(game.state,-1)
	_sync()

func _hint() -> void:
	if not allowed.call() or game.won(): return
	field._cancel()
	game.hint()
	_sync()

func _move(dir: int) -> void:
	if not allowed.call() or not play.visible or game.won(): return
	var old:=game.state
	var changed:=game.move(dir)
	field.show_move(old,dir)
	_sync()
	if not changed: return
	var s:=game.state
	var fx:="duo_p"
	if game.won(): fx="duo_final"
	elif s.w!=old.w: fx="duo_chord_p"
	elif s.y in game.tunnel and old.y!=s.y: fx="duo_chord_b"
	elif absi(s.y-old.y) in [2,10]: fx="duo_b"
	app.effects.play_effect(fx)

func _guide() -> String:
	var s:=game.state
	if game.index==0 and game.day<0 and s.x==11 and s.y==12: return "Jeszcze raz w górę i czas na drzemkę!"
	if s.x==game.goal.x or s.y==game.goal.y: return "Z kocyka można zejść i wrócić razem."
	if not s.w: return "Stańcie razem na żółtych guzikach. Każde na swoim znaku."
	if game.index<5 and game.day<0: return INTRO[game.index]
	if s.z>=0 and game.tunnel.is_empty(): return "Gloria pcha złotą poduszkę nosem. Bobik ją przeskakuje."
	if s.z>=0: return "Gloria pcha złotą poduszkę. Bobik zna skrót pod stołem."
	if not game.tunnel.is_empty(): return "Bobik wchodzi pod jeden stolik i wychodzi pod drugim."
	return "Droga wolna! Teraz razem na kocyk."

func _sync() -> void:
	var count:=game.history.size()
	var s:=game.state
	var finish:=game.won()
	var prefix:="Dziś" if game.day>=0 else "%d/%d"%[game.index+1,Game.count()]
	name_line.text=prefix+"  ·  "+game.title
	moves.text="Ruchy %d   ★ %d"%[count,game.par]
	if game.best>0 and not finish: moves.text="Ruchy %d  ·  Rekord %d   ★ %d"%[count,game.best,game.par]
	moves.accessibility_name="Ruchy %d. Minimum %d."%[count,game.par]
	field.accessibility_name="Piesek na polu %d, cel %d. Bobik na polu %d, cel %d."%[s.x+1,game.goal.x+1,s.y+1,game.goal.y+1]
	pad.visible=not finish
	controls.next.visible=finish
	controls.undo.disabled=count==0
	controls.hint.disabled=finish
	for d in 4:
		var btn:=arrows[d]
		for mode in arrow_styles:
			btn.add_theme_stylebox_override(mode,lit_style if game.tip==d else arrow_styles[mode])
		btn.queue_redraw()
	var puppy:=app.session.pet.pet_name
	if puppy.length()>10: puppy="Piesek"
	status.text=puppy+" na łapkę, Bobik na uszka."
	tip.text=_guide().replace("Gloria",puppy)
	if finish:
		var end:=game.index+1==Game.count()
		controls.next.text="Zagraj ponownie" if game.day>=0 else ("Wybierz planszę" if end else "Kolejna plansza")
		controls.next.accessibility_name=controls.next.text
		status.text="Idealnie! Najkrótsza droga." if count==game.par else "Są razem! Czas na drzemkę."
		tip.text="Ruchy %d  ·  Rekord %d  ·  Minimum %d"%[count,game.best,game.par]
		if game.previous_best>count and not game.record_error: status.text="Nowy rekord! Razem na kocyku."
		if game.record_error: tip.text="Nie udało się zapisać wyniku. Spróbuj jeszcze raz."
	elif game.tip>=0:
		status.text="Spróbuj "+Game.WORDS[game.tip]+"."
		tip.text="To jeden krok najkrótszej drogi z tego miejsca."
	elif field.last_dir>=0:
		var old:=field.origin
		if old==s: tip.text="Ups, ani kroku! Spróbuj w inną stronę."
		elif old.w!=s.w: tip.text="Klik! Bramka zostaje otwarta. Teraz na kocyk!"
		elif s.y in game.tunnel and s.y!=old.y: tip.text="Gdzie Bobik? A kuku! Już po drugiej stronie."
		elif old.x==s.x: tip.text=puppy+" czeka. Bobik daje susa!"
		elif old.y==s.y: tip.text="Bobik tupie łapką. Teraz czeka na pieska."
