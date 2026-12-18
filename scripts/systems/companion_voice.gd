class_name CompanionVoice
extends RefCounted

# A presentation of real game state: no new needs, rewards or invented events.
const QUIET_SECONDS := 45.0
const NEED_LIMIT := 40.0
const NEEDS := {
	"fullness": ["Burczy mi w brzuchu. Zjemy coś?", "feed", "Nakarm"],
	"energy": ["Oczka mi się kleją. Czas na drzemkę.", "rest", "Drzemka"],
	"hygiene": ["Przydałoby się trochę czesania…", "clean", "Wyczesz"],
	"play": ["Mam ochotę na wspólną zabawę!", "play", "Pobaw się"],
	"contact": ["Posiedzisz ze mną? Mam ochotę na spokojne głaski.", "cuddle", "Przytul"]
}
const INVITATIONS := {
	"ball": ["Rzucisz mi piłkę? Już czekam!", "Rzuć piłkę"],
	"tug": ["Chwycisz drugi koniec liny?", "Chwyć linę"],
	"cups": ["Schowaj smakołyk. Spróbuję go znaleźć!", "Schowaj"],
	"cuddle": ["Posiedzisz ze mną?", "Przytul"]
}
const THOUGHTS := {
	"calm": ["Lubię te nasze spokojne chwile.", "pet", "Pogłaszcz"],
	"playful": ["A gdyby tak jeszcze chwilę się pobawić?", "play", "Pobaw się"],
	"cuddly": ["Najlepsze miejsce? Blisko Ciebie.", "pet", "Pogłaszcz"],
	"sleepy": ["Może we śnie dogonię tę piłkę…", "rest", "Drzemka"],
	"curious": ["Ciekawe, co słychać za oknem…", "window", "Do okna"]
}
const QUIRKS := {
	"sock_collector": "Skarpetki pachną prawie jak przytulanie.",
	"ball_guard": "Moja piłka. Pilnuję jej nawet jednym okiem.",
	"window_watch": "Za oknem zawsze jest coś do wypatrzenia.",
	"door_listener": "Każdy szelest za drzwiami ma swoją historię.",
	"toy_sorter": "Każda zabawka powinna mieć swoje miejsce.",
	"bed_circles": "Jeszcze kółeczko i legowisko będzie idealne.",
	"happy_wiggle": "Czasem radość nie mieści się w samym ogonie.",
	"brush_lean": "Szczotka za uszkiem… to jest przyjemne.",
	"meal_sniff": "Najpierw powąchać. To ważna część posiłku.",
	"sun_napper": "Plamka słońca to prawie drugie legowisko.",
	"head_tilter": "A jeśli przechylę głowę, lepiej zrozumiem?",
	"dream_runner": "We śnie mam chyba jeszcze szybsze łapki."
}
const MEMORIES := {
	"feed": "Pamiętam naszą pierwszą wspólną miskę.",
	"rest": "Pamiętam pierwszą drzemkę w tym domu.",
	"pet": "Nasze pierwsze głaski… od tego się zaczęło.",
	"clean": "Pamiętam nasze pierwsze spokojne czesanie.",
	"play": "Nasza pierwsza zabawa trafiła do albumu!",
	"first_come": "Pamiętasz pierwsze udane „przyjdź”?",
	"first_sit": "Pamiętasz nasze pierwsze udane „siad”?",
	"first_paw": "Pamiętasz pierwszą łapkę podaną na komendę?",
	"learned_come": "Tyle ćwiczeń „przyjdź”. Znamy się coraz lepiej.",
	"learned_sit": "Nasze ćwiczenia „siad” przyniosły efekty!",
	"learned_paw": "Podawanie łapki idzie nam coraz pewniej.",
	"touch_play_ball": "Pamiętasz naszą pierwszą zabawę piłką?",
	"touch_play_tug": "Pierwsze przeciąganie liny jest w albumie.",
	"touch_play_cups": "Pamiętasz naszą pierwszą zabawę w szukanie?"
}

var _contact_elapsed := 0.0
var _context := ""
var _quiet_left := QUIET_SECONDS
var _quiet_index := 0

func describe(game: GameSession, visible_delta: float = 0.0) -> Dictionary:
	if game.pet == null: return {}
	var pet := game.pet
	if game.is_sleeping():
		return _line("activity", DailyRhythm.sleep_label(pet, game._local_now()) if game.scheduled_sleep else "Ciii… zbieram siły na kolejne przygody.", "rest", "Obudź", game)
	if game.sleep_warning:
		return _line("activity", "Za chwilę samodzielnie pójdę spać. Po pobudce dam znać.", "", "", game)
	if game.busy():
		var text: String = {
			"feed": "Mniam! Teraz pora na jedzenie.",
			"clean": "O tak… jeszcze trochę za uszkiem.",
			"happy": "Ale było miło! Jeszcze chwilka…"
		}.get(game.activity, "Jeszcze chwilka…")
		if game.activity == "approach":
			text = {"feed": "Już idę do miski!", "rest": "Już idę do legowiska.",
				"touch_ball": "Biegnę po piłkę!"}.get(game._pending_action, "Już biegnę!")
		return _line("activity", text, "", "", game)
	var urgent := game.care_before_company()
	if not urgent.is_empty() and CareEpisode.priority(pet) != "care":
		if pet.care_episode.get("prolonged",false) and not CareEpisode.kind(pet).is_empty():
			var first: Array = NEEDS[urgent]
			return _line("care", condition_detail(pet), first[1], first[2], game)
		if game.wake_report_left > 0:
			var report := wake_report(game)
			return _line("wake", report.text, report.action, report.label, game)
		var words: Array = NEEDS[urgent]
		return _line("need", words[0], words[1], words[2], game)
	if not CareEpisode.kind(pet).is_empty():
		var care := _care_response(game)
		return _line("care", care.text, care.action, care.label, game)
	# A real invitation can satisfy low play or contact. Keep its accept/later
	# buttons ahead of generic thoughts about the very same need.
	if not game.invitation.is_empty():
		var kind: String = game.invitation.kind
		if kind == "friend":
			return _line("invitation", InitiativeSystem.invitation_text(pet, kind), "invite:friend", "Odwiedź", game)
		var words: Array = YardInvitations.WORDS[kind] if YardInvitations.WORDS.has(kind) else INVITATIONS[kind]
		var text: String = words[0]
		if game.invitation.get("follow_up", false):
			text = InitiativeSystem.FOLLOW_UP[kind][0]
		elif game.invitation.get("delivered", false):
			text = "Mam piłkę! Rzucisz?" if kind == "ball" else "Mam linę! Chwycisz drugi koniec?"
		return _line("invitation", text, "invite:" + kind, words[1], game)
	if SharedActivities.quiet(pet):
		return _line("thought", "Dobrze mi po naszej wspólnej chwili. Teraz trochę odpocznę.", "", "", game)
	if InitiativeSystem.resting_after_offer(pet):
		return _line("thought", "Zajmę się przez chwilę swoimi sprawami.", "", "", game)
	if not game.in_yard and game.wellbeing.lonely_seconds >= WellbeingSystem.SAD_AFTER and game.wellbeing.reunion_left > 0:
		return _line("need", "Tęskniłam. Możemy chwilę posiedzieć albo się pobawić.", "care:sit", "Posiedź ze mną", game)
	if game.wake_report_left > 0:
		var report := wake_report(game)
		return _line("wake", report.text, report.action, report.label, game)
	if game.wellbeing.misses_company():
		_contact_elapsed += maxf(0, visible_delta)
		# A short invitation followed by a quiet interval; render refreshes do not advance it.
		if fposmod(_contact_elapsed, 180.0) < 30:
			var playful := not DailyRhythm.quiet(pet, game._local_now()) and game.wellbeing.score() >= 35 and float(pet.needs.energy) >= 60 and pet.fatigue < 40 and game.play_readiness().is_empty()
			var recent_play := -INF
			for key in game.wellbeing.rewards:
				if key == "play" or str(key).begins_with("round_") or key in ["timed_course", "yard_course"]:
					recent_play = maxf(recent_play, float(game.wellbeing.rewards[key].at))
			playful = playful and game.wellbeing.awake_seconds - recent_play >= 1200
			return _line("need", "Pobawimy się razem przez chwilę?" if playful else "Brakuje mi wspólnych chwil. Przytulisz mnie?", "play" if playful else "cuddle", "Pobaw się" if playful else "Przytul", game)
		return _line("thought", "Lubię być blisko Ciebie.", "", "", game)
	else: _contact_elapsed = 0
	if game.wellbeing.reunion_left > 0:
		return _line("thought", "Miło Cię znowu widzieć! Posiedzisz ze mną?", "cuddle", "Przytul", game)
	if WellbeingSystem.state(game.wellbeing.score()) == 0:
		var words: Array = NEEDS[game.wellbeing.lowest_part()]
		return _line("need", words[0], words[1], words[2], game)
	# Exhaustion prevents play even when the play meter is the lowest one.
	var need := "energy" if float(pet.needs.energy) < 28 or pet.fatigue >= 75 else ""
	var lowest := NEED_LIMIT
	if need.is_empty():
		for key in PetState.NEED_KEYS:
			if float(pet.needs[key]) < lowest:
				need = key
				lowest = float(pet.needs[key])
	if not need.is_empty():
		var words: Array = NEEDS[need]
		return _line("need", words[0], words[1], words[2], game)
	var memories: Array = []
	for entry in pet.journal:
		if MEMORIES.has(entry.key):
			memories.append({"kind": "memory", "text": MEMORIES[entry.key], "action": "album", "label": "Zobacz album"})
			if memories.size() == 3: break
	var mood: String = pet.life.get("mood", "calm")
	var context := str([pet.pet_id, mood, pet.life.discovered, memories, BondLevels.heart(pet)])
	if context != _context:
		_context = context
		_quiet_index = 0
		_quiet_left = QUIET_SECONDS
	var words: Array = THOUGHTS.get(mood, THOUGHTS.calm)
	if game.in_yard and mood == "curious":
		words = ["Tyle tu zapachów! Kto tędy przebiegał?", "", ""]
	var quiet: Array = memories.slice(0, 1)
	quiet.append({"kind": "thought", "text": words[0], "action": words[1], "label": words[2]})
	for quirk in pet.life.discovered:
		var line: String = "Ciekawe, co się dzieje za płotem…" if game.in_yard and quirk == "window_watch" else QUIRKS[quirk]
		quiet.append({"kind": "thought", "text": line, "action": "", "label": ""})
	if BondLevels.heart(pet) >= 2:
		quiet.append({"kind": "thought", "text": BondLevels.thought(pet), "action": "pet", "label": "Pogłaszcz"})
	quiet.append_array(memories.slice(1))
	_quiet_left -= maxf(0, visible_delta)
	if _quiet_left <= 0:
		_quiet_index = (_quiet_index + 1) % quiet.size()
		_quiet_left = QUIET_SECONDS
	var selected: Dictionary = quiet[_quiet_index % quiet.size()]
	return _line(selected.kind, selected.text, selected.action, selected.label, game)

func _line(kind: String, text: String, action: String, label: String, game: GameSession) -> Dictionary:
	var enabled := game.writable and not game.suspended
	if game.in_yard and action in ["feed", "clean"]:
		action = "home"
		label = "Wróć do domu"
	if action == "album": enabled = not game.suspended
	elif action == "cuddle": enabled = enabled and game.can_pet()
	elif action == "play": enabled = enabled and game.play_readiness().is_empty()
	elif action != "pet" and float(game.cooldowns.get(action, 0)) > 0: enabled = false
	return {"kind": kind, "text": text, "action": action, "label": label, "enabled": enabled}

static func condition_detail(pet: PetState) -> String:
	var first := CareEpisode.priority(pet)
	if first == "care": return CareEpisode.summary(pet)
	if first.is_empty(): return ""
	var action: String = {"fullness": "Chcę coś zjeść.", "hygiene": "Wyczeszesz mnie?", "energy": "Potrzebuję odpoczynku."}[first]
	match CareEpisode.kind(pet):
		CareEpisode.SAD: return "Smutno mi. " + action
		CareEpisode.WEAK: return "Opadłam z sił. " + action
		CareEpisode.SICK: return "Lek już dostałam. " + action
	return str(NEEDS[first][0])

static func _care_response(game: GameSession) -> Dictionary:
	var care := CareEpisode.request(game.pet)
	if game.in_yard and care[1] in ["water", "blanket", "medicine"]:
		return {"text": care[0], "action": "home", "label": "Wróć do domu"}
	return {"text": care[0], "action": "" if care[1] == "" else "care:" + str(care[1]), "label": care[2]}

static func wake_report(game: GameSession) -> Dictionary:
	var pet := game.pet
	var priorities: Array = ["fullness", "hygiene", "play", "contact"]
	priorities.sort_custom(func(a: String, b: String): return float(pet.needs[a]) < float(pet.needs[b]))
	var texts: PackedStringArray = []
	var action := ""
	var label := ""
	var urgent := game.care_before_company()
	var condition := CareEpisode.kind(pet)
	if CareEpisode.priority(pet) == "care":
		return _care_response(game)
	if not urgent.is_empty() and not condition.is_empty() and pet.care_episode.get("prolonged",false):
		return {"text":condition_detail(pet),"action":NEEDS[urgent][1],"label":NEEDS[urgent][2]}
	if not urgent.is_empty():
		texts.append({"energy": "Potrzebuję odpocząć.", "fullness": "Chcę coś zjeść.", "hygiene": "Czas na czesanie."}[urgent])
		action = NEEDS[urgent][1]
		label = NEEDS[urgent][2]
	if YardRoutines.due(game) and not DailyRhythm.quiet(pet, game._local_now()):
		texts.append("Potrzebuję wyjść.")
		if action.is_empty():
			action = "outing" if game.in_yard else "yard"
			label = "Na potrzebę" if game.in_yard else "Na podwórko"
	for key in priorities:
		if key == urgent or float(pet.needs[key]) >= 60 or texts.size() >= 2: continue
		if key == "play" and not condition.is_empty(): continue
		texts.append({"fullness": "Chcę coś zjeść.", "hygiene": "Czas na czesanie.", "play": "Pobawimy się?", "contact": "Chcę głaski."}[key])
		if action.is_empty():
			action = NEEDS[key][1]
			label = NEEDS[key][2]
	var greeting := "Już nie śpię!"
	if game.wellbeing.misses_company():
		greeting += " Tęskniłam za Tobą."
		if action.is_empty():
			texts.append("Przytulisz mnie?")
			action = "cuddle"
			label = "Przytul"
	elif texts.is_empty():
		texts.append("Wszystko w porządku. Pobędziemy razem?")
	return {"text": greeting + " " + " ".join(texts), "action": action, "label": label}
