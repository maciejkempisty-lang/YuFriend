class_name SkillRecords
extends RefCounted

static func read(save_path: String, kind: String) -> Dictionary:
	var result := {"stars": 0, "score": 0, "seconds": 0.0}
	var config := ConfigFile.new()
	if config.load(save_path + ".games.cfg") != OK: return result
	for key in ["stars", "score"]:
		var value: Variant = config.get_value(kind, key, 0)
		var limit := 3 if key == "stars" else (24 if kind.begins_with("freestyle_") else (12 if kind.begins_with("bubbles") else 10))
		if kind == "socks" and key == "score": limit = preload("res://scripts/systems/sock_play.gd").TOTAL
		if kind == "leaves" and key == "score": limit = preload("res://scripts/systems/leaf_play.gd").MAX_SCORE
		if value is int and value >= 0 and value <= limit: result[key] = value
	var seconds: Variant = config.get_value(kind, "seconds", 0.0)
	if (seconds is int or seconds is float) and is_finite(seconds) and seconds >= 0 and seconds <= (60 if kind.begins_with("agility") else 45): result.seconds = float(seconds)
	return result

static func write(save_path: String, game: SkillPlaySystem) -> bool:
	if game.drill or game.phase != "result" or not game.settled: return false
	if not game.uses_skill_record(): return false
	var path := save_path + ".games.cfg"
	var config := ConfigFile.new()
	var error := config.load(path)
	# Never overwrite an unreadable previous record with an empty file.
	if error not in [OK, ERR_FILE_NOT_FOUND]: return false
	var section := game.record_key()
	var old := read(save_path, section)
	config.set_value(section, "stars", maxi(old.stars, game.stars))
	var score := game.score
	if game.kind == "cups2":
		score = game.level + 1 if game.success else 0
	if game.is_home_match(): SkillPlaySystem.HomeScores.update(config, game)
	config.set_value(section, "score", maxi(old.score, score))
	var seconds: float = old.seconds
	if game.kind == "tag" and game.score == 3 and game.result_time > 0:
		seconds = game.result_time if seconds <= 0 else minf(seconds, game.result_time)
	config.set_value(section, "seconds", seconds)
	if config.save(path + ".tmp") != OK: return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK

static func write_course(save_path: String, seconds: float, stars: int, section := "agility", splits := [], taps := []) -> bool:
	if section not in ["agility_87", "agility_87_clean", "agility", "agility_clean", "agility_long", "agility_long_clean"]: return false
	if not is_finite(seconds) or seconds <= 0 or seconds >= 60 or stars < 1 or stars > 3: return false
	var path := save_path + ".games.cfg"
	var config := ConfigFile.new()
	if config.load(path) not in [OK, ERR_FILE_NOT_FOUND]: return false
	var old := read(save_path, section)
	if old.seconds <= 0 or seconds < old.seconds:
		config.set_value(section, "seconds", seconds)
		if splits.size() == 3 and taps.size() == 3:
			config.set_value(section, "splits", splits)
			config.set_value(section, "taps", taps)
	config.set_value(section, "stars", maxi(old.stars, stars))
	if config.save(path + ".tmp") != OK: return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK

static func course_trace(save_path: String, key: String) -> Array:
	var config := ConfigFile.new()
	if config.load(save_path + ".games.cfg") != OK: return []
	var trace: Variant = config.get_value("agility_87", key, [])
	if not trace is Array or trace.size()!=3: return []
	for value in trace:
		if not PetState.valid_number(value) or value < 0 or value >= 60: return []
	return trace

# Bobik games use separate sections for the normal game and rematch.
static func write_duo(path: String, key: String, points: int) -> bool:
	if path.is_empty() or key.is_empty() or points not in range(4): return false
	var file := path + ".games.cfg"
	var config := ConfigFile.new()
	if config.load(file) not in [OK, ERR_FILE_NOT_FOUND]: return false
	var best: Variant = config.get_value(key, "score", -1)
	if best is int and best >= points and best <= 3: return true
	config.set_value(key, "score", points)
	if config.save(file + ".tmp") != OK: return false
	return DirAccess.rename_absolute(file + ".tmp", file) == OK
