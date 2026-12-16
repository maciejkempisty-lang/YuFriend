extends AcceptDialog

# The menu groups the two cup games. Only the original game keys reach the session.
const CAPTIONS := {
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
var more: Button
var page := ""
var return_page := ""
var suggestions: Array[String] = []

func setup(owner_app: GameUI) -> void:
	app = owner_app
	title = "Pobawmy się"
	ok_button_text = "Zamknij"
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
	more = app._button("Wszystkie zabawy", _navigate)
	choices.add_child(more)

func _group(kind: String) -> String:
	if kind in VARIANTS: return "cups_menu"
	if kind == "timed_course": return "agility"
	return kind

func _suggest() -> Array[String]:
	var s := app.session
	var memory: Dictionary = s.pet.social.get("activities", SharedActivities.initial())
	var age := Time.get_unix_time_from_system() - float(memory.last_counted_at)
	var last := _group(memory.recent.front()) if not memory.recent.is_empty() and age >= 0 and age < SharedActivities.RETURN_AFTER else ""
	var favorite := _group(SharedActivities.favorite(s.pet, SharedActivities.GAMES))
	var order := ["bubbles", "tag", "frisbee", "agility"] if s.in_yard else ["ball", "cups_menu", "tug"]
	if float(s.pet.needs.energy) < 45: order.push_front("cups_menu")
	if favorite in CATALOG: order.push_front(favorite)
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

func open() -> void:
	suggestions = _suggest()
	_render("suggestions")
	popup()

func _choose(key: String) -> void:
	if key == "cups_menu":
		return_page = page
		_render("cups")
	else:
		app._choose_play(key)

func _navigate() -> void:
	if page == "cups": _render(return_page)
	elif page == "all": _render("suggestions")
	else: _render("all")

func _render(next: String) -> void:
	page = next
	var keys: Array = suggestions
	grid.columns = 1
	var height := 450
	match page:
		"suggestions":
			hint.text = "Na teraz"
			more.text = "Wszystkie zabawy"
		"all":
			keys = CATALOG
			grid.columns = 2
			height = 534
			hint.text = "Wszystkie zabawy" if app.session.in_yard else "Do zabaw na dworze wyjdziemy razem."
			more.text = "Wróć do propozycji"
		"cups":
			keys = VARIANTS
			height = 390
			hint.text = "Kubki · wybierz wariant"
			more.text = "Wróć do zabaw"
	for key in buttons: buttons[key].hide()
	for key in keys:
		var button: Button = buttons[key]
		grid.move_child(button, -1)
		button.text = CAPTIONS[key]
		var need := ActivityAccess.requirement(app.session.pet, key)
		if not need.is_empty(): button.text += "\nĆwicz " + need
		elif key in ActivityAccess.OUTSIDE: button.text += "\nPodwórko"
		button.accessibility_name = button.text.replace("\n", ". ")
		button.show()
	scroll.scroll_vertical = 0
	app._position_dialog(self, Vector2i(360, height))
