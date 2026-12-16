class_name TrainingGesture
extends Control

signal completed
const HINTS := {
	"stay": "Przytrzymaj koło, aż piłka się zatrzyma. Potem puść.",
	"lie": "Poprowadź smakołyk w dół na matę.",
	"paw": "Dotknij łapki, kiedy ją uniosę.",
	"bow": "Dotknij przednich łap, gdy się ukłonię.",
	"come": "Wybierz lewą lub prawą stronę. Potem dotknij mnie.",
	"bark": "Odpowiedz dwoma stuknięciami, gdy koło się rozjaśni.",
	"roll": "Przesuń po macie od kropki do strzałki.",
	"spin": "Zatocz koło w dowolną stronę. Zacznij przy kropce.",
	"sit": "Dotknij, gdy pupa zetknie się z podłogą."
}
const INK := Color("244f41")
const SUN := Color("ffd783")
const MILK := Color("fff7db")
const GREEN := Color("aada9a")
var key := "lie"
var hold_mode := false
var pointer := -2
var elapsed := 0.0
var clock := 0.0
var progress := 0.0
var finished := false
var message := ""
var dog := Rect2()
var facing_left := false
var cue_open := false
var side := 0
var taps := 0
var last_tap := -1.0
var turn := 0.0
var angle := 0.0
var pressed := Vector2.ZERO
var accepted := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	reset()

func prepare(trick: String) -> void:
	key = trick
	hold_mode = key == "stay"
	finished = false
	side = 0
	cue_open = false
	clock = 0
	reset()

func reset() -> void:
	pointer = -2
	elapsed = 0
	progress = 0
	turn = 0
	taps = 0
	last_tap = -1
	accepted = false
	message = HINTS["stay" if hold_mode else key]
	queue_redraw()

func hub() -> Vector2:
	if not dog.has_area(): return size / 2
	return dog.get_center().clamp(Vector2(36, 36), (size - Vector2(36, 36)).max(Vector2(36, 36)))

func radius() -> float:
	return clampf(minf(size.x, size.y) * 0.32, 32, 98)

func pivot() -> Vector2:
	var margin := Vector2.ONE * (radius() + 16)
	return hub().clamp(margin, (size - margin).max(margin))

func point(ratio: float) -> Vector2:
	var center := hub()
	var direction := -1.0 if facing_left else 1.0
	if hold_mode:
		return Vector2(size.x * (0.84 if center.x < size.x * 0.5 else 0.16), size.y * 0.64)
	match key:
		"lie":
			var height := minf(110.0, size.y - 44.0)
			var bottom := clampf(dog.end.y + 10, height + 22, size.y - 22) if dog.has_area() else size.y / 2 + height / 2
			return Vector2(clampf(center.x + direction * dog.size.x * 0.34, 24, size.x - 24), bottom - height * (1.0 - ratio))
		"spin": return pivot() + Vector2.from_angle(-PI / 2 + ratio * TAU) * radius()
		"roll": return Vector2(46 + (size.x - 92) * ratio, minf(center.y + 0.34 * dog.size.y, size.y - 24))
		"come":
			if side == 0: return Vector2(40 + (size.x - 80) * ratio, size.y * 0.78)
		"paw", "bow":
			return (center + Vector2(direction * dog.size.x * (0.25 if key == "paw" else 0.23), dog.size.y * (0.15 if key == "paw" else 0.34))).clamp(Vector2(26, 26), size - Vector2(26, 26))
	return center

func press(at: Vector2, id: int) -> void:
	if finished or pointer != -2 or not at.is_finite(): return
	if key == "come" and side == 0:
		if minf(at.distance_to(point(0)), at.distance_to(point(1))) > 42: return
	elif at.distance_to(point(0)) > (maxf(44, dog.size.x * 0.45) if key in ["come", "sit", "bow", "paw", "bark"] else 40): return
	pointer = id
	pressed = at
	elapsed = 0
	progress = 0
	turn = 0
	angle = (at - pivot()).angle()
	accepted = cue_open
	queue_redraw()

func move(at: Vector2, id: int) -> void:
	if pointer != id or finished or not at.is_finite(): return
	if hold_mode:
		if at.distance_to(point(0.5)) > 55: reset()
	elif key in ["lie", "roll"]:
		var path := point(1) - point(0)
		var ratio := clampf((at - point(0)).dot(path) / maxf(1, path.length_squared()), 0, 1)
		if at.distance_to(point(ratio)) > 45 or ratio < progress - 0.25: reset()
		else: progress = maxf(progress, ratio)
	elif key == "spin":
		var delta := at - pivot()
		if absf(delta.length() - radius()) > radius() * 0.65:
			reset()
			return
		var change := angle_difference(angle, delta.angle())
		if absf(change) > PI * 0.65:
			reset()
			return
		turn += change
		angle = delta.angle()
		progress = minf(1, absf(turn) / TAU)
	queue_redraw()

func release(at: Vector2, id: int, canceled: bool = false) -> void:
	if pointer != id or finished: return
	if canceled or not at.is_finite():
		reset()
		return
	move(at, id)
	if pointer != id: return
	pointer = -2
	var success := false
	if hold_mode: success = elapsed >= 2 and elapsed <= 3 and at.distance_to(point(0.5)) <= 55
	elif key in ["lie", "roll"]: success = progress >= 0.9 and at.distance_to(point(1)) <= 40
	elif key == "spin": success = progress >= 0.75
	elif at.distance_to(pressed) < 40:
		if key == "come" and side == 0:
			side = -1 if pressed.x < size.x / 2 else 1
			message = "Teraz dotknij pieska, żeby przywołać go na wybraną stronę."
			queue_redraw()
			return
		success = key == "come" or accepted
		if key == "bark" and success:
			if taps == 0 or clock - last_tap > 1.0:
				taps = 1
				last_tap = clock
				message = "Jeszcze jedno stuknięcie!"
				return
			success = clock - last_tap > 0.08
	if success: complete()
	else:
		reset()
		message = "Spróbuj jeszcze raz. " + str(HINTS[key])

func complete() -> void:
	if finished: return
	finished = true
	pointer = -2
	completed.emit()

func _gui_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch:
		if event.pressed: press(event.position, event.index)
		else: release(event.position, event.index, event.canceled)
	elif event is InputEventScreenDrag: move(event.position, event.index)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: press(event.position, -1)
		else: release(event.position, -1)
	elif event is InputEventMouseMotion: move(event.position, -1)
	accept_event()

func _process(delta: float) -> void:
	if finished or (is_inside_tree() and not is_visible_in_tree()): return
	clock += minf(delta, 0.1)
	if taps > 0 and clock - last_tap > 1.0: reset()
	if pointer != -2 and hold_mode:
		elapsed += minf(delta, 0.1)
		message = "Puść teraz!" if elapsed >= 2 else ("Jeszcze chwila… %.1f s" % (2 - elapsed)).replace(".", ",")
		if elapsed > 3:
			reset()
			message = "Za długo. Spróbuj ponownie."
	queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]: reset()

func ring(at: Vector2, r: float, color: Color) -> void:
	draw_arc(at, r, 0, TAU, 48, INK, 7, true)
	draw_arc(at, r, 0, TAU, 48, color, 3.5, true)

func _draw() -> void:
	if finished or size.y < 60: return
	var font := get_theme_default_font()
	if hold_mode:
		var at := point(0)
		var fraction := minf(elapsed / 2, 1)
		draw_circle(at, 29, GREEN if elapsed >= 2 else MILK)
		ring(at, 30, MILK)
		draw_arc(at, 32, -PI / 2, -PI / 2 + TAU * fraction, 48, INK, 6, true)
		draw_string(font, at + Vector2(-30, 5), "PUŚĆ" if elapsed >= 2 else "Trzymaj", HORIZONTAL_ALIGNMENT_CENTER, 60, 13, INK)
		var ball := Vector2(22 + (size.x - 44) * smoothstep(0, 1, fraction), size.y - 22)
		draw_circle(ball, 15, Color("7a4429"))
		draw_circle(ball, 12, Color("ee9353"))
		draw_arc(ball, 9, progress + fraction * TAU, fraction * TAU + PI, 20, MILK, 3)
	elif key == "come" and side == 0:
		for i in 2:
			draw_circle(point(i), 26, MILK)
			ring(point(i), 26, SUN)
			draw_string(font, point(i) + Vector2(-25, 5), "Tu!", HORIZONTAL_ALIGNMENT_CENTER, 50, 16, INK)
	elif key in ["spin", "roll", "lie"]:
		if key == "spin":
			ring(pivot(), radius(), MILK)
			if absf(turn) > 0.01:
				draw_arc(pivot(), radius(), -PI / 2, -PI / 2 + turn, 48, INK, 6, true)
		else:
			draw_line(point(0), point(1), INK, 9, true)
			draw_line(point(0), point(1), MILK, 4, true)
			var path := (point(1) - point(0)).normalized()
			for sign_y in [-1, 1]: draw_line(point(1), point(1) - path * 13 + path.orthogonal() * sign_y * 11, INK, 5, true)
		var dot := point(-progress if turn < 0 else progress)
		draw_circle(dot, 17, SUN)
		ring(dot, 17, INK)
		if key == "lie": draw_texture_rect(GameIcons.texture("treat", INK), Rect2(dot - Vector2(12, 12), Vector2(24, 24)), false)
	elif cue_open or key == "come":
		ring(point(0), 26 + 3 * sin(clock * 10), GREEN if taps == 0 else SUN)
