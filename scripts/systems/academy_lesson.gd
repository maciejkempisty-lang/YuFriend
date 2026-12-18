extends RefCounted

# Each gesture is specified in normalized coordinates, independent of camera zoom.
const N := preload("res://scripts/systems/neighborhood.gd")
const TASKS := {
	"together": "Połącz trzy łapki jednym ruchem, żeby psy skoczyły razem.",
	"heel": "Poprowadź pieska przy nodze. Przesuwaj palec od łapki do kolejnych śladów.",
	"leave": "Przytrzymaj koło, gdy obok toczy się piłka. Puść po sygnale.",
	"fetch": "Wskaż przedmiot do przyniesienia.",
	"drop": "Rozsuń dwa palce na piłce lub przesuń palec od piłki w górę.",
	"find": "Dotknij próbki zapachu, a potem wskaż taki sam ślad.",
	"bed": "Przeciągnij pieska na legowisko.",
	"five": "Przybij piątkę, gdy piesek uniesie łapkę.",
	"weave": "Poprowadź pieska slalomem przez kolejne bramki."
}
const ITEMS := ["piłkę", "patyk", "paczkę"]
const CLIPS := {"together": "play_bow", "heel": "walk", "leave": "sit_down", "fetch": "run", "drop": "treat_take_stand", "find": "sniff", "bed": "lie_down", "five": "give_paw", "weave": "run", "sit": "sit_down", "come": "run", "stay": "sit_down", "spin": "spin", "roll": "roll", "paw": "give_paw", "bow": "play_bow", "lie": "lie_down", "bark": "bark_stand"}
const SOLO := {
	"together": "Połącz trzy łapki jednym ruchem.",
	"sit": "Zanim otworzymy paczkę, usiądź przy mnie.",
	"stay": "Piłka się toczy. Zaczekaj w miejscu.",
	"paw": "Połóż łapkę na mojej dłoni.",
	"lie": "Połóż się wygodnie na dywanie.",
	"bow": "Zaproś mnie do zabawy ukłonem.",
	"spin": "Zrób pełen obrót na czterech łapach.",
	"roll": "Przeturlaj się po dywanie.",
	"bark": "Daj mi znać głosem."
}
const CASES := {
	"sit": "Listonosz prosi, żeby piesek usiadł przed odbiorem paczki.",
	"come": "Wróćmy od płotu do opiekuna.",
	"stay": "Figa rusza do piłki. Daj jej pierwszeństwo.",
	"paw": "Gość wyciąga rękę na powitanie.",
	"lie": "Luna kładzie się na trawie. Połóżmy się obok.",
	"bow": "Figa zaprasza do zabawy. Odpowiedz ukłonem.",
	"spin": "Pokaż Fidze obrót na czterech łapach.",
	"roll": "Bruno tarza się w trawie. Powtórz jego ruch.",
	"bark": "Ogrodniczka nas nie widzi. Daj sygnał głosem."
}
const NEXT := {"together": "five", "heel": "bed", "leave": "heel", "fetch": "drop", "drop": "five", "find": "fetch", "bed": "leave", "five": "weave", "weave": "heel", "sit": "five", "come": "heel", "stay": "fetch", "paw": "five", "lie": "bed", "bow": "weave", "spin": "heel", "roll": "bed", "bark": "find"}
const HOLD := Vector2(0.33, 0.68)
const PAW := Vector2(0.45, 0.60)
const BALL := Vector2(0.43, 0.70)
const SAMPLE := Vector2(0.24, 0.44)
const RADIUS := 0.105
var solo := false
var command := ""
var key := ""
var stage := 0
var chain := false
var combined := false
var assisted := false
var target := 0
var options: Array = []
var points: Array[Vector2] = []
var progress := 0
var elapsed := 0.0
var held := false
var seconds := 0.0
var hint := ""
var pointer := Vector2.ZERO
var done := false
var flipped := false

func setup(pet: PetState, value: String, rng: RandomNumberGenerator) -> void:
	command = value
	stage = N.stage(pet, command)
	chain = stage >= 3
	combined = false
	assisted = false
	_prepare(value, rng)

func _prepare(value: String, rng: RandomNumberGenerator) -> void:
	key = value
	elapsed = 0
	held = false
	seconds = 0
	done = false
	progress = 0
	hint = ""
	flipped = rng.randi_range(0, 1) == 1
	target = rng.randi_range(0, 2)
	options.clear()
	points.clear()
	if key in CASES:
		var usable := PetState.TRICK_KEYS.duplicate()
		usable.erase(key)
		for i in 2: options.append(usable.pop_at(rng.randi_range(0, usable.size() - 1)))
		options.insert(target, key)
	elif key == "together":
		points.assign([Vector2(0.18,0.78),Vector2(0.50,0.50),Vector2(0.82,0.78)])
	elif key == "heel":
		points.assign([Vector2(0.18, 0.72), Vector2(0.47, 0.66), Vector2(0.78, 0.6)])
	elif key == "weave":
		points.assign([Vector2(0.15, 0.74), Vector2(0.37, 0.42), Vector2(0.60, 0.78), Vector2(0.84, 0.43)])
	elif key == "bed": points.assign([Vector2(0.25, 0.75), Vector2(0.77, 0.68)])
	elif key == "drop": points.assign([BALL, Vector2(BALL.x, 0.30)])
	if flipped and key in ["heel", "weave", "bed"]:
		for i in points.size(): points[i].x = 1.0 - points[i].x

func advance(delta: float) -> void:
	if done: return
	elapsed += delta
	if key == "leave" and held: seconds += minf(delta, 0.20)

func label() -> String:
	return str(N.COMMANDS.get(key, TrainingSystem.LABELS.get(key, "")))

func prompt() -> String:
	if not hint.is_empty(): return hint
	if key == "leave" and held: return "Puść teraz!" if seconds >= 1.2 else "Jeszcze chwilę…"
	if key == "fetch": return "Przynieś %s. Wskaż przedmiot na planszy." % ITEMS[target]
	if key == "find" and progress == 1: return "Który ślad pasuje do próbki?"
	if key == "five" and elapsed >= 0.8: return "Teraz! Dotknij uniesionej łapki."
	if solo and SOLO.has(key): return SOLO[key]
	return str(TASKS.get(key, CASES.get(key, "")))

func spot(i: int) -> Vector2:
	return Vector2(0.18 + 0.32 * i, 0.78)

func press(p: Vector2) -> void:
	if done: return
	hint = ""
	pointer = p
	if key == "leave":
		held = p.distance_to(HOLD) <= 0.14
		seconds = 0
	elif not points.is_empty():
		held = p.distance_to(points[0]) <= 0.15
		progress = 1 if held else 0
	elif key == "five":
		held = elapsed >= 0.8 and p.distance_to(PAW) <= 0.14

func move(p: Vector2) -> void:
	if not held or done: return
	pointer = p
	if key == "leave" and p.distance_to(HOLD) > 0.2: held = false
	if progress < points.size() and p.distance_to(points[progress]) <= RADIUS:
		progress += 1

func spread(distance: float) -> void:
	if key == "drop" and held and distance >= 0.22: progress = points.size()

func release(p: Vector2, cancelled := false) -> bool:
	if done: return false
	if cancelled:
		held = false
		seconds = 0
		progress = 0
		return false
	move(p)
	if key == "five": done = held and p.distance_to(PAW) <= 0.14
	elif key == "leave": done = held and seconds >= 1.2
	elif not points.is_empty(): done = held and progress == points.size()
	elif key == "find" and progress == 0:
		if p.distance_to(SAMPLE) <= 0.14: progress = 1
		else: hint = "Najpierw dotknij próbki u góry."
		return false
	elif key in ["fetch", "find"]:
		done = p.distance_to(spot(target)) <= 0.135
		if not done:
			hint = "Poszukaj takiego samego śladu." if key == "find" else "Spróbuj wskazać %s." % ITEMS[target]
			return false
	held = false
	if not done:
		hint = "Zaczekaj na łapkę i dotknij koła." if key == "five" else ("Przytrzymaj koło aż do sygnału." if key == "leave" else "Zacznij od łapki i połącz kolejne punkty.")
		progress = 0
	return done

func choose(wanted: String) -> bool:
	if done: return false
	if wanted == "assist":
		assisted = true
		done = true
	elif wanted in options:
		done = wanted == key
		if not done: hint = "Spróbuj komendy „%s”." % label()
	return done

func continue_chain(rng: RandomNumberGenerator) -> bool:
	if not done or not chain or combined: return false
	combined = true
	_prepare(NEXT[command], rng)
	return true
