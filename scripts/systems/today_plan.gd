class_name TodayPlan
extends RefCounted

# A read-only view over existing progress, never another daily checklist or save.
static func suggestions(pet: PetState, local_seconds: float, wellbeing: WellbeingSystem = null, in_yard := false) -> Array[Dictionary]:
	if pet.resting:
		var label := DailyRhythm.sleep_label(pet, local_seconds) if DailyRhythm.should_sleep(pet, local_seconds) else "Krótka drzemka. Możesz dać mi jeszcze chwilę."
		return [
			{"id": "wake", "title": "Czas na sen", "detail": label, "button": "Obudź"},
			{"id": "album", "title": "Wasze wspomnienia", "detail": "Zajrzyj do Albumu w czasie drzemki.", "button": "Otwórz Album"},
		]
	var first := CareEpisode.priority(pet)
	var album := {"id": "album", "title": "Wasze wspomnienia", "detail": "Możesz zajrzeć do wspólnego Albumu.", "button": "Otwórz Album"}
	if not first.is_empty():
		var request: Array = CareEpisode.request(pet) if first == "care" else CompanionVoice.NEEDS[first]
		return [{"id": "together", "title": "Chwila z pieskiem", "detail": CompanionVoice.condition_detail(pet), "action": request[1], "button": request[2] if not request[1].is_empty() else "Do pieska"}, album]
	if DailyRhythm.phase(pet, local_seconds) == "night":
		return [{"id": "rest", "title": "Spokojny wieczór", "detail": "Pora odpocząć. Wspólne zabawy mogą poczekać.", "button": "Czas odpocząć"}, album]
	var lonely := wellbeing.misses_company() if wellbeing != null else float(pet.emotion.get("lonely", 0)) >= WellbeingSystem.LONGING_AFTER
	if lonely:
		return [{"id": "together", "title": "Chwila razem", "detail": "Mam ochotę być blisko Ciebie.", "action": "sit", "button": "Posiedź ze mną"}, album]
	var state := DailyAdventure.view(pet, local_seconds)
	var result: Array[Dictionary] = []
	for task in DailyAdventure.PLANS[int(state.day) % DailyAdventure.PLANS.size()]:
		if task == "treasure":
			result.append({"id": "play/detect", "title": "Detektywi zapachów", "detail": "Sprawdźcie trop z dwójką przyjaciół.", "button": "Poszukajmy"})
			continue
		result.append({"id": task, "title": {"garden": "Zajrzyjcie do ogródka", "trick": "Chwila ze sztuczką", "treasure": "Zapachy i skarby"}[task],
			"detail": "Miła chwila już za Wami. Powtórka? Tylko jeśli chcecie." if task in state.done else {"garden": "Posadź, podlej lub obejrzyj roślinę.", "trick": "Wybierz dowolną sztuczkę i nagródź pieska.", "treasure": "Powęszcie przy krzakach lub zajrzyjcie do piaskownicy."}[task],
			"button": "Do treningu" if task == "trick" else ("Do ogródka" if task == "garden" else "Poszukajmy")})
	# One occasional suggestion, with no quota, bonus or additional progress.
	var favorite := SharedActivities.favorite(pet, ["frisbee", "timed_course"] if in_yard else ["ball", "cups", "cups2", "tug", "freestyle"])
	if int(state.day) % 2 == 0 and not SharedActivities.quiet(pet) and not DailyRhythm.quiet(pet, local_seconds) and not DailyRhythm.should_sleep(pet, local_seconds) and pet.needs.energy >= 45 and pet.needs.fullness > 25 and pet.needs.hygiene > 25 and pet.fatigue < 75:
		var game := "agility" if favorite == "timed_course" else favorite
		if not in_yard and game == "ball": game = "passes"
		if not game.is_empty() and (not in_yard or ActivityAccess.requirement(pet, game).is_empty()):
			result.append({"id": "play/" + game, "title": "Ulubiona zabawa", "detail": "Może znowu " + str(SharedActivities.LABELS[favorite]) + "?", "button": "Pobawmy się"})
	result.append({"id": "together", "title": "Po prostu razem", "detail": "Pogłaszcz pieska lub popatrz, jak odpoczywa. Bez zadań.", "button": "Do pieska"})
	return result
