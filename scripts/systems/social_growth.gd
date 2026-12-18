extends RefCounted

# A separate, lazy extension of social. Existing traits, habits and the seed stay intact.
const Style := preload("res://scripts/systems/character_style.gd")
const Friends := preload("res://scripts/systems/friend_memories.gd")
const Dev := preload("res://scripts/systems/development.gd")
const GROUP := {
	"triangle":"Piłka w trójkącie", "scouts":"Wielkie podchody", "course":"Drużynowe agility",
	"blanket":"Przeprowadzka zabawek", "band":"Psia orkiestra", "picnic":"Wielki piknik"
}
const LABELS := {
	"brave": "Odwaga", "independent": "Samodzielność", "empathy": "Empatia",
	"playful": "Psotliwość", "persistent": "Wytrwałość", "confident": "Pewność siebie"
}
const STORIES := {
	"figa": "Zaginiona piłka Figi", "bruno": "Wielkie odkrycie Bruna",
	"luna": "Luna uczy cierpliwości", "cat": "Nieufny kot", "post": "Tajemnicza paczka"
}
const EXTRAS := {
	"baton": "Sztafeta agility", "dig": "Poszukiwacze skarbów", "disc": "Frisbee w parze",
	"chase": "Wielka gonitwa", "dance": "Psi taniec", "mail": "Pomocnicy listonosza"
}
const QUIRKS := {
	"hide": "Chowa piłkę przy koszu", "gift": "Przynosi zabawkę w prezencie",
	"stretch": "Przeciąga się po pobudce", "lookout": "Wypatruje przyjaciół",
	"bedside": "Zabiera zabawkę do snu", "copy": "Naśladuje przyjaciela",
	"trick": "Popisuje się sztuczką", "roll": "Tarza się na dywanie",
	"trail": "Tropi zapachy po pokoju", "tap": "Zaprasza łapką",
	"peek": "Zagląda do miski z dwóch stron", "rest": "Prosi o spokojną chwilę"
}
const DOGS := ["figa", "bruno", "luna", "mika"]
const GUESTS := ["figa", "bruno", "luna", "mika", "cat", "bird", "butterfly", "post", "gardener"]
const FIELDS := ["trust", "affinity", "team"]
const MOMENTS := ["outing", "plant", "pack", "meet", "lesson", "ritual", "story", "roam", "relay", "mirror", "trail", "seek", "race", "rope"]
const STYLE := {"mika": "give_paw", "figa": "play_bow", "bruno": "sniff", "luna": "lie_down"}
const LIMIT := 8

static func data(p: PetState) -> Dictionary:
	return p.social.get("growth", {})

static func relation(p: PetState, guest: String) -> Dictionary:
	return data(p).get("bonds", {}).get(guest, {})

static func chapter(p: PetState, guest: String) -> int:
	return int(relation(p, guest).get("chapter", 0))

static func known(p: PetState, key: String) -> bool:
	return data(p).get("habits", []).has(key)

static func valid(d: Variant) -> bool:
	if not d is Dictionary: return false
	for k in d:
		if k not in ["day", "traits", "gains", "habits", "bonds", "album"]: return false
	if not PetState.valid_count(d.get("day", 0)): return false
	for field in ["traits", "gains", "bonds"]:
		if not d.get(field, {}) is Dictionary: return false
	for field in ["traits", "gains"]:
		for key in d.get(field, {}):
			var n: Variant = d[field][key]
			if key not in LABELS or not PetState.valid_count(n) or n > (95 if field == "traits" else 3): return false
	if not d.get("habits", []) is Array or d.get("habits", []).size() > QUIRKS.size(): return false
	var seen := {}
	for k in d.get("habits", []):
		if k not in QUIRKS or seen.has(k): return false
		seen[k] = true
	for guest in d.get("bonds", {}):
		var b: Variant = d.bonds[guest]
		if guest not in GUESTS or not b is Dictionary: return false
		for k in b:
			if k == "last":
				if b[k] not in MOMENTS and b[k] not in EXTRAS and b[k] not in GROUP and b[k] not in Dev.GAMES: return false
			elif k == "flower":
				if guest != "gardener" or not PetState.valid_count(b[k]) or b[k] > 2: return false
			else:
				if not PetState.valid_count(b[k]): return false
				if k in FIELDS:
					if b[k] > 100: return false
				elif k == "chapter":
					if guest not in STORIES or b[k] > 3: return false
				elif k == "today":
					if b[k] > 3: return false
				elif k != "day": return false
	if not d.get("album", []) is Array or d.get("album", []).size() > LIMIT: return false
	for m in d.get("album", []):
		if not m is Dictionary or m.size() != 4 or m.get("guest") not in GUESTS: return false
		if m.get("activity") not in MOMENTS and m.get("activity") not in EXTRAS and m.get("activity") not in GROUP and m.get("activity") not in Dev.GAMES: return false
		if not PetState.valid_count(m.get("day")) or m.get("event") not in ["turn", "help", "retry", "rest", "first", "together", "chapter", "end"]: return false
	return true

static func restore(d: Dictionary) -> void:
	if d.has("day"): d.day = int(d.day)
	for field in ["traits", "gains"]:
		for k in d.get(field, {}): d[field][k] = int(d[field][k])
	for b in d.get("bonds", {}).values():
		for k in b:
			if k != "last": b[k] = int(b[k])
	for m in d.get("album", []): m.day = int(m.day)

static func values(p: PetState) -> Dictionary:
	var t := p.traits
	var v := {"brave": 24 + roundi(32 * (1.0 - t.sensitivity)),
		"independent": 17 + roundi(37 * t.curiosity), "empathy": 16 + roundi(46 * t.sociability),
		"playful": 14 + roundi(42 * t.curiosity), "persistent": 17 + roundi(42 * t.patience),
		"confident": 18 + roundi(35 * (t.sociability + t.patience) / 2.0)}
	v.merge(data(p).get("traits", {}), true)
	return v

static func notice(p: PetState, id: String) -> void:
	if id not in QUIRKS or known(p, id): return
	var d := data(p)
	if not d.has("habits"): d.habits = []
	d.habits.append(id)
	p.social.growth = d

# A repeat on the same day has little weight. No decay on inactive days.
static func grow(p: PetState, day: int, traits: Array) -> void:
	var d := data(p)
	if day < int(d.get("day", 0)) or day > PetState.MAX_EVENT_COUNT: return
	if day > int(d.get("day", -1)) or not d.has("gains"):
		d.day = day
		d.gains = {}
	if not d.has("traits"): d.traits = values(p)
	for key in traits:
		if key not in LABELS: continue
		var amount := mini(2, 3 - int(d.gains.get(key, 0)))
		d.gains[key] = int(d.gains.get(key, 0)) + amount
		d.traits[key] = mini(95, int(d.traits.get(key, values(p)[key])) + amount)
	p.social.growth = d

static func rank(p: PetState, guest: String, level: int, rounds: int) -> int:
	var b := relation(p, guest)
	if rounds == 0 and b.is_empty(): return 0
	return level * 100 + mini(4, rounds) + int(b.get("trust", 0)) / 5 + int(b.get("affinity", 0)) / 3 + int(b.get("team", 0)) / 4

static func summary(p: PetState, guest: String, level: int) -> String:
	var b := relation(p, guest)
	var a: Array[String] = []
	for i in FIELDS.size():
		var n := int(b.get(FIELDS[i], 0)) + (level * 12 if i == 0 else 0)
		var word: String = ["początki", "rośnie", "wysoki poziom"][2 if n >= 45 else (1 if n > 0 else 0)]
		a.append(["Zaufanie", "Sympatia", "Zgranie"][i] + " · " + word)
	return "\n".join(a)

static func bond(p: PetState, who: String, day: int, activity: String, liked: bool, team: bool) -> void:
	if day > PetState.MAX_EVENT_COUNT or day < 0: return
	var d := data(p)
	var b := relation(p, who)
	if not d.has("bonds"): d.bonds = {}
	if day > int(b.get("day", -1)):
		b.day = day
		b.today = 0
	if day == int(b.day):
		var strength: int = [5, 2, 1, 0][int(b.get("today", 0))]
		b.today = mini(3, int(b.get("today", 0)) + 1)
		b.trust = mini(100, int(b.get("trust", 0)) + strength)
		b.affinity = mini(100, int(b.get("affinity", 0)) + strength * (2 if liked else 1))
		if team: b.team = mini(100, int(b.get("team", 0)) + strength)
	if activity != "meet" or not b.has("last"): b.last = activity
	d.bonds[who] = b
	p.social.growth = d

static func record(p: PetState, who: String, local: float, activity: String, event: String, led: bool, flower: int, decision := "") -> void:
	var day := maxi(0, PersonalitySystem.day_of(local))
	var d := data(p)
	if not d.has("bonds") or not d.bonds.has(who) or day > PetState.MAX_EVENT_COUNT: return
	var b: Dictionary = d.bonds[who]
	if who == "gardener" and activity == "meet": b.flower = flower
	if activity == "story":
		b.chapter = mini(3, chapter(p, who) + 1)
		event = "end" if b.chapter == 3 else "chapter"
		if b.chapter == 3:
			p.remember("story_" + who, STORIES[who], "Wspólnie dotarliśmy do końca historii.")
	if not d.has("album"): d.album = []
	var m := {"guest": who, "activity": activity, "event": event, "day": day}
	if d.album.is_empty() or d.album.front() != m:
		d.album.push_front(m)
		if d.album.size() > LIMIT: d.album.pop_back()
	p.social.growth = d
	var traits := []
	if event in ["first", "chapter", "end"] or activity in ["chase", "race", "disc"]: traits.append("brave")
	if led or activity in ["trail", "dig", "roam", "mail"]: traits.append("independent")
	if event in ["rest", "help", "turn"] or activity in ["meet", "ritual"]: traits.append("empathy")
	if activity in ["mirror", "seek", "rope", "dance", "roam", "relay"]: traits.append("playful")
	if event == "retry" or activity in ["baton", "lesson", "rope"]: traits.append("persistent")
	if led or activity in ["baton", "dance", "disc", "story"]: traits.append("confident")
	grow(p, day, traits)
	Friends.keep(p, who, event)
	if decision.is_empty() and activity not in GROUP and activity not in Dev.GAMES and activity not in ["pack","outing"]:
		var preference := ""
		if event in ["help","turn"]: preference = "care"
		elif event == "rest": preference = "close"
		elif led: preference = "lead"
		elif activity in ["dig","trail","mail","plant"]: preference = "explore"
		elif activity in ["seek","chase","rope","roam"]: preference = "joke"
		elif activity in ["baton","lesson","race","disc"]: preference = "sport"
		elif activity in ["dance","mirror","relay"]: preference = "lead"
		Style.note(p,preference,who,day)

static func profile(p: PetState) -> String:
	var v := values(p)
	var intro := "%s %s i %s." % [p.pet_name, "chętnie nawiązuje kontakt" if p.traits.sociability > 0.6 else "lubi spokojne powitania", "wszędzie zagląda" if p.traits.curiosity > 0.6 else "uważnie obserwuje otoczenie"]
	var lines: Array[String] = ["Jaka jest " + p.pet_name + "?", intro]
	lines.append_array(Style.profile(p))
	var favorite_place := SharedActivities.favorite_place(p)
	if not favorite_place.is_empty(): lines.append("Chętnie wraca w to samo miejsce · " + SharedActivities.PLACE_NAMES[favorite_place])
	for who in DOGS:
		var gesture := Friends.gesture(p,who)
		if gesture == "help": lines.append("Pomogła wrócić do zabawy. Pamięta o tym " + str({"figa":"Figa","bruno":"Bruno","luna":"Luna"}[who]) + ".")
		elif who == "figa" and gesture == "turn": lines.append("Podczas zabawy piłką dała Fidze pierwszeństwo.")
		elif who == "luna" and gesture == "rest": lines.append("Z Luną odpoczywała w trawie.")
	var moments: Array = data(p).get("album", [])
	if not moments.is_empty():
		var last: Dictionary = moments[0]
		var observation: String = {"turn":"Ostatnio spokojnie zaczekała na swoją kolej.", "help":"Pomogła przyjacielowi wrócić do zabawy.", "rest":"Po spotkaniu chętnie odpoczywa obok przyjaciela.", "retry":"Po pomyłce wróciła do zadania."}.get(last.event,"")
		if not observation.is_empty(): lines.append(observation)
	for k in LABELS:
		var strength: String = "wyraźna" if v[k] >= 60 else ("rośnie" if v[k] >= 42 else "w zalążku")
		lines.append("%s · %s" % [LABELS[k], strength])
	var learned: Array = data(p).get("habits", [])
	if not learned.is_empty():
		lines.append("\nWłasne zwyczaje")
		for id in learned: lines.append("• " + QUIRKS[id])
	lines.append(Dev.journal(p))
	return "\n".join(lines)

static func memory(m: Dictionary, name: String, title: String) -> String:
	var text: String = {"turn": "Udało się poczekać na swoją kolej.", "help": "Jedno z nas potrzebowało pomocy. Daliśmy radę razem!",
		"retry": "Po pomyłce spróbowaliśmy jeszcze raz.", "rest": "Odpoczęliśmy razem na trawie.",
		"first": "To była nasza pierwsza wspólna chwila.", "chapter": "Kolejny rozdział za nami.",
		"end": "Wspólnie ukończyliśmy tę przygodę.", "together": "Wspólnie spędziliśmy chwilę na podwórku."}[m.event]
	return "%s · %s\n%s" % [name, title, text]

# Return a real action the dog can perform, with a bias towards successful past choices.
static func preference(p: PetState, who: String) -> String:
	var last: String = relation(p, who).get("last", "")
	if p.fatigue >= 50 or p.needs.energy < 40 or p.life.mood == "sleepy": return "roam"
	var rounds := int(p.social.get("neighborhood",{}).get("friends",{}).get(who,{}).get("rounds",0))
	var offer := Friends.offer(p,who)
	if not offer.is_empty() and offer != last: return offer
	return Style.choose_game(p, who, last, rounds)

static func habit_choice(p: PetState, best: String, roll: int, last: String, waking: bool) -> String:
	if waking: return "stretch"
	if p.needs.energy < 40 or p.fatigue >= 55 or p.life.mood == "sleepy": return "rest"
	var v := values(p)
	var options := ["peek", "trail", "gift", "roll", "tap", "hide", "bedside", "lookout"]
	if Dev.has(p,"nose"): options.append("trail")
	if Dev.has(p,"kind"): options.append("gift")
	if Dev.has(p,"leader"): options.append("tap")
	if Dev.recent(p,"mischief"): options.append("hide")
	if v.independent >= 45: options.append("trail")
	if v.playful >= 43: options.append_array(["roll", "hide"])
	if v.empathy >= 50: options.append("gift")
	if p.skills.sit.mastery >= 75 or p.skills.spin.mastery >= 75: options.append("trick")
	if not best.is_empty(): options.append_array(["lookout", "copy"])
	for key in Style.favorites(p):
		var habit: String = Style.STYLES[key][2]
		if habit == "trick" and Style.best_trick(p).is_empty(): habit = "gift"
		for i in 4: options.append(habit)
	if not last.is_empty():
		while options.has(last): options.erase(last)
	return options[posmod(roll, options.size())]

static func home_sequence(p: PetState, id: String, best: String, ball: Vector2) -> Array:
	var toys: Vector2 = RoomLayout.STATIONS.toys.stand
	var bed: Vector2 = RoomLayout.STATIONS.bed.stand
	var food: Vector2 = RoomLayout.STATIONS.food.stand
	var start := RoomLayout.START
	var chosen: Array = []
	match id:
		"gift": chosen = [toys, "@tug", start, "tail_wag_stand", "@", "play_bow"]
		"hide": chosen = [ball, "@ball", toys + Vector2(-40, 4), "@", "sniff", "head_tilt_stand"]
		"bedside": chosen = [ball, "@ball", bed + Vector2(-22, 6), "@", "lie_down", "idle_lie"]
		"stretch": chosen = ["stretch", "shake", "tail_wag_stand"]
		"lookout": chosen = [RoomLayout.STATIONS.window.stand, "head_tilt_stand", RoomLayout.STATIONS.door.stand, "tail_wag_stand"]
		"copy": chosen = [start, "head_tilt_stand", STYLE.get(best, "play_bow"), "tail_wag_stand"]
		"trick": chosen = [start, Style.SHOW.get(Style.best_trick(p),"sit_down"), "tail_wag_stand"]
		"roll": chosen = [Vector2(640, 320), "roll", "shake"]
		"trail": chosen = [toys, "sniff", start, "sniff", "play_bow"]
		"tap": chosen = [start, "give_paw", "tail_wag_sit"]
		"peek": chosen = [food + Vector2(-32, 0), "sniff", food + Vector2(30, 0), "head_tilt_stand"]
		"rest": chosen = [start, "lie_down", "idle_lie"]
	if id == "gift" and SharedActivities.favorite_toy(p) == "ball" and Style.dominant(p) in ["lead","joke","sport"]:
		chosen = [ball, "@ball", start, "head_tilt_stand", "@", "play_bow"]
	var out := []
	for step in chosen:
		if step is Vector2: out.append({"point": RoomLayout.clamp_walk(step)})
		elif step.begins_with("@"): out.append({"carry": step.trim_prefix("@")})
		else:
			var clip: String = PetAnimator.AFFECTION_POSES.get(step, step)
			out.append({"clip": clip, "seconds": 4.0 if clip == "idle_lie" else 1.65})
	return out
