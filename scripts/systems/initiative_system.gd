class_name InitiativeSystem
extends RefCounted

const OFFER_INTERVAL := 300.0
const VISIT_DELAY := 8.0
const RESPONSE_SECONDS := 30.0
const SECOND_GESTURE_AT := 12.0
# Leave the delivered ball on the rug, clear of the food and water bowls.
const TOY_DELIVERY := Vector2(760, 322)
const FOLLOW_UP := {
	"friend": ["Kto czeka przy płocie?", "head_tilt_stand"],
	"ball": ["Może jeden rzut?", "play_bow"],
	"tug": ["Złap za koniec liny!", "tail_wag_stand"],
	"cups": ["Gdzie schowasz smakołyk?", "sniff"],
	"cuddle": ["Pogłaszczesz mnie?", "nuzzle"]
}
const LABELS := {"ball": "Piłka", "tug": "Przeciąganie liny", "cups": "Szukanie smakołyka", "cuddle": "Bliskość"}
const RESPONSES := {"accepted": "wspólna chwila", "declined": "później", "ignored": "własne sprawy"}

static func home_interval(pet: PetState) -> float:
	if not pet.social.recent.is_empty():
		var last: Dictionary = pet.social.recent[0]
		if last.response == "accepted" and float(last.at) >= float(pet.social.last_offer_at):
			return SharedActivities.QUIET_SECONDS
	return OFFER_INTERVAL

static func resting_after_offer(pet: PetState) -> bool:
	if pet.social.recent.is_empty(): return false
	var last: Dictionary = pet.social.recent[0]
	return last.response in ["declined", "ignored"] and Time.get_unix_time_from_system() - float(last.at) < OFFER_INTERVAL

static func weights(pet: PetState, quiet_hours: bool = false, now: float = -1.0) -> Dictionary:
	var result := {}
	for kind in PetState.INITIATIVE_KEYS:
		result[kind] = 0.3 + float(pet.social.responses[kind].interest) * 2.0
	result.ball += float(pet.traits.curiosity)
	result.tug += float(pet.traits.patience)
	result.cups += float(pet.traits.curiosity)
	result.cuddle += float(pet.traits.sociability)
	if float(pet.needs.contact) < CompanionVoice.NEED_LIMIT: result.cuddle += 3.0
	if pet.life.mood == "playful":
		result.ball += 1.0
		result.tug += 1.0
	if pet.life.mood == "curious": result.cups += 1.5
	if pet.life.mood in ["cuddly", "sleepy", "calm"]: result.cuddle += 1.2
	if pet.habits.has("cuddler"): result.cuddle += 0.6
	if pet.habits.has("playful"): result[SharedActivities.favorite_toy(pet)] += 0.6
	if pet.life.quirks.has("ball_guard"): result.ball += 0.7
	if pet.life.quirks.has("meal_sniff"): result.cups += 0.7
	# A gentle invitation remains possible when energetic games are unsuitable.
	if quiet_hours or float(pet.needs.energy) < 35 or pet.fatigue >= 75:
		for kind in PetState.PLAY_KEYS: result[kind] = 0.0
	SharedActivities.diversify(pet, result, now)
	return result

static func choose(pet: PetState, roll: float = -1.0, quiet_hours: bool = false, would_play: bool = false, now: float = -1.0) -> String:
	var options := weights(pet, quiet_hours, now)
	if would_play and float(options.ball + options.tug + options.cups) > 0:
		options.cuddle = 0.0
	var total := 0.0
	for weight in options.values(): total += float(weight)
	var cursor := clampf(randf() if roll < 0 else roll, 0, 0.999999) * total
	for kind in PetState.INITIATIVE_KEYS:
		cursor -= float(options[kind])
		if cursor < 0: return kind
	return "cuddle"

static func invitation_text(pet: PetState, kind: String) -> String:
	if kind == "friend":
		var neighbors := preload("res://scripts/systems/neighborhood.gd")
		return "Pójdziemy na podwórko? Może czeka tam %s." % neighbors.NAMES.get(neighbors.favorite(pet),"przyjaciel")
	return {
		"ball": "%s ma ochotę na piłkę. Rzucisz?",
		"tug": "%s zaprasza do zabawek. Może przeciąganie liny?",
		"cups": "%s ma ochotę powęszyć. Schowasz smakołyk do znalezienia?",
		"cuddle": "%s zaprasza Cię do wspólnej chwili",
	}[kind] % pet.pet_name

static func record(pet: PetState, kind: String, response: String, now: float) -> bool:
	if not PetState.INITIATIVE_KEYS.has(kind) or not PetState.RESPONSE_KEYS.has(response) or not is_finite(now) or now < 0: return false
	var memory: Dictionary = pet.social.responses[kind]
	memory[response] = mini(PetState.MAX_EVENT_COUNT, int(memory[response]) + 1)
	memory.interest = clampf(float(memory.interest) + {"accepted": 0.12, "declined": 0.0, "ignored": 0.0}[response], 0.15, 0.95)
	pet.social.recent.push_front({"kind": kind, "response": response, "at": now})
	if pet.social.recent.size() > 12: pet.social.recent.resize(12)
	if response == "accepted" and int(memory.accepted) == 3:
		pet.remember("initiative_" + kind, "Nasz mały rytuał: " + LABELS[kind],
			"Trzy przyjęte zaproszenia. Coraz lepiej wie, jakie wspólne chwile lubicie.", now)
	return true

static func profile_text(pet: PetState) -> String:
	var favorite := SharedActivities.favorite(pet)
	var learned := "Najczęściej bawimy się razem: %s.\n" % SharedActivities.LABELS[favorite] if not favorite.is_empty() else ""
	if pet.social.recent.is_empty(): return learned + "Dopiero poznaje Twoje odpowiedzi na zaproszenia."
	var best := ""
	var interest := -1.0
	for kind in PetState.INITIATIVE_KEYS:
		var memory: Dictionary = pet.social.responses[kind]
		if int(memory.accepted) > 0 and float(memory.interest) > interest:
			best = kind
			interest = memory.interest
	var text := "Chętnie proponuje: %s." % LABELS[best].to_lower() if not best.is_empty() else "Poznaje Wasz rytm. Może zaproponować inną wspólną chwilę."
	text += "\nOstatnie zaproszenia:"
	for index in mini(3, pet.social.recent.size()):
		var entry: Dictionary = pet.social.recent[index]
		text += "\n• %s — %s" % [LABELS[entry.kind], RESPONSES[entry.response]]
	return learned + text
