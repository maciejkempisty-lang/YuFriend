extends RefCounted

const N := preload("res://scripts/systems/neighborhood.gd")
const Growth := preload("res://scripts/systems/social_growth.gd")
const Friends := preload("res://scripts/systems/friend_memories.gd")
const Pair := preload("res://scripts/systems/duo_adventure.gd")
const Trio := preload("res://scripts/systems/pack_round.gd")
const Dev := preload("res://scripts/systems/development.gd")
const Adventures := preload("res://scripts/systems/yard_adventure.gd")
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
var goal_tap := false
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
var cue_sound := ""
var ritual := false
var trio := Trio.new()
# Session-only memory, scoped per friend and cleared when leaving the meeting.
var hiding_memory := {}
var first_check := -1
var excluded := -1
var tricked := false
var hide_origin := -1
const SIGNS := {"figa":"Szukaj wystającego ogonka Figi.", "bruno":"Bruno węszy. Widzisz ślady łap?", "mika":"Mika zerka zza liści.", "luna":"Zaczekaj na ruch ucha Luny."}
var pair := Pair.new()
var casual := false
var saved := false
var assisted_friend := false
var friend_waits := false
var friend_level := 0
var linked := false
var style := {}
var flower := 0
var blossom := 0
var replay_suggestion := ""
var disposition := ""
var response := ""
var ending := -1
var garden_stage := 0
var request_hint := false
var talents := {}
var rescued := false
var team_pace := false
var slowed := false

static func group_game(key: String) -> bool:
	return key in Trio.INTRO or key in Dev.GAMES

static func graded(key: String) -> bool:
	return key in N.games() or key in Growth.GROUP or key in Dev.PLAY

func _cue(id: String) -> void:
	cue_event += 1
	cue_sound = id

func _group_sync() -> void:
	if not trio.sound.is_empty():
		_cue(trio.sound)
		trio.sound = ""
	mistakes = trio.mistakes
	helper = trio.assisted
	calm = trio.calm
	if trio.finished:
		for key in trio.commands:
			if key in PetState.TRICK_KEYS: primary = key
		_enter("praise")

func _pair_sync() -> void:
	if not pair.sound.is_empty():
		_cue(pair.sound)
		pair.sound = ""
	mistakes = pair.mistakes
	helper = pair.guided
	if pair.finished:
		if game == "dance": primary = pair.plan.back()
		_enter("praise")

func offer_help() -> bool:
	return friend_waits and phase in ["rush","free","scent","search","race","pull","imitate","lead"]

func suggestion(p: PetState) -> String:
	if guest not in N.DOGS: return ""
	if p.fatigue >= 50 or p.needs.energy < 40 or p.life.mood == "sleepy": return "roam"
	if mistakes > 0 and (disposition == "sport" or (style.persistent >= 40 and disposition != "close")): return game
	return Growth.Style.choose_game(p,guest,game,int(N.friend(p,guest).get("rounds",0)),true)

func active() -> bool:
	return phase != "" and phase != "result"

func cancel() -> void:
	phase = ""
	owner = ""
	motion = ""
	held = false
	lesson.held = false
	result = ""

static func blocked(s: GameSession, starting := true) -> String:
	if not s.active or s.pet == null or not s.writable or s.suspended: return "Wróć do aktywnej gry."
	if s.is_sleeping() or DailyRhythm.should_sleep(s.pet, s._local_now()): return "Wrócimy do zabawy po drzemce."
	# Natural hunger or a dirty coat may cross the threshold while the
	# player is waiting for praise. Let the current round settle once.
	if starting or not CareEpisode.kind(s.pet).is_empty() or CareEpisode.urgent(s.pet) == "energy":
		var issue := CareEpisode.play_issue(s.pet)
		if not issue.is_empty(): return issue
	if s.in_yard and DailyRhythm.phase(s.pet, s._local_now()) == "night": return "Na dworze już ciemno."
	return ""

func start(s: GameSession, what: String, who: String, gentle := true, command := "", reverse := false, seed_value := 0, unscored := false, second := "", config := {}) -> bool:
	if active() or s.storage == null or not blocked(s).is_empty() or s.busy(false) or (who not in N.ALL and not (what == "custom" and who == "")): return false
	if what == "custom":
		if not Adventures.valid_route(who,config) or not second.is_empty(): return false
	elif group_game(what):
		if who not in N.DOGS or second not in N.DOGS or who == second: return false
	elif not second.is_empty(): return false
	if what == "party" and (command not in N.DOGS or command in [who,second]): return false
	if what == "coach" and "mika" not in [who,second]: return false
	if what == "outing":
		if command.is_empty() and who not in Friends.TALES: return false
		if not command.is_empty() and (command not in Friends.EPISODES or Friends.EPISODES[command].who != who): return false
	if what == "plant" and (who != "gardener" or command not in ["0","1","2"]): return false
	if what not in ["meet", "lesson", "ritual", "story", "roam","plant","outing"] and not N.games().has(what) and not group_game(what): return false
	if what == "story" and (who not in Growth.STORIES or Growth.chapter(s.pet, who) >= 3): return false
	if what != "lesson" and not s.in_yard: return false
	if what == "lesson" and not (s.in_yard or s.training_view_active): return false
	if what == "ritual" and N.level(s.pet, who) < 4: return false
	if what == "lesson" and not N.COMMANDS.has(command) and (command not in PetState.TRICK_KEYS or not TrainingSystem.unlock_reason(s.pet, command).is_empty()): return false
	if (N.games().has(what) or what == "roam") and who not in N.DOGS: return false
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
	first_check = -1
	excluded = -1
	tricked = false
	hide_origin = -1
	helper = false
	primary = ""
	held = false
	result = ""
	used_stay = false
	given = false
	trophy = false
	ritual = what == "ritual"
	pair = Pair.new()
	trio = Trio.new()
	talents = Dev.data(s.pet).get("talents",{}).duplicate()
	rescued = false
	team_pace = who=="figa" and Dev.memory(s.pet,who).has("care")
	slowed = false
	casual = (unscored and graded(game)) or game in ["pack","party","custom","neighbors"]
	saved = false
	replay_suggestion = ""
	friend_level = N.level(s.pet, who)
	linked = friend_level >= 3 or int(Growth.relation(s.pet, who).get("team", 0)) >= 15
	style = Growth.values(s.pet)
	disposition = Growth.Style.dominant(s.pet, who)
	response = Friends.gesture(s.pet,who)
	ending = Friends.path(s.pet,who)
	request_hint = false
	if response == "help" or (guest == "bruno" and ending == 1): linked = true
	assisted_friend = false
	friend_waits = what in N.GAMES and not calm and rng.randf() < (0.18 if linked else 0.4)
	flower = (int(Growth.relation(s.pet,"gardener").get("flower", -1)) + 1) % 3
	if what == "plant":
		flower = int(command)
		var garden := Friends.garden(s.pet)
		garden_stage = int(garden.stage) if garden.get("seed",-1) == flower else 0
		if garden.get("seed",-1) == flower and PersonalitySystem.day_of(s._local_now()) > garden.day:
			garden_stage = mini(2,garden_stage+1)
	level = int(N.record(s.pet, game).level)
	limit = 2 + level
	clue = rng.randi_range(0, 2)
	race_time = 0
	opponent = 0
	lesson = Lesson.new()
	if group_game(game):
		if game in Dev.GAMES:
			var activity := Adventures.new()
			activity.configure(s.pet,game,guest,second,calm,level,rng,command,config)
			if game == "detect": activity.assign_roles(guest, second, swapped)
			trio = activity
		else: trio.setup(s.pet,game,guest,second,calm,level,rng)
		_enter("group")
		_group_sync()
		s.changed.emit()
		return true
	if game in Growth.EXTRAS or game in ["story","roam","outing"]:
		pair.setup(s.pet, game, guest, calm, level, rng, friend_level, command if game == "outing" else "")
		_enter("adventure")
		s.changed.emit()
		return true
	match game:
		"plant": _enter("water")
		"relay":
			if guest == "mika" and (Dev.mentor(s.pet)>=2 or Friends.path(s.pet,"arrival")==1) and not reverse: _play("return_ball","free",1.3)
			elif guest == "figa" and response in ["turn","present"] and not reverse: _play("return_ball","free",1.3)
			else: _enter("greet")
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
			# After the competitive ending, Figa adds one final obstacle.
			if guest == "figa" and ending == 0: limit += 1
			sequence = _distinct(OBSTACLES, 3)
			for i in range(3, limit): sequence.append(OBSTACLES[rng.randi_range(0, 2)])
			_enter("race")
		"lesson":
			lesson.solo = not s.friends_enabled
			lesson.setup(s.pet, command, rng)
			_enter("lesson")
		"ritual":
			match guest:
				"figa","mika": _enter("bow")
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
				"mika":
					if Dev.mentor(s.pet) >= 2: _play("return_ball","bow",1.3)
					else: _enter("bow")
				"post":
					if ending >= 0:
						pair.setup(s.pet, "mail", guest, true, 1, rng, friend_level)
						pair.plan.resize(2)
						_enter("adventure")
					else: _enter("parcel")
				"gardener": _enter("seed")
				"bird":
					if friend_level >= 3: clue += 1
					_enter("song")
				"butterfly": _enter("flower")
				"cat":
					if ending == 0 or Friends.path(s.pet,"lost") == 0: _play("yarn","yarn_back",1.2)
					elif ending == 1: _play("wait","rest",1.2)
					else: _enter("cat")
				"luna": _enter("rest")
				"bruno":
					if response in ["help","present"] or ending == 1:
						sequence = _distinct([0,1,2],2)
						limit = 2
						_enter("scent")
					else: _enter("seed")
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
	request_hint = false
	time = 0
	feedback = ""
	held = false
	goal_tap = false
	pointer = ORIGIN
	motion = ""
	if phase in ["pull", "relax"]: duration = (1.12 if linked else rng.randf_range(0.9, 1.55)) / speed()
	if phase == "search":
		if turn > 0: _next_clue()
		excluded = -1
		_cue("brush")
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
	request_hint = mistakes >= (3 if disposition == "sport" else 2) and not helper and phase in ["race","scent","search","rush","free","pull","relax"]
	feedback = message
	held = false

func mirror_period() -> float:
	return (1.42 if calm else 1.18 - level * 0.09) + (0.25 if guest == "luna" else 0.0) + (0.16 if linked else 0.0)

func speed() -> float:
	if team_pace: return 0.98
	return {"figa": 1.12, "bruno": 1.0, "luna": 0.84, "mika":0.92}.get(guest, 1.0)

func window() -> float:
	return (2.65 - level * 0.25 + (0.20 if linked else 0.0)) / speed()

func race_progress() -> float:
	return clampf(time / window(), 0, 1)

func tug_ready() -> bool:
	return time >= duration and (calm or time <= duration + 0.95 - level * 0.09)

func clue_visible() -> bool:
	if phase == "search" and guest == "luna" and time < 0.85 and excluded < 0: return false
	if talents.get("nose",0) == 3 or calm or helper or guest == "bruno" or linked or not feedback.is_empty(): return true
	return fmod(time, 2.4) < 1.30 - 0.16 * level

func step(delta: float) -> void:
	if not active() or delta <= 0 or phase == "praise": return
	time += delta
	if offer_help() and time < 1.4:
		if (style.empathy >= 55 or disposition == "care" or talents.get("kind",0)==3) and time >= 0.85:
			assisted_friend = true
			friend_waits = false
			feedback = "Już razem! Wracamy do zabawy."
			time = 0
		return
	if offer_help():
		friend_waits = false
		time = 0
	if feedback == "Już razem! Wracamy do zabawy." and time > 0.55: feedback = ""
	match phase:
		"group":
			trio.step(delta)
			_group_sync()
		"adventure":
			pair.step(delta)
			_pair_sync()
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
			if floori(time / 2.4) > floori((time - delta) / 2.4): _cue("brush")

func _move_sequence() -> void:
	if not lesson.done: return
	if lesson.assisted: helper = true
	primary = lesson.command
	_play(Lesson.CLIPS[lesson.key], "next_lesson" if lesson.chain and not lesson.combined else "praise", 1.3)

func touch(event: String, p: Vector2) -> void:
	if not active() or not p.is_finite(): return
	if phase == "group":
		trio.touch(event,p)
		_group_sync()
		return
	if phase == "adventure":
		pair.touch(event, p)
		_pair_sync()
		return
	if event == "cancel":
		hide_origin = -1
		held = false
		goal_tap = false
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
			goal_tap = p.distance_to(GOAL) <= 0.125
		elif event == "move" and p.distance_to(GOAL) > 0.16: goal_tap = false
		if held: pointer = p.clamp(Vector2.ZERO, Vector2.ONE)
		if event == "up" and (held or goal_tap):
			goal_tap = false
			var hit := p.distance_to(GOAL) <= 0.125
			if not hit and held and not rescued and talents.get("reflex",0)==3 and p.distance_to(GOAL)<=0.25:
				rescued = true
				hit = true
			if hit: _pass()
			elif held: _wrong("Wyceluj bliżej obręczy.")
		return
	if phase in ["search", "cover"]:
		if event == "down": hide_origin = bush_at(p)
		if event == "up":
			var hit := bush_at(p)
			if hit >= 0 and hit == hide_origin: choose(str(hit))
			hide_origin = -1
		return
	if event != "up" or p.y < 0.40 or p.y > 0.98: return
	if phase in ["scent", "search", "cover", "flower", "seed"] and p.x >= 0 and p.x <= 1:
		choose(str(clampi(int(p.x * 3), 0, 2)))

static func bush_at(p: Vector2) -> int:
	for i in 3:
		if ((p - Vector2((i+0.5)/3,0.765)) / Vector2(0.113,0.125)).length_squared() <= 1.0: return i
	return -1

func _pass() -> void:
	_play("send", "praise" if used_stay else "rush", 1.1)

func _next_clue() -> void:
	clue = (clue + 1 + rng.randi_range(0, 1)) % 3

func _cycle(next: String, clip: String) -> void:
	turn += 1
	_play(clip, "praise" if turn >= limit else next)

func choose(action: String) -> void:
	if not active() or phase in ["praise", "movie"]: return
	if phase == "group":
		trio.choose(action)
		_group_sync()
		return
	if phase == "adventure":
		if action == "slow":
			slowed = not calm
			pair.calm = true
			calm = true
			helper = true
			pair.guided = true
		else: pair.choose(action)
		_pair_sync()
		return
	if offer_help():
		friend_waits = false
		if action == "rescue":
			time = 0
			assisted_friend = true
			feedback = "Już razem! Wracamy do zabawy."
			return
	if request_hint and action == "guide":
		request_hint = false
		helper = true
		calm = true
		if phase in ["rush","free"]: choose("stay" if phase == "rush" else "go")
		elif phase == "race": choose(sequence[turn])
		elif phase == "scent": choose(str(sequence[turn]))
		elif phase == "search": choose(str(clue))
		else:
			time = duration
			choose(phase)
		return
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
			first_check = hiding_memory.get(guest,-1)
			hiding_memory[guest] = spot
			if first_check >= 0 and first_check != spot: tricked = true
			clue = spot
			places.append(spot)
			_cycle("search", "hide")
			return
		var goal := int(sequence[turn]) if phase == "scent" else clue
		if spot != goal:
			if phase == "search":
				if spot == excluded: return
				excluded = spot
			_wrong("Tu pusto. " + SIGNS[guest] if phase == "search" else "Spójrz jeszcze raz na ślad.")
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
				blossom = spot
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
		"yarn_back":
			if action == "yarn":
				_cue("ball_roll")
				_play("send_yarn","praise",1.0)
		"parcel":
			if action == "sit":
				primary = "sit"
				_play("sit", "accept")
		"accept":
			if action == "take":
				_cue("parcel")
				_play("fetch", "praise")
		"water":
			if action == "water": _play("water", "praise")
		"rest", "cat", "bow":
			if guest=="mika" and ritual and turn==1 and phase=="bow":
				if action in ["paw","bow"]: _play("paw","praise",1.2)
				return
			if action == {"rest": "lie", "cat": "wait", "bow": "bow"}[phase]:
				turn += 1
				_play(action, "bow" if ritual and action == "bow" and turn < 2 else "praise", 1.8 if action != "bow" else 1.0)
		"song":
			if action == "beat":
				_cue("chirp")
				turn += 1
				if turn == clue + 1: _play("bow", "praise")
				else: feedback = "Jeszcze %d." % (clue + 1 - turn)

func caption() -> String:
	if group_game(game): return N.title(game)
	if game == "lesson":
		if phase == "lesson" and lesson.key in Lesson.CASES: return "Która komenda?"
		return lesson.label()
	if game == "outing": return Friends.tale(pair.story_id).title
	if game == "plant": return Friends.FLOWERS[flower]
	if game == "story": return Pair.CHAPTERS[guest][pair.chapter][0]
	if N.games().has(game) or game == "roam": return N.title(game)
	if ritual: return N.RITUALS[guest]
	return N.NAMES.get(guest, "Spotkanie")

func hint() -> String:
	if phase == "group": return trio.prompt()
	if phase == "adventure": return pair.prompt()
	if request_hint: return "Przechyla główkę. Pokażesz jej ten ruch?"
	if guest=="mika" and ritual and phase=="bow" and turn==1: return "Mika już czeka. Teraz łapka!"
	if guest == "mika" and phase == "bow": return "Mika obserwuje Cię przy płocie. Pokaż jej ukłon."
	if guest == "mika" and phase == "movie" and motion == "return_ball": return "Mika sama przyniosła piłkę!"
	if rescued and phase == "movie" and motion == "send": return "Jeszcze zdążyła! Złapała piłkę w ostatniej chwili."
	if phase == "movie" and motion == "return_ball": return "Figa oddaje piłkę. Zaczynasz!"
	if phase == "movie" and motion == "yarn": return "Kot sam przyniósł kłębek!"
	if phase == "yarn_back": return "Potocz kłębek z powrotem do kota."
	if phase == "rest" and guest == "cat": return "Kot już podszedł. Połóżmy się obok."
	if phase == "scent" and guest == "bruno" and response == "help": return "Bruno się odwdzięcza. Wskazuje trop łapką!"
	if offer_help(): return N.NAMES[guest] + " gubi rytm. Pomóż albo graj dalej."
	if not feedback.is_empty() and not (phase in ["pull", "relax"] and tug_ready()) and not (phase == "race" and race_progress() >= 0.4): return feedback
	if phase == "lesson":
		if not lesson.solo and guest == "bird" and lesson.key == "stay" and lesson.hint.is_empty(): return "Ptak przysiadł na płocie. Zaczekajmy w miejscu."
		return lesson.prompt()
	if phase == "result": return result
	if phase == "race": return "%s · %d/%d · %s" % ["Spokojnie" if calm else "W zielonym pasie", turn + 1, limit, {"jump": "Skocz!", "left": "W lewo", "right": "W prawo"}[sequence[turn]]]
	if phase == "watch": return "Zapamiętaj · %d/%d · %s" % [shown + 1, sequence.size(), TrainingSystem.LABELS[sequence[shown]]]
	if phase == "lead": return "Twój pokaz · wybierz ruch %d z %d" % [index + 1, limit]
	if phase == "movie" and motion.begins_with("copy_"): return "%s powtarza · %s" % [N.NAMES[guest], TrainingSystem.LABELS[primary]]
	if phase == "imitate" and talents.get("memory",0)==3: return "Pamiętam! Teraz · " + TrainingSystem.LABELS[sequence[index]]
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
		"search": SIGNS.get(guest, "Sprawdź krzak."),
		"cover": "Schowaj Glorię. " + ("Najpierw sprawdzi " + ["lewy","środkowy","prawy"][hiding_memory[guest]] + " krzak." if guest in hiding_memory else "Wybierz krzak."),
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
	if not blocked(s, false).is_empty() or s.storage == null or s.storage.path != save_path: return false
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
	var previous := N.level(p, guest) if not guest.is_empty() else 0
	if s.in_yard and not guest.is_empty(): N.meet(p, guest, local, game)
	var report := ""
	var scored := not casual and graded(game)
	var group := group_game(game)
	var day := PersonalitySystem.day_of(local)
	var deeds := _decisions()
	if group:
		for id in trio.dogs.slice(2):
			N.meet(p,id,local,game)
			Growth.record(p,id,local,game,"rest" if trio.rested else "together",false,0)
		var friends := ", ".join(trio.names)
		p.remember("group_" + game, N.title(game),friends + " · " + trio.keepsake)
		if trio.playful: p.remember("pack_playful","Podwórkowe wygłupy",friends + " · " + trio.funny_moment)
	if scored:
		var rec := N.record(p, game)
		var d := N.data(p)
		if not d.has("records"): d.records = {}
		var grade := maxi(1, 5 - mini(4, mistakes))
		if game == "balloon" and not calm:
			var balloon := trio as Adventures
			grade = mini(grade, maxi(1, roundi(5.0*balloon.longest/balloon.plan.size())))
		if helper: grade = mini(grade, 3)
		if calm and game in ["rope", "race"]: grade = mini(grade, 4)
		var next := clampi(level + (1 if grade >= 4 else (-1 if grade <= 2 else 0)), 1, 3)
		d.records[game] = {"plays": mini(PetState.MAX_EVENT_COUNT, int(rec.plays) + 1), "best": maxi(int(rec.best), grade), "level": next}
		trophy = grade > rec.best
		report = "%d/5 · %s" % [grade, "nowy rekord" if trophy else "razem z przyjacielem"]
		if game == "balloon":
			var best_rally := int(rec.get("rally",0))
			var series := (trio as Adventures).longest
			d.records[game].rally = best_rally if calm else maxi(series, best_rally)
			if not calm: report += " · Seria %d · rekord %d" % [series,d.records[game].rally]
		if game == "race" and not calm: report = "%d/5 · %.1f s · %s" % [grade, race_time, "Wygrana!" if race_time <= opponent else "Drugi pies był szybszy."]
		if not group: p.remember("park_" + game, N.title(game), "Pierwsza wspólna runda · " + N.NAMES[guest])
	elif game == "outing":
		report = Friends.finish(p,pair.story_id,pair.branch,PersonalitySystem.day_of(local))
	elif game == "plant":
		Friends.plant(p,flower,PersonalitySystem.day_of(local))
		report = Friends.garden_text(p)
	elif game == "story":
		report = "Rozdział %d/3 · %s" % [pair.chapter+1, Growth.STORIES[guest]]
		if guest == "post" and pair.chapter == 2: report = "Gwiazdka z paczki czeka w swobodnej zabawie!"
	elif casual or game == "roam": report = "Miła chwila razem · bez punktów"
	elif game == "ritual":
		p.remember("ritual_" + guest, N.RITUALS[guest], "To już nasz zwyczaj.")
	if s.in_yard and not guest.is_empty():
		var event := "first" if previous == 0 else "together"
		if used_stay or (game == "lesson" and primary == "stay"): event = "turn"
		if mistakes > 0: event = "retry"
		if assisted_friend or pair.helped: event = "help"
		if trio.rested or pair.rested or (guest == "luna" and game in ["meet","ritual"]): event = "rest"
		if game in ["meet", "ritual"]:
			if guest == "bird" and p.remember("bird_feather", "Piórko na trawie", "Po wspólnej melodii przy płocie zostało błękitne piórko."):
				report = "Piórko trafiło do albumu!"
			if guest == "butterfly":
				var color: String = ["kremowy", "różowy", "błękitny"][blossom]
				if p.remember("butterfly_flower_" + str(blossom), "Motyl na łące", "Motyl pokazał nam " + color + " kwiatek."):
					report = "Nowe odkrycie · " + color + " kwiatek"
		Growth.record(p, guest, local, game, event, swapped or pair.lead, flower, "" if deeds.is_empty() else deeds[0])
	elif game == "lesson" and not helper:
		Growth.grow(p, PersonalitySystem.day_of(local), ["confident","persistent"] if lesson.combined else ["persistent"])
	if s.in_yard:
		var players := trio.dogs.slice(1) if group else [guest]
		var won := scored and mistakes == 0 and not helper and (game != "race" or calm or race_time <= opponent)
		for person in players:
			Dev.remember_round(p, person, day, game, deeds, won, players.size()>1)
		var traits := Dev.observe(p,day,deeds,guest,players[1] if players.size()>1 else "",game != "outing")
		if not traits.is_empty(): Growth.grow(p,day,traits)
	if game == "lesson" or scored:
		var eligible := now - float(p.social.last_reward_at) >= TouchPlaySystem.REWARD_INTERVAL
		# Lessons have the ordinary fatigue cost. Games share the play cooldown.
		if game == "lesson" or eligible:
			p.social.last_reward_at = now
			if scored: s._note("play", false)
			if group:
				for key in trio.commands:
					if key in N.COMMANDS: N.learn(p, key, not helper and mistakes == 0, false)
			var detail := _training(s, local)
			if not detail.is_empty(): report = detail if report.is_empty() else report + " · " + detail
		else: report += " · przerwa w nagrodach"
		# A second completed round is still company, even without points.
		s.wellbeing.shared_time("club", 6.0 if eligible or game == "lesson" else 0.0)
		var key: String = {"triangle":"ball","scouts":"cups","course":"yard_course","band":"freestyle","picnic":"cups2","blanket":"tug","rope": "tug", "relay": "ball", "race": "timed_course", "seek": "cups", "trail": "cups", "baton": "yard_course", "disc": "frisbee", "dig": "cups", "chase": "tag", "dance": "freestyle", "mail": "training"}.get(game, "training")
		if game in Dev.PLAY: key = game
		SharedActivities.record(p, key, now, not s.in_yard)
	if game in ["roam","story","outing","plant"] or casual:
		SharedActivities.rest_after(p, now)
		s.wellbeing.shared_time("club")
	if game == "lesson" and helper: report += " · z pomocą"
	if report.is_empty(): report = N.describe(p, guest)
	elif not guest.is_empty() and N.level(p, guest) > previous: report += " · " + N.LEVELS[N.level(p, guest)]
	# Queue one short demonstration only after an actual game with Figa.
	if game=="seek" and guest=="figa" or (game in ["detect","balloon"] and "figa" in trio.dogs):
		preload("res://scripts/systems/bobik_memory.gd").set_story(p,"trick")
	if not s.commit_action(before, "Nie udało się zapisać spotkania."):
		result = "Błąd zapisu. Postępy pozostały bez zmian."
		trophy = false
		return false
	saved = true
	result = report
	if game == "seek" and tricked: result += " · Zmiana kryjówki zmyliła trop!"
	if game in ["detect","balloon"]:
		var reaction := (trio as Adventures).reaction()
		if not reaction.is_empty(): result += " · " + reaction
	if game in N.games():
		replay_suggestion = suggestion(p)
		if replay_suggestion == game and mistakes > 0: result += " · Spróbuję jeszcze raz!"
	s.sound_requested.emit("success")
	s.changed.emit()
	return true

func _decisions() -> Array:
	var list := trio.deeds.duplicate()
	if game == "outing":
		var path: Array = Friends.tale(pair.story_id).paths[pair.branch]
		list.append({"sport":"brave","lead":"lead","close":"rest","care":"share","explore":"trail","joke":"cheer"}[path[3]])
		if pair.story_id == "lesson": list.append("teach")
	if game == "relay" and not helper and not rescued: list.append("pass")
	if game == "mirror" and not helper: list.append("lead" if swapped else "copy")
	if game in ["trail","dig","scouts"] and not helper: list.append("trail")
	if game == "dance" and not helper: list.append("beat")
	if game == "disc" and not helper: list.append("pass")
	if game == "race" and not calm: list.append("brave")
	if game=="neighbors" and trio.watch_only: return []
	if game == "roam" and pair.action in ["sit","paw"]: list.append("lead")
	if pair.rested or (guest=="luna" and game in ["ritual","meet"]): list.push_front("rest")
	if list.is_empty() and group_game(game) and game!="neighbors": list.append("rest" if trio.rested else ("cheer" if trio.playful else "lead"))
	if used_stay: list.push_front("wait")
	if mistakes > 0 and not (trio.free_mode or game=="roam"): list.push_front("retry")
	if slowed: list.push_front("slow")
	if assisted_friend or pair.helped: list.push_front("help")
	return list
