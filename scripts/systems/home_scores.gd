extends RefCounted

# Extra records live next to their original game, inside the same atomic
# file replacement. Trial storage and the permanent pet file stay separate.
static func section(kind: String, difficulty: int) -> String:
	return "home_%s_%d" % [kind, difficulty]

static func read(path: String, kind: String, difficulty: int) -> Dictionary:
	var config := ConfigFile.new()
	config.load(path + (".tug.cfg" if kind == "tug" else ".games.cfg"))
	var result := {}
	var cap := 12 if kind == "socks" else (3 if kind == "cups2" else 5)
	for key in ["run", "solo", "precise"]:
		var value: Variant = config.get_value(section(kind, difficulty), key, 0)
		result[key] = value if value is int and value >= 0 and value <= cap else 0
	return result

static func update(config: ConfigFile, g) -> void:
	var records := {"run": g.rope.best_run, "precise": g.rope.precise} if g.kind == "tug" else {"run": g.biscuits.best_run, "solo": g.biscuits.solo}
	if g.kind == "socks": records = {"run": g.socks.best_run}
	var name := section(g.kind, g.difficulty)
	for key in records:
		var prior: Variant = config.get_value(name, key, 0)
		if prior is int and prior >= 0:
			config.set_value(name, key, maxi(prior, records[key]))
