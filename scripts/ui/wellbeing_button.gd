class_name WellbeingButton
extends Button

var feeling := 3
var sleeping := false
var condition := ""

func _ready() -> void:
	custom_minimum_size = Vector2(120, 44)
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_theme_font_size_override("font_size", 12)
	add_theme_color_override("font_pressed_color", Color("6445bd"))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxEmpty.new()
		style.content_margin_left = 28
		add_theme_stylebox_override(state, style)

func _draw() -> void:
	var center := Vector2(12, size.y / 2)
	var ink := Color("4a3552")
	var face := Color("ffd16e") if feeling >= 2 else Color("dad4e6")
	match condition:
		CareEpisode.SICK:
			ink = Color("933826")
			face = Color("ffd2bf")
		CareEpisode.WEAK:
			ink = Color("80521d")
			face = Color("f6dcaa")
		CareEpisode.SAD:
			ink = Color("3b5671")
			face = Color("c8deed")
	draw_circle(center, 10, face, true, -1, true)
	draw_circle(center, 10, ink, false, 1.25, true)
	if condition == CareEpisode.SICK and feeling == 0:
		draw_line(center + Vector2(6,-7), center + Vector2(12,-7), ink, 2)
		draw_line(center + Vector2(9,-10), center + Vector2(9,-4), ink, 2)
	if condition == CareEpisode.SAD and feeling == 0:
		draw_circle(center + Vector2(5,2), 1.7, Color("4a88af"))
	for x in [-3, 3]:
		if sleeping: draw_line(center + Vector2(x - 1, -2), center + Vector2(x + 1, -2), ink, 1.5, true)
		else: draw_circle(center + Vector2(x, -2), 1, ink)
	if sleeping or feeling == 1: draw_line(center + Vector2(-3, 4), center + Vector2(3, 4), ink, 1.5, true)
	elif feeling == 2: draw_arc(center + Vector2(0, 0), 5, PI * 0.25, PI * 0.75, 12, ink, 1.5, true)
	elif feeling == 3: draw_arc(center + Vector2(0, 1), 4, 0, PI, 16, ink, 1.5, true)
	else: draw_arc(center + Vector2(0, 7), 4, PI, TAU, 16, ink, 1.5, true)
