class_name CourseTimingView
extends Control

# An alternative to the large command button. Times come from the simulation,
# so rendering FPS and a second finger cannot make the pointer run faster.
var model: TimedCourse
var session: GameSession
var finger := -1
var pressed_at := 0.0
var gates := 0
var station := -1
var pointer := Vector2.ZERO
const GATES := [Vector2(0.18,0.25),Vector2(0.42,0.77),Vector2(0.67,0.25)]

func _ready() -> void:
	custom_minimum_size.y = 58
	mouse_filter = Control.MOUSE_FILTER_STOP
	visibility_changed.connect(_reset)

func _reset() -> void:
	finger = -1
	gates = 0

func _process(_delta: float) -> void:
	if not is_visible_in_tree(): return
	if model == null or not model.can_cue() or model.segment != station: _reset()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if model == null or not model.can_cue() or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		if e.canceled:
			if e.index == finger: _reset()
		elif e.pressed: _press(e.index, e.position)
		else: _release(e.index,e.position)
	elif e is InputEventScreenDrag: _drag(e.index,e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _press(-2,e.position)
		else: _release(-2,e.position)
	elif e is InputEventMouseMotion: _drag(-2,e.position)
	else: return
	accept_event()

func _press(id: int, point: Vector2) -> void:
	if finger != -1: return
	if not model.ghost.is_empty() and point.x >= size.x - 44:
		model.show_ghost = not model.show_ghost
		return
	finger = id
	station = model.segment
	pressed_at = model.phase_time
	gates = 0
	_drag(id,point)

func _width() -> float:
	return size.x - (48 if not model.ghost.is_empty() else 0)

func _drag(id: int, point: Vector2) -> void:
	if id != finger or station != model.segment: return
	pointer = point
	if station == 0 and gates < 3 and point.distance_to(GATES[gates] * Vector2(_width(),size.y)) <= 23: gates += 1

func _release(id: int, point: Vector2) -> void:
	if id != finger: return
	_drag(id,point)
	var inside := Rect2(Vector2.ZERO,size).has_point(point)
	var ok := [gates==3, true, model.phase_time-pressed_at>=0.30]
	if station == model.segment and inside and ok[station]: model.cue(session)
	_reset()

func _draw() -> void:
	if model == null or model.phase != "cue": return
	var width := _width()
	var duration := model.contact()+TimedCourse.WINDOW
	var goal := (model.contact()-TimedCourse.WINDOW)/duration
	var ink := Color("324866")
	var mid := size.y*0.5
	draw_rect(Rect2(width*goal,2,width*(1-goal),size.y-4), Color("ffdfa3"))
	draw_line(Vector2(6,mid),Vector2(width,mid),Color("8ca58e"),3)
	if model.segment == 0:
		for i in 3:
			var point: Vector2 = GATES[i]*Vector2(width,size.y)
			if i>0: draw_dashed_line(GATES[i-1]*Vector2(width,size.y),point,ink,2)
			draw_circle(point,10,Color("328169") if gates>i else ink)
			draw_string(get_theme_default_font(),point+Vector2(-4,5),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,14,13,Color.WHITE)
	if model.segment == 1: draw_line(Vector2(width*0.82,mid-15),Vector2(width*0.82,mid+15),Color("be623c"),6)
	if model.segment == 2 and finger != -1:
		draw_arc(Vector2(width*0.5,mid),18,0,TAU*minf(1,(model.phase_time-pressed_at)/0.30),36,ink,4)
	if not model.ghost.is_empty():
		draw_string(get_theme_default_font(),Vector2(width,mid+4),"Cień" if model.show_ghost else "Pokaż",HORIZONTAL_ALIGNMENT_CENTER,48,13,ink)
		if model.show_ghost and model.ghost[model.segment]>0:
			var ghost_x := width * minf(1,model.ghost[model.segment]/duration)
			draw_arc(Vector2(ghost_x,mid),11,0,TAU,32,Color("503477ae"),3)
	var at := Vector2(6+(width-12)*clampf(model.phase_time/duration,0,1),mid)
	draw_circle(at,8,ink)
	draw_circle(at,4,Color.WHITE)
