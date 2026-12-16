extends RefCounted

const N := preload("res://scripts/systems/neighborhood.gd")
const Lesson := preload("res://scripts/systems/academy_lesson.gd")
const MIRROR := ["sit", "bow", "paw", "spin", "lie"]
const OBSTACLES := ["jump", "left", "right"]
const ORIGIN := Vector2(0.35, 0.75)
const GOAL := Vector2(0.64, 0.71)
const SECTIONS := ["Lewo", "Środek", "Prawo"]
var rng := RandomNumberGenerator.new()
var owner := ""
var save_path := ""
var game := ""
var guest := ""
var phase := ""
var after := ""
var feedback := ""
var motion := ""
var duration := 0.0
var time := 0.0
var turn := 0
var limit := 3
var mistakes := 0
var level := 1
var sequence: Array = []
var index := 0
var shown := 0
var clue := 0
var calm := true
var held := false
var pointer := ORIGIN
var helper := false
var primary := ""
var lesson := Lesson.new()
var result := ""
var swapped := false
var places: Array = []
var used_stay := false
var given := false
var race_time := 0.0
var opponent := 0.0
var trophy := false
var cue_event := 0
var ritual := false

func active() -> bool:
	return phase != "" and phase != "result"

func cancel() -> void:
	phase = ""
	owner = ""
	motion = ""
	held = false
	lesson.held = false
	result = ""

static func blocked(s: GameSession) -> String:
	if not s.active or s.pet == null or not s.writable or s.suspended: return "Wróć do aktywnej gry."
	if s.is_sleeping() or DailyRhythm.should_sleep(s.pet, s._local_now()): return "Wrócimy do zabawy po drzemce."
	if not CareEpisode.kind(s.pet).is_empty(): return CareEpisode.refusal(s.pet)
	if s.pet.needs.energy < 28 or s.pet.fatigue >= 75: return "Najpierw chwila odpoczynku."
	if s.pet.needs.fullness < 25: return "Najpierw coś do jedzenia."
	if s.in_yard and DailyRhythm.phase(s.pet, s._local_now()) == "night": return "Na dworze już ciemno."
	return ""

func start(s: GameSession, what: String, who: String, gentle := true, command := "", reverse := false, seed_value := 0) -> bool:
	if active() or s.storage == null or not blocked(s).is_empty() or s.busy(false) or who not in N.ALL: return false
	if what not in ["meet", "lesson", "ritual"] and not N.GAMES.has(what): return false
	if what != "lesson" and not s.in_yard: return false
	if what == "lesson" and not (s.in_yard or s.training_view_active): return false
	if what == "ritual" and N.level(s.pet, who) < 4: return false
	if what == "lesson" and not N.COMMANDS.has(command) and (command not in PetState.TRICK_KEYS or not TrainingSystem.unlock_reason(s.pet, command).is_empty()): return false
	if N.GAMES.has(what) and who not in N.DOGS: return false
	if seed_value == 0: rng.randomize()
	else: rng.seed = seed_value
	s._cancel_invitation()
	s._cancel_motion()
	s.player_activity()
	s.activity = "club"
	s.activity_left = 0
	owner = s.pet.pet_id
	save_path = s.storage.path
	guest = who
	game = what
	calm = gentle
	swapped = reverse
	turn = 0
	index = 0
	shown = 0
	time = 0
	mistakes = 0
	sequence.clear()
	places.clear()
	helper = false
	primary = ""
	held = false
	result = ""
	used_stay = false
	given = false
	trophy = false
	ritual = what == "ritual"
	level = int(N.record(s.pet, game).level)
	limit = 2 + level
	clue = rng.randi_range(0, 2)
	race_time = 0
	opponent = 0
	lesson = Lesson.new()
	match game:
		"relay": _enter("greet")
		"mirror":
			limit = mini(5, level + 1)
			if not swapped: sequence = _distinct(MIRROR, limit)
			_enter("lead" if swapped else "watch")
		"trail":
			limit = 3
			for i in limit: sequence.append(rng.randi_range(0, 2))
			_enter("scent")
		"seek":
			limit = 2 + level
			_enter("cover" if swapped else "search")
		"rope":
			limit = 5
			_enter("pull")
		"race":
			sequence = _distinct(OBSTACLES, 3)
			for i in range(3, limit): sequence.append(OBSTACLES[rng.randi_range(0, 2)])
			_enter("race")
		"lesson":
			lesson.setup(s.pet, command, rng)
			_enter("lesson")
		"ritual":
			match guest:
				"figa": _enter("bow")
				"luna": _enter("rest")
				"post":
					lesson.setup(s.pet, "five", rng)
					lesson.chain = false
					_enter("lesson")
				"bruno":
					limit = 2
					sequence = _distinct([0, 1, 2], limit)
					_enter("scent")
				"cat": _enter("cat")
				"gardener": _enter("water")
				"butterfly": _enter("flower")
				"bird":
					clue = 2
					_enter("song")
		"meet":
			match guest:
				"post": _enter("parcel")
				"gardener": _enter("seed")
				"bird": _enter("song")
				"butterfly": _enter("flower")
				"cat": _enter("cat")
				"luna": _enter("rest")
				"bruno": _enter("seed")
				_: _enter("bow")
	s.changed.emit()
	return true

func _distinct(pool: Array, count: int) -> Array:
	var copy := pool.duplicate()
	var out := []
	for i in count: out.append(copy.pop_at(rng.randi_range(0, copy.size() - 1)))
	return out

func _enter(p: String) -> void:
	phase = p
	time = 0
	feedback = ""
	held = false
	pointer = ORIGIN
	motion = ""
	if phase in ["pull", "relax"]: duration = rng.randf_range(0.9, 1.55)
	if phase == "search": cue_event += 1
	if phase == "watch":
		shown = 0
		index = 0

func _play(clip: String, next: String, seconds := 0.78) -> void:
	_enter("movie")
	motion = clip
	duration = seconds
	after = next

func fraction() -> float:
	return clampf(time / maxf(0.001, duration), 0, 1)

func _wrong(message: String) -> void:
	mistakes += 1
	feedback = message
	held = false

func mirror_period() -> float:
	return (1.42 if calm else 1.18 - level * 0.09) + (0.25 if guest == "luna" else 0.0)

func speed() -> float:
	return {"figa": 1.12, "bruno": 1.0, "luna": 0.84}.get(guest, 1.0)

func window() -> float:
	return (2.65 - level * 0.25) / speed()

func race_progress() -> float:
	return clampf(time / window(), 0, 1)

func tug_ready() -> bool:
	return time >= duration and (calm or time <= duration + 0.95 - level * 0.09)

func clue_visible() -> bool:
	if calm or helper or guest == "bruno" or not feedback.is_empty(): return true
	return fmod(time, 2.4) < 1.30 - 0.16 * level

func step(delta: float) -> void:
	if not active() or delta <= 0 or phase == "praise": return
	time += delta
	match phase:
		"movie":
			if time >= duration:
				if after == "echo":
					_play("copy_" + primary, "praise" if index == limit else "lead", mirror_period())
					return
				if after == "next_lesson": lesson.continue_chain(rng)
				_enter("lesson" if after == "next_lesson" else after)
		"watch":
			if time >= mirror_period():
				shown += 1
				time = 0
				if shown >= sequence.size(): _enter("imitate")
		"race":
			race_time += delta
			if not calm and time > window():
				_wrong("Za późno. Spróbuj jeszcze raz przy chorągiewce.")
				time = 0
		"pull", "relax":
			if not calm and time > duration + 0.95 - level * 0.09:
				_wrong("Poczekaj na zielony sygnał. Powtórz wymianę.")
				phase = "pull"
				time = 0
		"lesson": lesson.advance(delta)
		"search":
			if floori(time / 2.4) > floori((time - delta) / 2.4): cue_event += 1

func _move_sequence() -> void:
	if not lesson.done: return
	if lesson.assisted: helper = true
	primary = lesson.command
	_play(Lesson.CLIPS[lesson.key], "next_lesson" if lesson.chain and not lesson.combined else "praise", 1.3)

func touch(event: String, p: Vector2) -> void:
	if not active() or not p.is_finite(): return
	if event == "cancel":
		held = false
		lesson.release(p, true)
		return
	if phase == "lesson":
		if event == "down": lesson.press(p)
		elif event == "move": lesson.move(p)
		elif event == "up" and lesson.release(p): _move_sequence()
		return
	if phase == "pass":
		if event == "down":
			held = p.distance_to(ORIGIN) <= 0.135
		if held: pointer = p.clamp(Vector2.ZERO, Vector2.ONE)
		if event == "up":
			var hit := p.distance_to(GOAL) <= 0.125
			if hit: _pass()
			elif held: _wrong("Wyceluj bliżej obręczy.")
		return
	if event != "up" or p.y < 0.40 or p.y > 0.98: return
	if phase in ["scent", "search", "cover", "flower", "seed"] and p.x >= 0 and p.x <= 1:
		choose(str(clampi(int(p.x * 3), 0, 2)))

func _pass() -> void:
	_play("send", "praise" if used_stay else "rush", 1.1)

func _next_clue() -> void:
	clue = (clue + 1 + rng.randi_range(0, 1)) % 3

func _cycle(next: String, clip: String) -> void:
	turn += 1
	_play(clip, "praise" if turn >= limit else next)

func choose(action: String) -> void:
	if not active() or phase in ["praise", "movie"]: return
	if action == "help" and phase in ["search", "scent", "race", "pull", "relax"]:
		helper = true
		calm = true
		feedback = "Bez pośpiechu. Podpowiedź zostaje."
		return
	if phase == "lesson":
		if lesson.choose(action): _move_sequence()
		return
	if phase in ["scent", "search", "cover", "flower", "seed"] and action in ["0", "1", "2"]:
		var spot := int(action)
		if phase == "cover":
			clue = spot
			places.append(spot)
			_cycle("search", "hide")
			return
		var goal := int(sequence[turn]) if phase == "scent" else clue
		if spot != goal:
			_wrong("Posłuchaj i spójrz, gdzie drżą liście." if phase == "search" else "Spójrz jeszcze raz na ślad.")
			time = 0
			return
		match phase:
			"scent":
				places.append(spot)
				_cycle("scent", "sniff")
			"search":
				places.append(spot)
				_cycle("cover", "found")
			"flower":
				turn += 1
				_play("spin" if ritual else "bow", "flower" if ritual and turn < 2 else "praise")
			"seed": _play("sniff", "water" if guest == "gardener" else "praise")
		_next_clue()
		return
	match phase:
		"greet":
			if action in ["bow", "sit"]:
				var first := (action == "bow") != swapped
				_play(action, "rush" if first else "free")
		"rush", "free":
			if action not in ["stay", "go"]: return
			if phase == "rush" and action == "stay":
				used_stay = true
				primary = "stay"
				_play("stay", "praise" if given else "free", 1.35)
			elif phase == "free" and action == "go": _play("fetch", "bring", 0.86)
			else: _wrong("Teraz kolej drugiego pieska." if phase == "rush" else "Teraz nasza kolej. Biegnij!")
		"bring":
			if action == "come":
				given = true
				_play("come", "pass")
		"pass":
			if action == "assist":
				helper = true
				_pass()
		"lead":
			if action in MIRROR and action not in sequence:
				sequence.append(action)
				primary = action
				index += 1
				_play(action, "echo", 1.0)
		"imitate":
			if action == "replay":
				helper = true
				_enter("watch")
			elif action in MIRROR:
				if action != sequence[index]:
					_wrong("Spróbuj „%s”. Powtarzamy tylko ten krok." % TrainingSystem.LABELS[sequence[index]])
					return
				index += 1
				primary = action
				_play(action, "praise" if index == sequence.size() else "imitate", 0.96)
		"race":
			if action not in OBSTACLES: return
			if action != sequence[turn]:
				_wrong("Spójrz na kierunek strzałki lub płotek.")
				time = 0
			elif not calm and race_progress() < 0.52:
				_wrong("Za wcześnie. Zaczekaj na zielony pas.")
				time = 0
			else:
				opponent += window() * (0.78 / speed())
				_cycle("race", action)
		"pull", "relax":
			if action not in ["pull", "relax"]: return
			if action != phase or not tug_ready():
				_wrong("Zaczekaj na sygnał. Najpierw pociągnij, potem poluzuj.")
				phase = "pull"
				time = 0
			elif phase == "pull": _enter("relax")
			else: _cycle("pull", "tug")
		"parcel":
			if action == "sit":
				primary = "sit"
				_play("sit", "accept")
		"accept":
			if action == "take": _play("fetch", "praise")
		"water":
			if action == "water": _play("water", "praise")
		"rest", "cat", "bow":
			if action == {"rest": "lie", "cat": "wait", "bow": "bow"}[phase]:
				turn += 1
				_play(action, "bow" if ritual and action == "bow" and turn < 2 else "praise", 1.8 if action != "bow" else 1.0)
		"song":
			if action == "beat":
				turn += 1
				if turn == clue + 1: _play("bow", "praise")
				else: feedback = "Jeszcze %d." % (clue + 1 - turn)

func caption() -> String:
	if game == "lesson":
		if phase == "lesson" and lesson.key in Lesson.CASES: return "Która komenda?"
		return lesson.label()
	if N.GAMES.has(game): return N.GAMES[game]
	if ritual: return N.RITUALS[guest]
	return N.NAMES.get(guest, "Spotkanie")

func hint() -> String:
	if not feedback.is_empty() and not (phase in ["pull", "relax"] and tug_ready()) and not (phase == "race" and race_progress() >= 0.4): return feedback
	if phase == "lesson":
		if guest == "bird" and lesson.key == "stay" and lesson.hint.is_empty(): return "Ptak przysiadł na płocie. Zaczekajmy w miejscu."
		return lesson.prompt()
	if phase == "result": return result
	if phase == "race": return "%s · %d/%d · %s" % ["Spokojnie" if calm else "W zielonym pasie", turn + 1, limit, {"jump": "Skocz!", "left": "W lewo", "right": "W prawo"}[sequence[turn]]]
	if phase == "watch": return "Zapamiętaj · %d/%d · %s" % [shown + 1, sequence.size(), TrainingSystem.LABELS[sequence[shown]]]
	if phase == "lead": return "Twój pokaz · wybierz ruch %d z %d" % [index + 1, limit]
	if phase == "movie" and motion.begins_with("copy_"): return "%s powtarza · %s" % [N.NAMES[guest], TrainingSystem.LABELS[primary]]
	if phase == "imitate": return "Teraz razem · ruch %d z %d" % [index + 1, sequence.size()]
	if ritual and phase == "bow" and turn == 1: return "I jeszcze jeden ukłon, jak zawsze!"
	if phase == "song": return "Ptak podskoczył przy płocie. Wystukaj tyle razy, ile widzisz nut."
	if phase in ["pull", "relax"]: return "%d/%d · %s" % [turn + 1, limit, ("Pociągnij!" if phase == "pull" else "Poluzuj!") if tug_ready() else "Poczekaj na zielony sygnał…"]
	if phase == "movie": return {"stay": "Zostań! Teraz kolej drugiego pieska.", "send": "Piłka wędruje do przyjaciela.", "come": "Wracamy razem.", "fetch": "Mam!", "tug": "Udana wymiana.", "found": "Tu jesteś!", "hide": "Teraz szuka przyjaciel.", "sniff": "Mamy trop!", "water": "Sadzonka podlana."}.get(motion, "Świetnie, razem!")
	return {
		"greet": "Jak odpowiemy na zaproszenie do zabawy?",
		"rush": "Drugi pies rusza do piłki. Co zrobimy?",
		"free": "Piłka jest wolna. Drugi pies czeka.",
		"bring": "Mamy piłkę. Zawołaj pieska do siebie.",
		"pass": "Przeciągnij piłkę do obręczy albo dotknij celu.",
		"scent": "Podążaj za śladem łapki · %d/%d" % [turn + 1, limit],
		"search": "Za którym krzakiem poruszają się liście?",
		"cover": "Teraz schowaj pieska. Przyjaciel będzie szukać.",
		"parcel": "Najpierw spokojne powitanie listonosza.",
		"accept": "Odbierz paczkę z rąk listonosza.",
		"rest": "Luna kładzie się w cieniu. Odpocznijmy obok.",
		"water": "Teraz podlejmy młodą sadzonkę.",
		"cat": "Poczekaj spokojnie, aż kot sam podejdzie.",
		"bow": "Figa robi ukłon. Zaproś ją do zabawy.",
		"seed": "Znajdź nasiona pod złotym listkiem." if guest == "gardener" else "Bruno wyczuł smakołyk. Szukaj złotego listka.",
		"flower": "Wskaż kwiatek, nad którym zatrzymał się motyl.",
		"praise": "Udało się! Pochwal pieska, aby zakończyć."
	}.get(phase, "")

func allowed(s: GameSession) -> bool:
	if not blocked(s).is_empty() or s.storage == null or s.storage.path != save_path: return false
	if owner != s.pet.pet_id or s.activity != "club": return false
	return s.in_yard or (game == "lesson" and s.training_view_active)

func abort(s: GameSession) -> void:
	cancel()
	if s.activity == "club":
		s.activity = "idle"
		s.activity_left = 0

func advance(s: GameSession, delta: float) -> void:
	if not active(): return
	if not allowed(s):
		abort(s)
		s.changed.emit()
		return
	step(delta)

func _training(s: GameSession, local: float) -> String:
	var p := s.pet
	var text := ""
	if primary in PetState.TRICK_KEYS and TrainingSystem.unlock_reason(p, primary).is_empty():
		# The player has already performed this guided task in the scene.
		var trial := TrainingSystem.new()
		var tired := p.fatigue >= 50
		PracticeSystem.sync(p, local)
		if trial.begin(p, primary, true).ok:
			trial.advance(trial.time_left)
			var reward := trial.reward(p, "praise", local)
			if reward.ok:
				s.record_training_start(true, tired)
				s._note("reward_praise")
				var bonus := PracticeSystem.record(p, primary, local)
				DailyAdventure.record(p, "trick", local)
				text = "%s · %d%%" % [TrainingSystem.LABELS[primary], roundi(p.skills[primary].mastery)]
				if bonus: text += " · +2 więzi"
				if game == "lesson":
					var rank := N.learn(p, primary, not helper, lesson.combined)
					text += " · " + str(N.STAGES[maxi(0, rank - 1)])
				return text
	if game == "lesson" and primary in N.COMMANDS:
		var step_now := N.learn(p, primary, not helper, lesson.combined)
		p.fatigue = minf(100, p.fatigue + 12)
		NeedsSystem.change(p, {"contact": 4, "energy": -2})
		s.record_training_start(helper, p.fatigue - 12 >= 50)
		s._note("reward_praise")
		BondLevels.add(p, 1.0, local)
		return "%s · %s" % [N.COMMANDS[primary], N.STAGES[maxi(0, step_now - 1)]]
	NeedsSystem.change(p, {"play": 8, "contact": 4, "energy": -2})
	BondLevels.add(p, 0.35, local)
	return ""

func praise(s: GameSession) -> bool:
	if phase != "praise" or not allowed(s): return false
	phase = "result"
	s.activity = "idle"
	var p := s.pet
	var before := p.to_dict()
	var local := s._local_now()
	var now := Time.get_unix_time_from_system()
	var previous := N.level(p, guest)
	if s.in_yard: N.meet(p, guest, local, game)
	var report := ""
	if game in N.GAMES:
		var rec := N.record(p, game)
		var d := N.data(p)
		if not d.has("records"): d.records = {}
		var grade := maxi(1, 5 - mini(4, mistakes))
		if helper: grade = mini(grade, 3)
		if calm and game in ["rope", "race"]: grade = mini(grade, 4)
		var next := clampi(level + (1 if grade >= 4 else (-1 if grade <= 2 else 0)), 1, 3)
		d.records[game] = {"plays": mini(PetState.MAX_EVENT_COUNT, int(rec.plays) + 1), "best": maxi(int(rec.best), grade), "level": next}
		trophy = grade > rec.best
		report = "%d/5 · %s" % [grade, "nowy rekord" if trophy else "razem z przyjacielem"]
		if game == "race" and not calm: report = "%d/5 · %.1f s · %s" % [grade, race_time, "Wygrana!" if race_time <= opponent else "Drugi pies był szybszy."]
		p.remember("park_" + game, N.GAMES[game], "Pierwsza wspólna runda · " + N.NAMES[guest])
	elif game == "ritual":
		p.remember("ritual_" + guest, N.RITUALS[guest], "To już nasz zwyczaj.")
	if game == "lesson" or game in N.GAMES:
		var eligible := now - float(p.social.last_reward_at) >= TouchPlaySystem.REWARD_INTERVAL
		# Lessons have the ordinary fatigue cost. Games share the play cooldown.
		if game == "lesson" or eligible:
			p.social.last_reward_at = now
			var detail := _training(s, local)
			if not detail.is_empty(): report = detail if report.is_empty() else report + " · " + detail
			s.wellbeing.shared_time("club")
		else: report += " · przerwa w nagrodach"
		var key: String = {"rope": "tug", "relay": "ball", "race": "timed_course", "seek": "cups", "trail": "cups"}.get(game, "training")
		SharedActivities.record(p, key)
	if game == "lesson" and helper: report += " · z pomocą"
	if report.is_empty(): report = N.describe(p, guest)
	elif N.level(p, guest) > previous: report += " · " + N.LEVELS[N.level(p, guest)]
	if not s.commit_action(before, "Nie udało się zapisać spotkania."):
		result = "Błąd zapisu. Postępy pozostały bez zmian."
		trophy = false
		return false
	result = report
	s.sound_requested.emit("success")
	s.changed.emit()
	return true
