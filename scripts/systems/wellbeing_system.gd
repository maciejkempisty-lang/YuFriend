class_name WellbeingSystem
extends RefCounted

# Persistent emotions. Sleep pauses longing; opening the app does not reset it.
const WEIGHTS := {"contact": 0.30, "play": 0.25, "fullness": 0.20, "energy": 0.15, "hygiene": 0.10}
const JOY_LIMIT := 20.0
const JOY_HALF_LIFE := 1200.0
# Half, one and two of Gloria's hour-long wake windows without shared time.
const CONTENT_AFTER := 1800.0
const LONGING_AFTER := 3600.0
const SAD_AFTER := 7200.0
const LONGING_LIMIT := 18000.0
# Two missed wake windows invite contact. Three call for a shared moment.
# Physical care has a separate clock: play alone doesn't fill the bowl.
const SAD_CARE_AFTER := 10800.0
const WEAK_AFTER := 21600.0
const SICK_AFTER := 43200.0
const WEAK_NEED := 35.0
const SICK_FOOD := 25.0
const SICK_HYGIENE := 30.0
const SETTLING_SECONDS := 60.0
const REWARD_INTERVAL := 30.0
const WELCOME_LEVEL := 80.0
const LABELS := ["Smutna", "Markotna", "Zadowolona", "Radosna"]
var parts: Dictionary = {}
var observed: Dictionary = {}
var joy := 0.0
var awake_seconds := 0.0
var rewards: Dictionary = {}
var reunion_left := 0.0
var lonely_seconds := 0.0
var care_gap := 0.0
var settling_left := 0.0
var saved_at := 0.0

static func valid_saved(value: Variant) -> bool:
	if not value is Dictionary: return false
	if value.is_empty(): return true
	for key in ["joy", "lonely", "awake", "at"]:
		if not PetState.valid_number(value.get(key)) or float(value[key]) < 0: return false
	if value.joy > JOY_LIMIT or value.lonely > LONGING_LIMIT: return false
	if not value.get("parts") is Dictionary or value.parts.size() != WEIGHTS.size(): return false
	for key in WEIGHTS:
		if not PetState.valid_number(value.parts.get(key)) or value.parts[key] < 0 or value.parts[key] > 100: return false
	for key in ["zone", "offset", "awake_until", "pause_until", "settling_left", "care_gap"]:
		if value.has(key) and not PetState.valid_number(value[key]): return false
	if value.get("care_gap", 0) < 0 or value.get("care_gap", 0) > SICK_AFTER: return false
	if value.get("settling_left", 0) < 0 or value.get("settling_left", 0) > SETTLING_SECONDS: return false
	if absf(float(value.get("zone", 0))) > 86400: return false
	if float(value.get("offset", 0)) < -30 or float(value.get("offset", 0)) > 180: return false
	return true

# Integral of the six scheduled wake hours. Bounded work even after years away.
static func scheduled_awake(from_local: float, until_local: float, offset: float = 0.0, awake_until: float = 0.0) -> float:
	if until_local <= from_local: return 0.0
	var start := from_local - offset * 60
	var finish := until_local - offset * 60
	var total := 0.0
	for hour in DailyRhythm.WAKE_HOURS:
		var left: float = floor(start / 86400) * 3600 + clampf(fposmod(start, 86400) - hour * 3600, 0, 3600)
		var right: float = floor(finish / 86400) * 3600 + clampf(fposmod(finish, 86400) - hour * 3600, 0, 3600)
		total += right - left
	if awake_until > 0 and awake_until > from_local:
		var end := minf(until_local, awake_until)
		total += end - from_local - scheduled_awake(from_local, end, offset)
	return maxf(0, total)

func begin(pet: PetState, away: float = 0.0, project_absence: bool = true) -> void:
	parts.clear()
	joy = 0
	awake_seconds = 0
	lonely_seconds = 0
	care_gap = 0
	settling_left = 0
	rewards.clear()
	for key in WEIGHTS: parts[key] = maxf(WELCOME_LEVEL, float(pet.needs[key]))
	saved_at = Time.get_unix_time_from_system()
	if not pet.emotion.is_empty():
		parts = pet.emotion.parts.duplicate(true)
		joy = float(pet.emotion.joy)
		lonely_seconds = float(pet.emotion.lonely)
		care_gap = float(pet.emotion.get("care_gap", 0))
		settling_left = float(pet.emotion.get("settling_left", 0))
		awake_seconds = float(pet.emotion.awake)
		saved_at = float(pet.emotion.at)
		if project_absence: catch_up(pet)
	rebase(pet)
	reunion_left = 60.0 if away > 4 * 3600 else 0.0

func catch_up(pet: PetState, now: float = -1.0, local_now: float = -1.0) -> void:
	if now < 0: now = Time.get_unix_time_from_system()
	if local_now < 0: local_now = PersonalitySystem.local_now()
	advance(awake_since(pet, saved_at, now, local_now), true)
	# Sleep pays back energy only once. This also repairs old v19 saves where
	# the emotional component stayed near zero after several offline naps.
	parts.energy = maxf(float(parts.energy), float(pet.needs.energy))
	saved_at = maxf(saved_at, now)

static func awake_since(pet: PetState, since: float, now: float, local_now: float) -> float:
	var anchor: Dictionary = pet.emotion
	var zone := float(anchor.get("zone", local_now - now))
	var start := maxf(since, float(anchor.get("pause_until", 0)))
	return scheduled_awake(start + zone, now + zone, float(anchor.get("offset", pet.rhythm.offset_minutes)), float(anchor.get("awake_until", pet.rhythm.awake_until)))

func save_into(pet: PetState, local_now: float = -1.0) -> void:
	if parts.is_empty(): return
	saved_at = maxf(saved_at, Time.get_unix_time_from_system())
	var now := Time.get_unix_time_from_system()
	if local_now < 0: local_now = PersonalitySystem.local_now()
	var pause_until := now
	if pet.resting and not DailyRhythm.should_sleep(pet, local_now):
		pause_until += float(pet.rhythm.get("manual_left", maxf(0, (NeedsSystem.WAKE_ENERGY - float(pet.needs.energy)) / 0.8)))
	pet.emotion = {"zone": float(Time.get_time_zone_from_system().bias) * 60, "offset": pet.rhythm.offset_minutes, "awake_until": pet.rhythm.awake_until, "pause_until": pause_until, "parts": parts.duplicate(true), "joy": joy, "lonely": lonely_seconds, "care_gap": care_gap, "awake": awake_seconds, "at": saved_at}

	if settling_left > 0: pet.emotion.settling_left = settling_left

func rebase(pet: PetState) -> void:
	observed = pet.needs.duplicate()

func returned(pet: PetState, away: float) -> void:
	if parts.is_empty(): begin(pet, away)
	else:
		catch_up(pet)
		rebase(pet)
		if away > 4 * 3600: reunion_left = 60

func shared_time(kind: String, amount: float = 6.0) -> void:
	add_joy(kind, amount)
	if kind in ["feed", "clean", "medicine", "care_company"]: care_gap = 0
	if kind == "pet":
		# Even after days away, the first stroke should be felt. A full activity
		# or cuddle gives more relief than a brief greeting.
		lonely_seconds = clampf(lonely_seconds - CONTENT_AFTER, 0, SAD_AFTER - CONTENT_AFTER)
	elif kind in ["feed", "clean"]:
		lonely_seconds = maxf(0, lonely_seconds - 15.0 * 60)
	else:
		lonely_seconds = 0.0
		# A shared game or training can cheer her up before the quiet minute ends.
		if kind not in ["care_company", "cuddle"]: settling_left = 0
	reunion_left = 0

func observe(pet: PetState, allow_loss: bool = true) -> void:
	if parts.is_empty(): begin(pet)
	for key in WEIGHTS:
		var change := float(pet.needs[key]) - float(observed[key])
		if key == "energy" and not allow_loss:
			parts.energy = maxf(float(parts.energy), float(pet.needs.energy))
		else:
			parts[key] = clampf(float(parts[key]) + (change if allow_loss else maxf(0, change)), 0, 100)
	rebase(pet)

func advance(seconds: float, awake: bool) -> void:
	if not awake or not is_finite(seconds) or seconds <= 0: return
	awake_seconds += seconds
	settling_left = maxf(0, settling_left - seconds)
	lonely_seconds = minf(LONGING_LIMIT, lonely_seconds + seconds)
	care_gap = minf(SICK_AFTER, care_gap + seconds)
	joy *= pow(0.5, seconds / JOY_HALF_LIFE)
	reunion_left = maxf(0, reunion_left - seconds)

# A deterministic forecast used at boot, resume and during play. A sleeping
# dog can still show an earlier condition but never accrues more awake time.
static func care_needed(needs: Dictionary, lonely: float, gap: float) -> String:
	if gap >= SICK_AFTER and needs.fullness <= SICK_FOOD and needs.hygiene <= SICK_HYGIENE:
		return "sick"
	if gap >= WEAK_AFTER and minf(needs.fullness, needs.hygiene) <= WEAK_NEED:
		return "weak"
	if lonely >= SAD_CARE_AFTER: return "sad"
	return ""

func add_joy(kind: String, amount: float) -> void:
	if not is_finite(amount) or amount <= 0: return
	var previous: Dictionary = rewards.get(kind, {"at": -INF, "count": 0})
	if awake_seconds - float(previous.at) < REWARD_INTERVAL: return
	var count := int(previous.count) if awake_seconds - float(previous.at) < JOY_HALF_LIFE else 0
	joy = minf(JOY_LIMIT, joy + amount / (1 + count))
	rewards[kind] = {"at": awake_seconds, "count": count + 1}

func comfort(after_sadness: bool = false) -> void:
	lonely_seconds = 0
	if after_sadness: settling_left = SETTLING_SECONDS
	# One completed ritual visibly helps even when several needs are low.
	var gain := maxf(0, 58 - score())
	for key in parts: parts[key] = minf(100, float(parts[key]) + gain)

func score() -> float:
	if parts.is_empty(): return 75.0
	var value := joy
	for key in WEIGHTS: value += float(parts[key]) * float(WEIGHTS[key])
	var ceiling := 100.0 if lonely_seconds < CONTENT_AFTER else (74.0 if lonely_seconds < LONGING_AFTER else 54.0)
	if settling_left > 0:
		ceiling = minf(ceiling, lerpf(75, 58, settling_left / SETTLING_SECONDS))
	return clampf(value, 0, ceiling)

static func state(value: float) -> int:
	return 3 if value >= 75 else (2 if value >= 55 else (1 if value >= 35 else 0))

func label() -> String:
	# Only an actual care episode can refuse a game for sadness.
	return "Stęskniona" if misses_company() else LABELS[maxi(1, state(score()))]

func misses_company() -> bool:
	return lonely_seconds >= LONGING_AFTER

func display_label(sleeping: bool) -> String:
	if not sleeping: return label()
	return "Śpi · " + label().to_lower() if state(score()) <= 1 else "Śpi spokojnie"

func lowest_part() -> String:
	if misses_company(): return "contact"
	var lowest := "contact"
	for key in parts:
		if float(parts[key]) < float(parts[lowest]): lowest = key
	return lowest

static func favorite(pet: PetState) -> int:
	return posmod(pet.personality_seed, 2)

static func favorite_label(pet: PetState) -> String:
	return ["za uszkiem", "pod brodą"][favorite(pet)]
