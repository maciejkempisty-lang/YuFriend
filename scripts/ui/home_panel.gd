extends Control

var app: GameUI
var s: GameSession
var g: SkillPlaySystem
var field := preload("res://scripts/ui/home_field.gd").new()
var card := Panel.new()
var title: Label
var heading: Label
var tip: Label
var record: Label
var instructions: Label
var help: Button
var leave: Button
var primary: Button
var extra: Button
var review: Button
var modes: Array[Button] = []
var last_safe: Rect2
var issue := ""
var cups := false
var laundry := false

func setup(ui: GameUI) -> void:
	app = ui
	s = app.session
	g = s.play
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(card)
	card.add_theme_stylebox_override("panel",app._surface(24,0))
	title = app._label("",21,app.INK,true)
	heading = app._label("",19,app.INK,true)
	tip = app._label("",14,app.MUTED,true)
	record = app._label("",14,app.MUTED,true)
	instructions = app._label("",16,app.INK)
	help = app._button("?",_help)
	help.accessibility_name = "Zasady zabawy"
	leave = app._button("×",close)
	leave.accessibility_name = "Zamknij zabawę"
	primary = app._button("",_primary,true)
	extra = app._button("",_extra)
	review = app._button("Pokaż trasę",_review)
	for item in [title,heading,tip,record,instructions,help,leave,primary,extra,review,field]:
		card.add_child(item)
	for i in 3:
		var b := app._button(g.MODES[i], _choose.bind(i))
		b.add_theme_font_size_override("font_size",14)
		card.add_child(b)
		modes.append(b)
	for item in [title,heading,tip,record,instructions]:
		item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if item != title: item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item.clip_text = true
	instructions.add_theme_stylebox_override("normal",app._style(Color("fff7e6"),16,16))
	leave.add_theme_font_size_override("font_size",17)
	field.setup(ui)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("241e3ba8"))

func open() -> void:
	cups = g.kind == "cups2"
	laundry = g.kind == "socks"
	title.text = g.display_name()
	issue = ""
	instructions.hide()
	field.show()
	field.finger = -1
	field.clock = 0.0
	show()
	_fit()
	_render()
	app._update_attention()

func close() -> void:
	if visible: s.cancel_touch_game()

func dismiss() -> void:
	if not visible: return
	field.finger = -1
	hide()
	app._update_attention()

func _setup_available() -> bool:
	return (g.phase == "ready" and g.rounds == 0) if cups or laundry else (g.phase == "pull" and g.tug_round == 0)

func _choose(index: int) -> void:
	if not _setup_available() or g.held or index == g.difficulty: return
	g.set_mode(index)
	g.home_best = g.HomeScores.read(s.storage.path,g.kind,index)
	s.pregame_idle = 0
	_render()

func _help() -> void:
	if g.held: return
	instructions.visible = not instructions.visible
	field.visible = not instructions.visible
	if instructions.visible:
		var name := s.pet.pet_name
		if laundry:
			instructions.text = "Połącz skarpetki z tym samym wzorem. Stuknij kolejno w obie lub przeciągnij jedną na drugą. %s czasem trzyma jedną w pyszczku.\n\nW Wyzwaniu wzory znikają w trzecim koszu, w trybie Mistrz w każdym. Pomyłka lub podgląd przerywa serię. Bez nich dostajesz gwiazdkę." % name
		elif cups:
			instructions.text = "Zapamiętaj ciastko. Stuknij „Tasuj”, śledź kubek i wskaż go palcem.\n\nWyzwanie dodaje serduszko. W finale %s wybiera ciastko dopiero po tasowaniu. W trybie Mistrz już od drugiej rundy.\n\nGwiazdka oznacza samodzielny sukces, serce wspólne odkrycie." % name
		else:
			instructions.text = "Pociągnij kółko w prawo. Gdy %s szarpie, trzymaj dalej. Puść przy ukłonie.\n\nWolisz stukać? Dotknij kółka i stuknij w planszę przy ukłonie.\n\nPierwszą próbę powtarzasz do skutku. Za reakcję poniżej pół sekundy dostajesz „W punkt!”." % name
		if not laundry and not OS.has_feature("mobile"):
			instructions.text += "\n\nKlawisze 1, 2 i 3 wybierają kubek." if cups else "\n\nMożesz też przytrzymać spację."
	_render()

func _replay(mode: int) -> void:
	var options := {"mode": mode, "tap": g.rope.tap}
	if cups: options.level = mini(4,g.level + (1 if g.success else 0))
	if not s.start_touch_game(g.kind,options):
		issue = s.play_readiness()
		if issue.is_empty(): issue = s.last_message
		_render()

func _primary() -> void:
	if g.held or instructions.visible: return
	if g.phase == "result": _replay(g.difficulty)
	elif cups or laundry: s.play_cue()
	_render()

func _extra() -> void:
	if g.held or instructions.visible: return
	if g.phase == "result": _replay(g.difficulty+1 if g.difficulty < 2 else 0)
	elif laundry: s.play_cue()
	elif not cups and g.phase == "pull": g.rope.tap = not g.rope.tap
	elif cups:
		match g.phase:
			"ready":
				if g.rounds == 0:
					var maximum := mini(4,g.best_record.score)
					g.select_cups(g.level-1 if g.level > 0 else maximum)
			"guess": s.play_cue()
			"between": _review()
	_render()

func _review() -> void:
	if not cups or g.held: return
	g.biscuits.toggle_review(g)
	_render()

func _fit() -> void:
	last_safe = app.safe_rect
	var width := minf(440,last_safe.size.x-12)
	var k := minf((width-20)/400,(last_safe.size.y-256)/428)
	var bottom := roundf(111+428*k)
	card.size = Vector2(width,bottom+134)
	card.position = (last_safe.get_center()-card.size*0.5).round()
	field.position = Vector2(roundf((width-400*k)/2),111)
	field.scale = Vector2.ONE*k
	var small := width < 360
	title.add_theme_font_size_override("font_size",17 if small else 21)
	heading.add_theme_font_size_override("font_size",17 if small else 19)
	tip.add_theme_font_size_override("font_size",13 if small else 14)
	record.add_theme_font_size_override("font_size",13 if small else 14)
	instructions.add_theme_font_size_override("font_size",13 if bottom < 453 else 15)
	for button in [extra,primary,review]:
		button.add_theme_font_size_override("font_size",13 if small else 15)
	_place(title,15,7,width-123,44)
	_place(help,width-106,7,44,44)
	_place(leave,width-55,7,44,44)
	for i in 3:
		_place(modes[i],10+i*(width-14)/3,59,(width-14)/3-6,44)
	_place(instructions,10,111,width-20,bottom-111)
	_place(heading,7,bottom+2,width-14,31)
	_place(tip,8,bottom+31,width-16,45)
	_place(review,width-133,59,121,44)

func _place(node: Control, x: float,y: float,w: float,h: float) -> void:
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)

func _process(delta: float) -> void:
	if not visible: return
	if not g.is_home_match():
		dismiss()
		return
	if app.safe_rect != last_safe: _fit()
	field.clock += delta
	if g.phase == "result":
		if cups and g.biscuits.reviewing: g.biscuits.advance_review(delta)
		else: g.elapsed += delta
	_render()

func _render() -> void:
	var w := card.size.x
	var y := card.size.y-56
	var final := g.phase == "result"
	var setup := _setup_available()
	var replay := cups and g.biscuits.reviewing
	var info := instructions.visible
	for i in 3:
		var b := modes[i]
		b.visible = setup and not info
		if not b.visible: continue
		if not b.has_meta("active") or b.get_meta("active") != (g.difficulty == i):
			var active := g.difficulty == i
			b.set_meta("active",active)
			b.add_theme_stylebox_override("normal",app._style(app.ACCENT if active else app.SOFT,14,6))
			b.add_theme_color_override("font_color",Color.WHITE if active else app.INK)
			b.add_theme_stylebox_override("hover",app._style(app.ACCENT if active else Color("e5dff9"),14,6))
			b.add_theme_color_override("font_hover_color",Color.WHITE if active else app.INK)
			b.add_theme_color_override("font_focus_color",Color.WHITE if active else app.INK)
			b.accessibility_name = g.MODES[i] + (" · wybrano" if active else "")
	help.disabled = g.held or replay or g.phase not in ["ready","guess","between","pull","result","match"]
	help.text = "OK" if info else "?"
	# Do not hide and re-show a pressed button during frame refresh.
	primary.visible = not info and not replay and (final or ((cups or laundry) and g.phase in ["ready","between"]))
	var offer_level := cups and setup and int(g.best_record.get("score",0)) > 0
	var offer_help := cups and g.phase == "guess" and g.eliminated < 0
	var peek := laundry and g.phase == "match" and g.socks.memory
	extra.visible = not info and (not final if replay else (final or offer_level or offer_help or peek or (not laundry and g.phase in ["pull","between"])))
	review.visible = cups and final and not info
	review.text = "Wróć" if replay else "Pokaż trasę"
	record.visible = not setup or info
	_place(record,10,59,w-(146 if review.visible else 20),44)
	var best := g.home_best
	var mode: String = g.MODES[g.difficulty]
	if laundry: record.text = "%s  ·  rekord serii %d/12" % [mode,best.run]
	elif cups: record.text = "%s · poziom %d/5" % [mode,g.level+1]
	else: record.text = "%s  ·  rekord serii %d/5" % [mode,best.run]
	if info:
		heading.text = "Jak się bawić?"
		tip.text = "Stuknij OK, żeby wrócić."
	elif replay:
		heading.text = "Tu jechało ciasteczko"
		tip.text = "Złoty ślad pokazuje drogę przysmaku."
		if not final:
			extra.text = "Wróć do wyniku"
	elif final:
		primary.text = "Jeszcze raz"
		extra.text = "Trudniejszy rewanż" if g.difficulty < 2 else "Spokojniej"
		if laundry:
			heading.text = "Wszystkie 12 par!"
			tip.text = "Najlepsza seria %d  ·  gwiazdki %d/3\n" % [g.score,g.stars]
			tip.text += "Stuknij w skarpetkę na głowie!" if g.socks.hat else "I ostatnia w koszu!"
		elif cups:
			heading.text = "Trzy na trzy!" if g.score == 3 else "Trafienia %d/3" % g.score
			tip.text = "Samodzielnie %d/3  ·  rekord %d/3\nNajlepsza seria bez pomocy %d" % [g.biscuits.solo,best.solo,best.run]
		else:
			heading.text = "Idealne zgranie! 5/5" if g.tug_good == 5 else "Udane wymiany %d/5" % g.tug_good
			tip.text = "Seria %d  ·  w punkt %d/5\nRekord celnych reakcji %d/5" % [g.rope.best_run,g.rope.precise,best.precise]
		if g.home_record_failed: tip.text = "Nie udało się zapisać wyniku."
		if not issue.is_empty(): tip.text = issue
	elif laundry: _socks()
	elif cups: _cups()
	else: _tug()
	if s.pregame_idle >= GameSession.PREGAME_WARNING:
		tip.text = "Czas na sen. Za chwilę wrócimy do legowiska."
	if primary.visible and extra.visible:
		var left := roundf((w-30)*(0.55 if final else 0.49))
		_place(extra,12,y,left,44)
		_place(primary,18+left,y,w-left-30,44)
	elif primary.visible: _place(primary,12,y,w-24,44)
	elif extra.visible: _place(extra,12,y,w-24,44)
	extra.accessibility_name = "Zmień poziom kubków. " + extra.text if offer_level else extra.text
	field.queue_redraw()

func _cups() -> void:
	var c := g.biscuits
	var item := "serduszko" if c.request == 1 else ("łapkę" if c.cookies.y != -1 else "ciasteczko")
	match g.phase:
		"ready":
			primary.text = "Tasuj"
			if g.rounds == 0:
				extra.text = "Poziom %d/5  ‹" % (g.level+1)
			heading.text = "Śledź oba ciastka!" if c.request < 0 else "Znajdź " + item + "!"
			tip.text = "Wybór po tasowaniu." if c.request < 0 else "Po tasowaniu stuknij w odpowiedni kubek."
			if g.rounds == 0 and g.home_mood in ["calm","sleepy"] and g.difficulty == 0: tip.text = "Dziś mam ochotę na spokojne tasowanie."
		"cover","shuffle":
			heading.text = "Zapamiętaj oba kubki" if c.request < 0 else "Śledź " + item
			tip.text = "Zamiana %d z %d" % [c.step+1,c.pairs.size()]
		"guess":
			heading.text = "Znajdź " + item + "!"
			tip.text = "Stuknij w kubek z przysmakiem." if g.eliminated == -1 else "Pusty kubek odpada. Zostały dwa!"
			extra.text = "Poproś o pomoc"
		"sniff":
			heading.text = "Węszę…"
			tip.text = "Zaraz znajdę pusty kubek."
		"reveal","between":
			heading.text = ("Razem się udało!" if g.assisted else "Jest! Brawo!") if c.last_hit else "Tutaj był przysmak!"
			tip.text = "Chrup, chrup!" if c.last_hit else "Zobacz, którędy jechało ciasteczko."
			if g.phase == "between":
				primary.text = "Dalej"
				extra.text = "Pokaż trasę"

func _tug() -> void:
	var r := g.rope
	match g.phase:
		"pull":
			extra.text = "Wolę przeciągać" if r.tap else "Wolę stukać"
			heading.text = "Stuknij w pleciony uchwyt" if r.tap else "Pociągnij kółko w prawo"
			tip.text = "Nawet gdy szarpnę, czekaj na ukłon."
			if g.tug_round == 0:
				tip.text = "Pierwszą próbę możesz powtarzać do skutku."
				if g.home_mood == "playful": tip.text = "Mam ochotę na psoty! Czekaj na ukłon."
				elif g.home_mood in ["calm","sleepy"] and g.difficulty == 0: tip.text = "Pobawmy się spokojnie. Poczekaj na ukłon."
		"drag":
			heading.text = "Dociągnij kółko do obrysu" if not r.tap else "Podnieś palec"
			tip.text = "Potem zaczekaj na ukłon."
		"hold":
			heading.text = "Wypatruj ukłonu"
			tip.text = "Szarpnięcie to jeszcze nie sygnał."
		"warning":
			heading.text = "Ukłon!"
			tip.text = "Stuknij w planszę." if r.tap else "Oderwij palec od ekranu."
		"reaction":
			if r.outcome == "hit":
				heading.text = "Świetnie! Seria %d" % r.combo if r.combo >= 2 else "W samą porę!"
				tip.text = "W punkt! Mniej niż pół sekundy." if r.sharp else "Świetnie się rozumiemy."
			else:
				heading.text = "Troszkę za wcześnie" if r.outcome == "early" else "Troszkę za późno"
				tip.text = "Podnieś palec, żeby wrócić." if g.held else "Spróbuj w chwili ukłonu."

func _socks() -> void:
	var pair := g.socks
	match g.phase:
		"ready":
			primary.text = "Zakryj wzory" if pair.memory else "Zaczynamy!"
			heading.text = "Zapamiętaj wzory" if pair.memory else "Znajdź dwie takie same!"
			tip.text = "Jedną mam w pyszczku!" if pair.carried >= 0 else "Stuknij w dwie lub przeciągnij jedną na drugą."
		"match":
			extra.text = "Podejrzyj wzory · przerwie serię" if pair.combo else "Podejrzyj wzory"
			heading.text = "Gdzie druga do pary?" if pair.selected >= 0 else "Połącz skarpetki w pary"
			tip.text = "Sprawdź też mój pyszczek!" if pair.carried >= 0 else "Seria %d  ·  bez pośpiechu" % pair.combo
		"roll":
			heading.text = "Do kosza!  Seria %d" % pair.combo if pair.combo > 1 else "Jest para!"
			tip.text = "Oddaję, oddaję!" if pair.carried in [pair.selected, pair.mate] else "Hop!"
		"mismatch":
			heading.text = "Dwa różne wzory"
			tip.text = "Spróbuj z inną skarpetką."
		"peek":
			heading.text = "Mała podpowiedź"
			tip.text = "Za chwilę wzory znów znikną."
		"between":
			primary.text = "Następny kosz"
			heading.text = "Kosz na gwiazdkę!" if pair.stars.back() else "Wszystkie w koszu!"
			tip.text = "A co, jeśli porwę jedną?"
