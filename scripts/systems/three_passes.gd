extends RefCounted

# Presentation and scoring use the same circular hit area in screen pixels.
const ORIGIN := Vector2(0.5, 0.84)
const RADIUS := 0.105
const START := Vector2(0.5, 0.60)
const FLIGHT := 0.65
const RETURN := 1.05
var goals: Array[Vector2] = []
var pointer := ORIGIN
var landing := ORIGIN
var elapsed := 0.0
var hit := false
var tip := ""
var field := Vector2.ONE
var aim_time := 0.0
var locked := false
var perfect := false
var history: Array[bool] = []
var centers := 0

func start(rng: RandomNumberGenerator) -> void:
	var direction := -1 if rng.randi_range(0, 1) == 0 else 1
	goals.assign([Vector2(0.50 + direction * rng.randf_range(0.22, 0.30), 0.57),
		Vector2(0.50 - direction * rng.randf_range(0.19, 0.25), 0.40),
		Vector2(0.50, 0.27)])
	history.clear()
	centers = 0
	_reset_aim()

func _reset_aim() -> void:
	elapsed = 0
	aim_time = 0
	locked = false
	pointer = ORIGIN
	landing = ORIGIN
	tip = ""
	hit = false
	perfect = false

func next() -> void:
	goals.pop_front()
	_reset_aim()

func radius() -> float:
	return minf(field.x, field.y) * RADIUS

func distance(point: Vector2) -> float:
	return ((point - target()) * field).length()

func launch(point: Vector2) -> void:
	var center := target()
	goals[0] = center
	locked = true
	landing = point.clamp(Vector2(0.08, 0.16), Vector2(0.92, 0.85))
	hit = distance(point) <= radius()
	perfect = distance(point) <= radius() * 0.4
	if hit:
		tip = "W sam środek!" if perfect else "Celnie! Przynoszę piłkę."
	elif absf(point.x - center.x) > absf(point.y - center.y):
		tip = "Spróbuj bardziej w prawo." if point.x < center.x else "Spróbuj bardziej w lewo."
	else:
		tip = "Rzuć trochę dalej." if point.y > center.y else "Rzuć trochę bliżej."

func advance(delta: float) -> bool:
	var before := elapsed
	elapsed = minf(elapsed + delta, FLIGHT + RETURN)
	if before < FLIGHT and elapsed >= FLIGHT:
		history.append(hit)
		if perfect: centers += 1
	return elapsed >= FLIGHT + RETURN

func target() -> Vector2:
	if locked or goals.size() == 3: return goals[0]
	var offset := 0.075 * sin(aim_time * 1.7) if goals.size() == 2 else 0.25 * sin(aim_time * 1.95)
	return goals[0] + Vector2(offset, 0)

func dog() -> Vector2:
	if elapsed <= FLIGHT: return START.lerp(landing, smoothstep(0, FLIGHT, elapsed))
	return landing.lerp(START, smoothstep(FLIGHT, FLIGHT + RETURN - 0.24, elapsed))

func delivered_ball(mouth: Vector2) -> Vector2:
	# Leave the ball on the rug while the dog stays in the same place
	# between throws. Interpolate from the current sprite's muzzle.
	var contact := smoothstep(FLIGHT, FLIGHT + 0.12, elapsed)
	var release := smoothstep(FLIGHT + RETURN - 0.28, FLIGHT + RETURN, elapsed)
	return landing.lerp(mouth, contact).lerp(ORIGIN, release)

func arc(point: Vector2, t: float) -> Vector2:
	return ORIGIN.lerp(point, t) - Vector2(0, 0.16 * sin(t * PI))

func ball() -> Vector2:
	return arc(landing, minf(elapsed / FLIGHT, 1))
