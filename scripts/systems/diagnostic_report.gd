class_name DiagnosticReport
extends RefCounted

# Explicit export only; no identifiers, name, photos, paths or automatic sending.
static func make(game: GameSession) -> Dictionary:
	var events: Array = []
	for entry in game.pet.history.slice(-12):
		if entry is Dictionary:
			var safe := {}
			for key in ["day", "events"]:
				if entry.has(key): safe[key] = entry[key]
			events.append(safe)
	var reminders := {}
	var status_path := game.storage.path.get_base_dir().path_join("reminders-status.json")
	if FileAccess.file_exists(status_path):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(status_path))
		if raw is Dictionary:
			for key in ["status", "enabled", "pending"]:
				if raw.has(key): reminders[key] = raw[key]
	var issue := "read_only" if not game.writable else game.last_issue
	if issue not in ["read_only", "write_failed", "play_blocked", "activity_blocked", "door_blocked", "care_changed"]: issue = ""
	return {"report_version": 2, "trial": game.is_care_trial(), "care": {"kind": CareEpisode.kind(game.pet), "stage": int(game.pet.care_episode.get("stage", 0))}, "last_issue": issue, "app_version": ProjectSettings.get_setting("application/config/version", "unknown"), "platform": OS.get_name(), "build": ProjectSettings.get_setting("application/config/build", 0), "schema": SaveSystem.VERSION, "saved_ok": game.save_ok, "writable": game.writable, "sleeping": game.is_sleeping(), "suspended": game.suspended, "emotion": {"label": game.feeling_label(), "score": game.wellbeing.score(), "lonely_seconds": game.wellbeing.lonely_seconds, "joy": game.wellbeing.joy}, "needs": game.pet.needs.duplicate(), "recent_events": events, "reminders": reminders}

static func export_report(game: GameSession) -> String:
	var text := JSON.stringify(make(game), "  ")
	var file := FileAccess.open(game.storage.path.get_base_dir().path_join("diagnostic-report.json"), FileAccess.WRITE)
	if file == null: return ""
	file.store_string(text)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return text if ok else ""
