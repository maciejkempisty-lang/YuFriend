extends SceneTree
const Routine := preload("res://scripts/systems/duet_routine.gd")
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _initialize() -> void:
	var s := GameSession.new()
	s.pet = PetState.create(77)
	s.storage = SaveSystem.new(preload("res://tests/helper_paths.gd").data_root() + "/yuf-duet-%s/pet.json" % Time.get_ticks_usec())
	s.pet.needs.energy = 95
	s.pet.needs.fullness = 95
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600
	s.active = true
	s.set_training_view(true)
	s.wellbeing.begin(s.pet)
	var demo := Routine.new()
	var seq := ["stay", "come", "paw", "bow"]
	check(not demo.begin(s, seq) and not demo.remember(s), "unlearned tricks unavailable")
	for key in s.pet.skills: s.pet.skills[key].mastery = 100
	s.pet.skills.stay.mastery = 92
	s.flush()
	check(Routine.known(s.pet).size() == 9, "all nine eligible")
	check(not demo.begin(s, ["sit", "unknown", "spin"]) and not demo.begin(s, ["sit", "paw"]), "invalid shows rejected")
	var skills := s.pet.skills.duplicate(true)
	var practice := s.pet.practice.duplicate(true)
	var energy: float = s.pet.needs.energy
	var fatigue := s.pet.fatigue
	check(demo.begin(s, seq), "practice below 100 allowed")
	check(not demo.acknowledge(s, 0, "bow") and demo.index == 0, "wrong gesture stays on step")
	check(demo.acknowledge(s, 0, "stay") and not demo.acknowledge(s, 0, "stay"), "repeated callback cannot advance twice")
	demo.cancel()
	check(s.pet.needs.energy == energy and s.pet.fatigue == fatigue and Routine.favorite(s).is_empty(), "abandonment is free")
	SkillRecords.write_course(s.storage.path, 14.74, 1)
	for i in 2:
		check(demo.begin(s, seq), "show starts")
		for index in seq.size():
			check(demo.acknowledge(s, index, seq[index]), "valid sequence")
		check(demo.completed and not demo.acknowledge(s, 3, "bow"), "single settlement")
		check(s.pet.skills == skills and s.pet.practice == practice and s.pet.fatigue == fatigue, "no artificial training or fatigue")
		check(s.pet.needs.energy == energy - 2, "one charge within cooldown")
	check(demo.remember(s) and Routine.favorite(s) == seq, "explicit favorite saved and read")
	check(SkillRecords.read(s.storage.path, "agility").stars == 1, "preserve other records")
	var old := s.pet
	s.pet = PetState.create(55)
	check(Routine.favorite(s).is_empty(), "another dog cannot inherit the selection")
	s.pet = old
	s.pet.resting = true
	check(not demo.begin(s, seq), "sleep blocks show")
	s.pet.resting = false
	s.pet.needs.fullness = 12
	check(not demo.begin(s, seq), "hunger blocks show")
	s.pet.needs.fullness = 90
	check(demo.begin(s, seq), "ready again")
	s.suspended = true
	check(not demo.acknowledge(s, 0, "stay") and not demo.active and not demo.remember(s), "suspension cancels sequence")
	s.free()
	_inputs()
	print("DUET: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _inputs() -> void:
	var g := TrainingGesture.new()
	g.size = Vector2(280, 215)
	g.dog = Rect2(85, 68, 105, 113)
	for key in ["paw", "bow", "sit", "bark"]:
		g.prepare(key)
		var spot := g.point(0)
		g.press(spot, 1)
		g.release(spot, 1)
		check(not g.finished, "wait for visible cue " + key)
		g.cue_open = true
		g.press(spot, 1)
		g.release(spot, 1)
		if key == "bark":
			check(not g.finished, "bark needs two taps")
			g._process(0.1)
			g.press(spot, 1)
			g.release(spot, 1)
		check(g.finished, "cue accepted " + key)
	for side in [0, 1]:
		g.prepare("come")
		var spot := g.point(side)
		g.press(spot, 0)
		g.release(spot, 0)
		check(not g.finished and g.side == (-1 if side == 0 else 1), "choice before recall")
		g.press(g.point(0), 0)
		g.release(g.point(0), 0)
		check(g.finished, "recall")
	for direction in [-1, 1]:
		g.prepare("spin")
		g.press(g.point(0), 0)
		for j in range(1, 17): g.move(g.point(j / 16.0 * direction), 0)
		g.release(g.point(1), 0)
		check(g.finished and signf(g.turn) == direction, "spin both directions")
	for key in ["roll", "lie"]:
		g.prepare(key)
		g.press(g.point(0), 1)
		g.move(g.point(0.95), 1)
		g.release(g.point(1), 1, true)
		check(not g.finished, "cancelled " + key)
		g.press(g.point(0), 2)
		g.release(g.point(1), 2)
		check(g.finished, "complete " + key)
	g.free()
