extends RefCounted

# A deal has exactly two of each motif. Picking up a sock only moves its
# touch target. Its identity and its mate remain unchanged.
const FIELD := Vector2(400,428)
const MUZZLE := Vector2(171,136)
const TOTAL := 12
var types: Array[int] = []
var cleared: Array[int] = []
var stars: Array[bool] = []
var selected := -1
var pressed := -1
var mate := -1
var carried := -1
var pointer := Vector2.ZERO
var dragged := false
var peeks := 0
var mistakes := 0
var combo := 0
var best_run := 0
var made := 0
var memory := false
var hat := false
var pair_center := Vector2.ZERO

func start(g) -> void:
	var count: int = 3 + g.rounds
	var order := [0,1,2,3,4,5,6,7]
	_shuffle(g,order)
	types.clear()
	for i in count:
		types.append(order[i])
		types.append(order[i])
	_shuffle(g,types)
	cleared.clear()
	mate = -1
	selected = -1
	pressed = -1
	dragged = false
	mistakes = 0
	peeks = 0
	carried = g._rng.randi_range(0,types.size()-1) if g.rounds > 0 else -1
	memory = g.difficulty == 2 or (g.difficulty == 1 and g.rounds == 2)
	g.phase = "ready"
	g.elapsed = 0
	g.held = false

func _shuffle(g, items: Array) -> void:
	for i in range(items.size()-1,0,-1):
		var j: int = g._rng.randi_range(0,i)
		var prev: int = items[i]
		items[i] = items[j]
		items[j] = prev

func place(i: int) -> Vector2:
	if carried == i: return MUZZLE
	var n := types.size()/2
	var pitch := 338.0/n
	return Vector2(31+pitch*(0.5+i%n),247+93*(i/n))

func at(point: Vector2) -> int:
	if not point.is_finite(): return -1
	var pos := point*FIELD
	var distance := 42.0
	var key := -1
	for i in types.size():
		if i in cleared: continue
		var gap := pos.distance_to(place(i))
		if gap <= distance:
			key = i
			distance = gap
	return key

func cue(g) -> void:
	if g.held: return
	match g.phase:
		"ready":
			g.phase = "match"
			g.elapsed = 0.0
		"match":
			if not memory: return
			g.phase = "peek"
			g.elapsed = 0.0
			peeks += 1
			combo = 0
		"between": start(g)

func press(g, point: Vector2) -> void:
	if g.held or g.phase not in ["match","ready"]: return
	if g.phase == "ready" and memory: return
	pressed = at(point)
	if pressed == -1: return
	if g.phase == "ready": cue(g)
	g.held = true
	dragged = false
	pointer = point*FIELD

func move(g, point: Vector2) -> void:
	if not g.held or not point.is_finite(): return
	pointer = point*FIELD
	if pointer.distance_to(place(pressed)) >= 44: dragged = true

func release(g, point: Vector2, cancelled: bool) -> void:
	if not g.held: return
	move(g,point)
	var first := pressed
	var last := at(point)
	var drag := dragged
	g.held = false
	pressed = -1
	dragged = false
	if cancelled or not g._valid_point(point) or last < 0: return
	if drag:
		if first == last: return
		selected = first
	elif first != last: return
	elif selected == -1 or selected == last:
		selected = last if selected == -1 else -1
		g.home_sound.emit("ui")
		return
	mate = last
	g.elapsed = 0.0
	if types[selected] == types[mate]:
		pair_center = (place(selected)+place(mate))/2.0
		g.phase = "roll"
		g.home_sound.emit("ball_bounce")
		combo += 1
		best_run = maxi(best_run,combo)
	else:
		g.phase = "mismatch"
		mistakes += 1
		combo = 0
		g.home_sound.emit("step")

func advance(g, delta: float) -> void:
	g.elapsed += delta
	match g.phase:
		"mismatch","peek":
			if g.elapsed < (1.7 if g.phase == "peek" else 0.72): return
			if g.phase == "mismatch": selected = -1
			mate = -1
			g.phase = "match"
			g.elapsed = 0
		"roll":
			if g.elapsed < 0.66: return
			cleared.append_array([selected,mate])
			if carried in [selected,mate]:
				carried = -1
				g.home_sound.emit("bark")
			else: g.home_sound.emit("step")
			selected = -1
			mate = -1
			made += 1
			g.elapsed = 0.0
			if cleared.size() < types.size():
				g.phase = "match"
				return
			stars.append(mistakes == 0 and peeks == 0)
			g.rounds += 1
			g.stars = stars.count(true)
			g.score = best_run
			if g.rounds == 3:
				hat = true
				g._finish(true)
			else:
				g.phase = "between"
				g.home_sound.emit("pet_happy")
