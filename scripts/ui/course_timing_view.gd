class_name CourseTimingView
extends Control

# One input rule for all stations. The simulation owns both the clock and
# the scoring window. Dragging or holding a single contact is still valid.
const INK := Color("332c4b")
const PAPER := Color("fff7dd")
const GOLD := Color("ffce59")
const GREEN := Color("74e2ba")
const LIGHT := Color("fffdf7")
const CORAL := Color("ff996c")
const GATES := [Vector2(0.18,0.25),Vector2(0.42,0.77),Vector2(0.67,0.25)]
const PAD := 20.0
const LEAD_OUT := 0.12
var model: TimedCourse
var session: GameSession
var finger := -1
var station := -1
var panel := StyleBoxFlat.new()
var hud := Control.new()
var clock := Button.new()
var room: RoomView

func attach(yard: RoomView, font: Font) -> void:
	room = yard
	hud.mouse_filter = MOUSE_FILTER_IGNORE
	hud.hide()
	room.add_child(hud)
	room.gui_input.connect(_field_input)
	hud.draw.connect(_progress)
	hud.add_child(clock)
	clock.size = Vector2(76, 44)
	clock.add_theme_font_override("font", font)
	clock.add_theme_font_size_override("font_size", 14)
	for state in ["normal","disabled","focus","pressed","hover"]:
		clock.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for key in ["font_color","font_disabled_color","font_hover_color","font_focus_color","font_pressed_color"]:
		clock.add_theme_color_override(key, GOLD)
	clock.pressed.connect(func(): model.show_ghost = not model.show_ghost)

func _ready() -> void:
	custom_minimum_size.y = 78
	mouse_filter = Control.MOUSE_FILTER_STOP
	accessibility_name = "Tor. Stuknij, gdy łapka trafi na złote pole."
	panel.bg_color = INK
	panel.set_corner_radius_all(17)
	visibility_changed.connect(_reset)
	resized.connect(_release_capture)

func _release_capture() -> void:
	finger = -1
	station = -1

func _reset() -> void:
	_release_capture()
	hud.visible = is_visible_in_tree() and model != null and model.active()
	if hud.visible: _sync_hud()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_release_capture()

func _sync_hud() -> void:
	hud.position = Vector2(room.overlay_left, room.hud_bottom)
	hud.size = Vector2(minf(444, room.overlay_right - room.overlay_left), 44)
	var ghost := model.ghost.size() == 3 and model.practice < 0
	clock.disabled = not ghost
	clock.accessibility_name = "Ukryj cień rekordu" if model.show_ghost else "Pokaż cień rekordu"
	var label := "%.1f s" % model.elapsed if model.practice < 0 else "Próba"
	if ghost: label += " ◉" if model.show_ghost else " ○"
	if clock.text != label: clock.text = label
	hud.queue_redraw()

func _process(_delta: float) -> void:
	if not is_visible_in_tree(): return
	if model == null or not model.can_cue() or model.segment != station: _release_capture()
	if model == null or not model.active(): return
	_sync_hud()
	queue_redraw()

func _field_input(e: InputEvent) -> void:
	if not room.timed_run or not model.can_cue() or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		_touch(e.index, e.position, e.pressed, e.canceled, true)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_touch(-2, e.position, e.pressed, e.canceled, true)

func _gui_input(e: InputEvent) -> void:
	if model == null or not model.can_cue() or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		_touch(e.index, e.position, e.pressed, e.canceled)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_touch(-2, e.position, e.pressed, e.canceled)
	elif e is not InputEventScreenDrag: return
	accept_event()

func _touch(id: int, point: Vector2, down: bool, cancelled: bool, on_field := false) -> void:
	if cancelled:
		if id == finger: _release_capture()
		return
	var inside := room.render_rect.has_point(point) if on_field else Rect2(Vector2.ZERO,size).has_point(point)
	if down:
		if finger == -1 and inside:
			finger = id
			station = model.segment
	elif id == finger:
		var valid := station == model.segment and inside
		_release_capture()
		if valid: model.cue(session)

func _progress() -> void:
	if not model.active() or hud.size.x < 240: return
	hud.draw_style_box(panel, Rect2(Vector2.ZERO, hud.size))
	var width := (hud.size.x - 82) / 3.0
	for i in 3:
		var start := 77 + width * i
		var stage := 0 if model.practice == i else i
		var grade := model.grades[stage] if (model.practice < 0 or model.practice == i) and model.grades.size() > stage else -1
		var active := model.segment == i
		var color := PAPER if active else Color("bdb7ce")
		if active or grade >= 0:
			var bg: Color = PAPER if grade < 0 else [CORAL, GREEN, GOLD][grade]
			hud.draw_line(Vector2(start + 14,22), Vector2(start + width - 14,22), bg, 28)
			for x in [start + 14, start + width - 14]: hud.draw_circle(Vector2(x,22),14,bg,true,-1,true)
			color = INK
		var text: String = model.STATIONS[i]
		var prefix: String = ["× ","✓ ","★ "][grade] if grade >= 0 else ""
		if width > 76 or i > 0 or grade >= 0: text = prefix + text
		hud.draw_string(clock.get_theme_font("font"), Vector2(start,27), text, HORIZONTAL_ALIGNMENT_CENTER, width, 13, color)

func _paw(at: Vector2, ready: bool) -> void:
	if ready: draw_circle(at, 19, Color("fff1a7ad"), true, -1, true)
	draw_circle(at, 16, INK, true, -1, true)
	draw_circle(at, 14, GREEN if ready else LIGHT, true, -1, true)
	draw_circle(at + Vector2(0, 3), 5, INK, true, -1, true)
	for x in [-1,1]:
		draw_circle(at + Vector2(x*3, -6), 2.45, INK, true, -1, true)
		draw_circle(at + Vector2(x*7, -2), 2.1, INK, true, -1, true)
		draw_circle(at + Vector2(x*3.4, 5), 3.0, INK, true, -1, true)

func _finish_flag(x: float, y: float) -> void:
	draw_line(Vector2(x,y+12),Vector2(x,y-14), PAPER, 2)
	for col in 4:
		for row in 3:
			draw_rect(Rect2(x+col*4,y-14+row*4,4,4),LIGHT if (col+row)%2==0 else INK)

func _path(t: float) -> Vector2:
	var y := 0.0
	if model.segment == 0: y = -sin(t * TAU * 1.5) * 11
	if model.segment == 1: y = -12.0 * sin(t * PI)
	return Vector2(PAD + (size.x - 2*PAD) * t, size.y * 0.5 + y)

func _draw() -> void:
	if model == null or not model.active(): return
	draw_style_box(panel,Rect2(Vector2.ZERO,size))
	var demo := model.phase in ["countdown", "approach"]
	var running := model.phase == "cue" and not model.judged
	if not running and not demo:
		_receipt()
		return
	var duration := model.contact() + model.WINDOW + LEAD_OUT
	var t := fposmod(model.phase_time, duration) / duration if demo else model.phase_time / duration
	var goal := _path(model.contact()/duration)
	var half := (size.x - 2*PAD)*model.WINDOW/duration
	var region := Rect2(goal.x-half, 6, half*2, size.y-12)
	var ready := region.has_point(_path(t)) if demo else model.in_target()
	draw_rect(region, GOLD if not ready else Color("ffe28a"))
	for side in [-1,1]:
		var apex := Vector2(goal.x, size.y/2 + side*(size.y/2-16))
		draw_colored_polygon(PackedVector2Array([apex,apex+Vector2(-6,side*6),apex+Vector2(6,side*6)]), INK)
	for i in range(1,41):
		var at := i/40.0
		var color := Color("815535") if region.has_point(_path(at)) else Color("aaa2be")
		if at <= t and not region.has_point(_path(at)): color = GREEN
		draw_line(_path(at-0.025), _path(at), color, 3, true)
	if model.segment == 0:
		for x in [0.19,0.38,0.56]:
			var p := _path(x)
			draw_circle(p,6,INK,true,-1,true)
			draw_circle(p,4,GREEN if t >= x else PAPER,true,-1,true)
	elif model.segment == 1:
		for x in [0.35,0.55]:
			var p := _path(x)
			draw_rect(Rect2(p+Vector2(-3,4),Vector2(6,25)), CORAL)
			draw_rect(Rect2(p+Vector2(-6,26),Vector2(12,4)), PAPER)
		draw_line(_path(0.35)+Vector2(0,9),_path(0.55)+Vector2(0,9),PAPER,4)
	else: _finish_flag(size.x - 20, size.y * 0.5)
	if not demo and model.show_ghost and model.ghost.size()==3 and model.ghost[model.segment]>0:
		draw_circle(_path(minf(1,model.ghost[model.segment]/duration)), 9, Color("9675cd"), false, 2.5, true)
	_paw(_path(t), ready)

func _receipt() -> void:
	var color := CORAL if model.missed else GREEN
	var y := size.y * 0.5
	var message := model.feedback
	if model.phase == "slalom": message = "Slalom · %d/%d" % [model.step, (model.LONG_PATH.size() if model.longer else YardCourse.PATH.size())-1]
	if model.phase == "jump": message = "Hop!"
	if model.phase == "podium": message = "Do mety!"
	if model.phase == "finish": message = "Meta!"
	draw_string(clock.get_theme_font("font"), Vector2(2,y+5),message,HORIZONTAL_ALIGNMENT_CENTER,size.x-4,17,color)
	if model.phase == "penalty":
		var fraction := clampf(model.phase_time / model.PENALTY, 0, 1)
		draw_line(Vector2(24, y+21),Vector2(24+(size.x-48)*fraction,y+21),color,4)
	elif not model.missed:
		for i in 5:
			var x := 10 + (i*37 + model.phase_time * 115)
			var pos := Vector2(fposmod(x, size.x-20)+10, 10 + (i%2)*(size.y - 23))
			draw_rect(Rect2(pos, Vector2(5,4)), [GOLD,GREEN,CORAL][i%3])
