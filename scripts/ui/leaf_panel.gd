extends Control

const Game := preload("res://scripts/systems/leaf_play.gd")
var app: GameUI
var game: Game
var field := preload("res://scripts/ui/leaf_field.gd").new()
var card := Panel.new()
var icon := TextureRect.new()
var title: Label
var heading: Label
var tip: Label
var distance: Label
var meter := ProgressBar.new()
var help: Button
var exit_button: Button
var again: Button
var fresh: Button
var instructions: Label
var last_safe: Rect2
var best := 0
var previous := 0
var issue := ""

func setup(ui: GameUI) -> void:
	app = ui
	game = app.session.play.leaves
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(card)
	card.add_theme_stylebox_override("panel",app._surface(24,0))
	icon.texture = preload("res://scripts/ui/leaf_art.gd").texture(0,0)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card.add_child(icon)
	title = app._label("Hop w liście!", 21, app.INK, true)
	help = app._button("?", _help)
	help.accessibility_name = "Zasady zabawy"
	exit_button = app._button("×", close)
	exit_button.accessibility_name = "Zakończ zabawę"
	exit_button.add_theme_font_size_override("font_size", 22)
	for item in [title, help, exit_button, field]: card.add_child(item)
	field.setup(app)
	distance = app._label("Zasięg ruchu",13,app.MUTED,true)
	meter.max_value = Game.REACH
	meter.show_percentage = false
	meter.add_theme_stylebox_override("background",app._style(app.SOFT,5,0))
	meter.add_theme_stylebox_override("fill",app._style(Color("8461d9"),5,0))
	heading = app._label("",17,app.INK,true)
	tip = app._label("",14,app.MUTED)
	again = app._button("",_advance,true)
	fresh = app._button("Nowy układ", _replay.bind(true))
	for item in [distance,meter,heading,tip,again,fresh]: card.add_child(item)
	for text in [heading,tip]:
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for text in [heading,tip,title,distance]: text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	instructions = app._label("",16,app.INK)
	instructions.add_theme_stylebox_override("normal",app._style(Color("fff7e6"),16,18))
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instructions.clip_text = true
	instructions.mouse_filter = MOUSE_FILTER_STOP
	instructions.text = "Zgarnij przynajmniej dwa liście jednym ruchem. Puść palec, a Gloria wskoczy w stertę.\n\nPasek mierzy drogę od pierwszego liścia. Możesz się zatrzymać i poczekać na wiatr.\n\nZłoty liść daje 3 pkt. Cele kolejnych skoków to 5, 7 i 9 pkt."
	if not OS.has_feature("mobile"): instructions.text += "\n\nNa klawiaturze użyj strzałek i przytrzymaj spację."
	card.add_child(instructions)
	hide()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("241e3ba8"))

func open() -> void:
	app.yard_menu.close()
	best = app.session.play.best_record.score
	show()
	_begin_jump()
	app._update_attention()

func _begin_jump() -> void:
	issue = ""
	instructions.hide()
	field.show()
	field.reset()
	_fit()
	_render()

func close() -> void:
	if visible: app.session.cancel_touch_game()

func dismiss() -> void:
	if not visible: return
	field.stop()
	previous = 0
	hide()
	app._update_attention()

func _help() -> void:
	if field.finger != -1: return
	instructions.visible = not instructions.visible
	field.visible = not instructions.visible
	_fit()

func _advance() -> void:
	if game.phase != "done": return
	if game.stage == 2:
		_replay(false)
		return
	game.next_jump()
	_begin_jump()

func _replay(new_layout: bool) -> void:
	if game.phase != "done" or game.stage != 2: return
	var old := game.points
	var options := {} if new_layout else {"layout":game.layout_seed}
	if app.session.start_touch_game("leaves", options):
		previous = 0 if new_layout else old
	else:
		issue = app.session.play_readiness()

func _fit() -> void:
	last_safe = app.safe_rect
	var width := minf(440, last_safe.size.x-12)
	var s := minf((width-20)/Game.FIELD.x, (last_safe.size.y-194)/Game.FIELD.y)
	s = maxf(s,0.5)
	var bottom := roundf(62+Game.FIELD.y*s)
	card.size = Vector2(width, bottom+120)
	card.position = (last_safe.get_center()-card.size*0.5).round()
	field.position = Vector2(roundf((width-Game.FIELD.x*s)/2),62)
	field.scale = Vector2.ONE*s
	_place(icon,14,12,35,35)
	_place(title,55,7,width-170,44)
	_place(help,width-107,8,44,44)
	_place(exit_button,width-56,8,44,44)
	_place(instructions,10,62,width-20,bottom-62)
	_place(distance,17,bottom+4,104,30)
	_place(meter,119,bottom+15,width-137,10)
	_place(fresh,12,bottom+63,width*0.48-15,46)
	var compact := width < 360
	title.add_theme_font_size_override("font_size",18 if compact else 21)
	heading.add_theme_font_size_override("font_size",15 if compact else 17)
	tip.add_theme_font_size_override("font_size",13 if compact else 14)
	instructions.add_theme_font_size_override("font_size",14 if bottom < 458 else 16)

func _place(node: Control, x: float, y: float, w: float, h: float) -> void:
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)

func _process(delta: float) -> void:
	if not visible: return
	if app.safe_rect != last_safe: _fit()
	if app.session.play.kind != "leaves":
		dismiss()
		return
	if app.session.play.phase == "result": game.age += delta
	field.update_view(delta)
	_render()

func _render() -> void:
	var done := game.phase == "done"
	var final := done and game.stage == 2
	var w := card.size.x
	var bottom := card.size.y - 120
	help.disabled = game.phase in ["drag","rush"] or done
	help.text = "OK" if instructions.visible else "?"
	again.visible = done
	fresh.visible = final
	meter.visible = not done
	distance.visible = not done
	meter.value = game.remaining
	_place(heading,6,bottom+(3 if done else 36),w-12,27)
	_place(tip,10,bottom+(29 if done else 63),w-20,32 if done else 43)
	if done:
		_place(again,w*0.48+4 if final else 12,bottom+63,w*0.52-16 if final else w-24,46)
		again.text = ["Drugi skok", "Ostatni skok", "Jeszcze raz"][game.stage]
		heading.text = ("Jest gwiazdka!  ·  %d pkt" if game.earned.back() else "Skok na %d pkt") % game.score
		tip.text = "Stuknij w listek na głowie Glorii." if field.extra < 0 else "Listek odleciał!"
		if final:
			heading.text = "%d pkt  ·  Gwiazdki %d/3" % [game.points, game.earned.count(true)]
			var record: int = app.session.play.best_record.score
			tip.text = "Nowy rekord!" if record > best else "Rekord %d pkt" % record
			if previous > 0: tip.text += "  ·  %+d pkt od ostatniej gry" % (game.points-previous)
			elif field.extra < 0: tip.text += "  ·  Stuknij w listek!"
			if record < game.points: tip.text = "Rekord nie został zapisany."
			if not issue.is_empty(): tip.text = issue
	elif instructions.visible:
		heading.text = "Trzy skoki, trzy gwiazdki"
		tip.text = "Stuknij OK, żeby wrócić na podwórko."
	elif game.phase == "ready":
		heading.text = ["Zgarnij 5 liści jednym ruchem","Złoty liść jest wart 3 pkt","Poczekaj na podmuch"][game.stage]
		tip.text = ["Puść palec, a Gloria wskoczy w stertę.","Zbierz 7 pkt i puść palec, żeby zdobyć gwiazdkę.","Zbierz 9 pkt. Wiatr podsuwa liście pod palec."][game.stage]
		if game.retry:
			heading.text = "Połącz przynajmniej dwa liście"
			tip.text = "Spróbuj jeszcze raz. Skok wciąż przed Tobą!"
	elif game.phase == "drag":
		if game.remaining <= 0:
			heading.text = "Puść palec!"
			tip.text = "Tu wyląduje Gloria." if game.gathered.size() >= 2 else "Za mało liści. Możesz spróbować jeszcze raz."
		elif game.score >= game.goal():
			heading.text = "Gwiazdka jest Twoja!"
			tip.text = "Puść palec lub zgarnij jeszcze kilka liści."
		elif game.gathered.size() < 2:
			heading.text = "Przesuń po kolejnych liściach"
			tip.text = "Pasek skraca się dopiero od pierwszego liścia."
		else:
			heading.text = "Do gwiazdki jeszcze %d pkt" % (game.goal()-game.score)
			tip.text = "Możesz już puścić albo powiększyć stertę."
	else:
		heading.text = "Ale sterta!" if game.earned.back() else "Gloria już biegnie!"
		tip.text = "Złoty liść dodał 3 pkt." if game.gathered.any(func(leaf): return leaf.color == 4) else ""
