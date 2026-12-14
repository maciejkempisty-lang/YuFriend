class_name SharedActivities
extends RefCounted

const KEYS := ["ball", "tug", "cups", "tag", "cups2", "frisbee", "freestyle", "bubbles", "cuddle", "training", "yard_course", "timed_course"]
const LABELS := {"ball": "piłka", "tug": "przeciąganie liny", "cups": "szukanie smakołyka", "tag": "berek", "cups2": "kubki", "frisbee": "frisbee", "freestyle": "taniec", "bubbles": "bańki", "cuddle": "przytulanie", "training": "trening", "yard_course": "tor przeszkód", "timed_course": "tor na czas"}
const QUIET_SECONDS := 180.0

static func initial() -> Dictionary:
	return {"counts": {}, "recent": [], "quiet_until": 0.0, "last_counted_at": 0.0}

static func valid(value: Variant) -> bool:
	if not value is Dictionary or not value.get("counts") is Dictionary or not value.get("recent") is Array: return false
	if value.counts.size() > KEYS.size() or value.recent.size() > 6: return false
	for key in value.counts:
		if key not in KEYS or not PetState.valid_count(value.counts[key]): return false
	for key in value.recent:
		if key not in KEYS: return false
	if value.has("last_cuddle_at") and (not PetState.valid_number(value.last_cuddle_at) or value.last_cuddle_at < 0): return false
	for key in ["quiet_until", "last_counted_at"]:
		if not PetState.valid_number(value.get(key)) or value[key] < 0: return false
	return true

static func record(pet: PetState, kind: String, now: float = -1) -> void:
	if kind not in KEYS: return
	if now < 0: now = Time.get_unix_time_from_system()
	if not is_finite(now): return
	var memory: Dictionary = pet.social.get("activities", initial()).duplicate(true)
	# Completion belongs to the same transaction as the pet's rewards.
	if now - float(memory.last_counted_at) >= 30:
		memory.counts[kind] = mini(PetState.MAX_EVENT_COUNT, int(memory.counts.get(kind, 0)) + 1)
		memory.last_counted_at = now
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

static func favorite(pet: PetState) -> String:
	var counts: Dictionary = pet.social.get("activities", {}).get("counts", {})
	var best := ""
	var most := 2 # Learn from repeated completed activity, never one accidental tap.
	for key in KEYS:
		if int(counts.get(key, 0)) > most:
			best = key
			most = int(counts[key])
	return best

static func diversify(pet: PetState, weights: Dictionary) -> void:
	var memory: Dictionary = pet.social.get("activities", initial())
	var favorite_kind := favorite(pet)
	if weights.has(favorite_kind) and float(weights[favorite_kind]) > 0: weights[favorite_kind] += 1.5
	var previous: Array = []
	if not memory.recent.is_empty(): previous.append(str(memory.recent[0]))
	if not pet.social.recent.is_empty(): previous.append(str(pet.social.recent[0].kind))
	for recent in previous:
		if weights.has(recent):
			var alternatives := 0
			for key in weights:
				if key != recent and float(weights[key]) > 0: alternatives += 1
			if alternatives > 0: weights[recent] = 0.0
