extends RefCounted

# A stroke is measured in yard coordinates, independent of screen size and FPS.
const FIELD := Vector2(400, 495)
const REACH := 310.0
const RADIUS := 34.0
const GOALS := [5, 7, 9]
const COUNTS := [14, 16, 17]
const MAX_SCORE := 14 + 16 + 17 + 2 * 2
const ROUTES := [
	[Vector2(68,299), Vector2(126,274), Vector2(183,275), Vector2(235,304), Vector2(291,326)],
	[Vector2(68,379), Vector2(104,335), Vector2(137,292), Vector2(187,271), Vector2(238,293), Vector2(280,337)],
	[Vector2(53,333), Vector2(92,293), Vector2(140,278), Vector2(183,304), Vector2(216,345), Vector2(259,370), Vector2(305,362)]
]
const FLIGHT := 0.52
signal sound(key: String)

class Leaf:
	var home: Vector2
	var pos: Vector2
	var offset: float
	var rotation: float
	var color: int
	var form: int
	var width: float
	var caught := false

	func _init(at: Vector2, gold: bool, rng: RandomNumberGenerator) -> void:
		home = at
		pos = home
		offset = rng.randf_range(0, TAU)
		rotation = rng.randf_range(-1.1, 1.1)
		color = 4 if gold else rng.randi_range(0, 3)
		form = 0 if gold else rng.randi_range(0, 2)
		width = 36.0 if gold else rng.randf_range(26, 32)

var layout_seed := 0
var stage := 0
var phase := ""
var time := 0.0
var age := 0.0
var items: Array[Leaf] = []
var gathered: Array[Leaf] = []
var trail := PackedVector2Array()
var start_pos: Vector2
var pile: Vector2
var remaining := REACH
var score := 0
var points := 0
var earned: Array[bool] = []
var launch := 0.0
var impact := 0.0
var retry := false

func start(seed_value: int) -> void:
	layout_seed = seed_value
	points = 0
	earned.clear()
	stage = 0
	_layout()

func next_jump() -> void:
	if phase != "done" or stage == 2: return
	stage += 1
	_layout()

func goal() -> int:
	return GOALS[stage]

func _layout() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout_seed * 551 + stage * 8383
	var flip := rng.randf() > 0.5
	var high := rng.randf() > 0.5
	start_pos = Vector2(302 if flip else 98, 192)
	time = 0
	items.clear()
	# Place a reachable arc before scattering the other leaves. Only round one
	# reveals the route. Its reflection and the golden leaf stay fixed on replay.
	for i in ROUTES[stage].size():
		var p: Vector2 = ROUTES[stage][i]
		if flip: p.x = FIELD.x - p.x
		if high: p.y = 663 - p.y
		p += Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4))
		items.append(Leaf.new(p, i == [-1, 4, 3][stage], rng))
	for attempt in 600:
		if items.size() == COUNTS[stage]: break
		var point := Vector2(rng.randf_range(44,356), rng.randf_range(221,446))
		var clear := true
		for other in items:
			if other.home.distance_to(point) < (55 if attempt < 400 else 46):
				clear = false
				break
		if clear: items.append(Leaf.new(point, false, rng))
	_reset_stroke()
	_wind()

func _reset_stroke() -> void:
	phase = "ready"
	age = 0
	retry = false
	score = 0
	remaining = REACH
	gathered.clear()
	trail.clear()
	for leaf in items: leaf.caught = false

func _wind() -> void:
	if stage != 2: return
	for leaf in items:
		if leaf.caught: continue
		leaf.pos = leaf.home + Vector2(
			sin(time * 1.8 + leaf.home.y / 103) * 12 + sin(time * 1.35 + leaf.offset) * 4,
			cos(time * 2.7 + leaf.offset) * 4)

func advance(delta: float) -> void:
	time += delta
	age += delta
	if phase in ["ready", "drag"]:
		_wind()
		# A stationary finger can wait for the wind without spending reach.
		if stage == 2 and phase == "drag" and remaining > 0: _collect()
	elif phase == "rush":
		if age >= impact and age - delta < impact: sound.emit("happy")
		if age >= impact + (1.35 if earned.back() else 0.95):
			phase = "done"
			age = 0

func _bounded(normalized: Vector2) -> Vector2:
	return (normalized * FIELD).clamp(Vector2(46,211), Vector2(354,455))

func begin(point: Vector2) -> void:
	if phase != "ready": return
	phase = "drag"
	retry = false
	pile = _bounded(point)
	_collect()

func _collect() -> void:
	for leaf in items:
		if leaf.caught or leaf.pos.distance_squared_to(pile) > RADIUS * RADIUS: continue
		leaf.caught = true
		gathered.append(leaf)
		var prev := score
		score += 3 if leaf.color == 4 else 1
		sound.emit("chirp" if prev < goal() and score >= goal() else "ui")
	if score > 0 and (trail.is_empty() or trail[-1].distance_to(pile) > 6): trail.append(pile)

func move(point: Vector2) -> void:
	if phase != "drag" or not point.is_finite() or remaining <= 0: return
	var from := pile
	var to := _bounded(point)
	# Resample even the last segment delivered with touch-up.
	var steps := maxi(1, ceili(from.distance_to(to) / 5.0))
	for i in range(1, steps + 1):
		var target := from.lerp(to, float(i) / steps)
		if score > 0:
			var distance := pile.distance_to(target)
			if distance > remaining: target = pile.move_toward(target, remaining)
			remaining = maxf(0, remaining - distance)
		pile = target
		_collect()
		if remaining <= 0: break

func release(point: Vector2, cancelled: bool) -> void:
	if phase != "drag": return
	if cancelled or not point.is_finite():
		_reset_stroke()
		return
	move(point)
	if gathered.size() < 2:
		_reset_stroke()
		retry = true
		return
	phase = "rush"
	age = 0
	launch = 0.15 + maxf(0.18, (start_pos.distance_to(pile) - 90) / 430)
	impact = launch + FLIGHT
	earned.append(score >= goal())
	points += score
	sound.emit("brush")
