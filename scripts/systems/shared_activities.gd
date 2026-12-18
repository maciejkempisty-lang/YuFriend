class_name SharedActivities
extends RefCounted

const Style := preload("res://scripts/systems/character_style.gd")
const KEYS := ["ball", "tug", "cups", "tag", "cups2", "frisbee", "freestyle", "bubbles", "cuddle", "training", "yard_course", "timed_course", "waterjet", "sneak", "balloon", "detect", "fort", "coach"]
const OPTIONAL := ["leaves", "socks"]
const FAVORITES := KEYS + OPTIONAL
const LABELS := {"ball": "piłka", "tug": "przeciąganie liny", "cups": "szukanie smakołyka", "tag": "berek", "cups2": "kubki", "frisbee": "frisbee", "freestyle": "taniec", "bubbles": "bańki", "cuddle": "przytulanie", "training": "trening", "yard_course": "tor przeszkód", "timed_course": "tor na czas", "waterjet": "wodne szaleństwo", "sneak": "skradanie", "balloon": "balonowa drużyna", "detect": "detektywi zapachów", "fort": "budowanie bazy", "coach": "trening Miki", "leaves": "skoki w liście", "socks": "skarpetki do pary"}
const GAMES := ["ball", "tug", "cups", "tag", "cups2", "frisbee", "freestyle", "bubbles", "timed_course"] + OPTIONAL
const QUIET_SECONDS := 180.0
const LEARN_INTERVAL := 30.0
const RETURN_AFTER := 600.0
const PLACE_NAMES := {"bush_0": "lewy krzak", "bush_1": "środkowy krzak", "bush_2": "prawy krzak", "shade": "legowisko w cieniu"}
const PLACE_WINDOW := 8
const VISIT_GAP := 300.0

static func initial() -> Dictionary:
	return {"counts": {}, "recent": [], "quiet_until": 0.0, "last_counted_at": 0.0}

static func valid(value: Variant) -> bool:
	if not value is Dictionary or not value.get("counts") is Dictionary or not value.get("recent") is Array: return false
	if value.counts.size() > KEYS.size() or value.recent.size() > 6: return false
	for key in value.counts:
		if key not in KEYS or not PetState.valid_count(value.counts[key]): return false
	for key in value.recent:
		if key not in KEYS: return false
	for key in OPTIONAL:
		if not value.has(key): continue
		var entry: Variant = value[key]
		if not entry is Dictionary or not PetState.valid_count(entry.get("count")): return false
		if not PetState.valid_number(entry.get("at")) or entry.at < 0: return false
	if value.has("last_cuddle_at") and (not PetState.valid_number(value.last_cuddle_at) or value.last_cuddle_at < 0): return false
	var counted: Variant = value.get("counted_at", {})
	if not counted is Dictionary or counted.size() > KEYS.size(): return false
	for key in counted:
		if key not in KEYS or not PetState.valid_number(counted[key]) or counted[key] < 0: return false
	for key in ["quiet_until", "last_counted_at"]:
		if not PetState.valid_number(value.get(key)) or value[key] < 0: return false
	var places: Variant = value.get("places", [])
	if not places is Array or places.size() > PLACE_WINDOW: return false
	var previous := INF
	for visit in places:
		if not visit is Dictionary or not PetState.valid_number(visit.get("at")) or visit.at <= 0 or visit.at >= previous: return false
		if not visit.get("spots") is Array or visit.spots.is_empty() or visit.spots.size() > PLACE_NAMES.size(): return false
		for place in visit.spots:
			if not place is String or not PLACE_NAMES.has(place) or visit.spots.count(place) != 1: return false
		previous = visit.at
	return true

# Treat a quick relaunch and a short pause as the same visit.
static func visit_start(pet: PetState, now: float, away: float) -> float:
	var places: Array = pet.social.get("activities", {}).get("places", [])
	if not places.is_empty() and away <= VISIT_GAP: return places[0].at
	return floorf(now)

static func record_place(pet: PetState, place: String, visit_at: float) -> bool:
	if not PLACE_NAMES.has(place) or not is_finite(visit_at) or visit_at <= 0: return false
	var memory: Dictionary = pet.social.get("activities", initial()).duplicate(true)
	var places: Array = memory.get("places", [])
	if not places.is_empty() and visit_at < places[0].at: return false
	if places.is_empty() or visit_at > places[0].at:
		places.push_front({"at": visit_at, "spots": []})
		if places.size() > PLACE_WINDOW: places.resize(PLACE_WINDOW)
	if place in places[0].spots: return false
	places[0].spots.push_front(place)
	memory.places = places
	pet.social.activities = memory
	var favorite_spot := favorite_place(pet)
	if not favorite_spot.is_empty():
		pet.remember("favorite_place", "Nasze ulubione miejsce", "Dobrze znam ten zakątek. To %s. Wrócimy tu razem?" % PLACE_NAMES[favorite_spot])
	return true

static func favorite_place(pet: PetState, before: float = INF) -> String:
	# Newest choice breaks a tie. Never suggest the spot the player just chose.
	var counts := {}
	for visit in pet.social.get("activities", {}).get("places", []):
		if visit.at >= before: continue
		for place in visit.spots: counts[place] = int(counts.get(place, 0)) + 1
	var best := ""
	var most := 2
	for place in counts:
		if counts[place] > most:
			best = place
			most = counts[place]
	return best

static func record(pet: PetState, kind: String, now: float = -1, observe_style := true) -> void:
	if kind not in FAVORITES: return
	if now < 0: now = Time.get_unix_time_from_system()
	if not is_finite(now): return
	var memory: Dictionary = pet.social.get("activities", initial()).duplicate(true)
	# Builds through 98 reject unfamiliar keys in counts, recent and counted_at.
	# Keep these optional counters outside all three so the v19 save can go back.
	if kind in OPTIONAL:
		var previous: Dictionary = memory.get(kind, {"count":0, "at":-LEARN_INTERVAL})
		if now - float(previous.at) >= LEARN_INTERVAL:
			if observe_style: Style.note(pet, Style.TO_STYLE[kind], "", PersonalitySystem.day_of(now))
			memory[kind] = {"count":mini(PetState.MAX_EVENT_COUNT, int(previous.count) + 1), "at":now}
		memory.quiet_until = maxf(memory.quiet_until, now + QUIET_SECONDS)
		pet.social.activities = memory
		return
	# An old save has only the last completion. Seed that key lazily.
	# Rewards are rate-limited separately by the game that settled the round.
	var counted: Dictionary = memory.get("counted_at", {})
	if counted.is_empty() and not memory.recent.is_empty():
		counted[memory.recent[0]] = memory.last_counted_at
	if now - float(counted.get(kind, -LEARN_INTERVAL)) >= LEARN_INTERVAL:
		if observe_style: Style.note(pet, Style.TO_STYLE[kind], "", PersonalitySystem.day_of(now))
		counted[kind] = now
		memory.counted_at = counted
		memory.counts[kind] = mini(PetState.MAX_EVENT_COUNT, int(memory.counts.get(kind, 0)) + 1)
		memory.last_counted_at = maxf(memory.last_counted_at, now)
		memory.recent.push_front(kind)
		if memory.recent.size() > 6: memory.recent.resize(6)
	memory.quiet_until = maxf(memory.quiet_until, now + QUIET_SECONDS)
	pet.social.activities = memory

# A break after company need not award points or teach a new favorite.
static func rest_after(pet: PetState, now: float = -1) -> void:
	if now < 0: now = Time.get_unix_time_from_system()
	var memory: Dictionary = pet.social.get("activities", initial()).duplicate(true)
	memory.quiet_until = maxf(memory.quiet_until, now + QUIET_SECONDS)
	pet.social.activities = memory

static func quiet(pet: PetState, now: float = -1) -> bool:
	if now < 0: now = Time.get_unix_time_from_system()
	return now < float(pet.social.get("activities", {}).get("quiet_until", 0))

static func count(pet: PetState, kind: String) -> int:
	var memory: Dictionary = pet.social.get("activities", {})
	if kind in OPTIONAL: return int(memory.get(kind, {}).get("count", 0))
	return int(memory.get("counts", {}).get(kind, 0))

static func favorite(pet: PetState, choices: Array = FAVORITES) -> String:
	var best := ""
	var most := 2 # Learn from repeated completed activity, never one accidental tap.
	for key in choices:
		var n := count(pet, key)
		if n > most:
			best = key
			most = n
	return best

# An invitation and a completed activity can refer to the same game.
# Use the newer event once, and always leave a quiet alternative.
static func diversify(pet: PetState, weights: Dictionary, now: float = -1) -> void:
	if now < 0: now = Time.get_unix_time_from_system()
	var memory: Dictionary = pet.social.get("activities", initial())
	var favorite_kind := favorite(pet)
	if float(weights.get(favorite_kind, 0)) > 0: weights[favorite_kind] += 1.5
	var previous := {}
	if not memory.recent.is_empty(): previous[memory.recent[0]] = memory.last_counted_at
	if not pet.social.recent.is_empty():
		var last: Dictionary = pet.social.recent[0]
		previous[last.kind] = maxf(float(previous.get(last.kind, 0)), last.at)
	for recent in previous:
		if float(weights.get(recent, 0)) <= 0: continue
		var age := now - float(previous[recent])
		if age < 0 or age >= RETURN_AFTER: continue
		for other in weights:
			if other != recent and float(weights[other]) > 0:
				weights[recent] *= smoothstep(QUIET_SECONDS, RETURN_AFTER, age)
				break

static func favorite_toy(pet: PetState) -> String:
	var memory: Dictionary = pet.social.get("activities", initial())
	var ball := int(memory.counts.get("ball", 0))
	var tug := int(memory.counts.get("tug", 0))
	if tug == ball:
		for key in memory.recent:
			if key in ["tug", "ball"]: return key
	return "tug" if tug > ball else "ball"

static func after_comfort(pet: PetState, local_time: float) -> String:
	if DailyRhythm.quiet(pet, local_time) or pet.needs.energy < 45 or pet.fatigue >= 65 or pet.life.mood == "sleepy":
		return "rest"
	if pet.needs.contact < CompanionVoice.NEED_LIMIT or pet.life.mood == "cuddly": return "cuddle"
	if pet.life.mood != "playful" and (favorite(pet) == "cuddle" or pet.habits.has("cuddler")):
		return "cuddle"
	return favorite_toy(pet)
