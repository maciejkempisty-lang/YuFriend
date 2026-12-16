extends RefCounted

# A separate playfield keeps all three distances reachable at every camera zoom.
const ORIGIN := Vector2(0.5, 0.84)
const RADIUS := 0.105
const FLIGHT := 0.65
const RETURN := 1.05
var goals: Array[Vector2] = []
var pointer := ORIGIN
var landing := ORIGIN
var elapsed := 0.0
var hit := false
var tip := ""

func start(rng: RandomNumberGenerator) -> void:
	var direction := -1 if rng.randi_range(0, 1) == 0 else 1
	goals.assign([Vector2(0.50 + direction * 0.26, 0.58), Vector2(0.50 - direction * 0.29, 0.40), Vector2(0.50, 0.26)])
	elapsed = 0
	pointer = ORIGIN
	landing = ORIGIN
	tip = ""
	hit = false

func next() -> void:
	goals.pop_front()
	pointer = ORIGIN
	elapsed = 0

func launch(point: Vector2) -> void:
	landing = point.clamp(Vector2(0.10, 0.20), Vector2(0.90, 0.83))
	hit = target().distance_to(landing) <= RADIUS
	tip = "W sam środek!" if hit else ("Rzuć trochę dalej." if landing.y > target().y + 0.09 else "Wyceluj bliżej obręczy.")

func advance(delta: float) -> bool:
	elapsed = minf(elapsed + delta, FLIGHT + RETURN)
	return elapsed >= FLIGHT + RETURN

func target() -> Vector2:
	return goals[0]

func dog() -> Vector2:
	if elapsed <= FLIGHT: return Vector2(0.50, 0.60).lerp(landing, smoothstep(0, FLIGHT, elapsed))
	return landing.lerp(ORIGIN, smoothstep(FLIGHT, FLIGHT + RETURN, elapsed))

func ball() -> Vector2:
	var t := minf(elapsed / FLIGHT, 1)
	return ORIGIN.lerp(landing, t) - Vector2(0, 0.16 * sin(t * PI))
