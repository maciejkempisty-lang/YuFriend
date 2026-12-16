extends Control

const N := preload("res://scripts/systems/neighborhood.gd")
const Round := preload("res://scripts/systems/team_round.gd")
const Field := preload("res://scripts/ui/club_field.gd")
const GUESTS := {"sit": "post", "paw": "post", "stay": "figa", "come": "cat", "bow": "figa", "bark": "gardener", "spin": "figa", "lie": "luna", "roll": "bruno"}
const INTRO := {
	"relay": "Obserwuj pieska. Zmieńcie się przy piłce i podaj do obręczy.",
	"mirror": "Zapamiętaj pokaz, potem odtwórz ruchy w tej samej kolejności.",
	"race": "Wybierz drogę lub skocz przy płotku. W szybkim tempie traf w zieloną strefę.",
	"trail": "Znajdź trzy kolejne ślady. Bruno potrafi wskazać trop.",
	"seek": "Na zmianę szukajcie się w krzakach. Słuchaj i obserwuj liście.",
	"rope": "Pociągnij i poluzuj, kiedy pasek zrobi się zielony. Pięć wymian."
}
var app: GameUI
var run: Round
var panel := PanelContainer.new()
var rows := VBoxContainer.new()
var field := Field.new()
var scroll := ScrollContainer.new()
var grid := GridContainer.new()
var title: Label
var hint: Label
var subtitle: Label
var leave: Button
var tempo: Button
var back: Button
var page := ""
var who := ""
var game := ""
var command := ""
var return_page := ""
var directory := false
var calm := true
var swapped := false
var current := ""
var revision := 0
var heard := 0
var owner_id := ""
var path := ""
var buttons := {}
var last_safe := Rect2()
var original_focus: Control

func setup(parent: GameUI) -> void:
	app = parent
	run = app.session.club
	hide()
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(panel)
	panel.add_theme_stylebox_override("panel", app._style(app.CREAM, 23, 12))
	panel.add_child(rows)
	# Wrapped text is measured after the container gets its actual width.
	panel.minimum_size_changed.connect(_fit, CONNECT_DEFERRED)
	rows.add_theme_constant_override("separation", 7)
	var header := HBoxContainer.new()
	rows.add_child(header)
	title = app._label("", 18, app.INK, true)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(title)
	leave = app._button("Zakończ", close)
	leave.size_flags_horizontal = SIZE_SHRINK_END
	leave.add_theme_font_size_override("font_size", 13)
	header.add_child(leave)
	rows.add_child(field)
	field.run = run
	subtitle = app._label("", 14, app.GREEN, true)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(subtitle)
	hint = app._label("", 14)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(0, 40)
	rows.add_child(hint)
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows.add_child(scroll)
	grid.columns = 2
	grid.size_flags_horizontal = SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	var foot := HBoxContainer.new()
	rows.add_child(foot)
	back = app._button("Wróć", _back)
	tempo = app._button("Spokojnie", _tempo)
	for b in [back, tempo]:
		b.add_theme_font_size_override("font_size", 14)
		foot.add_child(b)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("1b352d99"))

func _fit() -> void:
	if not visible: return
	var safe := app.safe_rect
	last_safe = safe
	var w := minf(480, safe.size.x - 16)
	var h := minf(724, safe.size.y - 16)
	var play := page == "round"
	var reserve := 380
	if play and game != "mirror":
		reserve = 342 if game in ["lesson", "seek", "trail", "race"] else 298
	var view_h := minf(w * 0.68, clampf(h - reserve, 128, 300 if play else 212))
	if play: h = minf(h, view_h + reserve + 22)
	field.custom_minimum_size.y = view_h
	panel.position = (safe.get_center() - Vector2(w, h) * 0.5).round()
	panel.size = Vector2(w, h)
	if h < 450:
		field.custom_minimum_size.y = minf(104, h * 0.30) if play else 0.0
		field.visible = play
	else: field.show()

func open(academy := false, friend_id := "") -> void:
	var s := app.session
	if visible or not s.active or s.busy(false) or s.suspended or app.duet.visible: return
	var reason := Round.blocked(s)
	if not reason.is_empty():
		s.say(reason)
		return
	if academy and not (s.training_view_active or s.in_yard): return
	if not academy and not s.in_yard: return
	owner_id = s.pet.pet_id
	path = s.storage.path
	original_focus = get_viewport().gui_get_focus_owner()
	if is_instance_valid(original_focus): original_focus.release_focus()
	if s.visitors.active(): s.visitors.finish(s, "Czas pobawić się razem.")
	s._cancel_invitation()
	s.player_activity()
	heard = run.cue_event
	directory = academy
	who = friend_id
	field.outside = s.in_yard
	page = "academy" if academy else ("friend" if friend_id in N.ALL else "hub")
	if page == "hub": who = ""
	calm = true
	swapped = false
	show()
	move_to_front()
	app._update_attention()
	_menu()

func close() -> void:
	if not visible: return
	field.reset_input()
	run.abort(app.session)
	field.guest.present("")
	hide()
	page = ""
	app._update_attention()
	if is_instance_valid(original_focus) and original_focus.is_visible_in_tree(): original_focus.grab_focus()
	app._refresh()

func _clear() -> void:
	revision += 1
	buttons.clear()
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	scroll.scroll_vertical = 0
	grid.columns = 2
	subtitle.text = ""
	hint.text = ""
	tempo.hide()
	back.text = "Wróć"
	back.show()


func _add(key: String, text: String, primary := false) -> Button:
	var b := app._button(text, _pick.bind(key, revision), primary)
	b.add_theme_font_size_override("font_size", 14 if grid.columns < 3 else 13)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.accessibility_name = text.replace("\n", ". ")
	b.custom_minimum_size.y = 48 if not text.contains("\n") else 58
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		if not b.has_theme_stylebox_override(state): continue
		var style := b.get_theme_stylebox(state)
		style.content_margin_top = 5
		style.content_margin_bottom = 5
		style.content_margin_left = 5
		style.content_margin_right = 5
	grid.add_child(b)
	buttons[key] = b
	return b

func _menu() -> void:
	_clear()
	var pet := app.session.pet
	field.preview = who
	match page:
		"hub":
			title.text = "Znajomi"
			back.text = "Do zabaw"
			var best := N.favorite(pet)
			field.preview = best if not best.is_empty() else "figa"
			subtitle.text = "Przy płocie"
			hint.text = "Wybierz przyjaciela lub zaproś go do wspólnej gry."
			_add("games", "Wspólne gry", true)
			_add("academy", "Akademia")
			for key in N.ALL:
				_add(key, N.NAMES[key] + "\n" + N.LEVELS[N.level(pet, key)])
		"friend":
			title.text = N.NAMES[who]
			subtitle.text = N.describe(pet, who)
			hint.text = N.BIO[who]
			_add("meet", {"figa": "Przywitaj się", "luna": "Odpocznijcie", "bruno": "Znajdź skarb", "post": "Odbierz paczkę", "gardener": "Posadź kwiat", "cat": "Poczekaj obok", "bird": "Powtórz rytm", "butterfly": "Śledź motyla"}[who], true)
			var key: String = N.SCENARIOS[who]
			if key in N.COMMANDS or TrainingSystem.unlock_reason(pet, key).is_empty():
				_add("scenario", "Ćwicz · " + str(N.COMMANDS.get(key, TrainingSystem.LABELS.get(key, ""))))
			if who in N.DOGS:
				for k in N.LIKES[who]: _add(k, N.GAMES[k])
			if N.level(pet, who) >= 4: _add("ritual", N.RITUALS[who])
		"games":
			title.text = "Wspólne gry"
			field.preview = "bruno"
			subtitle.text = "Dwa pieski, jedna drużyna"
			hint.text = "Wybierz zabawę. Potem zdecydujesz, kogo zaprosić."
			for key in N.GAMES:
				var rec := N.record(pet, key)
				_add(key, N.GAMES[key] + ("\nRekord %d/5" % rec.best if rec.plays > 0 else ""))
		"partner":
			title.text = N.GAMES[game]
			subtitle.text = "Z kim zagramy?"
			hint.text = INTRO[game]
			field.preview = "figa"
			for dog in N.DOGS: _add(dog, N.NAMES[dog] + "\n" + {"figa": "Szybka", "bruno": "Dobry nos", "luna": "Spokojna"}[dog])
		"ready":
			title.text = N.GAMES[game]
			subtitle.text = pet.pet_name + " i " + N.NAMES[who] + " · poziom %d" % N.record(pet, game).level
			hint.text = INTRO[game]
			grid.columns = 1
			_add("start", "Zaczynamy", true)
			if game in ["relay", "mirror", "seek"]:
				_add("turn", "Zamień role" if not swapped else "Przywróć role")
				if swapped: hint.text = {"mirror": "Ty wybierasz sztuczki, a drugi pies je powtarza.", "seek": "Najpierw chowasz swojego pieska.", "relay": "Zmieniamy kolejność przy piłce."}[game]
			tempo.show()
			_tempo_label()
		"academy", "advanced":
			title.text = "Akademia"
			field.preview = "luna" if app.session.in_yard else ""
			subtitle.text = "Nowe komendy" if page == "academy" else "Znane sztuczki w praktyce"
			hint.text = "Najpierw ćwicz z pomocą, potem samodzielnie. Na końcu połącz dwa ruchy."
			_add("academy", "Nowe komendy", page == "academy")
			_add("advanced", "Sytuacje", page == "advanced")
			var list: Array = N.COMMANDS.keys() if page == "academy" else PetState.TRICK_KEYS
			for key in list:
				var unlocked: bool = key in N.COMMANDS or TrainingSystem.unlock_reason(pet, key).is_empty()
				var value := N.stage(pet, key)
				var info: String = N.STAGES[maxi(0, value - 1)] if value > 0 else "Zacznij"
				if not unlocked: info = TrainingSystem.unlock_reason(pet, key)
				var label := str(N.COMMANDS.get(key, TrainingSystem.LABELS.get(key, "")))
				_add("learn_" + key, label + "\n" + info).disabled = not unlocked
			if directory: back.text = "Do treningu"
	_fit()

func _tempo_label() -> void:
	tempo.text = "Spokojnie ↻" if calm else "Wyzwanie ↻"
	tempo.accessibility_name = "Zmień tempo. Teraz " + tempo.text

func _tempo() -> void:
	if page != "ready": return
	calm = not calm
	_tempo_label()
	hint.text = "Bez limitu czasu. Podpowiedzi zostaną na planszy." if calm else "Szybsze tempo. Uważaj na krótkie sygnały."

func _back() -> void:
	match page:
		"hub":
			close()
			app._show_play_menu()
			return
		"academy", "advanced":
			if directory:
				close()
				return
			page = "hub"
		"friend", "games": page = "hub"
		"partner": page = "games"
		"ready": page = return_page
		"round":
			field.reset_input()
			run.abort(app.session)
			page = return_page if not game in N.GAMES else "ready"
			if page == "academy" or page == "advanced": who = ""
			app._refresh()
	if page == "hub": who = ""
	_menu()

func _pick(key: String, stamp: int) -> void:
	if stamp != revision or not visible: return
	if page == "round":
		if key == "praise":
			run.praise(app.session)
		elif key in ["again", "swap"]:
			if key == "swap": swapped = not swapped
			_start()
			return
		else: run.choose(key)
		_sync()
		return
	if key in ["games", "advanced", "academy"]:
		page = key
		if key == "games": who = ""
	elif key in N.ALL:
		who = key
		if page == "partner":
			calm = who == "luna" or calm
			return_page = "partner"
			page = "ready"
		else: page = "friend"
	elif key in N.GAMES:
		game = key
		swapped = false
		command = ""
		if page == "friend":
			page = "ready"
			return_page = "friend"
		else: page = "partner"
	elif key == "turn":
		swapped = not swapped
	elif key == "start":
		_start()
		return
	elif key in ["meet", "ritual", "scenario"] or key.begins_with("learn_"):
		return_page = page
		game = "lesson" if key == "scenario" or key.begins_with("learn_") else key
		swapped = false
		command = ""
		if key == "scenario": command = N.SCENARIOS[who]
		if key.begins_with("learn_"):
			command = key.trim_prefix("learn_")
			who = N.MENTORS.get(command, GUESTS.get(command, "figa"))
		_start()
		return
	_menu()

func _start() -> void:
	var s := app.session
	var blocked := Round.blocked(s)
	if not blocked.is_empty():
		if run.phase == "result": run.result = blocked
		hint.text = blocked
		return
	if not run.start(s, game, who, calm, command, swapped):
		hint.text = "Dokończmy poprzednią czynność."
		return
	page = "round"
	field.reset_input()
	field.last_clip = ""
	current = ""
	_sync()
	_fit()

func _sync() -> void:
	var state := "%s/%s/%d/%d/%d/%s" % [run.phase, run.motion, run.turn, run.index, run.shown, run.lesson.key]
	if run.cue_event != heard:
		heard = run.cue_event
		app.effects.play_effect("brush")
	hint.text = run.hint()
	if state == current: return
	current = state
	_clear()
	title.text = run.caption()
	subtitle.text = app.session.pet.pet_name + " i " + str(N.NAMES[who])
	if run.game == "lesson":
		var value := run.lesson.stage
		subtitle.text = "Akademia · " + N.STAGES[mini(3, value)]
		if run.lesson.chain: subtitle.text += " · %d/2" % (2 if run.lesson.combined else 1)
	hint.text = run.hint()
	back.text = "Wróć"
	var choices: Array = []
	match run.phase:
		"greet": choices = [["bow", "Ukłon"], ["sit", "Spokojny siad"]]
		"free", "rush": choices = [["stay", "Zostań"], ["go", "Biegnij"]]
		"bring": choices = [["come", "Przyjdź"]]
		"pass": choices = [["assist", "Podaj z pomocą"]]
		"search", "cover", "scent", "flower", "seed":
			for i in 3: choices.append([str(i), Round.SECTIONS[i]])
		"pull", "relax": choices = [["pull", "Pociągnij"], ["relax", "Poluzuj"]]
		"imitate", "lead":
			for k in Round.MIRROR:
				if run.phase == "lead" and k in run.sequence: continue
				choices.append([k, TrainingSystem.LABELS[k]])
			if run.phase == "imitate": choices.append(["replay", "Pokaż znów"])
		"race": choices = [["left", "W lewo"], ["jump", "Skocz"], ["right", "W prawo"]]
		"lesson":
			for k in run.lesson.options: choices.append([k, TrainingSystem.LABELS[k]])
			choices.append(["assist", "Z pomocą"])
		"parcel": choices = [["sit", "Siad"]]
		"accept": choices = [["take", "Odbierz paczkę"]]
		"rest": choices = [["lie", "Połóż się obok"]]
		"bow": choices = [["bow", "Ukłon"]]
		"cat": choices = [["wait", "Poczekaj spokojnie"]]
		"water": choices = [["water", "Podlej sadzonkę"]]
		"song": choices = [["beat", "Stuknij"]]
		"praise": choices = [["praise", "Pochwal"]]
		"result":
			choices = [["again", "Jeszcze raz"]]
			if game in ["mirror", "relay", "seek"]: choices.append(["swap", "Zamień role"])
	if run.phase in ["race", "pull", "relax", "scent", "search"] and not run.calm:
		choices.append(["help", "Zwolnij"])
	grid.columns = 1 if choices.size() < 2 else (3 if choices.size() == 3 or (choices.size() == 6 and app.safe_rect.size.x >= 370) else 2)
	for pair in choices:
		_add(pair[0], pair[1], choices.size() == 1 or pair[0] == "again")
	_fit()

func _process(_delta: float) -> void:
	if not visible: return
	var s := app.session
	if not s.active or s.suspended or s.pet.pet_id != owner_id or s.storage.path != path or s.is_sleeping() or not s.writable or not app.app_foreground or (not s.in_yard and not s.training_view_active) or DailyRhythm.should_sleep(s.pet, s._local_now()):
		close()
		return
	if last_safe != app.safe_rect: _fit()
	if page == "round":
		if run.phase.is_empty():
			close()
			return
		_sync()
