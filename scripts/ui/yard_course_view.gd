class_name YardCourseView
extends Node2D
var playing := false
var runner: PetAnimator
var timed: TimedCourse

func pace(model: TimedCourse, puppy: PetAnimator) -> void:
	timed = model
	if timed.active(): queue_redraw()
	var point := model.ghost_point()
	if not point.is_finite():
		if runner!=null: runner.hide()
		return
	if runner==null:
		runner = PetAnimator.new()
		add_child(runner)
		runner.set_skin(puppy.skin)
		runner.modulate = Color(0.72,0.68,1.0,0.36)
	runner.show()
	runner.scale = puppy.scale
	var clip := "run" if runner.position.distance_to(point)>0.1 else "idle"
	if runner.current!=clip: runner.request_clip(clip)
	runner.position = point-Vector2(0,22)

var draw_sign := true
func block(point: Vector2, extent: Vector2, color: String) -> void:
	draw_rect(Rect2((point / 3).round() * 3, extent), Color(color))
func _draw() -> void:
	# A folded course sign remains visible; props unfold only during a round.
	if draw_sign:
		block(Vector2(1000, 240), Vector2(6, 54), "947354")
		block(Vector2(979, 234), Vector2(54, 27), "e5ce96")
		block(Vector2(991, 246), Vector2(30, 3), "648778")
	if not playing: return
	if timed != null and timed.active():
		_track()
		return
	for x in [860, 920, 980]:
		block(Vector2(x - 12, 309), Vector2(24, 6), "e7c080")
		block(Vector2(x - 9, 300), Vector2(18, 9), "cc865f")
		block(Vector2(x - 6, 291), Vector2(12, 9), "f4e3bc")
		block(Vector2(x - 3, 285), Vector2(6, 6), "cc865f")
	for x in [1085, 1115]:
		block(Vector2(x, 276), Vector2(6, 42), "a77d56")
		block(Vector2(x - 6, 315), Vector2(18, 6), "947354")
	block(Vector2(1079, 288), Vector2(48, 6), "f2d4a2")
	block(Vector2(1094, 288), Vector2(12, 6), "cc865f")
	block(Vector2(1237, 315), Vector2(66, 9), "987557")
	block(Vector2(1231, 306), Vector2(78, 9), "d6b780")
	block(Vector2(1255, 306), Vector2(30, 3), "e8d8ad")

# The centre line follows the same world coordinates as the running dog.
func _track() -> void:
	var route := YardCourse.PATH
	var cursor: Vector2 = route[0]
	for i in range(1,route.size()):
		var end: Vector2 = route[i]
		for k in range(1,7):
			var dot := cursor.lerp(end, k/7.0)
			var passed := timed.segment > 0 or timed.step > i
			block(dot-Vector2(3,3), Vector2(6,6), "ffe9a8" if passed else "fff4d9")
		cursor = end
	for x in [860,920,980]:
		_cone(x)
	for x in [1083,1119]:
		block(Vector2(x-9,315),Vector2(24,6),"567944")
		block(Vector2(x-6,312),Vector2(18,6),"843e35")
		block(Vector2(x-3,270),Vector2(12,45),"653538")
		block(Vector2(x,273),Vector2(6,39),"fa8660")
		block(Vector2(x,273),Vector2(3,39),"ffc473")
	block(Vector2(1077,282),Vector2(57,15),"793834")
	for i in 6:
		block(Vector2(1080+9*i,285),Vector2(9,9),"ff794c" if i%2 else "fff1cb")
	_flag(Vector2(1086,270),false)
	for x in range(1146,1236,18): block(Vector2(x,318),Vector2(9,3),"ffefb9")
	block(Vector2(1227,315),Vector2(87,9),"517647")
	block(Vector2(1227,300),Vector2(87,18),"304e55")
	block(Vector2(1230,303),Vector2(81,12),"3a9b91")
	for x in range(1233,1311,12):
		block(Vector2(x,303),Vector2(6,6),"fff8dc")
		block(Vector2(x+6,309),Vector2(6,6),"fff8dc")
	for x in [1230,1302]:
		block(Vector2(x,237),Vector2(6,63),"644137")
		block(Vector2(x,240),Vector2(3,60),"ffcc70")
		_flag(Vector2(x+3,237),true)
	for i in 6:
		block(Vector2(1230+i*12,237),Vector2(12,9),"fff2cd" if i%2==0 else "423251")
		block(Vector2(1230+i*12,246),Vector2(12,9),"423251" if i%2==0 else "fff2cd")
	if timed.phase == "cue":
		var x: int = [920,1101,1297][timed.segment]
		var y: int = [243,222,207][timed.segment] + roundi(sin(timed.phase_time*7)*4)
		var color := "ffcf54" if timed.in_target() else "fffceb"
		for k in 3:
			block(Vector2(x-12+3*k,y+3*k),Vector2(27-6*k,9),"473146")
			block(Vector2(x-9+3*k,y+3*k),Vector2(21-6*k,6),color)
		if timed.in_target():
			for side in [-1,1]:
				block(Vector2(x+side*23-3,y),Vector2(6,9),"fff8c9")
				block(Vector2(x+side*23-6,y+3),Vector2(12,3),"fff8c9")

func _cone(x: int) -> void:
	block(Vector2(x-15,315),Vector2(33,6),"6f8546")
	block(Vector2(x-15,306),Vector2(30,9),"7c4239")
	block(Vector2(x-12,306),Vector2(24,6),"fa9150")
	for i in 4:
		var w := 12 - i*3
		block(Vector2(x-w,300-i*6),Vector2(w*2,9),"85443b")
		if w>3: block(Vector2(x-w+3,300-i*6),Vector2(w*2-6,6),"ffecbb" if i==1 else "ff824c")

func _flag(at: Vector2, finish: bool) -> void:
	for i in 5:
		var y := 3 * roundf(sin(timed.elapsed*5+i*0.7))
		var p := at + Vector2(i*6, y-15)
		block(p, Vector2(6,18-i*3),"773737")
		block(p, Vector2(6,15-i*3),"ff7960" if finish else "ffcd57")
