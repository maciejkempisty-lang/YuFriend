extends RefCounted

# A show reuses the known commands without making training attempts. Only a
# completed sequence can be saved. It belongs to this dog's active save path.
const ORDER := ["stay", "come", "paw", "bow", "sit", "lie", "spin", "roll", "bark"]
var moves: Array[String] = []
var index := 0
var active := false
var completed := false
var owner := ""

static func known(pet: PetState) -> Array[String]:
	var result: Array[String] = []
	for key in ORDER:
		if float(pet.skills[key].mastery) >= 50 and TrainingSystem.unlock_reason(pet, key).is_empty():
			result.append(key)
	return result

static func valid(pet: PetState, sequence: Variant) -> bool:
	if not sequence is Array or sequence.size() not in [3, 4]: return false
	var allowed := known(pet)
	for key in sequence:
		if not key is String or key not in allowed: return false
	return true

static func favorite(s: GameSession) -> Array:
	var config := ConfigFile.new()
	if config.load(s.storage.path + ".games.cfg") != OK: return []
	if config.get_value("duet", "owner", "") != s.pet.pet_id: return []
	var saved: Variant = config.get_value("duet", "moves", [])
	return saved if valid(s.pet, saved) else []

static func reason(s: GameSession) -> String:
	if not s.active or not s.training_view_active or s.in_yard: return "Wybierz trening w pokoju."
	var blocked := s.play_readiness()
	if not blocked.is_empty(): return blocked
	if s.pet.needs.fullness < 25: return "Najpierw coś do jedzenia."
	if s.pet.fatigue >= 75: return "Chwila przerwy od ćwiczeń."
	if known(s.pet).size() < 3: return "Do pokazu poznaj trzy sztuczki na 50%."
	return ""

func begin(s: GameSession, sequence: Array) -> bool:
	if active or not reason(s).is_empty() or not valid(s.pet, sequence): return false
	s.player_activity()
	owner = s.pet.pet_id
	moves.assign(sequence)
	index = 0
	active = true
	completed = false
	return true

func acknowledge(s: GameSession, step: int, key: String) -> bool:
	if not active or step != index or moves[index] != key: return false
	if not reason(s).is_empty() or s.pet.pet_id != owner or not valid(s.pet, moves):
		cancel()
		return false
	index += 1
	if index < moves.size(): return true
	active = false
	var before := s.pet.to_dict()
	s.wellbeing.shared_time("duet")
	SharedActivities.record(s.pet, "training")
	var now := Time.get_unix_time_from_system()
	if now - float(s.pet.social.last_reward_at) >= TouchPlaySystem.REWARD_INTERVAL:
		s.pet.social.last_reward_at = now
		NeedsSystem.change(s.pet, {"play": 8, "contact": 4, "energy": -2})
		BondLevels.add(s.pet, 0.35, s._local_now())
	if not s.commit_action(before, "Nie udało się zapisać pokazu. Spróbuj ponownie."): return false
	completed = true
	s.sound_requested.emit("success")
	s.changed.emit()
	return true

func remember(s: GameSession) -> bool:
	if not completed or s.suspended or not s.writable or owner != s.pet.pet_id or not valid(s.pet, moves): return false
	var config := ConfigFile.new()
	var path := s.storage.path + ".games.cfg"
	if config.load(path) not in [OK, ERR_FILE_NOT_FOUND]: return false
	config.set_value("duet", "moves", moves)
	config.set_value("duet", "owner", owner)
	if config.save(path + ".tmp") != OK: return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK

func cancel() -> void:
	active = false
	completed = false
	index = 0
	moves.clear()
	owner = ""
