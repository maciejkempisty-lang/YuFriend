class_name TodayPlan
extends RefCounted

# A read-only view over existing progress, never another daily checklist or save.
static func suggestions(pet: PetState, local_seconds: float) -> Array[Dictionary]:
	var condition := CareEpisode.kind(pet)
	if pet.resting:
		var label := DailyRhythm.sleep_label(pet, local_seconds) if DailyRhythm.should_sleep(pet, local_seconds) else "Krótka drzemka. Możesz dać mi jeszcze chwilę."
		return [
			{"id": "wake", "title": "Czas na sen", "detail": label, "button": "Obudź"},
			{"id": "album", "title": "Wasze wspomnienia", "detail": "Zajrzyj do Albumu w czasie drzemki.", "button": "Otwórz Album"},
		]
	if DailyRhythm.phase(pet, local_seconds) == "night":
		return [
			{"id": "rest", "title": "Spokojny wieczór", "detail": "Pora odpocząć. Wspólne zabawy mogą poczekać.", "button": "Czas odpocząć"},
			{"id": "album", "title": "Wasze wspomnienia", "detail": "Możesz zajrzeć do Albumu, gdy piesek śpi.", "button": "Otwórz Album"},
		]
	if not condition.is_empty():
		var request := CareEpisode.request(pet)
		return [
			{"id": "together", "title": "Chwila z pieskiem", "detail": request[0], "action": request[1], "button": request[2] if not request[1].is_empty() else "Do pieska"},
			{"id": "album", "title": "Wasze wspomnienia", "detail": "Możesz zajrzeć do wspólnego Albumu.", "button": "Otwórz Album"},
		]
	var state := DailyAdventure.view(pet, local_seconds)
	var result: Array[Dictionary] = []
	for task in DailyAdventure.PLANS[int(state.day) % DailyAdventure.PLANS.size()]:
		result.append({"id": task, "title": {"garden": "Zajrzyjcie do ogródka", "trick": "Chwila ze sztuczką", "treasure": "Zapachy i skarby"}[task],
			"detail": "Miła chwila już za Wami. Powtórka? Tylko jeśli chcecie." if task in state.done else {"garden": "Posadź, podlej lub obejrzyj roślinę.", "trick": "Wybierz dowolną sztuczkę i nagródź pieska.", "treasure": "Powęszcie przy krzakach lub zajrzyjcie do piaskownicy."}[task],
			"button": "Do treningu" if task == "trick" else ("Do ogródka" if task == "garden" else "Poszukajmy")})
	# One occasional suggestion, with no quota, bonus or additional progress.
	var favorite := SharedActivities.favorite(pet)
	if int(state.day) % 2 == 0 and not SharedActivities.quiet(pet) and not DailyRhythm.quiet(pet, local_seconds) and not DailyRhythm.should_sleep(pet, local_seconds) and pet.needs.energy >= 45 and pet.needs.fullness > 25 and pet.needs.hygiene > 25 and pet.fatigue < 75:
		var game := "agility" if favorite == "timed_course" else favorite
		if game in ["ball", "tug", "cups", "cups2", "tag", "frisbee", "freestyle", "bubbles", "agility"] and ActivityAccess.requirement(pet, game).is_empty():
			result.append({"id": "play/" + game, "title": "Ulubiona zabawa", "detail": "Może znowu " + str(SharedActivities.LABELS[favorite]) + "?", "button": "Pobawmy się"})
	result.append({"id": "together", "title": "Po prostu razem", "detail": "Pogłaszcz pieska lub popatrz, jak odpoczywa. Bez zadań.", "button": "Do pieska"})
	return result
