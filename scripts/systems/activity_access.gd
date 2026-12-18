class_name ActivityAccess
extends RefCounted

# Pure preflight shared by the room, Today, the games menu and doorway arrival.
const HOME_GAMES := ["cups2", "tug", "cups", "socks"]
# Older replays stay playable without appearing in the picker or daily suggestions.
const HOME_SUPPORTED := HOME_GAMES + ["passes", "freestyle"]
const YARD_GAMES := ["frisbee", "agility", "seek", "detect", "balloon"]
const BOBIK_YARD := ["frisbee", "agility", "seek", "leaves"]
const SOCIAL_GAMES := ["seek", "detect", "balloon"]
const OUTSIDE := ["leaves", "seek", "detect", "balloon", "club", "garden", "treasure", "tag", "frisbee", "bubbles", "agility", "agility_long", "tag_alt", "bubbles_alt"]

static func yard_games(s: GameSession) -> Array:
	return YARD_GAMES if s.friends_enabled else BOBIK_YARD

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
	return CareEpisode.play_issue(s.pet)

static func requirement(pet: PetState, key: String) -> String:
	if key == "freestyle" and SkillPlaySystem.known_dance_skills(pet).is_empty(): return "Siad 50%"
	if key in ["agility", "agility_long"] and not TrainingSystem.unlock_reason(pet, "stay").is_empty(): return "Siad 100%"
	return ""

static func reason(s: GameSession, task: String) -> String:
	task = task.trim_prefix("play/")
	if task.begins_with("visit_") or (task in SOCIAL_GAMES and (s.friends_enabled or task != "seek")): task = "club"
	if task == "club" and not s.friends_enabled: return "Dziś na podwórku bawi się Bobik."
	if task == "seek" and not s.friends_enabled and s.wellbeing.misses_company(): return "Najpierw spokojna chwila z pieskiem."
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
		var issue := CareEpisode.play_issue(s.pet)
		if not issue.is_empty(): return issue
		if task in ["garden", "treasure"]:
			return "Dokończmy najpierw tę czynność." if s.busy(false) else ""
	if task in ["agility", "agility_long"]: return s.course.readiness(s, true)
	return play(s)
