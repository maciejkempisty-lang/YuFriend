class_name BathView
extends Control
signal finished

const Art = preload("res://scripts/ui/bath_artwork.gd")
const TASKS := ["Pocieraj gąbką sierść w kółkach.", "Spłucz pianę w każdym kółku.", "Osusz kropelki ręcznikiem."]
const RELEASE := ["Puść palec, żeby spłukać pianę.", "Puść palec, żeby wziąć ręcznik.", "Puść palec, żeby skończyć."]
const INK := Color("24483d")
const MUTED := Color("536954")
const GREEN := Color("356346")
const SCENE_RATIO := 0.68
var bath: BathSystem
var art := Art.new()
var puppy: PetAnimator = art.puppy
var frame := Control.new()
var initial_dirt := 0.0
var bold: Font
var hint := Label.new()
var _heading := Label.new()
var _step := Label.new()
var _result := ""
var _compact := false

func _ready() -> void:
	custom_minimum_size = Vector2(220, 180)
	mouse_filter = Control.MOUSE_FILTER_STOP
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	art.bath = bath
	frame.add_child(art)
	if not bold: bold = get_theme_default_font()
	for label in [_heading, _step, hint]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font", bold)
		label.add_theme_color_override("font_color", INK)
		add_child(label)
	_heading.add_theme_font_size_override("font_size", 21)
	_heading.text = "Łazienka"
	_step.add_theme_font_size_override("font_size", 13)
	_step.add_theme_color_override("font_color", MUTED)
	_step.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 14)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.custom_minimum_size.x = 216
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.max_lines_visible = 2
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	if not art.is_node_ready() or size.x < 220 or size.y < 180: return
	if bath.pointer != -2: bath.release(bath.pointer, true)
	_compact = size.y < 300
	_heading.visible = not _compact
	_step.visible = not _compact
	_heading.position = Vector2(4, 0)
	_step.position = Vector2(0, 7)
	_step.size.x = size.x - 4
	var top := 0.0 if _compact else 40.0
	var bottom := 36.0 if _compact else 103.0
	var height := minf(size.y - top - bottom, maxf(202, size.x * SCENE_RATIO))
	var width := minf(size.x, height * 2)
	frame.position = Vector2(roundf((size.x - width) / 2), top)
	frame.size = Vector2(width, height)
	art.fit(frame.size)
	hint.size = Vector2(size.x, 36 if _compact else 42)
	hint.position = Vector2(0, frame.get_rect().end.y + (0 if _compact else 60))
	_update_feedback()

func zone_center(index: int) -> Vector2:
	return frame.position + art.transform * art.target(index)

func zone_at(point: Vector2) -> int:
	if not frame.get_rect().has_point(point): return -1
	var closest := -1
	var distance := maxf(24, 18 * art.scale.x)
	for i in 3:
		var d := point.distance_to(zone_center(i))
		if d < distance:
			closest = i
			distance = d
	return closest

func _gui_input(event: InputEvent) -> void:
	if not bath.active or bath.stage == 3: return
	if event is InputEventScreenTouch:
		if event.pressed: _press(event.position, event.index)
		else: _release(event.index, event.canceled)
	elif event is InputEventScreenDrag: _move(event.position, event.index)
	elif event is InputEventMouseButton and event.device != -1 and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: _press(event.position, -1)
		else: _release(-1, false)
	elif event is InputEventMouseMotion and event.device != -1 and bath.pointer == -1:
		_move(event.position, -1)
	else: return
	accept_event()

func _press(point: Vector2, id: int) -> void:
	if bath.pointer != -2 or not frame.get_rect().has_point(point): return
	bath.press(point, id)
	art.tool = art.transform.affine_inverse() * (point - frame.position)
	_update_feedback()

func _move(point: Vector2, id: int) -> void:
	if bath.pointer != id: return
	bath.move(point, id, zone_at(point))
	art.tool = art.transform.affine_inverse() * (point - frame.position)
	_update_feedback()

func _release(id: int, canceled: bool) -> void:
	if bath.pointer != id: return
	if bath.release(id, canceled) and bath.stage == 3: finished.emit()
	_update_feedback()

func celebrate(hygiene: int) -> void:
	_result = "Czystość po kąpieli · %d%%" % hygiene
	art.celebrate()
	_update_feedback()

func _update_feedback() -> void:
	if bath.stage == 3:
		_step.text = "Gotowe!" if bath.settled else "Błąd zapisu"
		hint.text = _result if bath.settled else "Nie zapisano kąpieli. Spróbuj ponownie."
	else:
		_step.text = "Krok %d z 3" % (bath.stage + 1)
		hint.text = TASKS[bath.stage]
		if bath.covered():
			hint.text = RELEASE[bath.stage] if bath.pointer != -2 else "Dotknij sierści i puść palec."
	accessibility_name = "Łazienka. " + _step.text + ". " + hint.text
	if puppy.sprite.material is ShaderMaterial:
		var clean := 0.0
		for i in 3: clean += bath.fraction(i) / 3.0
		puppy.sprite.material.set_shader_parameter("dirt", initial_dirt * (1.0 - clean) if bath.stage == 0 else 0.0)
	art.sync()
	queue_redraw()

func _draw() -> void:
	if _compact: return
	var y := frame.get_rect().end.y + 10
	var width := size.x / 3.0
	for i in 3:
		var center := Vector2((i + 0.5) * width, y + 13)
		var is_done := i < bath.stage and (bath.stage < 3 or bath.settled)
		var current := i == bath.stage
		var tint := GREEN if is_done or current else MUTED
		if is_done:
			draw_texture_rect(GameIcons.texture("check", GREEN), Rect2(center - Vector2(10,10), Vector2(20,20)), false)
		else:
			var texture: Texture2D = Art.SHEETS[Art.TOOLS[i]]
			var extent := texture.get_size() * minf(30.0 / texture.get_width(), 23.0 / texture.get_height())
			draw_texture_rect(texture, Rect2(center - extent / 2, extent), false, Color(1,1,1,1 if current else 0.65))
		draw_string(bold if current else get_theme_default_font(), Vector2(width * i, y + 41),
			BathSystem.LABELS[i], HORIZONTAL_ALIGNMENT_CENTER, width, 14, tint)
		draw_rect(Rect2(width * i + 4, y + 47, width - 8, 3), GREEN if current or is_done else Color("e4e6d5"))
