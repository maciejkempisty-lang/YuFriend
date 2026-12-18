extends RefCounted

const Dev := preload("res://scripts/systems/development.gd")
const MOVES := {"hurdle":"Skok","tube":"Nisko","cone":"Omiń","ring":"Wskocz","slalom":"Zygzak","mat":"Zaczekaj","stand":"Wejdź"}
var slot := 0
var label := ""
var items: Array = []
var brush := "hurdle"
var drag := -1
var selected := -1
var pointer := Vector2.ZERO
var notice := ""

static func center(cell: int) -> Vector2:
	return Vector2(0.18 + (cell%3)*0.32,0.27 + (cell/3)*0.29)

static func cell_at(p: Vector2) -> int:
	if not Rect2(0.02,0.125,0.96,0.87).has_point(p): return -1
	return int(p.x*3) + 3*clampi(int((p.y-0.125)/0.29),0,2)

func open(p: PetState, id: int) -> void:
	slot = id
	var saved: Dictionary = Dev.data(p).get("courses",{}).get(str(slot),{})
	label = saved.get("name","Mój tor %d" % [id+1])
	items = saved.get("items",[]).duplicate(true)
	selected = -1
	drag = -1
	notice = ""

func generate(random: RandomNumberGenerator, p: PetState, personal: bool) -> void:
	var cells := range(9)
	var pool := Dev.COURSE.keys()
	var style := Dev.Style.dominant(p)
	var pick: String = {"care":"mat","lead":"stand","explore":"tube","sport":"slalom","close":"mat","joke":"ring"}.get(style,"hurdle")
	items.clear()
	for i in (5 if personal else 7):
		var key: String = pick if personal and i==0 else pool[random.randi_range(0,pool.size()-1)]
		pool.erase(key)
		var cell: int = cells.pop_at(random.randi_range(0,cells.size()-1))
		items.append({"cell":cell,"type":key})
	notice = p.pet_name + " wybrała trasę!" if personal else "Gotowe. Możesz przesunąć przeszkody."
	selected = 0

func order(delta: int) -> void:
	if selected < 0: return
	var next := clampi(selected+delta,0,items.size()-1)
	var it: Dictionary = items.pop_at(selected)
	items.insert(next,it)
	selected = next
	notice = ""

func touch(event: String, p: Vector2) -> void:
	if event == "cancel":
		drag = -1
		return
	pointer = p
	var cell := cell_at(p)
	if event == "down":
		drag = cell
		return
	if event != "up" or drag<0: return
	var start := drag
	drag = -1
	if cell < 0: return
	notice = ""
	var src := -1
	var dest := -1
	for i in items.size():
		if items[i].cell == start: src = i
		if items[i].cell == cell: dest = i
	if src >= 0:
		selected = src
		if cell != start:
			if dest>=0: items[dest].cell = start
			items[src].cell = cell
	elif dest<0:
		items.append({"cell":cell,"type":brush})
		selected = items.size()-1

func store(s: GameSession) -> bool:
	if not s.active or not s.writable or s.suspended or not s.in_yard or s.busy(false): return false
	var before := s.pet.to_dict()
	if not Dev.save_course(s.pet,slot,label,items):
		notice = "Dodaj pierwszą przeszkodę."
		return false
	if not s.commit_action(before,"Nie udało się zapisać toru."):
		notice = "Tor pozostał w edytorze."
		return false
	notice = "Zapisano · " + str(Dev.data(s.pet).courses[str(slot)].name)
	return true
