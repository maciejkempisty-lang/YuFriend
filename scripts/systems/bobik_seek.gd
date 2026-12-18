extends RefCounted

# A round waits for the player. Only the animation advances on the clock.
# All clues are repeatable and describe the same hiding spot until found.
const SPOTS := ["Krzak", "Koszyk", "Drewno", "Doniczka", "Skrzynka", "Siano"]
const COUNT := 6
const RECORD := "bobik_seek"
const HARD_RECORD := "bobik_seek_sprytny"
const FOUND_TIME := 1.85
const MISS_TIME := 1.05
const HINT_TIME := 1.22
var rng := RandomNumberGenerator.new()
var hard := false
var stage := 0
var phase := ""
var elapsed := 0.0
var revision := 0
var layout: Array[int] = []
var goals: Array[int] = []
var route: Array[int] = []
var trails: Array[int] = []
var checked: Array[int] = []
var marks: Array[bool] = []
var helped := false
var picked := -1
var sound := ""
var previous := -1

func active() -> bool:
	return not phase.is_empty()

func target() -> int:
	return goals[stage]

func score() -> int:
	return marks.count(true)

func section() -> String:
	return HARD_RECORD if hard else RECORD

func interval() -> float:
	return 0.65 if hard else 0.90

func _change(next: String) -> void:
	phase = next
	elapsed = 0.0
	revision += 1

func _shuffle(items: Array[int]) -> void:
	for i in range(items.size()-1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := items[i]
		items[i] = items[j]
		items[j] = tmp

func begin(tricky := false, seed_value := 0) -> void:
	if seed_value != 0: rng.seed = seed_value
	else: rng.randomize()
	hard = tricky
	marks.clear()
	sound = ""
	# Three different answers. A rematch starts somewhere else.
	layout.assign(range(COUNT))
	_shuffle(layout)
	goals.assign(range(COUNT))
	_shuffle(goals)
	if goals.front() == previous:
		goals[0] = goals.back()
	goals.resize(3)
	previous = goals.front()
	_round(0)

func _round(index: int) -> void:
	stage = index
	checked.clear()
	helped = false
	picked = -1
	route.clear()
	trails.clear()
	match stage:
		0: _change("search")
		1:
			# One hop per interval. Every leg connects neighbouring covers so
			# even the fast version never teleports across the whole board.
			route.append(target())
			for i in (5 if hard else 3):
				var at: int = route.front()
				var choices: Array[int] = []
				for j in COUNT:
					if j == at or absi(j % 3 - at % 3) > 1 or j == target(): continue
					if route.size() > 1 and j == route[1]: continue
					choices.append(j)
				route.push_front(choices[rng.randi_range(0,choices.size()-1)])
			_change("watch")
		2:
			# Different lanes keep prints apart on the smallest phone.
			for col in 3:
				if target() % 3 == col: trails.append(target())
				else: trails.append(col + 3*rng.randi_range(0,1))
			_change("search")

func pick(id: int) -> bool:
	if phase != "search" or id < 0 or id >= COUNT or id in checked: return false
	picked = id
	if id == target():
		marks.append(checked.is_empty() and not helped)
		sound = "success"
		_change("found")
	else:
		checked.append(id)
		sound = ["earth","blanket","door","earth","parcel","blanket"][layout[id]]
		_change("miss")
	return true

func sniff() -> void:
	if phase != "search" or helped: return
	helped = true
	sound = "step"
	_change("sniff")

func replay() -> void:
	if phase != "search" or stage == 0: return
	# Watching again is free. It never resets missed attempts or a hint.
	_change("watch" if stage == 1 else "search")

func advance(delta: float) -> void:
	if not active() or not is_finite(delta) or delta <= 0.0: return
	var old := elapsed
	elapsed += delta
	match phase:
		"watch":
			if elapsed >= route.size()*interval():
				_change("search")
			elif floori(elapsed/interval()) != floori(old/interval()): sound = "step"
		"miss":
			if elapsed >= MISS_TIME: _change("search")
		"sniff":
			if elapsed >= HINT_TIME: _change("search")
		"found":
			if elapsed < FOUND_TIME: return
			if stage < 2: _round(stage+1)
			else:
				sound = "happy"
				_change("result")

func message() -> String:
	match phase:
		"result":
			if score() == 3: return "Trzy trafienia bez pomocy! Bobik aż podskakuje."
			return "Gwiazdka za każdy pierwszy trafny wybór bez podpowiedzi."
		"sniff": return "Gloria łapie trop…"
		"miss": return "Tu pusto! Sprawdźmy inne miejsce."
		"found": return "Jest Bobik!" if not marks.back() else "W punkt! Mamy Bobika!"
		"watch": return "Patrz, gdzie Bobik skończy skakać."
	if helped: return "Tu pachnie Bobikiem! " + SPOTS[layout[target()]] + "."
	match stage:
		0: return "Stuknij tam, gdzie wystają uszy Bobika."
		1: return "Gdzie wylądował? Stuknij w kryjówkę."
		_: return "Która para śladów prowadzi do końca?" if hard else "Stuknij tam, gdzie kończą się długie ślady."

# Scores live outside the pet file. Old partner records and Bobik's home
# game favourites stay intact. Never replace an unreadable record file.
func save_best(path: String) -> bool:
	if phase != "result" or marks.size() != 3 or path.is_empty(): return false
	var file := path + ".games.cfg"
	var config := ConfigFile.new()
	if config.load(file) not in [OK, ERR_FILE_NOT_FOUND]: return false
	var best: Variant = config.get_value(section(), "score", -1)
	if best is int and best >= score() and best <= 3: return true
	config.set_value(section(), "score", score())
	if config.save(file + ".tmp") != OK: return false
	return DirAccess.rename_absolute(file + ".tmp", file) == OK
