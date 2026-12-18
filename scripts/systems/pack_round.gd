extends RefCounted

# One transient round, owned by TeamRound. Only praise is allowed to write.
const N := preload("res://scripts/systems/neighborhood.gd")
const INTRO := {
	"triangle":"Podawaj piłkę do pieska z uniesioną łapką. Po każdym podaniu zmienia się podający.",
	"scouts":"Jeden pies zostawia ślady. Z drugim odnajdźcie kolejne znaki, a potem zamieńcie się rolami.",
	"course":"Każdy pies ma inny odcinek. Pomóż mu ominąć przeszkodę, potem skoczcie razem.",
	"blanket":"Przenieście zabawki na kocyku. Podnoś niższy róg, żeby nic nie spadło.",
	"band":"Posłuchaj i powtórz rytm, dotykając piesków. Możesz też śledzić ruch łapek.",
	"picnic":"Znajdźcie koszyk, rozłóżcie koc i ułóżcie na nim rzeczy dla całej trójki.",
	"pack":"Obserwuj pieski, dotknij jednego lub przeciągnij piłkę. Możesz też dołączyć z komendą."
}
const COMMANDS := {"stay":"Zostań","come":"Do mnie","fetch":"Przynieś","drop":"Puść","together":"Razem"}
const CALLS := {"stay":"Teraz kolej drugiego psa. Poproś o czekanie.","come":"Zawołaj pieska do siebie.","fetch":"Koszyk jest gotowy. Poproś o przyniesienie.","drop":"Koszyk nad kocem. Poproś o puszczenie.","together":"Ostatnia przeszkoda. Daj całej trójce znak do skoku."}
const SPOTS := ["Lewa","Środek","Prawa"]
const RHYTHM := ["Łapka","Szczek","Obrót"]
const SOUNDS := ["step","bark","pet_happy"]
const TOYS := ["Piłka","Patyk","Paczka"]
const FREE := {"observe":"Piłka wędruje między przyjaciółmi.","invite":"Ukłon i zaproszenie do gonitwy.","tag":"Kto prowadzi? Za chwilę zmiana!","ball":"Piłka wędruje od łapki do łapki.","rest":"Chwila odpoczynku w trawie.","sniff":"Trzy nosy na jednym tropie.","pet":"Jeszcze jedno głaskanie!","sneeze":"Źdźbło połaskotało nos. Apsik!"}
const LINE := [Vector2(0.18,0.66),Vector2(0.50,0.61),Vector2(0.82,0.66)]
const VERTICES := [Vector2(0.18,0.79),Vector2(0.50,0.59),Vector2(0.82,0.79)]
const START := Vector2(0.30,0.81)
const END := Vector2(0.70,0.81)
var kind := ""
var dogs: Array = []
var names: Array = []
var calm := true
var level := 1
var plan: Array = []
var index := 0
var action := ""
var actor := 0
var target := 0
var from := 0
var elapsed := 0.0
var age := 0.0
var effect := 0.0
var finished := false
var mistakes := 0
var assisted := false
var hint := ""
var sound := ""
var commands: Array = []
var rhythm: Array = []
var echo := 0
var show := -1
var leader := 0
var tempo := 0.76
var styles := ""
var tired := false
var rng: RandomNumberGenerator
var held := false
var pointer := Vector2.ZERO
var origin := Vector2.ZERO
var stamps := [0,1,2]
var keepsake := ""
var rested := false
var watched := false
var playful := false
var funny_moment := ""
var turns := 0
var expert := false
var free_mode := false
var deeds: Array = []
var rescue := false
var recall := false
var revision := 0

func prioritize(deed: String) -> void:
	deeds.erase(deed)
	deeds.push_front(deed)

func setup(p: PetState, game: String, one: String, two: String, gentle: bool, rank: int, random: RandomNumberGenerator) -> void:
	kind = game
	dogs = ["",one,two]
	names = [p.pet_name, N.NAMES[one], N.NAMES[two]]
	rng = random
	calm = gentle
	level = rank
	styles = N.Growth.Style.dominant(p, one)
	tired = p.needs.energy < 40 or p.fatigue >= 50 or p.life.mood == "sleepy"
	expert = N.stage(p,"together") >= 2
	leader = 0 if styles == "lead" else rng.randi_range(1,2)
	if N.Growth.Dev.has(p,"leader") or (game == "band" and N.Growth.Dev.has(p,"rhythm")): leader = 0
	rescue = N.Growth.Dev.has(p,"reflex")
	recall = N.Growth.Dev.has(p,"memory")
	tempo = (0.85 if "luna" in dogs else 0.75) - (level-1)*0.07 + (0.08 if expert else 0.0)
	free_mode = kind == "pack"
	match game:
		"pack":
			_free("rest" if tired else "invite")
			return
		"triangle":
			plan = ["pass","stay","pass","pass","come","pass"]
			for i in rank: plan.append("pass")
		"scouts":
			leader = dogs.find("bruno") if "bruno" in dogs else leader
			for i in 3 + rank: plan.append("track")
			plan.append("come")
		"course":
			for i in 2 + rank:
				plan.append(["jump","duck","turn"][(i+leader)%3])
			plan.append("together")
		"blanket":
			for i in 3 + rank: plan.append("balance")
			plan.append("drop")
		"band":
			for i in 2 + rank: plan.append("song")
		"picnic": plan = ["basket","fetch","spread","place","place","place","drop","rest"]
	_begin()

func _begin() -> void:
	action = plan[index]
	age = 0
	held = false
	hint = ""
	var prev := target
	target = (target + rng.randi_range(1,2)) % 3
	match action:
		"pass":
			actor = from
			# Passes alternate through all three, with a choice of direction.
			if turns % 3 == 0: leader = rng.randi_range(1,2)
			target = (from + leader) % 3
		"track","basket","place":
			actor = (leader + index) % 3
			if action == "place": target = index - 3
			var shift := rng.randi_range(0,2)
			for i in 3: stamps[i] = (i + shift) % 3
		"jump","duck","turn":
			actor = (leader + index) % 3
		"balance":
			target = rng.randi_range(0,1)
			actor = target * 2
		"song":
			if rhythm.is_empty():
				rhythm = [leader,(leader+1)%3]
			else: rhythm.append((int(rhythm.back()) + rng.randi_range(1,2))%3)
			_replay()
		_:
			actor = 0
			target = prev

func _replay() -> void:
	show = 0
	echo = 0
	age = 0
	sound = SOUNDS[rhythm.front()]

func _free(move: String) -> void:
	action = move
	age = 0
	held = false
	hint = ""
	if move == "rest": rested = true
	if move == "observe":
		watched = true
		leader = rng.randi_range(1,2)
	if move == "tag": leader = (leader+1)%3
	if move in ["tag","sneeze"]:
		playful = true
		funny_moment = "Razem goniliśmy się w trawie." if move == "tag" else "Źdźbło połaskotało nos. Apsik!"
	sound = {"ball":"ball_roll","pet":"pet","tag":"step","sneeze":"pet_happy","together":"bark"}.get(move,"")
	keepsake = str(FREE.get(move, COMMANDS.get(move,"Wspólny spacer")))
	if move == "observe": keepsake = "%s i %s podają sobie piłkę." % [names[1],names[2]]

func step(dt: float) -> void:
	if finished or dt <= 0: return
	elapsed += dt
	age += dt
	if free_mode:
		var length := 5.2 if action in ["tag","ball","sniff","rest","observe"] else 2.4
		if age >= length:
			var pool := ["tag","ball","rest","sniff","sneeze","invite","observe"]
			if tired: pool = ["sniff","rest","invite"]
			elif styles in ["joke","sport"]: pool.append_array(["tag","ball"])
			elif styles == "close": pool.append("rest")
			if "bruno" in dogs: pool.append("sniff")
			if "luna" in dogs: pool.append("rest")
			if "figa" in dogs and not tired: pool.append("tag")
			while action in pool: pool.erase(action)
			actor = (actor+1)%3
			if action == "tag" and not watched: _free("observe")
			elif action == "observe": _free("rest" if tired else "invite")
			elif action == "invite" and not tired: _free("tag")
			else: _free(pool[rng.randi_range(0,pool.size()-1)])
		return
	if effect > 0:
		effect = maxf(0,effect-dt)
		if effect == 0:
			if action == "pass":
				from = target
				turns += 1
			index += 1
			if index == plan.size(): finished = true
			else: _begin()
		return
	if show >= 0 and age >= tempo * (1.35 if calm else 1.0):
		age = 0
		show += 1
		if show >= rhythm.size(): show = -1
		else: sound = SOUNDS[rhythm[show]]
	if age > 1.5: hint = ""

func fraction() -> float:
	if effect > 0: return 1.0 - effect / 0.85
	return fposmod(age/(tempo*2.7),1)

func ready() -> bool:
	return calm or action not in ["jump","duck","turn","together","balance","pass"] or fraction() >= 0.46

func choices() -> Array:
	if finished or effect > 0 or show >= 0: return []
	if free_mode:
		return [["ball","Dołącz" if action in ["observe","stay"] else "Piłka"],["come","Do mnie"],["stay","Zostań"],["fetch","Przynieś"],["drop","Puść"],["together","Razem"],["finish","Zakończ razem"]]
	if action in COMMANDS:
		var alt: String = {"come":"stay","stay":"come","fetch":"drop","drop":"fetch","together":"stay"}[action]
		var list := [[action,COMMANDS[action]],[alt,COMMANDS[alt]]]
		if index % 2 == 0: list.reverse()
		return list
	match action:
		"jump","duck","turn": return [["jump","Skok"],["duck","Pod belką"],["turn","Slalom"]]
		"balance": return [["0","Unieś lewy"],["1","Unieś prawy"]]
		"spread": return [["assist","Rozłóż z pomocą"]]
		"rest": return [["rest","Usiądźcie razem"]]
	var labels: Array = SPOTS
	if action == "pass": labels = names
	if action == "song": labels = RHYTHM
	if action == "place": labels = [TOYS[stamps[0]],TOYS[stamps[1]],TOYS[stamps[2]]]
	var keys := [["0",labels[0]],["1",labels[1]],["2",labels[2]]]
	if action == "song": keys.append(["listen","Posłuchaj znów"])
	return keys

func prompt() -> String:
	if finished: return ""
	if free_mode:
		if action in ["observe","stay"]: return names[0] + " patrzy, jak " + names[1] + " i " + names[2] + " podają sobie piłkę."
		if action == "pet": return names[actor] + " · " + FREE.pet
		if action == "invite": return names[leader] + " zaprasza pozostałą dwójkę."
		return keepsake
	if effect > 0: return keepsake
	if not hint.is_empty(): return hint
	if show >= 0: return "Zapamiętaj rytm · " + RHYTHM[rhythm[show]]
	var text: String = CALLS.get(action,"")
	match action:
		"pass": text = "Podaj do pieska z łapką. Przeciągnij piłkę lub dotknij celu."
		"track": text = names[actor] + " zostawia znak. Znajdź taki sam ślad."
		"jump","duck","turn":
			text = names[actor] + " · " + {"jump":"niski płotek","duck":"niska belka","turn":"slalom między tyczkami"}[action]
		"balance": text = "Przesuń niższy róg koca w górę lub wybierz go poniżej."
		"song":
			text = "Powtórz rytm · ruch %d z %d" % [echo+1,rhythm.size()]
			if recall: text += " · " + RHYTHM[rhythm[echo]]
		"basket": text = "Pod którym krzakiem widać rączkę koszyka?"
		"spread": text = "Rozwiń koc. Przeciągnij od łapki do obręczy."
		"place": text = "Co trafi na koc? " + TOYS[target] + "."
		"rest": text = "Piknik gotowy. Odpocznijcie na kocu."
	if not calm and action in ["jump","duck","turn","together","balance","pass"]:
		text += " Teraz!" if ready() else " Czekaj…"
	return "%d/%d · " % [index+1,plan.size()] + text

func _miss(text: String) -> void:
	mistakes += 1
	hint = text
	age = 0
	held = false

func choose(key: String) -> void:
	if finished or effect > 0 or show >= 0: return
	if free_mode:
		if key == "finish":
			if elapsed >= 2: finished = true
		elif key in COMMANDS or key in ["ball","pet"]:
			prioritize({"stay":"wait","pet":"help","ball":"share"}.get(key,"lead"))
			_free(key)
		return
	if key == "slow":
		prioritize("slow")
		assisted = true
		calm = true
		hint = ""
		return
	if key == "listen" and action == "song":
		_replay()
		return
	var expected := action
	match action:
		"pass","balance","basket": expected = str(target)
		"track","place": expected = str(stamps.find(target))
		"song": expected = str(rhythm[echo])
		"spread":
			if key == "assist":
				assisted = true
				key = "spread"
	if action == "pass" and rescue and key in ["0","1","2"] and key != expected and ready():
		rescue = false
		key = expected
		deeds.append("help")
	if key != expected or not ready():
		_miss("Poczekaj na zielony sygnał." if key == expected else "Spójrz jeszcze raz. Powtarzamy tylko ten ruch.")
		if action == "song": _replay()
		return
	var learned: String = {"pass":"pass","track":"trail","song":"beat","balance":"help","stay":"wait","rest":"rest","spread":"share","together":"lead","jump":"brave","duck":"brave","turn":"brave"}.get(action,"")
	if learned != "" and learned not in deeds: deeds.append(learned)
	if action in COMMANDS and action not in commands: commands.append(action)
	sound = {"pass":"ball_bounce","track":"brush","basket":"brush","balance":"step","spread":"parcel","place":"step","together":"pet_happy","jump":"step","fetch":"ball_roll","drop":"parcel"}.get(action,"")
	if action == "song":
		sound = SOUNDS[int(key)]
		echo += 1
		hint = ""
		if echo < rhythm.size(): return
	keepsake = {"pass":"Udane podanie!","track":"Mamy trop!","song":"Zagraliśmy razem!","balance":"Koc wyrównany.","rest":"Piknik w trójkę.","spread":"Koc rozłożony.","basket":"Jest koszyk!","place":"Na swoim miejscu!"}.get(action,"Brawo, cała trójka!")
	if action == "rest": rested = true
	held = false
	effect = 0.85

func ball_origin() -> Vector2:
	var at: Vector2 = VERTICES[from]
	return at + Vector2((1-from)*0.115,0.065 if from==1 else 0.015)

func touch(event: String, p: Vector2) -> void:
	if event == "cancel":
		held = false
		return
	if finished or effect > 0 or show >= 0: return
	if event == "down":
		origin = p
		pointer = p
		held = true
		if action == "spread": held = p.distance_to(START) < 0.15
		return
	if not held: return
	pointer = p.clamp(Vector2.ZERO,Vector2.ONE)
	if event != "up": return
	held = false
	if not Rect2(0,0,1.001,1.001).has_point(p): return
	if free_mode:
		choose("pet" if origin.distance_to(p) < 0.1 else "ball")
		return
	match action:
		"pass","song":
			for i in 3:
				var pos: Vector2 = VERTICES[i] if action == "pass" else LINE[i]
				var icon := pos + Vector2(0,0.075) if action=="pass" else Vector2((i+0.5)/3,0.82)
				if p.distance_to(pos - Vector2(0,0.10)) < 0.20 or p.distance_to(icon)<0.135:
					if action == "song" or origin.distance_to(ball_origin()) < 0.18 or origin.distance_to(p) < 0.12: choose(str(i))
					return
		"track","place","basket":
			if p.y > 0.57: choose(str(clampi(int(p.x*3),0,2)))
		"spread":
			if p.distance_to(END) < 0.16: choose("spread")
			else: _miss("Przeciągnij koc do prawej obręczy.")
		"balance":
			if origin.y > 0.53 and origin.y - p.y > 0.1: choose("0" if origin.x < 0.5 else "1")
