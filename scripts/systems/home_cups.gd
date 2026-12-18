extends RefCounted

# A round stores cup identities separately from table positions. At most seven
# exchanges. A replay reads the immutable route without touching the result.
const FIELD := Vector2(400, 428)
const PAIRS := [Vector2i(0, 1), Vector2i(1, 2), Vector2i(0, 2)]
const COVER := 0.59
const PAUSE := 0.098
const SLOW := 1.65
var history: Array[String] = []
var pairs: Array[Vector2i] = []
var positions: Array[Vector3i] = []
var durations: Array[float] = []
var cookies := Vector2i()
var first := 0
var request := 0
var step := 0
var reviewing := false
var review_time := 0.0
var pressed := -1
var solo := 0
var clean_run := 0
var best_run := 0
var last_hit := false

func start(g) -> void:
	first = g._rng.randi_range(0, 1)
	new_round(g)

func new_round(g) -> void:
	g.phase = "ready"
	g.elapsed = 0.0
	g.held = false
	g.eliminated = -1
	g.selected_cup = -1
	g.assisted = false
	pressed = -1
	step = 0
	last_hit = false
	var stage := history.size()
	var two: bool = g.difficulty > 0
	cookies.x = g._rng.randi_range(0, 2)
	cookies.y = (cookies.x + g._rng.randi_range(1, 2)) % 3 if two else -1
	request = 0
	if two:
		request = first if stage == 0 else 1 - first
		if stage == 2 or (stage == 1 and g.difficulty == 2): request = -1
	g.treat_cup = cookies[request] if request >= 0 else -1
	# Pick a final slot first. Equal odds for each destination regardless
	# of the starting slot, without an immediate undo of the previous swap.
	var count := mini(7, 3 + stage + int(g.level) / 2)
	var pivot: int = g.treat_cup if request >= 0 else 0
	var routes: Array = []
	_collect([], pivot, count, g._rng.randi_range(0, 2), routes)
	var chosen: Array = routes[g._rng.randi_range(0, routes.size()-1)]
	pairs.clear()
	durations.clear()
	positions.assign([Vector3i(0, 1, 2)])
	var pace: float = [[0.72, 0.62, 0.55], [0.70, 0.57, 0.62], [0.58, 0.54, 0.49]][g.difficulty][stage]
	for pair: Vector2i in chosen:
		if g._rng.randi_range(0, 1): pair = Vector2i(pair.y, pair.x)
		pairs.append(pair)
		durations.append(pace - int(g.level) * 0.025 + (0.19 if absi(pair.x - pair.y) == 2 else 0.0))
		var slots: Vector3i = positions.back()
		for id in 3:
			if slots[id] == pair.x: slots[id] = pair.y
			elif slots[id] == pair.y: slots[id] = pair.x
		positions.append(slots)
	_sync(g)

func _collect(route: Array, slot: int, count: int, end: int, out: Array) -> void:
	if route.size() == count:
		if slot == end: out.append(route)
		return
	for p: Vector2i in PAIRS:
		if route.is_empty() and slot != p.x and slot != p.y: continue
		if not route.is_empty() and p == route.back(): continue
		var next := p.y if slot == p.x else (p.x if slot == p.y else slot)
		_collect(route + [p], next, count, end, out)

func _sync(g) -> void:
	var slots := positions[step]
	g.slots.assign([slots.x, slots.y, slots.z])
	g.swaps_left = pairs.size() - step
	if step < pairs.size():
		g.swap_duration = durations[step] + PAUSE
		g.swap_a = g.slots.find(pairs[step].x)
		g.swap_b = g.slots.find(pairs[step].y)

static func place(slot: int) -> Vector2:
	return Vector2(77 + slot * 123, 309)

static func arc(slot: int, pair: Vector2i, fraction: float) -> Vector2:
	var p := place(slot)
	if slot != pair.x and slot != pair.y: return p
	var opposite := place(pair.y if slot == pair.x else pair.x)
	var far := absi(pair.x - pair.y) == 2
	var lift := smoothstep(0.0, 0.27 if far else 0.34, minf(fraction, 1.0-fraction))
	return Vector2(lerpf(p.x, opposite.x, smoothstep(0.055, 0.945, fraction)), p.y + lift * (90 if far else 53) * (1 if slot == pair.x else -1))

func point(g, id: int) -> Vector2:
	var slot := positions[step][id]
	if reviewing:
		return replay_point(id, review_time)
	if g.phase != "shuffle": return place(slot)
	return arc(slot, pairs[step], clampf(g.elapsed / durations[step], 0, 1))

func replay_point(id: int, at: float) -> Vector2:
	for i in pairs.size():
		if at <= durations[i] * SLOW + PAUSE:
			return arc(positions[i][id], pairs[i], clampf(at / (durations[i] * SLOW), 0, 1))
		at -= durations[i] * SLOW + PAUSE
	return place(positions.back()[id])

func toggle_review(g) -> void:
	if g.phase not in ["between", "result"]: return
	review_time = 0
	reviewing = not reviewing

func advance_review(delta: float) -> void:
	review_time += delta
	var end := 0.45
	for duration in durations: end += duration * SLOW + PAUSE
	if review_time >= end: reviewing = false

func hint(g) -> void:
	if g.phase != "guess" or g.eliminated >= 0 or g.held: return
	g.eliminated = 3 - cookies.x - cookies.y if cookies.y >= 0 else (cookies.x + g._rng.randi_range(1, 2)) % 3
	g.assisted = true
	g.phase = "sniff"
	g.elapsed = 0
	g.home_sound.emit("step")

func cue(g) -> void:
	if reviewing or g.held: return
	match g.phase:
		"ready":
			g.phase = "cover"
			g.home_sound.emit("step")
			g.elapsed = 0
		"guess": hint(g)
		"between": new_round(g)

func advance(g, delta: float) -> void:
	if reviewing:
		advance_review(delta)
		return
	g.elapsed += delta
	while true:
		match g.phase:
			"cover":
				if g.elapsed < COVER: return
				g.elapsed -= COVER
				g.phase = "shuffle"
				g.home_sound.emit("step")
			"shuffle":
				if g.elapsed < g.swap_duration: return
				g.elapsed -= g.swap_duration
				step += 1
				_sync(g)
				g.home_sound.emit("step")
				if step == pairs.size():
					if request < 0:
						request = g._rng.randi_range(0, 1)
						g.treat_cup = cookies[request]
						g.home_sound.emit("bark")
					g.phase = "guess"
					g.elapsed = 0.0
					return
			"sniff":
				if g.elapsed >= 1.1:
					g.phase = "guess"
					g.elapsed = 0.0
					g.home_sound.emit("bark")
				return
			"reveal":
				if last_hit and g.elapsed - delta < 0.82 and g.elapsed >= 0.82: g.home_sound.emit("treat")
				if g.elapsed >= (1.24 if last_hit else 0.84):
					if history.size() < 3: g.phase = "between"
					else:
						g.stars = 3 if solo == 3 else (2 if g.score >= 2 else g.score)
						g._finish(g.score > 0)
						g.elapsed = 0.0
				return
			_: return

func at(g, p: Vector2) -> int:
	if not g._valid_point(p): return -1
	var pos := p * FIELD
	if pos.x < 14 or pos.x > 386 or pos.y > 380: return -1
	var id: int = g.slots.find(clampi(roundi((pos.x - 77) / 123), 0, 2))
	if g.phase == "ready":
		return id if pos.y > 153 and id in [cookies.x, cookies.y] else -1
	return id if pos.y >= 211 and id != g.eliminated else -1

func press(g, p: Vector2) -> void:
	if g.held or g.phase not in ["ready", "guess"]: return
	pressed = at(g, p)
	g.held = pressed >= 0

func move(g, p: Vector2) -> void:
	if g.held and pressed != at(g, p): pressed = -1

func release(g, p: Vector2, cancelled: bool) -> void:
	if not g.held: return
	g.held = false
	var picked := pressed
	pressed = -1
	if cancelled or picked < 0 or picked != at(g, p): return
	if g.phase == "ready":
		cue(g)
		return
	if g.phase != "guess": return
	g.selected_cup = picked
	last_hit = picked == g.treat_cup
	var clean: bool = last_hit and not g.assisted
	history.append("solo" if clean else ("help" if last_hit else "miss"))
	if last_hit: g.score += 1
	if clean: solo += 1
	clean_run = clean_run + 1 if clean else 0
	best_run = maxi(best_run, clean_run)
	g.rounds = history.size()
	g.phase = "reveal"
	g.elapsed = 0.0
	g.home_sound.emit("pet_happy" if last_hit else "step")
