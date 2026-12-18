class_name TugRecord
extends RefCounted

static func read(save_path: String, playful := false) -> Dictionary:
	var config := ConfigFile.new()
	if config.load(save_path + ".tug.cfg") != OK: return {"best": 0, "seen": false}
	var value: Variant = config.get_value("tug", "playful" if playful else "best", 0)
	return {"best": value if value is int and value >= 0 and value <= 5 else 0, "seen": config.get_value("tug", "seen", false) == true}

static func write(save_path: String, best: int, seen: bool, playful := false, game = null) -> bool:
	var previous := read(save_path, playful)
	var config := ConfigFile.new()
	if config.load(save_path + ".tug.cfg") not in [OK, ERR_FILE_NOT_FOUND]: return false
	config.set_value("tug", "playful" if playful else "best", maxi(int(previous.best), clampi(best, 0, 5)))
	config.set_value("tug", "seen", seen or previous.seen)
	if game != null and game.is_home_match(): SkillPlaySystem.HomeScores.update(config, game)
	var path := save_path + ".tug.cfg"
	if config.save(path + ".tmp") != OK: return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK
