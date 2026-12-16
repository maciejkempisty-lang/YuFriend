class_name ActivityAccess
extends RefCounted

# Pure preflight shared by the room, Today, the games menu and doorway arrival.
const OUTSIDE := ["club", "garden", "treasure", "tag", "frisbee", "bubbles", "agility", "agility_long", "tag_alt", "bubbles_alt"]

static func doorway(s: GameSession, outside: bool) -> String:
	if not s.writable: return "Najpierw trzeba odzyskać poprawny zapis."
	if s.suspended: return "Wróć do gry."
	if s.is_sleeping(): return "Najpierw spokojnie obudź pieska."
	if s.in_bath or s.training.phase != "idle" or (outside and s.busy()): return "Dokończmy najpierw tę czynność."
	if outside and DailyRhythm.phase(s.pet, s._local_now()) == "night": return "Za ciemno, pora spać."
	return ""

static func play(s: GameSession) -> String:
	if not s.writable: return "Najpierw trzeba odzyskać poprawny zapis."
	if s.suspended: return "Wróć do gry, żeby się pobawić."
	if s.busy(false): return "Dokończmy najpierw tę czynność."
	if s.is_sleeping(): return "Najpierw spokojnie obudź pieska."
	if not CareEpisode.kind(s.pet).is_empty(): return CareEpisode.refusal(s.pet)
	if float(s.pet.needs.energy) < 28 or s.pet.fatigue >= 85: return "Najpierw chwila odpoczynku, potem zabawa."
	return ""

static func requirement(pet: PetState, key: String) -> String:
	if key == "freestyle" and SkillPlaySystem.known_dance_skills(pet).is_empty(): return "Siad 50%"
	if key in ["agility", "agility_long"] and not TrainingSystem.unlock_reason(pet, "stay").is_empty(): return "Siad 100%"
	return ""

static func reason(s: GameSession, task: String) -> String:
	task = task.trim_prefix("play/")
	if task.begins_with("visit_"): task = "club"
	if task == "album" or task == "together": return ""
	if not s.writable: return "Najpierw trzeba odzyskać poprawny zapis."
	if task == "wake": return "" if s.is_sleeping() else "Piesek już nie śpi."
	if s.is_sleeping(): return "Jeszcze śpię. Wróć po pobudce."
	if task == "rest": return ""
	if task == "trick": return s.training.readiness(s.pet, "sit")
	if task == "club":
		var issue := preload("res://scripts/systems/team_round.gd").blocked(s)
		if not issue.is_empty(): return issue
	if task in OUTSIDE:
		if not s.in_yard:
			var door := doorway(s, true)
			if not door.is_empty(): return door
		if DailyRhythm.should_sleep(s.pet, s._local_now()): return "Czas na sen. Wrócimy po pobudce."
		if not CareEpisode.kind(s.pet).is_empty(): return CareEpisode.refusal(s.pet)
		if float(s.pet.needs.energy) < 28: return "Najpierw chwila odpoczynku."
		if task in ["garden", "treasure"]:
			return "Dokończmy najpierw tę czynność." if s.busy(false) else ""
	if task in ["agility", "agility_long"]: return s.course.readiness(s, true)
	return play(s)
