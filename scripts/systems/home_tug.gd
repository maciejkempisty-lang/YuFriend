extends RefCounted

const FIELD := Vector2(400, 428)
const START := Vector2(224, 258)
const END := Vector2(336, 258)
var beats: Array[Vector3] = [] # delay, release window, preliminary tugs
var tap := false
var grip := 0.0
var retries := 0
var outcome := ""
var precise := 0
var sharp := false
var combo := 0
var best_run := 0
var attempted := false

func start(g) -> void:
	# Two short and two long beats have disjoint windows even on easy.
	# The first, repeatable exchange teaches the same gesture as all five.
	var rhythm := [0, 0, 1, 1]
	var impish: bool = g.home_mood == "playful"
	if impish or g.difficulty > 0: rhythm[3] = 2
	if impish and g.difficulty > 0 or g.difficulty == 2: rhythm[2] = 2
	for i in range(3, 0, -1):
		var other: int = g._rng.randi_range(0, i)
		var prev: int = rhythm[other]
		rhythm[other] = rhythm[i]
		rhythm[i] = prev
	beats.assign([Vector3(1.13, 1.28, 0)])
	for pulls: int in rhythm:
		var wait: float = g._rng.randf_range(0.68, 0.82) if pulls == 0 else g._rng.randf_range(2.07, 2.32)
		beats.append(Vector3(wait, [1.12, 0.98, 0.79][g.difficulty], pulls))
	_ready_grip(g)

func _ready_grip(g) -> void:
	g.phase = "pull"
	g.elapsed = 0.0
	g.held = false
	g.tug_started = false
	g.tug_pulled = false
	g.tug_handle = START / FIELD
	outcome = ""
	sharp = false

func beat(g) -> Vector3:
	return beats[mini(g.tug_round, 4)]

func twitch(g) -> float:
	if g.phase != "hold" or beat(g).z == 0: return 0
	var u := clampf((g.elapsed-0.52)/0.48, 0, 1)
	var v := clampf((g.elapsed-1.11)/0.43, 0, 1) if beat(g).z == 2 else 0.0
	return 4*u*(1-u) + 4*v*(1-v)

func press(g, p: Vector2) -> void:
	if g.held or not g._valid_point(p): return
	if tap and g.phase in ["hold", "warning"]:
		g.held = true
		return
	if g.phase != "pull" or (p*FIELD).distance_to(START) > 54: return
	g.held = true
	grip = p.x * FIELD.x
	g.phase = "drag"
	g.elapsed = 0
	g.home_sound.emit("ui")

func _tension(g) -> void:
	g.phase = "hold"
	g.elapsed = 0.0
	g.tug_handle = END / FIELD
	g.tug_started = true
	g.tug_pulled = true
	g.home_sound.emit("ball_bounce")

func move(g, p: Vector2) -> void:
	if tap or not g.held or g.phase != "drag" or not p.is_finite(): return
	var x := clampf(START.x + p.x * FIELD.x - grip, START.x, END.x)
	g.tug_handle = Vector2(x, START.y) / FIELD
	if x >= END.x - 23: _tension(g)

func release(g, p: Vector2, cancelled: bool) -> void:
	if not g.held: return
	if cancelled or not p.is_finite():
		g.held = false
		if g.phase in ["drag", "hold", "warning"]: _ready_grip(g)
		return
	move(g, p)
	g.held = false
	match g.phase:
		"drag":
			if tap and (p*FIELD).distance_to(START) <= 54: _tension(g)
			else: _ready_grip(g)
		"hold": _judge(g, "early")
		"warning": _judge(g, "hit")

func _judge(g, result: String) -> void:
	var hit := result == "hit"
	outcome = result
	sharp = hit and g.elapsed < 0.5 - 1e-6
	if sharp: precise += 1
	var retry: bool = g.tug_round == 0 and not hit
	if retry: retries += 1
	else:
		attempted = true
		g.tug_outcomes.append(hit)
		g.strokes += 1
		g.tug_round += 1
		if hit: g.tug_good += 1
		g.tug_demo_seen = true
	combo = combo + 1 if hit else 0
	best_run = maxi(best_run, combo)
	g.phase = "reaction"
	g.elapsed = 0.0
	g.home_sound.emit("pet_happy" if hit else "step")

func advance(g, delta: float) -> void:
	g.elapsed += delta
	if g.phase == "hold" and g.elapsed + 1e-6 >= beat(g).x:
		g.elapsed = maxf(0, g.elapsed - beat(g).x)
		g.phase = "warning"
		g.home_sound.emit("bark")
	if g.phase == "warning" and g.elapsed + 1e-6 >= beat(g).y:
		_judge(g, "late")
	if g.phase == "reaction" and not g.held and g.elapsed >= (1.09 if outcome == "hit" else 1.55):
		if g.tug_round == 5:
			g.stars = g.tug_stars()
			g._finish(g.tug_good > 0)
			g.elapsed = 0.0
		else: _ready_grip(g)
