extends Control

const N := preload("res://scripts/systems/neighborhood.gd")
const Growth := preload("res://scripts/systems/social_growth.gd")
const Friends := preload("res://scripts/systems/friend_memories.gd")
const Pair := preload("res://scripts/systems/duo_adventure.gd")
const Round := preload("res://scripts/systems/team_round.gd")
const Trio := preload("res://scripts/systems/pack_round.gd")
const TEAMS := [["figa","bruno"],["figa","luna"],["bruno","luna"]]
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
var second := ""
var team_page := ""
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
var casual := false
var shot_taken := false
var shot_notice := ""
var melody := AudioStreamPlayer.new()
var last_beat := -1
var notes := {}
var dancing := false

func setup(parent: GameUI) -> void:
	app = parent
	add_child(melody)
	melody.volume_db = -12.0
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
	if play and game not in ["mirror","roam"]:
		reserve = 356 if game in ["lesson","seek","trail","race","story"] or grid.get_child_count() > grid.columns or game in Growth.EXTRAS else 298
	if play and game in Trio.INTRO: reserve = 388 if game == "pack" or grid.get_child_count() > 4 else 355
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
	second = ""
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
	_stop_music()
	field.guest.present("")
	field.buddy.present("")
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

func _note(text: String) -> void:
	var note := app._label(text,14)
	note.size_flags_horizontal = SIZE_EXPAND_FILL
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	grid.add_child(note)

func _menu() -> void:
	_clear()
	var pet := app.session.pet
	field.preview = who
	field.companion = ""
	match page:
		"hub":
			title.text = "Znajomi"
			back.text = "Do zabaw"
			var best := N.favorite(pet)
			field.preview = best if not best.is_empty() else "figa"
			subtitle.text = "Przy płocie"
			hint.text = "Wybierz przyjaciela lub zaproś go do wspólnej gry."
			_add("trios","W trójkę",true)
			_add("games", "Wspólne gry")
			_add("stories","Historie")
			_add("yard","Swobodna zabawa")
			_add("academy", "Akademia")
			_add("gardener","Ogrodniczka\nNasz ogródek")
			for key in N.ALL:
				if key == "gardener": continue
				_add(key, N.NAMES[key] + "\n" + N.LEVELS[N.level(pet, key)])
		"friend":
			title.text = N.NAMES[who]
			subtitle.text = N.describe(pet, who)
			var rel := Growth.relation(pet, who)
			hint.text = N.BIO[who]
			if not rel.is_empty():
				var last: String = rel.get("last", "")
				if last in N.games(): hint.text = "Pamięta ostatnią zabawę · " + N.title(last)
				if who == "gardener" and rel.has("flower"): hint.text = "Ostatnio rozkwitł " + ["żółty tulipan.", "różowy kwiat.", "niebieski len."][int(rel.flower)]
			var reply := Friends.reply(pet,who)
			if not reply.is_empty(): hint.text = reply
			if who == "gardener": _add("garden","Nasz ogródek",true)
			if who in N.DOGS:
				var chosen := Growth.preference(pet, who)
				_add("offer", "Zaproszenie\n" + N.title(chosen), true)
				if chosen != "roam": _add("roam", "Swobodna zabawa")
			if who in Growth.STORIES:
				var part := Growth.chapter(pet, who)
				_add("story", "Historia\n" + ("Ukończona" if part >= 3 else "Rozdział %d" % (part+1))).disabled = part >= 3
			if who in Friends.TALES: _add("outing_"+who,Friends.TALES[who].title)
			_add("bond", "Nasza przyjaźń")
			_add("meet", {"figa": "Przywitaj się", "luna": "Odpocznijcie", "bruno": "Znajdź skarb", "post": ("Pomóż w dostawie" if Friends.path(pet,who)>=0 else "Odbierz paczkę"), "gardener": "Posadź kwiat", "cat": ("Oddaj kłębek" if Friends.path(pet,who)==0 else "Poczekaj obok"), "bird": "Powtórz rytm", "butterfly": "Śledź motyla"}[who], true)
			var key: String = N.SCENARIOS[who]
			if key in N.COMMANDS or TrainingSystem.unlock_reason(pet, key).is_empty():
				_add("scenario", "Ćwicz · " + str(N.COMMANDS.get(key, TrainingSystem.LABELS.get(key, ""))))
			if who in N.DOGS:
				for k in N.LIKES[who]: _add(k, N.GAMES[k])
				for k in Growth.EXTRAS: _add(k, N.title(k))
			if N.level(pet, who) >= 4: _add("ritual", N.RITUALS[who])
		"bond":
			title.text = N.NAMES[who]
			subtitle.text = N.LEVELS[N.level(pet, who)]
			hint.text = Growth.summary(pet, who, N.level(pet, who))
			grid.columns = 1
			var reply := Friends.reply(pet,who)
			if not reply.is_empty(): _note(reply)
			if Friends.path(pet,who) >= 0: _note(Friends.TALES[who].paths[Friends.path(pet,who)][2])
			if who == "gardener": _note(Friends.garden_text(pet))
			for m in Growth.data(pet).get("album", []):
				if m.guest != who: continue
				_note(Growth.memory(m, N.NAMES[who], N.title(m.activity)))
			if not grid.get_child_count(): _add("meet","Spędźmy chwilę razem",true)
		"stories":
			title.text = "Historie"
			field.preview = "post"
			subtitle.text = "Z podwórka"
			hint.text = "Pierwsze pięć przygód ma po dwa zakończenia. Wybierz drogę i pochwal pieska."
			grid.columns = 1
			for k in Friends.TALES:
				_add("outing_"+k,Friends.TALES[k].title + (" · ↻" if Friends.path(pet,k) >= 0 else ""))
			_note("Historie w trzech rozdziałach")
			for k in Growth.STORIES:
				var part := Growth.chapter(pet, k)
				_add("story_"+k, Growth.STORIES[k] + (" · ✓" if part >= 3 else " · %d/3" % [part+1])).disabled = part >= 3
		"garden":
			title.text = "Nasz ogródek"
			subtitle.text = Friends.garden_text(pet)
			hint.text = "Podlewaj ten sam kwiat w różne dni. Możesz też zacząć nową sadzonkę."
			grid.columns = 1
			for i in 3:
				var current_plant: bool = Friends.garden(pet).get("seed",-1) == i
				_add("seed_"+str(i),Friends.FLOWERS[i] + (" · podlej" if current_plant else " · posadź"),current_plant)
		"chapter":
			var part := Growth.chapter(pet,who)
			title.text = Growth.STORIES[who]
			grid.columns = 1
			if part < 3:
				subtitle.text = "%d/3 · %s" % [part+1, Pair.CHAPTERS[who][part][0]]
				hint.text = Pair.CHAPTERS[who][part][1]
				_add("start","Zaczynamy",true)
			else:
				subtitle.text = "Historia ukończona"
				hint.text = "Wspomnienie jest już w Albumie."
		"yard":
			title.text = "Swobodna zabawa"
			field.preview = "luna"
			subtitle.text = "Bez punktów i limitu czasu"
			hint.text = "Zaproś pieska. Możesz dołączyć w każdej chwili."
			_add("pack","W trójkę",true)
			for dog in N.DOGS: _add("free_"+dog,N.NAMES[dog])
		"trios":
			title.text = "W trójkę"
			subtitle.text = "Zaproś dwoje przyjaciół"
			hint.text = "Wybierz grę lub daj pieskom pobawić się po swojemu."
			field.preview = "figa"
			field.companion = "bruno"
			_add("pack","Swobodna zabawa",true)
			for key in Growth.GROUP:
				var rec := N.record(pet,key)
				_add(key,N.title(key)+("\nRekord %d/5" % rec.best if rec.plays > 0 else ""))
		"team":
			title.text = N.title(game)
			subtitle.text = "Kto do nas dołączy?"
			hint.text = Trio.INTRO[game]
			grid.columns = 1
			field.preview = "figa"
			field.companion = "luna"
			for i in TEAMS.size():
				var duo: Array = TEAMS[i]
				_add("team_"+str(i),N.NAMES[duo[0]]+" i "+N.NAMES[duo[1]])
		"games":
			title.text = "Wspólne gry"
			field.preview = "bruno"
			subtitle.text = "Dwa pieski, jedna drużyna"
			hint.text = "Wybierz zabawę. Potem zdecydujesz, kogo zaprosić."
			for key in Growth.EXTRAS.keys() + N.GAMES.keys():
				var rec := N.record(pet, key)
				_add(key, N.title(key) + ("\nRekord %d/5" % rec.best if rec.plays > 0 else ""))
		"partner":
			title.text = N.title(game)
			subtitle.text = "Z kim zagramy?"
			hint.text = INTRO.get(game,Pair.INTRO.get(game,""))
			field.preview = "figa"
			for dog in N.DOGS: _add(dog, N.NAMES[dog] + "\n" + {"figa": "Szybka", "bruno": "Dobry nos", "luna": "Spokojna"}[dog])
		"ready":
			title.text = N.title(game)
			subtitle.text = pet.pet_name + " i " + N.NAMES[who] + " · poziom %d" % N.record(pet, game).level
			hint.text = INTRO.get(game,Pair.INTRO.get(game,""))
			if game in Growth.GROUP:
				field.companion = second
				subtitle.text = _names() + " · poziom %d" % N.record(pet,game).level
				hint.text = Trio.INTRO[game]
			grid.columns = 1
			_add("start", "Zaczynamy", true)
			_add("casual", "Bez punktów" if not casual else "Bez punktów ✓ · włącz ocenę")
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

func _names() -> String:
	return "%s, %s i %s" % [app.session.pet.pet_name,N.NAMES[who],N.NAMES[second]]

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
		"friend", "games", "stories", "yard","trios": page = "hub"
		"team": page = team_page
		"chapter": page = return_page
		"bond","garden": page = "friend"
		"partner": page = "games"
		"ready": page = return_page
		"round":
			field.reset_input()
			run.abort(app.session)
			page = "ready" if game in N.games() or game in Growth.GROUP else return_page
			if page == "academy" or page == "advanced": who = ""
			if game == "story" and Growth.chapter(app.session.pet, who) < 3: page = "chapter"
			_stop_music()
			app._refresh()
	if page == "hub": who = ""
	_menu()

func _pick(key: String, stamp: int) -> void:
	if stamp != revision or not visible: return
	if page == "round":
		if key == "photo":
			_photo()
			return
		if key == "next":
			run.abort(app.session)
			page = "chapter"
			_menu()
			return
		if key == "suggest":
			game = run.replay_suggestion
			swapped = false
			casual = false
			run.abort(app.session)
			return_page = "friend"
			if game == "roam": _start()
			else:
				page = "ready"
				_menu()
			return
		if key == "praise":
			run.praise(app.session)
		elif key in ["again", "swap"]:
			if key == "swap": swapped = not swapped
			_start()
			return
		else: run.choose(key)
		_sync()
		return
	if key == "trios":
		page = "trios"
		_menu()
		return
	if key in Trio.INTRO:
		team_page = page
		game = key
		swapped = false
		casual = false
		calm = true
		command = ""
		page = "team"
		_menu()
		return
	if key.begins_with("team_"):
		var duo: Array = TEAMS[int(key.trim_prefix("team_"))]
		who = duo[0]
		second = duo[1]
		return_page = "team"
		if game == "pack": _start()
		else:
			page = "ready"
			_menu()
		return
	if key == "offer":
		key = Growth.preference(app.session.pet, who)
	if key.begins_with("outing_") or key.begins_with("seed_"):
		return_page = page
		game = "plant" if key.begins_with("seed_") else "outing"
		command = key.trim_prefix("seed_") if game == "plant" else ""
		if game == "outing": who = key.trim_prefix("outing_")
		swapped = false
		calm = true
		_start()
		return
	if key == "garden": page = "garden"
	elif key == "story" or key.begins_with("story_"):
		return_page = page
		if key != "story": who = key.trim_prefix("story_")
		game = "story"
		calm = true
		command = ""
		swapped = false
		page = "chapter"
	elif key == "roam" or key.begins_with("free_"):
		return_page = page
		if key != "roam": who = key.trim_prefix("free_")
		game = "roam"
		swapped = false
		command = ""
		calm = true
		_start()
		return
	elif key == "casual": casual = not casual
	elif key in ["games", "advanced", "academy", "yard", "stories", "bond"]:
		page = key
		if key == "games": who = ""
	elif key in N.ALL:
		who = key
		if page == "partner":
			calm = who == "luna" or calm
			return_page = "partner"
			page = "ready"
		else: page = "friend"
	elif key in N.games():
		casual = false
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
	if not run.start(s, game, who, calm, command, swapped, 0, casual, second if game in Trio.INTRO else ""):
		hint.text = "Dokończmy poprzednią czynność."
		return
	page = "round"
	shot_taken = false
	shot_notice = ""
	last_beat = -1
	field.reset_input()
	field.last_clip = ""
	current = ""
	_sync()
	_fit()

func _sync() -> void:
	var state := "%s/%s/%d/%d/%d/%s" % [run.phase, run.motion, run.turn, run.index, run.shown, run.lesson.key]
	if run.phase == "adventure":
		var a := run.pair
		state += "/%s/%d/%d/%d/%s" % [a.action,a.slot,a.taps,int(a.effect > 0),str(a.calm)]
		if game == "dance": _music(a.beat)
		if game == "roam": state += str(a.free_elapsed >= 2.0)
	elif run.phase == "group":
		var t := run.trio
		state += "/%s/%d/%d/%d/%s/%s" % [str(t.action in ["observe","stay"]) if t.free_mode else t.action,t.index,t.show,int(t.effect>0),str(t.free_mode and t.elapsed>=2.0),str(t.calm)]
		if game == "band":
			if t.show >= 0: _music(t.index*10+t.show,t.rhythm[t.show])
			elif t.echo > 0: _music(100+t.index*10+t.echo,t.rhythm[t.echo-1])
			else: last_beat = -1
	else: _stop_music()
	state += "/" + str(run.offer_help()) + "/" + str(run.request_hint)
	if run.cue_event != heard:
		heard = run.cue_event
		app.effects.play_effect(run.cue_sound)
	hint.text = run.hint() if shot_notice.is_empty() else shot_notice
	if state == current: return
	current = state
	_clear()
	title.text = run.caption()
	subtitle.text = app.session.pet.pet_name + " i " + str(N.NAMES[who])
	if game in Trio.INTRO: subtitle.text = _names()
	if run.game == "lesson":
		var value := run.lesson.stage
		subtitle.text = "Akademia · " + N.STAGES[mini(3, value)]
		if run.lesson.chain: subtitle.text += " · %d/2" % (2 if run.lesson.combined else 1)
	hint.text = run.hint()
	back.text = "Wróć"
	var choices: Array = []
	match run.phase:
		"group":
			choices = run.trio.choices()
			if not run.trio.calm and not choices.is_empty(): choices.append(["slow","Zwolnij"])
		"adventure":
			choices = run.pair.choices().duplicate(true)
			if game == "story": subtitle.text += " · %d/3" % (run.pair.chapter + 1)
			if not run.pair.calm and not choices.is_empty(): choices.append(["slow","Zwolnij"])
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
		"yarn_back": choices = [["yarn","Oddaj kłębek"]]
		"cat": choices = [["wait", "Poczekaj spokojnie"]]
		"water": choices = [["water", "Podlej sadzonkę"]]
		"song": choices = [["beat", "Stuknij"]]
		"praise": choices = [["praise", "Pochwal"]]
		"result":
			if game != "story" or not run.saved: choices = [["again", "Jeszcze raz"]]
			elif Growth.chapter(app.session.pet,who) < 3: choices = [["next","Dalej"]]
			if game in ["mirror", "relay", "seek"]: choices.append(["swap", "Zamień role"])
			if run.saved and app.session.in_yard: choices.append(["photo","Zrób zdjęcie"])
			if not run.replay_suggestion.is_empty() and run.replay_suggestion != game:
				choices.append(["suggest", "Propozycja\n" + N.title(run.replay_suggestion)])
	if run.request_hint: choices.append(["guide","Pokaż ruch"])
	if run.offer_help(): choices.append(["rescue","Pomóż"])
	if run.phase in ["race", "pull", "relax", "scent", "search"] and not run.calm and not run.request_hint:
		choices.append(["help", "Zwolnij"])
	# Keep long game titles intact on compact result cards.
	var three_across := choices.size() == 3 and (run.phase != "result" or app.safe_rect.size.x >= 390)
	grid.columns = 1 if choices.size() < 2 else (3 if three_across or (choices.size() == 6 and app.safe_rect.size.x >= 370) or (game == "pack" and choices.size() > 4) else 2)
	for pair in choices:
		var ctl := _add(pair[0], pair[1], choices.size() == 1 or pair[0] == "again")
		if pair[0] == "finish": ctl.disabled = (run.trio.elapsed if game == "pack" else run.pair.free_elapsed) < 2.0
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

func _photo() -> void:
	var s := app.session
	if shot_taken or app.taking_photo or run.phase != "result" or not run.saved: return
	if s.pet.photos.size() >= KeepsakeSystem.MAX_PHOTOS:
		shot_notice = "Album jest pełny. Wszystkie zdjęcia pozostały na miejscu."
		return
	app.taking_photo = true
	var stamp := revision
	await RenderingServer.frame_post_draw
	app.taking_photo = false
	if not visible or revision != stamp or not app.app_foreground or not s.active or s.suspended or not field.is_visible_in_tree(): return
	if s.pet.pet_id != owner_id or s.storage.path != path or run.phase != "result" or not run.saved: return
	var image := get_viewport().get_texture().get_image()
	var box := Rect2i(field.get_global_transform_with_canvas() * Rect2(Vector2.ZERO,field.size))
	box = box.intersection(Rect2i(Vector2i.ZERO,image.get_size()))
	if not box.has_area(): return
	var caption := "%s i %s · %s" % [s.pet.pet_name, N.NAMES[who], run.caption()]
	if game in Trio.INTRO: caption = _names() + " · " + run.caption() + " · " + run.trio.keepsake
	shot_taken = KeepsakeSystem.save_photo(s,image.get_region(box),caption)
	shot_notice = "Zdjęcie jest już w Albumie." if shot_taken else "Nie udało się zapisać zdjęcia."
	if shot_taken and buttons.has("photo"): buttons.photo.disabled = true

# A short plucked note on each beat. The visual pulse and audio use the same clock.
func _music(beat: int, voice := -1) -> void:
	if not app.music.enabled or not app.app_foreground or app.music.backgrounded:
		_stop_music()
		return
	if not dancing:
		app.music.stream_paused = true
		dancing = true
	if beat < 0 or beat == last_beat: return
	last_beat = beat
	var note: int = [0,4,7][voice] if voice >= 0 else [0,4,7,9,7,4,2,7][beat % 8]
	if not notes.has(note):
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var bytes := PackedByteArray()
		bytes.resize(17640)
		for i in 8820:
			var t := float(i) / wav.mix_rate
			var w := t * TAU * 329.63 * pow(2.0, note / 12.0)
			var envelope := minf(1.0, t * 160) * exp(-8*t) * minf(1,(0.4-t)*50)
			bytes.encode_s16(i*2,roundi(19000*envelope*(sin(w)+0.25*sin(2*w)+0.14*sin(w/2))))
		wav.data = bytes
		notes[note] = wav
	melody.stream = notes[note]
	melody.play()

func _stop_music() -> void:
	if not dancing: return
	dancing = false
	melody.stop()
	app.music.stream_paused = not app.music.enabled or app.music.backgrounded
