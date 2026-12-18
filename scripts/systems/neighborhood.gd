extends RefCounted

# Old sightings and friend milestones remain authoritative. New fields appear
# only after the first meeting, completed activity or lesson that needs them.
const Growth := preload("res://scripts/systems/social_growth.gd")
const DOGS := ["figa", "bruno", "luna", "mika"]
const NEW := ["figa", "bruno", "luna", "post", "gardener", "mika"]
const ALL := ["figa", "bruno", "luna", "post", "gardener", "cat", "bird", "butterfly", "mika"]
const NAMES := {"mika": "Mika", "figa": "Figa", "bruno": "Bruno", "luna": "Luna", "post": "Listonosz", "gardener": "Ogrodniczka", "cat": "Kot sąsiada", "bird": "Ptak przy płocie", "butterfly": "Motyl przy płocie"}
const BIO := {
	"mika": "Młoda corgi. Z początku trzyma się blisko płotu. Pokaż jej, jak się bawić.",
	"figa": "Border collie. Zaczyna od ukłonu i uwielbia biegać za piłką.",
	"bruno": "Beagle z dobrym nosem. Chętnie pokaże, gdzie szukać.",
	"luna": "Spokojna owczarka. Lubi wolniejsze tempo i odpoczynek w cieniu.",
	"post": "Przynosi paczkę. Najpierw spokojne powitanie, potem odbiór.",
	"gardener": "Przyniosła nasiona. Pomożemy znaleźć je i podlać sadzonkę.",
	"cat": "Woli spokojny dystans. Poczekaj, aż sam podejdzie.",
	"bird": "Podskakuje na płocie. Spróbujcie zapamiętać jego rytm.",
	"butterfly": "Przysiada na kwiatach. Pokaż, gdzie wyląduje."
}
const GAMES := {"relay": "Piłka na zmianę", "mirror": "Naśladuj mnie", "trail": "Tajemniczy trop", "race": "Psi wyścig", "seek": "Chowany z przyjaciółmi", "rope": "Lina w duecie"}
const LIKES := {
	"mika": ["mirror", "relay", "seek"],
	"figa": ["relay", "mirror", "race", "rope"], "bruno": ["trail", "seek", "relay", "rope"], "luna": ["mirror", "trail", "seek", "race"]
}
const COMMANDS := {"together": "Razem", "heel": "Do nogi", "leave": "Zostaw", "fetch": "Przynieś", "drop": "Puść", "find": "Szukaj", "bed": "Na miejsce", "five": "Piątka", "weave": "Slalom"}
const LEVELS := ["Nieznajomy", "Znajomy", "Kolega", "Przyjaciel", "Najlepszy przyjaciel"]
const STAGES := ["Nauka", "Samodzielność", "Skupienie", "Mistrzostwo"]
const MENTORS := {"together": "luna", "heel": "luna", "leave": "cat", "fetch": "post", "drop": "figa", "find": "bruno", "bed": "luna", "five": "post", "weave": "figa"}
const SCENARIOS := {"mika": "sit", "figa": "stay", "bruno": "find", "luna": "bed", "post": "sit", "gardener": "find", "cat": "leave", "bird": "stay", "butterfly": "come"}
const RITUALS := {"mika": "Ukłon i pierwsza łapka", "figa": "Dwa ukłony na powitanie", "bruno": "Wspólne węszenie", "luna": "Drzemka na trawie", "post": "Piątka na powitanie", "gardener": "Nasza sadzonka", "cat": "Odpoczynek obok kota", "bird": "Nasza melodia", "butterfly": "Taniec wśród kwiatów"}

static func games() -> Dictionary:
	return GAMES.merged(Growth.EXTRAS)

static func title(key: String) -> String:
	if key in Growth.Dev.GAMES: return Growth.Dev.GAMES[key]
	if key in Growth.GROUP: return Growth.GROUP[key]
	if key == "pack": return "Swobodnie w trójkę"
	if key == "outing": return "Historia z wyborem"
	if key == "plant": return "Wspólny ogródek"
	return GAMES.get(key, Growth.EXTRAS.get(key, {"roam": "Swobodna zabawa", "ritual": "Nasz rytuał", "story": "Przygoda", "lesson": "Akademia"}.get(key, "Spotkanie")))

static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	for k in data:
		if k not in ["friends", "academy", "records", "turn", "next", "last"]: return false
	if data.has("turn") and not data.turn is bool: return false
	if not PetState.valid_count(data.get("next", 0)) or data.get("next", 0) >= NEW.size(): return false
	if not data.get("last", "") is String or (data.has("last") and data.last not in ALL): return false
	for k in ["friends", "academy", "records"]:
		if not data.get(k, {}) is Dictionary: return false
	for guest in data.get("friends", {}):
		var f: Variant = data.friends[guest]
		if guest not in ALL or not f is Dictionary: return false
		for k in ["day", "days", "rounds"]:
			if not PetState.valid_number(f.get(k)) or f[k] != floor(f[k]) or f[k] < 0: return false
		if f.day > 10000000 or f.days > 5 or f.rounds > PetState.MAX_EVENT_COUNT or not f.get("last") is String: return false
		if f.last not in ["", "meet", "lesson", "ritual", "story", "roam","pack","outing","plant"] and f.last not in Growth.Dev.GAMES and f.last not in Growth.GROUP and not games().has(f.last): return false
	for key in data.get("academy", {}):
		var step: Variant = data.academy[key]
		if not COMMANDS.has(key) and key not in PetState.TRICK_KEYS: return false
		if not PetState.valid_count(step) or step > 4: return false
	for game in data.get("records", {}):
		var rec: Variant = data.records[game]
		if (not games().has(game) and game not in Growth.GROUP and game not in Growth.Dev.PLAY) or not rec is Dictionary: return false
		for k in ["best", "plays", "level"]:
			if not PetState.valid_count(rec.get(k)): return false
		if rec.has("rally") and (game!="balloon" or not PetState.valid_count(rec.rally)): return false
		if rec.best > 5 or rec.level > 3 or rec.level < 1: return false
	return true

# JSON deserializes numbers as floats. Match PetState's other counters.
static func restore_counts(d: Dictionary) -> void:
	if d.has("next"): d.next = int(d.next)
	for f in d.get("friends", {}).values():
		for k in ["day", "days", "rounds"]: f[k] = int(f[k])
	for key in d.get("academy", {}): d.academy[key] = int(d.academy[key])
	for rec in d.get("records", {}).values():
		for k in ["best", "plays", "level"]: rec[k] = int(rec[k])
		if rec.has("rally"): rec.rally = int(rec.rally)

static func data(pet: PetState) -> Dictionary:
	return pet.social.get("neighborhood", {})

static func friend(pet: PetState, guest: String) -> Dictionary:
	return data(pet).get("friends", {}).get(guest, {})

static func level(pet: PetState, guest: String) -> int:
	var f := friend(pet, guest)
	var days := maxi(VisitorMemory.level(pet, guest), int(f.get("days", 0)))
	if days >= 5 and int(f.get("rounds", 0)) > 0: return 4
	if pet.milestones.has("visitor_%s_friend" % guest): return 3
	return mini(3, days)

static func favorite(pet: PetState) -> String:
	var best := 0
	var result := ""
	for guest in DOGS:
		var count := int(friend(pet, guest).get("rounds", 0))
		var score := Growth.rank(pet, guest, level(pet, guest), count)
		if score > best:
			best = score
			result = guest
	return result

static func describe(pet: PetState, guest: String) -> String:
	var value := level(pet, guest)
	var text: String = LEVELS[value]
	if guest in YardVisitors.KINDS and value < 3: text = VisitorMemory.describe(pet, guest)
	var last: String = friend(pet, guest).get("last", "")
	if games().has(last): text += " · " + title(last)
	if guest == favorite(pet): text += " · ulubiony kompan"
	return text

static func stage(pet: PetState, command: String) -> int:
	var prior := 2 if command in PetState.TRICK_KEYS and pet.skills[command].mastery >= 100 else 0
	return maxi(prior, int(data(pet).get("academy", {}).get(command, 0)))

static func record(pet: PetState, game: String) -> Dictionary:
	return data(pet).get("records", {}).get(game, {"best": 0, "plays": 0, "level": 1})

static func next_guest(pet: PetState, regular: String) -> String:
	var d := data(pet)
	if not d.get("turn", false):
		# Older saves with all three original friends can meet a dog right away.
		if not d.has("turn") and level(pet, "bird") >= 3 and level(pet, "cat") >= 3 and level(pet, "butterfly") >= 3: return NEW[0]
		return regular
	var idx := int(d.get("next", 0))
	# Rotate through all six, including a return visit from a favorite.
	var preferred := favorite(pet)
	if preferred in DOGS and level(pet, preferred) >= 3:
		if idx == 0: return preferred
		if NEW[idx] == preferred: return NEW[0]
	return NEW[idx]

static func seen(pet: PetState, guest: String) -> void:
	# Keep the original three-way visitor_next in its v19 range.
	var d := data(pet)
	if guest in NEW:
		d.turn = false
		d.next = (int(d.get("next", 0)) + 1) % NEW.size()
		d.last = guest
	elif guest == "cat" or d.has("turn"):
		d.turn = true
	else: return
	pet.social.neighborhood = d

# Caller owns the transaction. Preserve old milestones even if the Album is full.
static func meet(pet: PetState, guest: String, local_time: float, activity: String) -> void:
	var day := maxi(0, PersonalitySystem.day_of(local_time))
	var d := data(pet)
	var f := friend(pet, guest)
	var latest := int(f.get("day", -1))
	for prior in VisitorMemory.days(pet, guest): latest = maxi(latest, prior)
	var days := maxi(level(pet, guest), int(f.get("days", 0)))
	if day > latest: days = mini(5, days + 1)
	var rounds := int(f.get("rounds", 0))
	if activity != "meet": rounds = mini(PetState.MAX_EVENT_COUNT, rounds + 1)
	if not d.has("friends"): d.friends = {}
	d.friends[guest] = {"day": maxi(latest, day), "days": days, "rounds": rounds, "last": activity if activity != "meet" else f.get("last", "")}
	pet.social.neighborhood = d
	var liked: bool = activity in LIKES.get(guest, []) or activity == {"figa": "baton", "bruno": "dig", "luna": "dance", "mika": "coach"}.get(guest, "-")
	Growth.bond(pet, guest, day, activity, liked, activity != "meet")
	Growth.Dev.meeting(pet, guest, day, activity)
	pet.remember("visitor_%s_met" % guest, NAMES[guest], "Pierwsze spotkanie na podwórku.")
	if guest in YardVisitors.KINDS and day > latest and days <= 3:
		pet.remember("visitor_%s_calm_%d" % [guest, day], NAMES[guest] + " · spokojne spotkanie", "Spędziliśmy spokojną chwilę przy płocie.")
	if days >= 3: pet.remember("visitor_%s_friend" % guest, "Nowa przyjaźń · " + NAMES[guest], "Trzy spokojne dni razem.")
	if days >= 5 and rounds > 0: pet.remember("neighbor_best_" + guest, NAMES[guest] + " · najlepsi przyjaciele", RITUALS[guest])

static func learn(pet: PetState, key: String, alone: bool, combined: bool) -> int:
	var d := data(pet)
	if not d.has("academy"): d.academy = {}
	var current := stage(pet, key)
	var cap := 4 if alone and combined else (3 if alone else 1)
	if current < cap:
		current += 1
		d.academy[key] = current
		pet.social.neighborhood = d
		if current == 4:
			pet.remember("academy_" + key, "Mistrzostwo · " + str(COMMANDS.get(key, TrainingSystem.LABELS.get(key, ""))), "Umiemy połączyć ruchy w prawdziwej sytuacji.")
	return current
