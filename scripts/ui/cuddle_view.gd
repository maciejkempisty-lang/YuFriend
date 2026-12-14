class_name CuddleView
extends Control

signal stroked(length: float, spot: int)
signal stroke_ended(cancelled: bool)
var _last := Vector2.ZERO
var model: CuddleSystem
var puppy := PetAnimator.new()
var _pointer := -1
var _requested := ""
var _mat := StyleBoxFlat.new()

func _ready() -> void:
	custom_minimum_size = Vector2(240, 260)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mat.bg_color = Color("efe5d5")
	_mat.set_corner_radius_all(20)
	add_child(puppy)
	puppy.set_skin(load("res://data/skins/puppy_pixel.tres"))
	puppy.request_clip("idle_lie")
	gui_input.connect(_on_input)
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			_requested = ""
			_pointer = -1)

func _process(_delta: float) -> void:
	if model == null or not is_visible_in_tree(): return
	puppy.scale = Vector2.ONE * size.x / 360.0
	puppy.position = Vector2(size.x * 0.50, size.y * 0.80)
	puppy.facing_left = false
	if _requested != model.reaction:
		_requested = model.reaction
		puppy.request_clip(model.reaction)

func _on_input(event: InputEvent) -> void:
	if model == null or event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch:
		if event.pressed: _down(event.position, event.index)
		else: _up(event.position, event.index, event.canceled)
		accept_event()
	elif event is InputEventScreenDrag:
		_move(event.position, event.index)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: _down(event.position, -2)
		else: _up(event.position, -2)
		accept_event()
	elif event is InputEventMouseMotion and _pointer == -2:
		_move(event.position, -2)
		accept_event()

func _down(point: Vector2, id: int) -> void:
	if _pointer != -1: return
	_pointer = id
	_last = point

func _move(point: Vector2, id: int) -> void:
	if _pointer != id or point == _last: return
	var stroke := puppy.sample_stroke(get_global_transform() * _last, get_global_transform() * point)
	if stroke.fraction > 0:
		stroked.emit(_last.distance_to(point) * stroke.fraction, stroke.spot)
		if puppy.current == "idle" and puppy.pending.is_empty(): _requested = ""
	_last = point

func _up(point: Vector2, id: int, cancelled: bool = false) -> void:
	if _pointer != id: return
	if not cancelled: _move(point, id)
	_pointer = -1
	stroke_ended.emit(cancelled)

func _draw() -> void:
	draw_style_box(_mat, Rect2(Vector2.ZERO, size))
