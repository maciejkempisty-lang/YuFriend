extends AcceptDialog

# Keep the order of the available games stable.
const HOME := {
	"socks": ["Skarpetki do pary!", "Połącz dwa takie same wzory", "socks", "f9e3ed"],
	"passes": ["Trzy podania", "Traf piłką do obręczy", "ball", "f7e6cc"],
	"tug": ["Przeciąganie liny", "Puść przy ukłonie", "rope", "e2ecda"],
	"cups": ["Trop smakołyka", "Powtórz ślady łapek", "paw", "f8e1d9"],
	"cups2": ["Sprytne kubki", "Śledź ciasteczko", "cups", "dee9ee"],
	"freestyle": ["Psi freestyle", "Zatańcz w rytm", "music", "ebe4f4"],
}
const BOBIK_SEEK := ["Chowany z Bobikiem", "Wypatrz uszy i ślady", "seek", "e4efcd"]
const YARD := {
	"leaves": ["Hop w liście!", "Zgarnij liście i puść", "leaves", "ffe5bb"],
	"frisbee": ["Frisbee", "Z Glorią · przeciągnij dysk", "disc", "ffebc5"],
	"agility": ["Tor na czas", "Stuknij na złotym polu", "course", "d9f3e7"],
	"seek": ["Chowany z przyjaciółmi", "W duecie · dotknij krzaka", "seek", "e4efcd"],
	"detect": ["Detektywi zapachów", "W trójkę · porównaj ślady", "detect", "d6edff"],
	"balloon": ["Balonowa drużyna", "W trójkę · podbij balon", "balloon", "ffe3db"],
}

# Keep one accessible touch target for the entire row, including its artwork.
class GameRow extends HBoxContainer:
	var detail: Label
	var caption: Label

	func _init(ui: GameUI, title: String, icon: String, color: String) -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_constant_override("separation", 11)
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.custom_minimum_size = Vector2(44, 44)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.add_theme_stylebox_override("panel", ui._style(Color(color), 14, 7))
		var tex: Texture2D
		match icon:
			"leaves": tex = preload("res://scripts/ui/leaf_art.gd").texture(0,0)
			"socks": tex = preload("res://scripts/ui/sock_art.gd").texture(0)
			"rope": tex = preload("res://assets/art/home/uchwyt.png")
			"cups": tex = preload("res://assets/art/home/kubek.png")
			"paw": tex = preload("res://assets/art/home/ciasteczko.png")
			_: tex = GameIcons.illustration(icon)
		var picture := _image(tex, 30)
		if icon in ["leaves", "socks", "rope", "cups", "paw"]: picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if icon == "seek" and not ui.session.friends_enabled:
			var atlas := AtlasTexture.new()
			atlas.atlas = preload("res://assets/sprites/bobik/bobik.png")
			atlas.region = Rect2(0,0,25,25)
			picture.texture = atlas
			picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		badge.add_child(picture)
		add_child(badge)
		var lines := VBoxContainer.new()
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lines.add_theme_constant_override("separation", 0)
		add_child(lines)
		detail = ui._label("", 13, ui.MUTED)
		caption = ui._label(title, 16, ui.INK, true)
		for label in [caption, detail]:
			label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			lines.add_child(label)
		add_child(_image(GameIcons.texture("chevron", ui.ACCENT), 16))

	func _image(texture: Texture2D, width: int) -> TextureRect:
		var image := TextureRect.new()
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		image.texture = texture
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(width, width)
		return image

var app: GameUI
var scroll := ScrollContainer.new()
var grid := GridContainer.new()
var hint: Label
var buttons := {}
var home_buttons := {}
var rows := {}
var friends: Button
var page := ""
var suggestions: Array[String] = []

func setup(owner_app: GameUI) -> void:
	app = owner_app
	title = "Pobawmy się"
	ok_button_text = "Zamknij"
	var rabbit:=add_button("Bobik",true)
	rabbit.name="BobikShortcut"
	rabbit.custom_minimum_size=Vector2(88,44)
	rabbit.accessibility_name="Wspólne zabawy z Bobikiem"
	rabbit.pressed.connect(func():
		hide()
		app.bobik_panel.open())
	for state in ["normal", "hover", "pressed"]:
		var color := app.ACCENT if state == "pressed" else app.SOFT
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
	for key in ActivityAccess.yard_games(app.session):
		var info: Array = _yard_info(key)
		var button := app._button("", _choose.bind(key))
		button.name = "Play_" + key
		button.custom_minimum_size = Vector2(0, 60)
		grid.add_child(button)
		buttons[key] = button
		_add_row(button, info[0], info[2], info[3])
	for key in ActivityAccess.HOME_GAMES:
		var info: Array = HOME[key]
		var button := app._button("", _choose.bind(key))
		button.name = "Home_" + key
		button.custom_minimum_size = Vector2(0, 60)
		grid.add_child(button)
		home_buttons[key] = button
		_add_row(button, info[0], info[2], info[3])
	friends = app._button("Znajomi", app._choose_play.bind("club"), true)
	friends.icon = GameIcons.texture("friends", Color.WHITE)
	friends.expand_icon = true
	friends.add_theme_constant_override("icon_max_width", 19)
	friends.add_theme_constant_override("h_separation", 7)
	friends.add_theme_font_size_override("font_size", 14)
	choices.add_child(friends)

func _add_row(button: Button, caption: String, icon: String, color: String) -> void:
	var row := GameRow.new(app, caption, icon, color)
	button.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	row.hide()
	rows[button] = row
	button.add_theme_stylebox_override("normal", app._style(Color("f6f3fa"), 16, 8))
	button.add_theme_stylebox_override("pressed", app._style(Color("ded5fd"), 16, 8))
	button.add_theme_color_override("font_pressed_color", app.INK)

func _show_row(button: Button, detail: String) -> void:
	var row: GameRow = rows[button]
	row.detail.text = detail
	row.show()
	button.text = ""

func open() -> void:
	page = "yard" if app.session.in_yard else "home"
	grid.columns = 1
	grid.add_theme_constant_override("v_separation", 4 if app.session.in_yard and app.safe_rect.size.y < 670 else 8)
	suggestions.assign(ActivityAccess.yard_games(app.session) if app.session.in_yard else ActivityAccess.HOME_GAMES)
	for button in home_buttons.values(): button.hide()
	for button in buttons.values(): button.hide()
	friends.visible = app.session.in_yard and app.session.friends_enabled
	if app.session.in_yard: _render_yard()
	else: _render_home()
	popup()

func _choose(key: String) -> void:
	if key in (ActivityAccess.yard_games(app.session) if app.session.in_yard else ActivityAccess.HOME_GAMES):
		app._choose_play(key)

func _yard_info(key: String) -> Array:
	return BOBIK_SEEK if key == "seek" and not app.session.friends_enabled else YARD[key]

func _render_yard() -> void:
	var pet := app.session.pet
	var favorite := SharedActivities.favorite(pet, ["frisbee","timed_course","leaves"])
	if favorite == "timed_course": favorite = "agility"
	if pet.needs.energy < 45 or pet.fatigue >= 60: favorite = "detect"
	if favorite not in suggestions or not ActivityAccess.requirement(pet, favorite).is_empty(): favorite = "seek"
	hint.text = "Może „%s”?" % _yard_info(favorite)[0]
	for key in ActivityAccess.yard_games(app.session):
		var button: Button = buttons[key]
		var need := ActivityAccess.requirement(pet, key)
		var detail: String = _yard_info(key)[1] if need.is_empty() else "Trening · " + need
		if key == "seek" and not app.session.friends_enabled:
			var best: int = SkillRecords.read(app.session.storage.path, "bobik_seek").score
			if best in [1,2,3]: detail = "Rekord ★ %d/3 · Uszy i ślady" % best
		if key == "leaves":
			var best: int = SkillRecords.read(app.session.storage.path, key).score
			if best > 0: detail = "Rekord %d pkt · Zgarnij i puść" % best
		_show_row(button, detail)
		button.accessibility_name = _yard_info(key)[0] + ". " + detail
		var compact := app.safe_rect.size.y < 670
		button.custom_minimum_size.y = 54 if compact else 60
		var row: GameRow = rows[button]
		row.offset_top = 5 if compact else 8
		row.offset_bottom = -row.offset_top
		row.caption.add_theme_font_size_override("font_size", 14 if app.safe_rect.size.x < 370 else 16)
		button.show()
	scroll.scroll_vertical = 0
	var height := 414 if app.safe_rect.size.y < 670 else 450
	app._position_dialog(self, Vector2i(374, 580 if app.session.friends_enabled else height))

func _render_home() -> void:
	var s := app.session
	var path := s.storage.path
	var favorite := SharedActivities.favorite(s.pet, ActivityAccess.HOME_GAMES)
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
			detail = {"socks": "Najlepsza seria %d/12", "passes": "Trafienia %d/3", "tug": "Wymiany %d/5", "cups": "Samodzielnie %d/3", "cups2": "Poziom %d/5", "freestyle": "Krótki układ %d/8"}[key] % value
		var button: Button = home_buttons[key]
		_show_row(button, detail)
		button.accessibility_name = info[0] + ". " + detail
		button.show()
	scroll.scroll_vertical = 0
	app._position_dialog(self, Vector2i(360, 455))
