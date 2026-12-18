class_name IconActionButton
extends Button

var caption: String = "":
	set(value):
		caption = value
		# The caption is drawn on the button; a hover tooltip on a phone only repeats it.
		accessibility_name = value
		queue_redraw()
var icon_name: String = "paw"
var accent := Color("e6ebd8")
var selected: bool = false:
	set(value):
		selected = value
		if navigation and not compact:
			accessibility_name = caption + (". Wybrana zakładka" if value else "")
		queue_redraw()
var navigation: bool = false
var compact: bool = false
var need_value := -1.0
var show_number := false
var cooldown_ratio := 0.0
var cooldown_left := 0.0
var reward_ratio := -1.0
var favorite := false
var flash_left := 0.0

func _process(delta: float) -> void:
	if flash_left > 0:
		flash_left = maxf(0, flash_left - delta)
		queue_redraw()

func _ready() -> void:
	custom_minimum_size = Vector2(48, 28 if compact else (50 if navigation else 88))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _draw() -> void:
	if compact:
		var pill := StyleBoxFlat.new()
		pill.bg_color = Color("e7e1fb") if selected else Color.TRANSPARENT
		pill.set_corner_radius_all(9)
		draw_style_box(pill, Rect2(Vector2.ZERO, size))
		var color := Color("28253e") if selected else Color("706882")
		var font := get_theme_font("font")
		var text_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var x := maxf(4, (size.x - text_width - 20) / 2)
		draw_texture_rect(GameIcons.texture(icon_name, color), Rect2(x, 6, 16, 16), false)
		draw_string(font, Vector2(x + 20, 18), caption, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 20, 11, color)
		return
	if navigation:
		_draw_tab()
		return
	var ink := Color("28253e") if not disabled else Color("78738b")
	var fill := accent if not disabled else Color("efedf2")
	var offset := 8 if need_value >= 0 and not show_number else 0
	var center := Vector2(size.x / 2, 26 + offset)
	if is_hovered() and not disabled: fill = fill.lightened(0.08)
	if button_pressed: fill = fill.darkened(0.09)
	if has_focus(): draw_circle(center, 26, Color("8270db"), false, 1.75, true)
	draw_circle(center, 20 if need_value >= 0 else 23, fill, true, -1, true)
	if need_value >= 0:
		var color := NeedIndicator.level_color(need_value)
		var arc_end := -PI / 2 + TAU * clampf(need_value / 100, 0, 1)
		draw_arc(center, 23, 0, TAU, 64, Color("e9e6ef"), 3, true)
		if need_value > 0:
			draw_arc(center, 23, -PI / 2, arc_end, 64, color, 3, true)
			for angle in [-PI / 2, arc_end]:
				draw_circle(center + Vector2.from_angle(angle) * 23, 1.5, color, true, -1, true)
		if flash_left > 0: draw_arc(center, 26, 0, TAU, 64, Color(color, flash_left / 1.2), 3, true)
	if cooldown_ratio > 0:
		var points := PackedVector2Array([center])
		for i in 49:
			var angle := -PI / 2 + TAU * cooldown_ratio * i / 48
			points.append(center + Vector2(cos(angle), sin(angle)) * 20)
		draw_colored_polygon(points, Color(0.20, 0.36, 0.28, 0.20))
	if reward_ratio >= 0:
		draw_arc(center, 24, 0, TAU, 64, Color("dedac4"), 4, true)
		draw_arc(center, 24, -PI / 2, -PI / 2 + TAU * reward_ratio, 64, Color("b08029"), 4, true)
	if favorite:
		draw_circle(center + Vector2(21, -17), 9, Color("315d49"))
		draw_texture_rect(GameIcons.texture("heart", Color("fff9ed")), Rect2(center + Vector2(15, -23), Vector2(12, 12)), false)
	if cooldown_left > 0:
		_draw_centered("%d s" % ceili(cooldown_left), center.y + 5, 14, ink)
	else:
		var side := 26.0 if button_pressed else 29.0
		var art := GameIcons.illustration(icon_name) if need_value >= 0 and not disabled else GameIcons.texture(icon_name, ink)
		draw_texture_rect(art, Rect2(center - Vector2.ONE * side / 2, Vector2.ONE * side), false)
	_draw_centered(caption, 66 + offset, 12, ink)
	if need_value >= 0 and show_number:
		_draw_centered("%d%%" % roundi(need_value), 83, 12, NeedIndicator.level_color(need_value))
	elif favorite:
		_draw_centered("Ulubiona", 83, 11, Color("527c51"))

func _draw_tab() -> void:
	var ink := Color("2c2447") if selected else Color("f1edfc")
	var pill := StyleBoxFlat.new()
	pill.set_corner_radius_all(24)
	pill.bg_color = Color("ddd3ff") if selected else Color.TRANSPARENT
	if button_pressed or is_hovered(): pill.bg_color = Color("c6b6ff") if selected else Color("443d5e")
	if has_focus():
		pill.set_border_width_all(2)
		pill.border_color = Color("9983ed")
	draw_style_box(pill, Rect2(Vector2(1, 1), size - Vector2(2, 2)))
	var font := get_theme_font("font")
	var px := 14 if size.x > 100 else 12
	var gap := 6.0 if size.x > 100 else 4.0
	var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var x := roundf((size.x - width - gap - 21) / 2)
	draw_texture_rect(GameIcons.texture(icon_name, ink), Rect2(x, roundf(size.y / 2 - 10), 21, 21), false)
	draw_string(font, Vector2(x + 21 + gap, roundf(size.y / 2 + 5)), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)

func _draw_centered(value: String, y: float, font_size: int, ink: Color) -> void:
	var font := get_theme_font("font")
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	while width > size.x - 6 and font_size > 9:
		font_size -= 1
		width = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) / 2, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
