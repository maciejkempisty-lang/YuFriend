extends SceneTree

# The real Godot rules are the oracle for the native offline projection.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(1)
		return
	var fixtures: Array = []
	for sociability in [0.0, 0.5, 1.0]:
		for energy in [0.0, 15.0, 55.0, 84.9995, 85.0, 100.0]:
			for sleeping in [false, true]:
				for elapsed in [-100.0, 0.0, 1.0, 1800.0, 7200.0, 28800.0, 604800.0]:
					var pet := PetState.create(42, 1000000)
					pet.pet_name = "Łapek"
					pet.needs = {"fullness": 26.0, "energy": energy, "hygiene": 100.0, "play": 0.0, "contact": 55.0}
					pet.traits.sociability = sociability
					pet.resting = sleeping
					var save := {"schema_version": 16, "pet": pet.to_dict()}
					NeedsSystem.catch_up(pet, 1000000 + elapsed)
					fixtures.append({"save": save, "at": 1000000 + elapsed, "needs": pet.needs.duplicate(), "resting": pet.resting})
	for offset in [-30, 0, 90, 180]:
		for hour in [0, 6, 7, 9, 12, 13, 21, 22]:
			for elapsed in [-100, 0, 1, 1800, 7200, 28800, 604800]:
				for override in [false, true]:
					var start: float = 100 * 86400.0 + hour * 3600
					var pet := PetState.create(42, start)
					pet.rhythm.offset_minutes = offset
					pet.rhythm.awake_until = start + 600 if override else 0.0
					pet.needs.energy = 55
					var save := {"schema_version": SaveSystem.VERSION, "pet": pet.to_dict()}
					NeedsSystem.catch_up_rhythm(pet, start + elapsed, start + elapsed)
					fixtures.append({"save": save, "at": start + elapsed, "needs": pet.needs.duplicate(), "resting": pet.resting, "utc": true})
	for offset in [-30, 0, 90, 180]:
		for hour in [6, 7, 12, 21, 22]:
			for elapsed in [-100, 0, 1799, 1800, 3599, 3600, 7200, 14399, 14400, 86400, 604800]:
				var start: float = 100 * 86400.0 + hour * 3600
				var pet := PetState.create(42, start)
				pet.rhythm.offset_minutes = offset
				pet.rhythm.awake_until = start + 600
				var emotion := WellbeingSystem.new()
				emotion.begin(pet)
				emotion.add_joy("ball", 12)
				emotion.save_into(pet)
				pet.emotion.at = start
				pet.emotion.zone = 0.0
				pet.emotion.pause_until = start
				emotion.saved_at = start
				var save := {"schema_version": SaveSystem.VERSION, "pet": pet.to_dict()}
				NeedsSystem.catch_up_rhythm(pet, start + elapsed, start + elapsed)
				emotion.catch_up(pet, start + elapsed, start + elapsed)
				fixtures.append({"save": save, "at": start + elapsed, "needs": pet.needs.duplicate(), "resting": pet.resting, "utc": true, "emotion": emotion.label(), "display": _display(pet, emotion, start + elapsed)})
	for elapsed in [0, 30, 59, 60, 61]:
		var start := 100 * 86400.0 + 12 * 3600
		var pet := PetState.create(58, start)
		pet.rhythm.offset_minutes = 0
		var emotion := WellbeingSystem.new()
		emotion.begin(pet)
		emotion.comfort(true)
		emotion.save_into(pet)
		pet.emotion.merge({"at": start, "zone": 0.0, "pause_until": start}, true)
		var save := {"schema_version": SaveSystem.VERSION, "pet": pet.to_dict()}
		NeedsSystem.catch_up_rhythm(pet, start + elapsed, start + elapsed)
		emotion.advance(elapsed, true)
		fixtures.append({"save": save, "at": start + elapsed, "needs": pet.needs.duplicate(), "resting": pet.resting, "utc": true, "emotion": emotion.label()})
	for zone in [-36000, 3600, 32400]:
		for pause in [0, 300, 3600]:
			for elapsed in [-100, 0, 1800, 3600, 86400, 604800]:
				var start := 100 * 86400.0 + 6 * 3600
				var pet := PetState.create(42, start)
				var emotion := WellbeingSystem.new()
				emotion.begin(pet)
				emotion.save_into(pet)
				pet.emotion.at = start
				pet.emotion.zone = zone
				pet.emotion.pause_until = start + pause
				emotion.begin(pet, 0, false)
				var save := {"schema_version": SaveSystem.VERSION, "pet": pet.to_dict()}
				NeedsSystem.catch_up_rhythm(pet, start + elapsed, start + elapsed)
				emotion.catch_up(pet, start + elapsed, start + elapsed)
				fixtures.append({"save": save, "at": start + elapsed, "needs": pet.needs.duplicate(), "resting": pet.resting, "utc": true, "emotion": emotion.label()})
	for minute in [10, 59]:
		for energy in [30.0, 84.0]:
			for elapsed in [-30, 0, 1, 6, 30, 60, 70, 600]:
				var start: float = 100 * 86400.0 + 12 * 3600 + minute * 60
				var pet := PetState.create(59, start)
				pet.needs.energy = energy
				pet.resting = true
				NeedsSystem.begin_manual_nap(pet)
				var save := {"schema_version": SaveSystem.VERSION, "pet": pet.to_dict()}
				NeedsSystem.catch_up_rhythm(pet, start + elapsed, start + elapsed)
				fixtures.append({"save": save, "at": start + elapsed, "needs": pet.needs.duplicate(), "resting": pet.resting, "utc": true})
	# Natural transitions in a saved, off-quarter-hour rhythm, including
	# one second before and at the first return after one and two days.
	for offset: int in [-30,0,30,180]:
		var start := 100 * 86400.0 + 12 * 3600 + offset * 60 + 823
		for elapsed: int in [0,9*3600-1,9*3600,16*3600,86399,86400,36*3600,172799,172800,259200,604800]:
			var pet := PetState.create(51, start)
			pet.rhythm.offset_minutes = offset
			for key in pet.needs: pet.needs[key] = 96.0
			var model := WellbeingSystem.new()
			model.begin(pet)
			model.save_into(pet)
			pet.emotion.merge({"at":start,"zone":0.0,"pause_until":start},true)
			model.saved_at = start
			var save := {"schema_version": SaveSystem.VERSION, "pet":pet.to_dict()}
			var end := start + elapsed
			NeedsSystem.catch_up_rhythm(pet, end, end)
			model.catch_up(pet, end, end)
			var display := _display(pet,model,end)
			fixtures.append({"save":save,"at":end,"needs":pet.needs.duplicate(),"resting":pet.resting,"utc":true,"display":display,"emotion":model.label(),"condition":CareEpisode.kind(pet,end)})
	var output := FileAccess.open(args[0], FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify(fixtures))
	output.close()
	print("Exported %d widget parity fixtures" % fixtures.size())
	quit(0)

func _display(pet: PetState, model: WellbeingSystem, now: float) -> String:
	var s := GameSession.new()
	s.pet = pet
	s.wellbeing = model
	s.writable = true
	s.episode.reconcile(s, now, now)
	var label := s.feeling_label()
	s.free()
	return label
