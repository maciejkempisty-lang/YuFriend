extends "res://scripts/systems/pack_round.gd"

const Dev := preload("res://scripts/systems/development.gd")
const Course := preload("res://scripts/systems/course_design.gd")
const GUIDE := {
	"waterjet":"Poprowadź palcem strumień do kropelki. Pieski przeskoczą przez wodę.",
	"sneak":"Zbliż się do zabawki, gdy strażnik się odwróci. Zatrzymaj palec, kiedy patrzy.",
	"balloon":"Poczekaj na opadający balon. Przesuń do pieska z łapką albo wybierz jego imię.",
	"detect":"Śledź łapki z tym samym znakiem. Na końcu porównaj je ze znakami piesków.",
	"fort":"Przenieś poduszki, koc i zabawkę do zaznaczonych miejsc. Potem wejdźcie razem.",
	"coach":"Pokaż Mice sztuczkę, obejrzyj próbę i pomóż jej, gdy się pomyli.",
	"party":"Dotknij pieska, żeby poprowadził zabawę. Podaj zabawkę, przeciągając ją do przyjaciela.",
	"neighbors":"Zobacz, co robią znajomi, pomóż im lub zaproponuj inną zabawę.",
	"custom":"Dotykaj kolejnych przeszkód i wybieraj ruchy."
}
# Each visit has a visible action, a response, and an alternative activity.
const PAIRS := {
	"figa+bruno":["Figa i Bruno ruszyli do tej samej piłki.","Podaj na zmianę","share","ball"],
	"figa+luna":["Figa biegnie za szybko. Luna zostaje z tyłu.","Zwolnij dla Luny","slow","pace"],
	"bruno+luna":["Bruno złapał trop. Luna sprawdza trawę.","Pokaż ślad","trail","sniff"],
	"figa+mika":["Mika niepewnie patrzy na pierwszy wyścig.","Biegnij obok","help","pace"],
	"bruno+mika":["Mika zgubiła trop Bruna przy krzaku.","Pokaż Mice ślad","teach","sniff"],
	"luna+mika":["Mika chowa się przy Lunie. Potrzebuje chwili.","Usiądź obok","rest","rest"]
}
const EVENTS := {
	"bush":["Piłka w krzaku!","Poszukaj","trail"],"cat":["Kot przejął piłkę.","Turlaj z kotem","share"],
	"butterfly":["Motyl usiadł na trawie.","Obejrzyj","new"],"bruno":["Bruno pokazuje ślad.","Sprawdź","trail"],
	"mika":["Mika próbuje sama.","Pokaż ruch","teach"],"figa":["Figa proponuje zmianę kierunku.","Zmień","new"],
	"luna":["Luna chce odpocząć.","Usiądź obok","rest"]
}
const TRICKS := {"sit":"Siad","paw":"Łapka","bow":"Ukłon","spin":"Obrót"}
const FABRIC := ["Poduszka","Poduszka","Koc","Zabawka"]
const BASE := [Vector2(0.35,0.68),Vector2(0.65,0.68),Vector2(0.50,0.46),Vector2(0.50,0.76)]
const FRIENDS := [Vector2(0.15,0.76),Vector2(0.38,0.48),Vector2(0.63,0.48),Vector2(0.85,0.76)]
const CLUES := [Vector2(0.13,0.8),Vector2(0.34,0.60),Vector2(0.52,0.81),Vector2(0.69,0.59),Vector2(0.87,0.8)]
const FUN := {"ball":"Piłka wędruje do przyjaciela.","rope":"Przeciągamy razem linę!","copy":"Cała paczka powtarza ruch lidera.","rest":"Odpoczywamy w trawie.","pace":"Razem do mety!","sniff":"Nosy tuż nad trawą.","watch":"Przyjaciele bawią się razem.","cheer":"Wspólna radość!"}
var event := ""
var surprise := ""
var pair_key := ""
var response := ""
var scene := ""
var talent := false
var direction := 1
var track: Array = []
var progress := 0.0
var mimic := ""
var tutor := 0
var training := ""
var mode := ""
var rival_time := 0.0
var held_since := 0.0
var saved_step := 0.0
var toy := "ball"
var watch_only := true
var water := Vector2(0.5,0.88)
var clue_color := 0
var shift := 0.0
const MARKS := ["kółko", "trójkąt", "kreska"]
var forks: Array[Vector2] = []
var guide := 1
var rabbit_listens := false
var wrong_turn := false
var rally := 0
var longest := 0
var drops := 0
var close_passes := 0
var brave := false
var recovered := false
var far_run := false
var rested_balloon := false

func assign_roles(one: String, two: String, reverse: bool) -> void:
	guide = dogs.find(two if reverse else one)
	clue_color = 3 - guide

func mark_at(i: int) -> int:
	return posmod(i + guide + direction, 3)

func branch_name(top: bool) -> String:
	var correct: bool = (track[index+1].y < forks[index].y) == top
	var symbol := mark_at(clue_color if correct else (clue_color+1+index%2)%3)
	return ("Góra · " if top else "Dół · ") + MARKS[symbol]

func reaction() -> String:
	if kind == "detect": return names[guide] + " prowadził" + ("" if dogs[guide]=="bruno" else "a") + " po śladach."
	if brave: return "Mika odważnie przyjęła kolejne podanie!"
	if far_run: return "Figa dobiegła do dalekiego podania!"
	if recovered: return "Refleks Glorii uratował wymianę!"
	if rested_balloon: return "Luna dała nam więcej czasu."
	return "Cała trójka utrzymała balon w powietrzu!" if drops==0 and mistakes==0 else ""

func descent() -> float:
	return 1.65 * tempo + (0.32 if "luna" in dogs else 0.0)

func height_progress() -> float:
	return clampf(age / descent(), 0, 0.82 if calm else 1.0)

func landing_x() -> float:
	return LINE[from].x + (0.042 if from == 0 else -0.042)

func _drop() -> void:
	if rally > 0 or index > 0: drops += 1
	rally = 0
	age = 0
	held = false
	hint = "Na trawie! Podbij, gdy cień się powiększy."
	revision += 1

func _pass_balloon(caught: bool) -> void:
	var far := absi(target-from) == 2
	if not far: close_passes += 1
	if dogs[target] == "mika" and close_passes >= 2: brave = true
	if dogs[target] == "figa" and far: far_run = true
	if "luna" in dogs and age > 1.65*tempo: rested_balloon = true
	if caught:
		recovered = true
		rescue = false
	rally += 1
	longest = maxi(longest, rally)
	_finish_move("Ocalony w locie!" if caught else "Odbicia z rzędu · %d" % rally, "balloon", "" if caught else "pass")

static func valid_route(who: String, config: Dictionary) -> bool:
	if not Dev.valid_course(config.get("items")): return false
	if config.get("mode") == "solo": return who == ""
	return who in Dev.DOGS and config.get("mode") in ["race","relay"]

func configure(p: PetState, game: String, one: String, two: String, gentle: bool, rank: int, random: RandomNumberGenerator, third: String, config: Dictionary) -> void:
	kind = game
	dogs = [""]
	names = [p.pet_name]
	for k in [one,two,third if game == "party" else ""]:
		if k.is_empty(): continue
		dogs.append(k)
		names.append(N.NAMES[k])
	rng = random
	calm = gentle
	level = rank
	rescue = Dev.has(p,"reflex")
	recall = Dev.has(p,"memory")
	talent = Dev.has(p,"nose")
	tired = p.needs.energy<40 or p.fatigue>=50 or p.life.mood=="sleepy"
	leader = 0 if Dev.has(p,"leader") else rng.randi_range(0,dogs.size()-1)
	tempo = 1.0 - 0.09*(rank-1)
	if "luna" in dogs or "care" in Dev.memory(p,one): tempo *= 1.14
	tutor = dogs.find("mika")
	if game == "custom":
		mode = config.mode
		track = config.items.duplicate(true)
		rival_time = track.size() * {"figa":1.75,"luna":3.0,"mika":2.8}.get(one,2.4)
		for it in track: plan.append(it.type)
	elif game in ["party","neighbors"]:
		free_mode = true
		if game == "neighbors":
			pair_key = one+"+"+two
			if pair_key not in PAIRS: pair_key = two+"+"+one
			scene = PAIRS[pair_key][3]
			if "care" in Dev.memory(p,"figa") and pair_key=="figa+bruno": scene = "ball"
			_free_scene(scene)
			if Dev.has(p,"kind") or N.Growth.values(p).empathy >= 55:
				response = PAIRS[pair_key][1]
		else:
			watch_only = false
			_free_scene("rest" if tired else ("copy" if leader==0 else "ball"))
		return
	else:
		var options := ["bush","cat","butterfly",one,two]
		if rng.randf()<0.34: surprise = options[rng.randi_range(0,options.size()-1)]
		match game:
			"waterjet","balloon":
				if game == "balloon": surprise = ""
				for i in 3+rank: plan.append(game)
			"sneak":
				for i in 2+rank: plan.append("sneak")
			"detect":
				assign_roles(one,two,false)
				rabbit_listens = p.social.has("bobik") and rng.randi_range(0,1)==1
				surprise = ""
				direction = 1 if rng.randi_range(0,1)==1 else -1
				track = CLUES.duplicate()
				if direction<0: track.reverse()
				for i in range(1,5):
					var high := rng.randi_range(0,1) == 0
					track[i].y = 0.62 if high else 0.87
					forks.append(Vector2(track[i].x, 0.87 if high else 0.62))
				plan = ["trace","trace","trace","trace","identify"]
			"fort":
				shift = rng.randf_range(-0.07,0.07)
				plan = ["place","place","place","place","inside"]
			"coach":
				var pool := TRICKS.keys()
				for i in 2+rank:
					if pool.is_empty():
						pool = TRICKS.keys()
						pool.erase(plan.back())
					plan.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
				# At least one real chance to demonstrate a correction.
				target = rng.randi_range(0,plan.size()-1)
				if Dev.mentor(p)>=3: target = plan.size()-1
	_next()

func _next() -> void:
	hint = ""
	age = 0
	held = false
	action = plan[index]
	wrong_turn = false
	if index == 1 and not surprise.is_empty():
		event = surprise
		surprise = ""
		sound = "whine" if event == "mika" else ("voice_"+event if event in Dev.DOGS else "chirp")
	match kind:
		"waterjet","balloon":
			actor = from
			target = posmod(from+direction*rng.randi_range(1,2),3)
		"sneak":
			actor = index%2+1
			target = rng.randi_range(0,2)
			progress = 0
		"fort": target = rng.randi_range(0,2)
		"coach":
			training = "show"
			mimic = ""
		"custom":
			actor = index%2 if mode=="relay" else 0
			target = track[index].cell
			saved_step = 0

func _free_scene(key: String) -> void:
	action = key
	age = 0
	held = false
	revision += 1
	keepsake = FUN[key]
	if key in ["copy","pace","ball","cheer"]:
		playful = true
		funny_moment = keepsake
	if key=="rest": rested = true
	sound = {"ball":"ball_bounce","rest":"blanket","sniff":"earth","cheer":"happy","pace":"step","rope":"blanket"}.get(key,"voice_"+dogs[leader] if leader>0 else "bark")

func watching() -> bool:
	return fposmod(age/(tempo*(3.25 if calm else 2.45)),1.0)>0.66

func ready() -> bool:
	if kind=="balloon": return height_progress() >= (0.45 if dogs[target] == "figa" and absi(from-target)==2 else 0.54)
	if kind=="sneak": return not watching()
	if kind=="custom" and action=="mat": return age>=0.85
	return calm or kind not in ["waterjet","balloon"] or fposmod(age/(2.2*tempo),1.0)>0.32

func step(dt: float) -> void:
	if finished or dt<=0: return
	elapsed += dt
	age += dt
	if not event.is_empty(): return
	if free_mode:
		if kind=="neighbors" and watch_only:
			if not response.is_empty() and age>=3.0:
				_respond("help")
			return
		if age>5.0:
			leader = (leader+1)%dogs.size()
			_free_scene("rest" if tired else ["ball","copy","pace","sniff"][rng.randi_range(0,3)])
		return
	if effect>0:
		effect = maxf(0,effect-dt)
		if effect<=0:
			if kind in ["waterjet","balloon"]: from = target
			index += 1
			if index >= plan.size(): finished = true
			else: _next()
		return
	if kind == "balloon" and not calm and age >= descent():
		if rescue and rally > 0: _pass_balloon(true)
		else: _drop()
		return
	if training=="try" and age>=1.15:
		training = "judge"
		revision += 1
	if age > (0.55 if kind == "balloon" else 1.8): hint = ""

func choices() -> Array:
	if finished or effect>0: return []
	if not event.is_empty(): return [["event",EVENTS[event][1]],["skip","Graj dalej"]]
	if free_mode:
		if watch_only: return [["watch","Obserwuj"],["join","Dołącz"],["help",PAIRS[pair_key][1]],["other","Inna zabawa"],["finish","Zakończ"]]
		return [["ball","Podaj piłkę"],["rope","Lina"],["leader","Zmień lidera"],["copy","Powtórz gest"],["rest","Odpocznij"],["finish","Zakończ"]]
	if kind=="custom":
		var keys := Course.MOVES.keys()
		var at := keys.find(action)
		var list := []
		for i in 3:
			var k: String = keys[posmod(at+i-((index+target)%3),keys.size())]
			list.append([k,Course.MOVES[k]])
		return list
	match action:
		"trace": return [["up",branch_name(true)],["down",branch_name(false)],["trace","Z pomocą"]]
		"place": return [["place","Przenieś z pomocą"]]
		"inside": return [["inside","Wszyscy do bazy!"]]
		"waterjet","balloon","identify": return [["0",names[0]],["1",names[1]],["2",names[2]]]
		"sneak": return [["tip","Mały krok"],["wait","Poczekaj"]]
	if training=="show": return [["sit","Siad"],["paw","Łapka"],["bow","Ukłon"],["spin","Obrót"]]
	if training=="judge": return [["yes","Brawo!"],["again","Pokaż jeszcze raz"]]
	return []

func prompt() -> String:
	if not event.is_empty(): return EVENTS[event][0]
	if not hint.is_empty(): return hint
	if effect>0: return keepsake
	if free_mode:
		if watch_only: return PAIRS[pair_key][0] + (" " + response + "?" if not response.is_empty() else "")
		return names[leader] + " prowadzi. " + keepsake
	var prefix := "%d/%d · " % [index+1,plan.size()]
	if kind=="custom":
		return prefix + names[actor] + " · " + Dev.COURSE[action] + (" · zaczekaj…" if not ready() else " · " + Course.MOVES[action])
	if kind=="coach":
		if training=="show": return prefix+"Pokaż Mice gest · "+TRICKS[action]
		if training=="try": return "Mika próbuje…"
		return "Mika pokazuje „"+TRICKS[mimic]+"”. Miało być „"+TRICKS[action]+"”."
	match action:
		"trace": return prefix + names[guide] + " prowadzi. " + ("Ślad się urwał. Sprawdź trawę." if index == 2 and not wrong_turn else "Szukaj łapki ze znakiem · " + MARKS[mark_at(clue_color)] + ".")
		"identify": return "Czyj to trop? Porównaj znaki przy łapkach."
		"place": return prefix + FABRIC[index] + " · przeciągnij do obręczy."
		"inside": return "Baza jest gotowa. Zaproś przyjaciół!"
		"sneak": return prefix + ("Stój, patrzy!" if watching() else "Przesuwaj powoli w prawo do piłki.")
		"waterjet": return prefix + ("Przesuń wodę pod kroplę · "+names[target] if ready() else "Nabieramy wody…")
		"balloon": return prefix + ("Teraz! Podaj · " + names[target] if ready() else ("Bruno wskazuje wolną stronę." if "bruno" in dogs else "Poczekaj, aż balon opadnie."))
	return ""

func _finish_move(text: String, cue: String, deed: String) -> void:
	sound = cue
	keepsake = text
	effect = 0.85
	hint = ""
	held = false
	if deed!="" and deed not in deeds: deeds.append(deed)

func _respond(key: String) -> void:
	if key=="watch":
		response = ""
		age = 0
		return
	watch_only = false
	leader = 0
	if key=="help":
		deeds.append(PAIRS[pair_key][2])
		scene = PAIRS[pair_key][3]
	elif key=="other":
		deeds.append("new")
		scene = "copy"
	else: deeds.append("share")
	_free_scene(scene)
	if key=="help":
		if "help" not in deeds: deeds.append("help")
		keepsake = "Już razem! "+FUN[scene]

func choose(key: String) -> void:
	if finished or effect>0: return
	if key=="slow" and not calm:
		assisted = true
		calm = true
		prioritize("slow")
		return
	if not event.is_empty():
		if key not in ["event","skip"]: return
		if key=="event":
			prioritize(EVENTS[event][2])
			if event=="figa": direction *= -1
			if event=="luna":
				rested = true
				calm = true
			if event=="bruno": talent = true
			sound = "happy"
			hint = Dev.DEEDS[EVENTS[event][2]][0]
		event = ""
		revision += 1
		age = 0
		return
	if free_mode:
		if key=="finish":
			if elapsed>=2.0: finished = true
		elif watch_only:
			if key in ["help","join","other","watch"]: _respond(key)
		elif key in ["ball","rope","leader","copy","rest"]:
			if key=="leader": leader = (leader+1)%dogs.size()
			if key in ["ball","rope"]: toy = key
			prioritize({"ball":"share","rest":"rest","rope":"cheer"}.get(key,"lead"))
			_free_scene("copy" if key=="leader" else key)
		return
	if kind=="coach":
		if training=="show" and key in TRICKS:
			if key!=action:
				_miss("Spróbuj gestu „"+TRICKS[action]+"”.")
				return
			hint = ""
			mimic = TRICKS.keys()[(TRICKS.keys().find(action)+1)%4] if index==target else action
			training = "try"
			sound = "voice_mika"
			age = 0
			revision += 1
		elif training=="judge" and key in ["yes","again"]:
			if (key=="yes") != (mimic==action):
				_miss("Porównaj gesty jeszcze raz.")
				return
			if key=="again":
				prioritize("help")
				mimic = action
				training = "try"
				age = 0
				hint = ""
				sound = "whine"
				revision += 1
			else: _finish_move("Mika już umie!","happy","teach")
		return
	if action == "trace" and key in ["down","up"]:
		if (key == "up") != (track[index+1].y < forks[index].y):
			wrong_turn = true
			_miss("Gloria wraca do ostatniej łapki. Szukaj znaku · " + MARKS[mark_at(clue_color)])
			return
		key = "manual"
	if not ready() and kind == "balloon":
		hint = "Jeszcze za wysoko!"
		return
	if not ready():
		if key!="wait": _miss("Poczekaj chwilę i spróbuj ponownie.")
		return
	if kind=="custom":
		if key != action:
			_miss("Spójrz na numer i rodzaj przeszkody.")
			return
		var text: String = Course.MOVES[key]+" · udało się!"
		if mode=="race" and index==plan.size()-1:
			text = "Pierwsza na mecie!" if elapsed<=rival_time else names[1]+" wygrywa. Dobiegamy razem!"
		_finish_move(text,{"stand":"platform","tube":"tunnel","mat":"blanket"}.get(key,"step"),"wait" if key=="mat" else "brave")
		return
	match action:
		"sneak":
			if key=="tip": _creep(0.26)
			elif key=="wait": prioritize("wait")
		"trace","place","inside":
			if key!=action and key!="manual": return
			if key!="manual" and action!="inside": assisted = true
			if action=="trace": _finish_move("Mamy kolejny ślad!","earth","trail" if not assisted else "")
			elif action=="inside": _finish_move("Wszyscy się zmieścili!","happy","share")
			else: _finish_move("Pasuje!","blanket","new")
		"waterjet","balloon","identify":
			if key not in ["0","1","2"]: return
			var goal := clue_color if action=="identify" else target
			var caught := false
			if int(key)!=goal:
				if action == "balloon" and not rescue:
					if not calm: _drop()
					else: hint = "Sprawdź, kto podnosi łapkę."
					mistakes += 1
					return
				if not rescue or action!="balloon":
					_miss("Porównaj kształt przy łapce." if action=="identify" else "Spójrz na łapkę nad pieskiem.")
					return
				rescue = false
				caught = true
			if action=="waterjet": _finish_move("Hop, kropelka złapana!","splash","brave")
			elif action=="balloon": _pass_balloon(caught)
			else: _finish_move("Zgadza się! To "+names[goal]+".","happy","copy")

func _creep(amount: float) -> void:
	if amount<=0: return
	progress = minf(progress+amount,1.0)
	if progress>=1: _finish_move("Zabawka znaleziona!","happy","new")

func source() -> Vector2:
	return Vector2((target+0.5)/3,0.9)

func goal_pos() -> Vector2:
	return BASE[index]+Vector2(shift,0)

func touch(event_type: String, p: Vector2) -> void:
	if event_type=="cancel":
		held = false
		return
	if finished or effect>0 or not event.is_empty(): return
	if not p.is_finite() or not Rect2(0,0,1.001,1.001).has_point(p):
		held = false
		return
	if event_type=="down":
		held = true
		origin = p
		pointer = p
		held_since = elapsed
		saved_step = progress
		if action == "waterjet":
			held = p.distance_to(Vector2(0.5, 0.92)) <= 0.21
			if held: water = p
		if action=="place": held = p.distance_to(source())<0.155
		if action=="trace":
			held = p.distance_to(track[index])<0.135 or p.distance_to(track[index+1])<0.11 or p.distance_to(forks[index])<0.11
			if not held and index == 2 and p.y > 0.51:
				wrong_turn = true
				hint = "Tu jest ślad! " + MARKS[mark_at(clue_color)].capitalize() + " przy łapce."
				age = 0
		if action=="sneak": held = p.y > 0.56 and absf(p.x-(0.13+progress*0.72))<0.20
		return
	if not held: return
	var last := pointer
	pointer = p.clamp(Vector2.ZERO,Vector2.ONE)
	if action=="waterjet": water = pointer
	if action=="sneak" and p.x>last.x+0.001:
		if watching() or p.x-origin.x>0.065+(elapsed-held_since)*(0.72 if calm else 0.44):
			_miss("Stój! Zbliżaj się powoli, gdy nie patrzy.")
			return
		_creep(maxf(0,saved_step+(p.x-origin.x)/0.72-progress))
	if event_type!="up": return
	held = false
	if free_mode and not watch_only:
		var positions := FRIENDS if dogs.size()==4 else LINE
		for i in positions.size():
			if p.distance_to(positions[i]-Vector2(0,0.08))<0.20:
				leader = i
				prioritize("lead" if origin.distance_to(p)<0.12 else "share")
				_free_scene("copy" if origin.distance_to(p)<0.12 else toy)
				return
	elif kind=="custom":
		if Course.cell_at(p)==target: choose(action)
		elif Course.cell_at(p)>=0: _miss("Najpierw przeszkoda numer %d." % [index+1])
	elif action=="place" and p.distance_to(goal_pos())<0.145: choose("manual")
	elif action=="trace":
		var valid_start := origin.distance_to(track[index])<0.135 or origin.distance_to(p)<0.08
		if valid_start and minf(p.distance_to(track[index+1]),p.distance_to(forks[index]))<0.12:
			choose("up" if p.y < 0.745 else "down")
	elif action in ["waterjet","balloon","identify"]:
		# Use the actual dog, marker and droplet positions, not a full-height
		# third of the screen. The named buttons are always available too.
		var index_at := clampi(int(p.x*3),0,2)
		var feet: Vector2 = LINE[index_at]
		if action == "waterjet":
			if p.y < 0.08 or p.y > feet.y+0.07 or origin.distance_to(p) < 0.13: return
		elif action == "balloon":
			if p.y < feet.y-0.42 or p.y > feet.y+0.08: return
		elif absf(p.y-0.48) > 0.19: return
		choose(str(index_at))
