extends AcceptDialog

# At home the same five games stay in predictable positions. The yard
# retains its full catalogue and its own suggestions.
const HOME := {
	"passes": ["Trzy podania", "Traf piłką do obręczy", "ball", "f7e6cc"],
	"tug": ["Przeciąganie liny", "Puść na sygnał", "rope", "e2ecda"],
	"cups": ["Trop smakołyka", "Powtórz ślady łapek", "paw", "f8e1d9"],
	"cups2": ["Sprytne kubki", "Śledź smakołyk", "cups", "dee9ee"],
	"freestyle": ["Psi freestyle", "Zatańcz w rytm", "music", "ebe4f4"],
}
const EXTRAS := ["passes", "tug_alt", "tag_alt", "bubbles_alt", "agility_long"]
const DETAILS := {"passes": "3 rzuty · celność", "tug_alt": "5 wymian · zmienny rytm", "bubbles_alt": "30 s · lewo i prawo", "tag_alt": "3 złapania · zmyłki", "ball": "Swobodny rzut", "cups_menu": "Spokojnie", "tug": "20 s · refleks", "freestyle": "20–60 s · rytm", "bubbles": "30 s · wiatr", "frisbee": "5 rzutów", "agility": "3 komendy", "tag": "3 złapania"}
const CAPTIONS := {
	"passes": "Trzy podania", "tug_alt": "Psotna lina", "tag_alt": "Berek z nawrotem",
	"bubbles_alt": "Bańki na boki", "agility_long": "Długi slalom", "resume": "Wróć do poziomu",
	"ball": "Piłka", "cups_menu": "Kubki", "tug": "Lina", "freestyle": "Psi freestyle",
	"bubbles": "Bańki", "tag": "Berek", "frisbee": "Frisbee", "agility": "Tor na czas",
	"cups": "Kubki klasyczne\nSchowaj smakołyk dla pieska",
	"cups2": "Kubki z nosem\nŚledź kubek i wskaż smakołyk"
}
const VARIANTS := ["cups", "cups2"]
const CATALOG := ["ball", "cups_menu", "tug", "freestyle", "bubbles", "tag", "frisbee", "agility"]
var app: GameUI
var scroll := ScrollContainer.new()
var grid := GridContainer.new()
var hint: Label
var buttons := {}
var home_buttons := {}
var more: Button
var extras: Button
var friends: Button
var page := ""
var return_page := ""
var suggestions: Array[String] = []

func setup(owner_app: GameUI) -> void:
	app = owner_app
	title = "Pobawmy się"
	ok_button_text = "Zamknij"
	for state in ["normal", "hover", "pressed"]:
		var color := app.GREEN if state == "pressed" else Color("efeeda")
		get_ok_button().add_theme_stylebox_override(state, app._style(color, 12, 14))
	min_size = Vector2i(280, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var choices := VBoxContainer.new()
	choices.add_theme_constant_override("separation", 10)
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(choices)
	hint = app._label("", 14, app.INK, true)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	choices.add_child(hint)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	choices.add_child(grid)
	for key in CAPTIONS:
		var button := app._button(CAPTIONS[key], _choose.bind(key))
		button.name = "Play_" + key
		button.custom_minimum_size = Vector2(0, 60)
		button.add_theme_font_size_override("font_size", 14)
		grid.add_child(button)
		buttons[key] = button
	for key in ActivityAccess.HOME_GAMES:
		var info: Array = HOME[key]
		var button := app._button("", _choose.bind(key))
		button.name = "Home_" + key
		button.custom_minimum_size = Vector2(0, 60)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = GameIcons.texture(info[2], Color.WHITE)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 29)
		button.add_theme_constant_override("h_separation", 14)
		button.add_theme_font_size_override("font_size", 14)
		button.add_theme_color_override("icon_normal_color", app.INK)
		button.add_theme_color_override("icon_hover_color", app.INK)
		button.add_theme_stylebox_override("normal", app._style(Color(info[3]), 15, 9))
		grid.add_child(button)
		home_buttons[key] = button
	more = app._button("Wszystkie zabawy", _navigate)
	extras = app._button("Nowe warianty", func(): _render("extras"))
	choices.add_child(extras)
	var links := HBoxContainer.new()
	choices.add_child(links)
	friends = app._button("Znajomi", app._choose_play.bind("club"), true)
	for link in [friends, more]:
		link.add_theme_font_size_override("font_size", 13)
		links.add_child(link)

func _group(kind: String) -> String:
	if kind in VARIANTS: return "cups_menu"
	if kind == "timed_course": return "agility"
	return kind

func _suggest() -> Array[String]:
	var s := app.session
	if not s.in_yard:
		var home: Array[String] = []
		home.assign(ActivityAccess.HOME_GAMES)
		return home
	var memory: Dictionary = s.pet.social.get("activities", SharedActivities.initial())
	var age := Time.get_unix_time_from_system() - float(memory.last_counted_at)
	var last := _group(memory.recent.front()) if not memory.recent.is_empty() and age >= 0 and age < SharedActivities.RETURN_AFTER else ""
	var favorite := _group(SharedActivities.favorite(s.pet, SharedActivities.GAMES))
	var order := ["bubbles", "tag", "frisbee", "agility"]
	# Keep one familiar pick. Offer a single change of pace after mastery,
	# never a harder version of the activity the player just put down.
	var tired := float(s.pet.needs.energy) < 45 or s.pet.fatigue >= 60
	if not tired:
		var variant := _next_variant(last)
		if not variant.is_empty(): order.insert(1, variant)
	if favorite in CATALOG:
		order.erase(favorite)
		order.push_front(favorite)
	if tired:
		order.push_front("cups_menu")
	order.append_array(CATALOG)
	while order.has(last): order.erase(last)
	if last in CATALOG: order.append(last)
	var result: Array[String] = []
	for key in order:
		if key in result: continue
		var game: String = "cups" if key == "cups_menu" else key
		if not ActivityAccess.requirement(s.pet, game).is_empty() or not ActivityAccess.reason(s, game).is_empty(): continue
		result.append(key)
		if result.size() == 3: break
	return result

func _next_variant(last: String) -> String:
	var s := app.session
	var path := s.storage.path
	if last != "bubbles" and SkillRecords.read(path, "bubbles").score == 12: return "bubbles_alt"
	if last != "tag" and SkillRecords.read(path, "tag").stars == 3: return "tag_alt"
	return ""

func open() -> void:
	suggestions = _suggest()
	_render("suggestions" if app.session.in_yard else "home")
	popup()

func _choose(key: String) -> void:
	if not app.session.in_yard:
		if key in ActivityAccess.HOME_GAMES: app._choose_play(key)
		return
	if key == "resume":
		var best := SkillRecords.read(app.session.storage.path, "cups2")
		if app.session.play_readiness().is_empty():
			hide()
			app.session.start_touch_game("cups2", {"level": maxi(0, int(best.score) - 1)})
		else: hint.text = app.session.play_readiness()
	elif key == "cups_menu":
		return_page = page
		_render("cups")
	else:
		app._choose_play(key)

func _navigate() -> void:
	if page == "cups": _render(return_page)
	elif page == "extras": _render("all")
	elif page == "all": _render("suggestions")
	else: _render("all")

func _render(next: String) -> void:
	page = next if app.session.in_yard else "home"
	for button in home_buttons.values(): button.hide()
	for button in buttons.values(): button.hide()
	more.visible = page != "home"
	var keys: Array = suggestions
	grid.columns = 1
	var height := 450
	extras.visible = page == "all"
	friends.visible = page == "suggestions"
	match page:
		"home":
			_render_home()
			return
		"suggestions":
			hint.text = "Na teraz"
			more.text = "Wszystkie zabawy"
		"all":
			keys = CATALOG
			grid.columns = 2
			height = 588
			hint.text = "Wszystkie zabawy" if app.session.in_yard else "Do zabaw na dworze wyjdziemy razem."
			more.text = "Wróć do propozycji"
		"extras":
			keys = EXTRAS
			hint.text = "Nowe warianty · osobne rekordy"
			grid.columns = 2
			more.text = "Wróć do zabaw"
		"cups":
			keys = VARIANTS.duplicate()
			if int(SkillRecords.read(app.session.storage.path, "cups2").score) > 1: keys.append("resume")
			height = 390
			hint.text = "Kubki · wybierz wariant"
			more.text = "Wróć do zabaw"
	for key in keys:
		var button: Button = buttons[key]
		grid.move_child(button, -1)
		button.text = CAPTIONS[key]
		var need := ActivityAccess.requirement(app.session.pet, key)
		if not need.is_empty(): button.text += "\nĆwicz " + need
		elif key == "resume": button.text += " " + str(mini(5, SkillRecords.read(app.session.storage.path, "cups2").score))
		elif page == "suggestions":
			var detail: String = DETAILS[key]
			if key == "freestyle": detail = "20 s · wybierz finał" if SkillPlaySystem.known_dance_skills(app.session.pet).size() > 1 else "20 s · rytm"
			if key == "frisbee":
				var best: int = SkillRecords.read(app.session.storage.path, key).score
				if best > 0: detail += " · rekord %d/10" % best
			if key in ActivityAccess.OUTSIDE and not app.session.in_yard: detail += " · Podwórko"
			button.text += "\n" + detail
		elif key in ActivityAccess.OUTSIDE: button.text += "\nPodwórko"
		button.accessibility_name = button.text.replace("\n", ". ")
		button.show()
	scroll.scroll_vertical = 0
	app._position_dialog(self, Vector2i(360, height))

func _render_home() -> void:
	var s := app.session
	var path := s.storage.path
	var favorite := SharedActivities.favorite(s.pet, ["ball", "tug", "cups", "cups2", "freestyle"])
	if favorite == "ball": favorite = "passes"
	if s.pet.needs.energy < 45 or s.pet.fatigue >= 60: favorite = "cups"
	hint.text = "Zabawy w domu" if favorite.is_empty() else "Może „%s”?" % HOME[favorite][0]
	for key in ActivityAccess.HOME_GAMES:
		var info: Array = HOME[key]
		var detail: String = info[1]
		var value := 0
		match key:
			"tug": value = TugRecord.read(path).best
			"freestyle":
				var warmup := SkillPlaySystem.known_dance_skills(s.pet).is_empty()
				value = SkillRecords.read(path, "freestyle_warmup" if warmup else "freestyle_20").score
				if warmup: detail = "Rozgrzewka w rytm"
			_: value = SkillRecords.read(path, key).score
		if value > 0:
			detail = {"passes": "Trafienia %d/3", "tug": "Wymiany %d/5", "cups": "Samodzielnie %d/3", "cups2": "Poziom %d/5", "freestyle": "Krótki układ %d/8"}[key] % value
		var button: Button = home_buttons[key]
		button.text = info[0] + "\n" + detail
		button.accessibility_name = info[0] + ". " + detail
		button.show()
	scroll.scroll_vertical = 0
	app._position_dialog(self, Vector2i(360, 526))
