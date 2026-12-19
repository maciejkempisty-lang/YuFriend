extends RefCounted

# Teaching, asking and watching use the same animations but settle differently.
const Challenges := preload("res://scripts/systems/trick_challenge.gd")
const DEFAULTS := ["paw", "spin", "stay"]
const PILOTS := DEFAULTS + ["roll", "bow"]
const SCENES := {
	"hello": ["Na powitanie", ["spin", "paw"]],
	"bobik": ["Przodem, Bobiku!", ["stay", "spin"]],
	"show": ["Mały występ", ["stay", "spin", "paw"]],
	"night": ["Dobranoc", ["lie", "stay"]],
	"star": ["Gwiazda salonu", ["spin", "roll", "bow"]],
	"photo": ["Rodzinne zdjęcie", ["sit", "stay", "paw"]]
}
const SHORT := {"paw":"łapka", "spin":"obrót", "stay":"czekanie", "bow":"ukłon", "sit":"siad", "lie":"leżenie", "roll":"turlanie"}
const EFFECTS := {"pet":{"contact":4}, "treat":{"fullness":2}, "praise":{"contact":4}, "play":{"play":4}}
var owner := ""
var file := ""
var scene := ""
var moves: Array = []
var step := 0
var learning := false
var watching := false
var finished := false
var reward := ""
var mastered := false
var practicing := false
var encore_day := -1
var total := 0
var stars := -1
var record := false
var saved := false
var gain := 0.0
var error := ""

static func known(pet: PetState, key: String) -> bool:
	return key in PetState.TRICK_KEYS and float(pet.skills[key].mastery) >= 100

static func missing(pet: PetState, id: String) -> String:
	for key in SCENES[id][1]:
		if not known(pet, key): return key
	return ""

static func suggestion(pet: PetState, local: float) -> String:
	var possible := []
	for id in SCENES:
		if missing(pet, id).is_empty():
			if id == "night":
				if int(local / 3600) % 24 >= 19: return id
			else: possible.append(id)
	if possible.is_empty(): return ""
	return possible[posmod(PersonalitySystem.day_of(local), possible.size())]

static func next_lesson(pet: PetState) -> String:
	var best := ""
	for key in PILOTS + PetState.TRICK_KEYS:
		if known(pet, key) or not TrainingSystem.unlock_reason(pet, key).is_empty(): continue
		if best == "" or pet.skills[key].mastery > pet.skills[best].mastery: best = key
	return best

static func reason(s: GameSession) -> String:
	if not s.active or s.in_yard or s.in_bath: return "Wróćmy na dywan do domu."
	if s.is_sleeping() or DailyRhythm.should_sleep(s.pet, s._local_now()): return "Teraz śpię. Spróbujemy po pobudce."
	return s.play_readiness()

static func greeting(s: GameSession) -> String:
	var config := ConfigFile.new()
	if config.load(s.storage.path + ".games.cfg") != OK or config.get_value("tricks","owner","") != s.pet.pet_id: return ""
	var saved: Variant = config.get_value("tricks","greeting","")
	if saved is String and SCENES.has(saved) and missing(s.pet, saved).is_empty(): return saved
	return ""

func belongs(s: GameSession) -> bool:
	return s.active and s.pet.pet_id == owner and s.storage.path == file

static func favorites(s: GameSession) -> Array:
	var config := ConfigFile.new()
	if config.load(s.storage.path + ".games.cfg") != OK or config.get_value("tricks","owner","") != s.pet.pet_id: return DEFAULTS.duplicate()
	var saved: Variant = config.get_value("tricks","favorites",[])
	if saved is Array and saved.size()==3:
		for key in saved:
			if key not in PetState.TRICK_KEYS or saved.count(key)!=1: return DEFAULTS.duplicate()
		return saved.duplicate()
	return DEFAULTS.duplicate()

# Best performance belongs to one pet and one profile. A new playthrough
# never changes the skill schema, home pins, welcome routine or other games.
static func challenge(s: GameSession, key: String) -> Dictionary:
	var empty := {"next":0,"best":[0,0,0]}
	if not Challenges.NAMES.has(key): return empty
	var config := ConfigFile.new()
	if config.load(s.storage.path + ".games.cfg") != OK or config.get_value("tricks","owner","") != s.pet.pet_id: return empty
	var result: Variant = config.get_value("tricks",key,{})
	if not result is Dictionary or not result.get("next") is int or result.next not in [0,1,2]: return empty
	if not result.get("best") is Array or result.best.size()!=3: return empty
	for value in result.best:
		if not value is int or value < 0 or value > 3: return empty
	return result

static func daily_best(s: GameSession, key: String, day: int) -> int:
	var config := ConfigFile.new()
	if config.load(s.storage.path + ".games.cfg") != OK or config.get_value("tricks","owner","") != s.pet.pet_id: return 0
	var result: Variant = config.get_value("tricks","encore_"+key,{})
	if not result is Dictionary or result.get("day")!=day or not result.get("best") is int: return 0
	return clampi(result.best,0,9)

static func _preference(s: GameSession, setting: String, value: Variant) -> bool:
	if not s.active or not s.writable or s.suspended: return false
	var config := ConfigFile.new()
	var path := s.storage.path + ".games.cfg"
	if config.load(path) not in [OK, ERR_FILE_NOT_FOUND]: return false
	if config.has_section("tricks") and config.get_value("tricks","owner","")!=s.pet.pet_id:
		config.erase_section("tricks")
	config.set_value("tricks",setting,value)
	config.set_value("tricks","owner",s.pet.pet_id)
	if config.save(path + ".tmp") != OK: return false
	return DirAccess.rename_absolute(path + ".tmp",path)==OK

static func pin(s: GameSession, key: String) -> bool:
	if key not in PetState.TRICK_KEYS: return false
	var keys := favorites(s)
	keys.erase(key)
	keys.push_front(key)
	return _preference(s,"favorites",keys.slice(0,3))

func remember(s: GameSession, clear := false) -> bool:
	if not belongs(s): return false
	if not clear and (not finished or watching or scene.is_empty() or not missing(s.pet, scene).is_empty()): return false
	return _preference(s,"greeting","" if clear else scene)

func begin(s: GameSession, key: String, lesson := false, id := "", preview := false) -> bool:
	if not reason(s).is_empty(): return false
	if id != "":
		if not SCENES.has(id) or not missing(s.pet, id).is_empty(): return false
		moves = SCENES[id][1].duplicate()
	else:
		if preview or key not in PetState.TRICK_KEYS: return false
		if not known(s.pet,key) and (not lesson or key not in PILOTS or not s.training.readiness(s.pet,key).is_empty()): return false
		moves = [key]
	owner = s.pet.pet_id
	file = s.storage.path
	scene = id
	step = 0
	learning = id == "" and not known(s.pet,key)
	watching = preview
	encore_day = -1
	total = 0
	practicing = lesson and id=="" and Challenges.NAMES.has(key)
	stars = -1
	record = false
	saved = false
	finished = false
	mastered = false
	gain = 0.0
	reward = ""
	error = ""
	if not preview: s.player_activity()
	return true

# A daily encore is one performance of a mastered trick. Each day has
# a stable order, with no partial form credit, streak or missed-day debt.
func begin_encore(s: GameSession, key: String) -> bool:
	if not Challenges.NAMES.has(key) or not known(s.pet,key) or not begin(s,key,true): return false
	encore_day = PersonalitySystem.day_of(s._local_now())
	practicing = false
	moves = [key,key,key]
	return true

func encore_route() -> int:
	var order := [[0,1,2],[1,2,0],[2,0,1],[0,2,1],[1,0,2],[2,1,0]]
	return order[posmod(encore_day+(2 if moves[0]=="bow" else 0),6)][step]

func accept(s: GameSession, index: int, key: String, route := -1, score := -1) -> bool:
	if finished or index != step or step >= moves.size() or moves[step] != key or not belongs(s): return false
	error = reason(s)
	if not error.is_empty(): return false
	if not learning and not known(s.pet, key): return false
	if encore_day>=0:
		if score<0 or score>3 or route!=encore_route(): return false
		if step+1<moves.size(): total += score
	if step + 1 < moves.size() or watching:
		step += 1
		finished = step == moves.size()
		return true
	# A complete scene restores form together. No half-finished routines,
	# previews or retries can score. Only a new lesson counts as training.
	var before := s.pet.to_dict()
	var local := s._local_now()
	if learning:
		if known(s.pet,key) or not s.training.readiness(s.pet,key).is_empty(): return false
		var skill: Dictionary = s.pet.skills[key]
		s.record_training_start(true, s.pet.fatigue >= 50)
		skill.attempts = int(skill.attempts) + 1
		s.pet.fatigue = minf(100, s.pet.fatigue + 12)
		NeedsSystem.change(s.pet, {"energy":-2})
		gain = minf(8.0, 100.0 - float(skill.mastery))
		mastered = TrainingSystem.apply_success(s.pet, key, gain)
		PracticeSystem.record(s.pet, key, local)
		SharedActivities.record(s.pet, "training")
		DailyAdventure.record(s.pet, "trick", local)
		s.wellbeing.shared_time("training")
	else:
		for command in ([key] if encore_day>=0 else moves): PracticeSystem.refresh_form(s.pet, command, local)
	if not s.commit_action(before, "Zapis nie powiódł się. Spróbuj ponownie."):
		error = "Nie udało się zapisać ruchu. Powtórz ten krok."
		mastered = false
		gain = 0.0
		return false
	step += 1
	finished = true
	if encore_day>=0:
		total += score
		var best := daily_best(s,key,encore_day)
		record = total>best
		saved = not record or _preference(s,"encore_"+key,{"day":encore_day,"best":total})
	elif practicing and route in [0,1,2] and score>=0 and score<=3:
		stars = score
		var card := challenge(s,key)
		record = score>card.best[route]
		if record: card.best[route] = score
		card.next = (route+1)%3
		saved = _preference(s,key,card)
	s.changed.emit()
	return true

func give(s: GameSession, kind: String) -> bool:
	if not finished or watching or reward != "" or not EFFECTS.has(kind) or not belongs(s): return false
	if s.suspended or not s.writable or s.is_sleeping() or not CareEpisode.kind(s.pet).is_empty(): return false
	reward = kind
	var now := Time.get_unix_time_from_system()
	if now - float(s.pet.social.last_reward_at) >= TouchPlaySystem.REWARD_INTERVAL:
		var before := s.pet.to_dict()
		s.pet.social.last_reward_at = now
		NeedsSystem.change(s.pet, EFFECTS[kind])
		BondLevels.add(s.pet, (1.5 if kind == s.pet.favorite_reward else 1.0) if learning else 0.35, s._local_now())
		if kind == s.pet.favorite_reward:
			s.pet.remember("favorite_reward", "Ulubiona nagroda", "Największą radość sprawia mi %s." % {"praise":"pochwała","treat":"smakołyk","play":"zabawa"}[kind])
		if not learning: s.wellbeing.shared_time("duet")
		s._note("reward_" + ("praise" if kind == "pet" else kind))
		if not s.commit_action(before, "Nie udało się zapisać nagrody."):
			reward = ""
			return false
		s.changed.emit()
	s.sound_requested.emit({"pet":"pet", "treat":"treat", "praise":"pet_happy", "play":"duo_final"}[kind])
	return true
