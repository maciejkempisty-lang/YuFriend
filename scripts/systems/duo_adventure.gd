extends RefCounted

const G := preload("res://scripts/systems/social_growth.gd")
const INTRO := {
	"baton": "Pokonujcie przeszkody na zmianę. Podaj pałeczkę, kiedy psy się spotkają.",
	"dig": "Odczytaj wskazówkę drugiego psa. Potrzyj ziemię nad skarbem.",
	"disc": "Przeciągnij dysk w stronę obręczy. Przy powrocie złap go w locie.",
	"chase": "Wybierz wolną ścieżkę. Skrót pozwala dogonić drugiego psa.",
	"dance": "Powtórz pozę partnera w rytm muzyki. Wskazówka pulsuje również bez dźwięku.",
	"mail": "Zapamiętaj znaczek. Znajdź przesyłkę i zanieś ją pod właściwe drzwi."
}
# Each chapter is completed in one transaction at praise. A new play session
# always reconstructs the beginning of the first unfinished chapter.
const CHAPTERS := {
	"figa": [
		["Pusta łapka", "Figa szuka piłki. Przywitaj ją i sprawdź ślady.", ["bow","track"]],
		["Za żywopłotem", "Podążaj za śladem i odkop piłkę.", ["track","dig"]],
		["Znowu razem", "Oddaj piłkę Fidze. Kiedy wróci, złap ją.", ["return","catch"]]],
	"bruno": [
		["Zapach w trawie", "Bruno krąży po trawie. Odnajdź dwa ślady.", ["track","track"]],
		["Ślad pod ziemią", "Tu coś pachnie! Pomóż Brunowi kopać.", ["track","dig"]],
		["Skrzynka skarbów", "Dopasuj znak do skrzynki i otwórz ją.", ["parcel","open"]]],
	"luna": [
		["W cieniu", "Przywitaj Lunę i połóż się przy niej.", ["bow","lie"]],
		["Spokojnie przy piłce", "Poczekaj na Lunę. Oddaj jej piłkę.", ["hold","return"]],
		["Równym krokiem", "Zaczekaj na sygnał, a potem skoczcie razem.", ["hold","jump"]]],
	"cat": [
		["Z daleka", "Kot obserwuje. Usiądź i pozwól mu podejść.", ["sit","hold"]],
		["Kłębek za płotem", "Znajdź kłębek i potocz go do kota.", ["track","return"]],
		["Razem na trawie", "Daj kotu czas. Potem ułóż się przy nim.", ["hold","lie"]]],
	"post": [
		["Dostawa", "Usiądź. Sprawdź, która paczka jest dla nas.", ["sit","parcel"]],
		["Zgubiony kluczyk", "Odszukaj ślad i odkop kluczyk.", ["track","dig"]],
		["Co jest w środku?", "Podaj łapkę i otwórz paczkę z nową zabawką.", ["paw","open"]]]
}
const ACTIONS := {
	"bow":"Ukłon", "sit":"Siad", "lie":"Połóż się", "paw":"Podaj łapę",
	"open":"Otwórz", "hold":"Zaczekaj", "return":"Podaj", "catch":"Złap!",
	"jump":"Skocz", "under":"Schyl się", "pass":"Pałeczka", "spin":"Obrót"
}
const LANES := [["0","Lewa"],["1","Środek"],["2","Prawa"]]
const DANCE := ["bow","paw","spin"]
const ROAM := {
	"hello":"Najpierw obwąchują się na powitanie.", "invite":"Kto odpowie na ukłon?",
	"tag":"Razem biegają po trawie.", "ball":"Łapią piłkę na zmianę.", "tug":"Każdy ciągnie w swoją stronę.",
	"watch":"Motyl! Oba nosy w górę.", "nap":"Odpoczywają obok siebie.", "pet":"Jeszcze trochę głaskania!",
	"sit":"Siadają razem.", "paw":"Łapki w górę!", "star":"Wypróbowują gwiazdkę z paczki."
}
var branch := -1
var story_id := ""
var kindness := ""
var favorite_move := ""
var kind := ""
var guest := ""
var chapter := 0
var plan: Array = []
var slot := 0
var action := ""
var age := 0.0
var elapsed := 0.0
var target := 0
var stamp := 0
var signs := [0, 1, 2]
var pace := 1.0
var calm := true
var level := 1
var effect := 0.0
var issue := ""
var mistakes := 0
var finished := false
var lead := false
var guided := false
var helped := false
var partner_slip := false
var slip_at := -1
var beat := -1
var taps := 0
var current := Vector2.ZERO
var start := Vector2.ZERO
var down := false
var sound := ""
var gift := false
var friendly := false
var resting := false
var rested := false
var random: RandomNumberGenerator
var original := ""
var next_choice := ""
var free_elapsed := 0.0
var toy_x := 0.5
var throw_from := Vector2(0.23,0.70)
var character: Dictionary

func setup(pet: PetState, game: String, who: String, gentle: bool, rank: int, rng: RandomNumberGenerator, friend_level: int, episode := "") -> void:
	random = rng
	kind = game
	guest = who
	story_id = who if episode.is_empty() else episode
	calm = gentle
	level = rank
	character = G.values(pet)
	friendly = friend_level >= 3 or int(G.relation(pet, who).get("team", 0)) >= 15
	gift = G.chapter(pet, "post") == 3
	resting = pet.fatigue >= 55 or pet.needs.energy < 40 or pet.life.mood == "sleepy"
	var tempo: float = {"figa": 0.90, "bruno": 1.0, "luna": 1.16, "mika": 1.25 - G.Dev.mentor(pet)*0.04}.get(guest, 1.0)
	pace = tempo * (1.0 if calm else 1.0 - 0.08 * (rank - 1))
	var style := G.Style.dominant(pet,who)
	lead = style == "lead" or (character.confident >= 50 and rng.randf() < 0.65)
	kindness = G.Friends.gesture(pet,who)
	if kindness == "help":
		friendly = true
		pace *= 1.18
	if game == "baton" and G.Friends.path(pet,"figa") == 1 and who == "figa": pace *= 1.12
	match game:
		"outing":
			plan = [G.Friends.tale(story_id).first,"fork"]
			calm = true
		"story":
			chapter = G.chapter(pet, who)
			plan = CHAPTERS[who][chapter][2].duplicate()
			calm = true
		"roam":
			action = "hello"
			next_choice = "nap" if resting else {"figa":"invite","bruno":"watch","luna":"nap","mika":"watch"}[guest]
			favorite_move = {"close":"nap","explore":"watch","sport":"tag","lead":"invite","joke":"tug","care":"ball"}.get(style,"")
			return
		"baton":
			for i in (2 + level):
				plan.append("jump" if (i + int(lead)) % 2 == 0 else "under")
				plan.append("pass")
		"dig":
			for i in (2 + level): plan.append("track")
			plan.append("dig")
		"disc":
			for i in (1 + level): plan.append_array(["throw", "catch"])
		"chase":
			for i in (3 + level): plan.append("route")
		"dance":
			for i in (3 + level):
				var trick: String = DANCE[rng.randi_range(0, 2)]
				if not plan.is_empty() and trick == plan.back(): trick = DANCE[(DANCE.find(trick) + 1) % 3]
				plan.append(trick)
		"mail":
			for i in (1 + level): plan.append_array(["parcel", "door"])
	if game in G.EXTRAS and not calm and rng.randf() < (0.18 if friendly else 0.38):
		slip_at = rng.randi_range(1, plan.size() - 1)
	target = rng.randi_range(0, 2)
	_begin()

func _begin() -> void:
	age = 0
	taps = 0
	issue = ""
	down = false
	effect = 0
	action = plan[slot]
	if action not in ["door","dig","catch"]: target = (target + random.randi_range(1,2)) % 3
	if action in ["parcel", "door"]:
		# Save the symbol, not the position. A delivery is a second matching
		# task, even if the player pauses or helps the other dog in between.
		if action == "parcel":
			stamp = random.randi_range(0, 2)
		else:
			target = (target + random.randi_range(1, 2)) % 3
		var offset := random.randi_range(1, 2)
		signs[target] = stamp
		signs[(target + 1) % 3] = (stamp + offset) % 3
		signs[(target + 2) % 3] = (stamp + 3 - offset) % 3
	if action == "route" or action == "jump" or action == "under": lead = not lead
	partner_slip = slot == slip_at
	if partner_slip:
		original = action
		action = "help"

func step(dt: float) -> void:
	if finished or dt <= 0: return
	elapsed += dt
	age += dt
	if kind == "roam":
		free_elapsed += dt
		var length := 3.2 if action in ["hello","invite","sit","paw","pet"] else 5.6
		if age >= length:
			var pool := ["invite", "tag", "ball", "tug", "watch", "nap"]
			if gift: pool.append("star")
			if not favorite_move.is_empty(): pool.append_array([favorite_move,favorite_move,favorite_move])
			if character.playful > 50: pool.append_array(["tag", "tug"])
			if character.empathy >= 55 and guest == "luna": pool.append("nap")
			if resting: pool = ["watch", "nap", "hello"]
			while action in pool: pool.erase(action)
			var next: String = next_choice if not next_choice.is_empty() else pool[random.randi_range(0,pool.size()-1)]
			next_choice = ""
			_free(next)
		return
	if effect > 0:
		effect = maxf(0, effect - dt)
		if effect == 0:
			slot += 1
			if slot == plan.size(): finished = true
			else: _begin()
		return
	if age >= 1.45: issue = ""
	if kind == "dance": beat = floori(elapsed / (0.62 * pace))

func _free(key: String) -> void:
	action = key
	if key == "nap": rested = true
	if key == "invite": next_choice = "tag" if guest == "figa" else "ball"
	if key == "tag": lead = not lead
	age = 0.0

func fraction() -> float:
	if effect > 0: return 1.0 - effect / 0.88
	if action == "hold": return minf(1, age / 1.4)
	if kind == "dance": return fposmod(elapsed / (0.62 * pace), 1.0)
	var pos := age / ((2.35 if kind == "baton" else 2.0) * pace)
	return minf(0.82, pos) if calm else fposmod(pos, 1.0)

func ready() -> bool:
	if action == "hold": return fraction() >= 1
	if calm: return true
	if kind == "dance": return fraction() < 0.38 or fraction() > 0.86
	if action in ["jump","under","pass","catch"]: return fraction() >= 0.56
	return true

func mark(i: int) -> Vector2:
	return Vector2((i + 0.5) / 3.0, 0.79)

func goal() -> Vector2:
	return Vector2(0.71, 0.31 + target * 0.17)

func choices() -> Array:
	if finished or effect > 0: return []
	if action == "fork":
		var routes: Array = G.Friends.tale(story_id).paths
		return [["a",routes[0][0]],["b",routes[1][0]]]
	if action == "help": return [["rescue","Pomóż"],["wait","Daj chwilę"]]
	if kind == "roam":
		var list := [["ball","Rzuć piłkę"],["pet","Pogłaszcz"],["sit","Siad"],["paw","Łapka"]]
		if gift: list.append(["star","Gwiazdka"])
		list.append(["finish","Zakończ razem"])
		return list
	if kind == "dance": return [["bow","Ukłon"],["paw","Łapka"],["spin","Obrót"]]
	if action in ["track","route","parcel","door"]: return LANES
	if action in ["jump","under"]: return [["jump","Skocz"],["under","Schyl się"]]
	if action == "dig": return [["dig","Kop · %d/3" % taps]]
	if action == "throw": return [["assist","Rzuć z pomocą"]]
	if action in ["lie","sit","paw","bow"]: return [[action, ACTIONS[action]],["wait","Poczekaj"]]
	return [[action,ACTIONS.get(action, "Dalej")]]

func prompt() -> String:
	if effect > 0: return "Razem!" if action != "dig" else "Mamy skarb!"
	if not issue.is_empty(): return issue
	if action == "fork": return G.Friends.tale(story_id).ask
	if kind == "outing" and guest == "cat" and action == "hold" and slot == 0:
		return "Kot sam przynosi kłębek. Zaczekaj." if not ready() else "Teraz! Zostań przy kocie."
	if action == "help": return "Drugi pies zgubił rytm. Pomożesz mu wrócić?"
	if kind == "roam": return ROAM[action]
	var prefix := "%d/%d · " % [slot + 1, plan.size()]
	if kind == "dance": return prefix + str(ACTIONS[action]) + (" · teraz!" if ready() else " · poczekaj na puls")
	var line: String = {
		"track":"Podążaj za nosem. Gdzie widać ślad?",
		"dig":"Pocieraj kopczyk lub stuknij go trzy razy.",
		"throw":"Przeciągnij dysk do złotej obręczy.",
		"catch":"Złap przy łapce." if not calm else "Złap, kiedy zechcesz.",
		"route":"Uciekaj wolną ścieżką!" if lead else "Szukaj skrótu między przeszkodami!",
		"parcel":"Która paczka ma taki sam znak?",
		"door":"Znajdź drzwi z tym samym znaczkiem.",
		"pass":"Przekaż pałeczkę, gdy pieski się zbliżą.",
		"jump":"Skok nad płotkiem.", "under":"Pod niską belką.",
		"hold":"Cierpliwie… poczekaj na sygnał." if not ready() else "Teraz! Potwierdź spokojne czekanie.",
		"return":"Potocz przedmiot do przyjaciela.",
		"open":"Otwórz znalezisko.", "lie":"Połóż się obok.", "bow":"Odpowiedz ukłonem.",
		"sit":"Usiądź spokojnie.", "paw":"Łapka na powitanie."
	}.get(action,"")
	if not calm and action in ["jump","under","pass","catch"]: line += " Teraz!" if ready() else " Czekaj…"
	return prefix + line

func choose(key: String) -> void:
	if finished or effect > 0: return
	if kind == "roam":
		if key == "finish":
			if free_elapsed < 2: return
			finished = true
		elif key in ["ball", "pet", "sit", "paw"] or (gift and key == "star"):
			next_choice = ""
			_free(key)
		return
	if action == "fork":
		if key not in ["a","b"]: return
		branch = 0 if key == "a" else 1
		plan.append_array(G.Friends.tale(story_id).paths[branch][1])
		slot += 1
		_begin()
		return
	if action == "help":
		if key not in ["rescue","wait"]: return
		helped = key == "rescue"
		partner_slip = false
		action = original
		age = 0
		issue = "Już razem. Spróbujmy!" if helped else "Znowu w rytmie."
		return
	if key == "wait": return
	if key == "assist" and action == "throw":
		guided = true
		key = "throw"
	var expected := str(target) if action in ["parcel","door","route","track"] else action
	if key != expected or not ready():
		if key != expected or action != "hold": mistakes += 1
		age = 0 if action != "hold" else age
		if action == "hold": return
		issue = "Poczekaj na sygnał." if key == expected else "Spójrz jeszcze raz. Spróbujmy razem."
		return
	if action == "dig":
		sound = "earth"
		taps += 1
		if taps < 3: return
	match action:
		"throw": sound = "disc"
		"parcel", "open": sound = "parcel"
		"door": sound = "door"
	down = false
	issue = ""
	effect = 0.88

func touch(event: String, p: Vector2) -> void:
	if event == "cancel":
		down = false
		return
	if finished or effect > 0: return
	if event == "down":
		start = p
		current = p
		down = action != "throw" or p.distance_to(throw_from) < 0.16
		return
	if not down: return
	if event == "move" and action == "dig" and p.distance_to(mark(target)) < 0.19 and current.distance_to(p) >= 0.055:
		choose("dig")
		current = p
	elif action != "dig": current = p
	if event != "up" or not down: return
	down = false
	if not Rect2(0,0,1.001,1.001).has_point(p): return
	if kind == "roam":
		if p.y > 0.42 and p.x < 0.43 and start.distance_to(p) < 0.12: choose("pet")
		else:
			toy_x = clampf(p.x,0.2,0.8)
			choose("ball")
	elif action == "throw":
		if p.distance_to(goal()) < 0.16: choose("throw")
		else:
			mistakes += 1
			issue = "Zacznij na dysku. Puść w obręczy."
			age = 0
	elif action in ["track","route","parcel","door"] and p.y > 0.48:
		choose(str(clampi(int(p.x*3),0,2)))
	elif action == "dig" and p.distance_to(mark(target)) < 0.19: choose("dig")
	elif action in ["catch","pass","return","open","hold"]: choose(action)
