class_name SkillPlaySystem
extends TouchPlaySystem

const EXTRA := ["tag", "cups2", "frisbee", "freestyle", "bubbles", "passes", "leaves", "socks"]
const VARIANTS := {"tug_alt": "tug", "tag_alt": "tag", "bubbles_alt": "bubbles"}
const LABELS := {"socks": "Skarpetki do pary!", "leaves": "Hop w liście!", "passes": "Trzy podania", "tug_alt": "Psotna lina", "tag_alt": "Berek z nawrotem", "bubbles_alt": "Bańki na boki", "tag": "Berek z zabawką", "cups2": "Kubki · śledź smakołyk", "frisbee": "Frisbee", "freestyle": "Psi freestyle", "bubbles": "Bańki mydlane"}
const DANCE_CLIPS := {"sit": "sit_down", "paw": "give_paw", "lie": "lie_down", "bow": "play_bow", "spin": "spin", "roll": "roll"}
const WARM_UP := {"tilt": "Przechyl głowę", "wag": "Zamerdaj"}
signal home_sound(key: String)
const MODES := ["Spokojnie", "Wyzwanie", "Mistrz"]
const HomeScores := preload("res://scripts/systems/home_scores.gd")
var socks := preload("res://scripts/systems/sock_play.gd").new()
var biscuits := preload("res://scripts/systems/home_cups.gd").new()
var rope := preload("res://scripts/systems/home_tug.gd").new()
var difficulty := 0
var home_mood := ""
var home_best := {}
var home_record_failed := false

var trail := preload("res://scripts/systems/scent_trail.gd").new()
var alternate := false
var eliminated := -1
var drill := false
var streak := 0
var best_streak := 0
var last_throw := {}
var last_miss := {}
var passes := preload("res://scripts/systems/three_passes.gd").new()
var bubbles := BubblePlay.new()
var leaves := preload("res://scripts/systems/leaf_play.gd").new()
var dance_skills: Array[String] = []
var dance_notes: Array[String] = []
var dance_grades: Array[int] = []
var dance_index := 0
var dance_combo := 0
var dance_best_combo := 0
var dance_last_clip := "idle"
var dance_action_at := -10.0

static func known_dance_skills(pet: PetState) -> Array[String]:
	var result: Array[String] = []
	for key in DANCE_CLIPS:
		if float(pet.skills[key].mastery) >= 50: result.append(key)
	return result

func dance_label(key: String) -> String:
	return WARM_UP.get(key, TrainingSystem.LABELS.get(key, ""))

func dance_duration() -> float: return dance_notes.size() * (2.5 if home_round else 5.0)
func dance_note_time(index: int) -> float: return 1.5 + index * 2.5 if home_round else 3.0 + index * 5.0
func max_steps() -> int:
	return 4 if dance_skills.size() < 3 else (8 if dance_skills.size() < 5 else 12)

func set_dance(count: int, finale := "") -> void:
	if kind != "freestyle" or phase != "ready" or count not in [4, 8, 12] or count > max_steps(): return
	dance_notes.clear()
	dance_grades.clear()
	var choices: Array[String] = []
	for i in count:
		if choices.is_empty(): choices.assign(dance_skills)
		var index := _rng.randi_range(0, choices.size() - 1) if dance_skills.size() > 2 else 0
		if choices.size() > 1 and i > 0 and choices[index] == dance_notes.back():
			index = (index + 1) % choices.size()
		dance_notes.append(choices[index])
		choices.remove_at(index)
		dance_grades.append(-1)
	if finale in dance_skills:
		if dance_notes[-2] == finale and dance_notes.back() != finale: dance_notes[-2] = dance_notes.back()
		dance_notes[-1] = finale

func dance_listening() -> bool:
	return phase == "dance" and dance_index < dance_notes.size() and total >= dance_note_time(dance_index) - (0.4 if home_round else 0.75)

func record_key() -> String:
	if playful: return "tug_alt"
	if alternate: return kind + "_alt"
	# Historical sections correspond to 4, 8 and 12 tricks. Keep those
	# records when the same routines play at the faster indoor tempo.
	if kind == "freestyle":
		if "wag" in dance_skills: return "freestyle_warmup"
		return "freestyle_%d" % (dance_notes.size() * 5)
	return kind

func uses_skill_record() -> bool:
	return kind in EXTRA or (home_round and kind == "cups")

func display_name() -> String:
	if home_round and kind == "cups": return "Trop smakołyka"
	if home_round and kind == "cups2": return "Sprytne kubki"
	return label(record_key() if alternate or playful else kind)

func dance_clip() -> String:
	return dance_last_clip if total - dance_action_at < (1.45 if home_round else 2.5) else "idle"

var clock_left := 45.0
var total := 0.0
var score := 0
var rounds := 0
var stars := 0
var assisted := false
var level := 0
var slots: Array[int] = [0, 1, 2]
var swap_a := 0
var swap_b := 1
var swaps_left := 0
var swap_duration := 0.7
var tag_x := 0.5
var tag_from := 0.5
var tag_target := 0.8
const DISC_PERFECT := 0.08
const DISC_CATCH := 0.18
const JUMP_PEAK := 0.30
const MIN_THROW := 0.12
const MAX_POWER := 0.85
const THROW_FROM := Vector2(0.18, 0.435)
var disk_power := 0.5
var disk_loft := 0.0
var throws: Array[int] = []
var prior_tap := -1.0
var throw_preview := false
var jumped := false
var jump_at := 0.0
var shot_score := 0
var feedback := ""
var result_time := 0.0
var wind := 0.0
var caught := false
var catch_at := 0.0
var feint_next := false
var tag_offers := 0
var best_record: Dictionary = {}

func catch_progress() -> float: return 0.68 + wind * 0.085

func disk_position_at(t: float) -> Vector2:
	# A gliding disc loses lift towards the end. Preview, flight and practice
	# all use the same normalized trajectory, independent of the frame rate.
	t = clampf(t, 0, 1)
	var arc := sin(t * PI)
	# Reserve room above a high catch for the head and the score strip.
	var lift := 0.065 + 0.046 * disk_power + 0.052 * disk_loft
	return Vector2(
		lerpf(THROW_FROM.x, 0.55 + 0.40 * disk_power, t) + wind * 0.07 * arc,
		THROW_FROM.y - lift * arc + 0.365 * pow(t, 6)
	)

func disk_attached() -> bool:
	return caught and phase in ["flight", "land", "result"]


static func label(game: String) -> String:
	return LABELS.get(game, InitiativeSystem.LABELS.get(game, game))

static func memory_key(game: String) -> String:
	return "cups" if game == "cups2" else ("ball" if game in ["tag", "frisbee", "freestyle", "bubbles", "passes"] else game)

func start(game: String, seed_value: int = 0) -> bool:
	if game not in EXTRA: return super.start(game, seed_value)
	if game == "freestyle" and dance_skills.is_empty(): return false
	var next_level := mini(level + 1, 4) if kind == "cups2" and game == kind and success else 0
	reset()
	kind = game
	if seed_value == 0: _rng.randomize()
	else: _rng.seed = seed_value
	clock_left = 45.0
	total = 0
	score = 0
	rounds = 0
	stars = 0
	assisted = false
	level = next_level
	slots.assign([0, 1, 2])
	tag_x = 0.5
	tag_from = tag_x
	tag_target = 0.8
	feedback = ""
	result_time = 0
	caught = false
	wind = _rng.randf_range(-1, 1)
	if game == "frisbee": wind *= 0.25
	feint_next = false
	tag_offers = 0
	phase = {"socks": "ready", "leaves": "gather", "passes": "aim", "tag": "run", "cups2": "show", "frisbee": "aim", "freestyle": "ready", "bubbles": "ready"}[game]
	if game == "leaves": leaves.start(seed_value if seed_value != 0 else _rng.randi_range(1, 2147483647))
	if game == "bubbles": bubbles.start(wind)
	if game == "passes": passes.start(_rng)
	if game == "freestyle":
		dance_index = 0
		dance_combo = 0
		dance_best_combo = 0
		dance_last_clip = "idle"
		dance_action_at = -10
		set_dance(4)
	if game == "cups2":
		treat_cup = _rng.randi_range(0, 2)
		swaps_left = 3 + level
		swap_duration = 0.7 - level * 0.08
	return true

func is_home_match() -> bool:
	return home_round and kind in ["tug", "cups2", "socks"]

func prepare_home(mode := 0, mood := "") -> void:
	home_round = true
	if kind == "cups":
		trail = preload("res://scripts/systems/scent_trail.gd").new()
	elif is_home_match():
		home_mood = mood
		set_mode(mode)

func set_mode(mode: int) -> void:
	if not is_home_match() or held or rounds or tug_round or phase not in ["show", "ready", "pull", "demo_pull"]: return
	difficulty = clampi(mode, 0, 2)
	if kind == "cups2":
		biscuits = preload("res://scripts/systems/home_cups.gd").new()
		biscuits.start(self)
	elif kind == "socks":
		socks = preload("res://scripts/systems/sock_play.gd").new()
		socks.start(self)
	else:
		var tapping := rope.tap
		rope = preload("res://scripts/systems/home_tug.gd").new()
		rope.tap = tapping
		rope.start(self)

func set_alternate() -> void:
	if kind == "tug": round_timing(true)
	elif kind == "bubbles": bubbles.start(wind, true)
	elif kind == "tag": tag_target = 0.2 if _rng.randi_range(0, 1) else 0.8
	else: return
	alternate = true

func select_cups(stage: int) -> void:
	if kind == "cups2" and phase in ["show", "ready"] and rounds == 0 and not held:
		level = clampi(stage, 0, 4)
		swaps_left = 3 + level
		swap_duration = 0.7 - level * 0.08
		if is_home_match(): set_mode(difficulty)

func small_hint() -> void:
	if is_home_match() and kind == "cups2":
		biscuits.hint(self)
		return
	if kind != "cups2" or phase != "guess" or assisted or eliminated != -1: return
	eliminated = (treat_cup + _rng.randi_range(1, 2)) % 3
	held = false

func jump_target() -> float:
	return flight_duration() * catch_progress() - JUMP_PEAK

func jump_grade(at: float) -> int:
	var error := absf(at - jump_target()) / flight_duration()
	return 2 if error <= DISC_PERFECT else (1 if error <= DISC_CATCH else 0)

func _aim_disc(point: Vector2) -> void:
	var drag := point - _press_point
	throw_preview = point.is_finite() and drag.length() >= MIN_THROW
	if throw_preview:
		disk_power = clampf(drag.length(), 0.15, MAX_POWER)
		disk_loft = clampf(-drag.y / 0.45, -1.0, 1.0)

func _release_disc(point: Vector2, cancelled: bool) -> void:
	# Only a press on the field arms a throw. Track the captured finger even
	# outside the dialog, but never turn an OS cancellation into a throw.
	if not cancelled and point.is_finite():
		if phase == "aim" and point.distance_to(_press_point) >= MIN_THROW:
			if not throw_preview: _aim_disc(point)
			_begin_flight()
		elif phase == "flight" and _valid_point(point) and point.distance_to(_press_point) < 0.10:
			cue()
	throw_preview = false

func jump_hint() -> String:
	if not jumped: return "Spróbuj skoczyć. Dotknij boiska lub „Skacz!”"
	if shot_score == 2: return "Idealny chwyt!"
	if shot_score == 1: return "Złapany! Spróbuj odrobinę " + ("później." if jump_at < jump_target() else "wcześniej.")
	return "Za wcześnie. Zaczekaj chwilę." if jump_at < jump_target() else "Za późno. Skocz wcześniej."

func _begin_flight() -> void:
	held = false
	jumped = false
	jump_at = 0.0
	shot_score = 0
	caught = false
	catch_at = 0.0
	phase = "flight"
	elapsed = 0

func repeat_throw(shot: Dictionary) -> void:
	if kind != "frisbee" or phase != "aim" or shot.is_empty(): return
	drill = true
	wind = shot.wind
	disk_power = shot.power
	disk_loft = shot.get("loft", 0.0)
	prior_tap = shot.get("tap", -1.0)
	phase = "practice"

func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0 or phase == "result": return
	if is_home_match():
		if kind == "cups2": biscuits.advance(self, delta)
		elif kind == "socks": socks.advance(self, delta)
		else: rope.advance(self, delta)
		return
	if kind == "leaves":
		leaves.advance(delta)
		if leaves.phase == "done":
			rounds = leaves.earned.size()
			stars = leaves.earned.count(true)
			score = leaves.points
			if rounds == 3: _finish(true)
		return
	if home_round and kind == "cups":
		trail.advance(self, delta)
		return
	if kind == "cups2" and phase == "ready": return
	if kind not in EXTRA:
		super.advance(delta)
		return
	if kind == "passes":
		if phase == "aim": passes.aim_time += delta
		total += delta
		if phase == "return" and passes.advance(delta):
			rounds += 1
			if passes.hit: score += 1
			if rounds == 3:
				stars = score
				_finish(score > 0)
			else:
				passes.next()
				phase = "aim"
		if total >= 90 and phase == "aim": _finish(false)
		return
	if kind == "frisbee" and phase == "practice": return
	if kind == "bubbles":
		if phase == "ready": return
		bubbles.advance(delta)
		total = bubbles.elapsed
		score = bubbles.score
		if bubbles.finished:
			stars = 3 if score >= 10 else (2 if score >= 6 else (1 if score > 0 else 0))
			_finish(score > 0)
		return
	if kind == "freestyle":
		if phase == "ready": return
		total = minf(dance_duration(), total + delta)
		while dance_index < dance_notes.size() and total > dance_note_time(dance_index) + 0.4:
			_dance_judge(0)
		if total >= dance_duration():
			stars = 3 if score == dance_notes.size() * 2 else (2 if score >= dance_notes.size() else (1 if score > 0 else 0))
			_finish(score > 0)
		return
	# Small bounded steps keep boundary events independent of frame rate.
	var left := minf(delta, 91)
	while left > 0 and phase != "result":
		var step := minf(left, 0.02)
		left -= step
		total += step
		elapsed += step
		if kind == "tag":
			clock_left = maxf(0, 45 - total)
			if clock_left <= 0:
				stars = score
				_finish(score > 0)
			elif phase == "run":
				tag_x = lerpf(tag_from, tag_target, smoothstep(0, 1, elapsed / 1.8))
				if elapsed >= 1.8:
					tag_offers += 1
					phase = "feint" if feint_next else "bow"
					elapsed = 0
			elif phase == "feint" and elapsed >= 0.35: _tag_run()
			elif phase == "bow" and elapsed >= 1.5: _tag_run()
		elif kind == "cups2":
			if phase == "show" and elapsed >= 1.4: _next_swap()
			elif phase == "shuffle" and elapsed >= swap_duration:
				var old := slots[swap_a]
				slots[swap_a] = slots[swap_b]
				slots[swap_b] = old
				swaps_left -= 1
				if swaps_left > 0: _next_swap()
				else:
					phase = "guess"
					elapsed = 0
			elif phase == "hint" and elapsed >= 1.2:
				phase = "guess"
				elapsed = 0
		elif kind == "frisbee":
			if phase == "flight" and jumped and shot_score > 0 and not caught and elapsed >= jump_at + JUMP_PEAK:
				caught = true
				catch_at = jump_at + JUMP_PEAK
			if phase == "flight" and elapsed >= flight_duration():
				feedback = jump_hint()
				held = false
				throws.append(shot_score)
				last_throw = {"wind": wind, "power": disk_power, "loft": disk_loft, "tap": jump_at if jumped else -1.0}
				if shot_score == 0: last_miss = last_throw
				streak = streak + 1 if shot_score > 0 else 0
				best_streak = maxi(best_streak, streak)
				score += shot_score
				rounds += 1
				phase = "land"
				elapsed = 0
			elif phase == "land" and elapsed >= 0.9:
				if drill: _finish(shot_score > 0)
				elif rounds >= 5:
					stars = 3 if score >= 8 else (2 if score >= 5 else (1 if score > 0 else 0))
					_finish(score > 0)
				else:
					phase = "aim"
					caught = false
					jumped = false
					disk_loft = 0.0
					disk_power = 0.5
					wind = _rng.randf_range(-1, 1) * minf(1, 0.25 * (rounds + 1))
					elapsed = 0
		# A forgotten open round never runs indefinitely.
		if total >= 90 and phase != "result":
			throw_preview = false
			stars = 0
			_finish(false)

func _tag_run() -> void:
	tag_from = tag_x
	tag_target = 0.2 if tag_x > 0.5 else 0.8
	if alternate:
		if absf(tag_x - 0.5) > 0.15: tag_target = 0.5
		else: tag_target = 0.2 if _rng.randi_range(0, 1) else 0.8
	# A feint can never follow another feint; the first invitation is genuine.
	feint_next = false if phase == "feint" or tag_offers == 0 else _rng.randf() < 0.3
	phase = "run"
	elapsed = 0

func _next_swap() -> void:
	# Always move the treat at least once. Never undo a swap immediately.
	var stationary := (3 - swap_a - swap_b + _rng.randi_range(1, 2)) % 3
	if swaps_left == 3 + level: stationary = (treat_cup + _rng.randi_range(1, 2)) % 3
	swap_a = (stationary + _rng.randi_range(1, 2)) % 3
	swap_b = 3 - stationary - swap_a
	phase = "shuffle"
	elapsed = 0

func cup_point(id: int) -> Vector2:
	if is_home_match() and kind == "cups2": return biscuits.point(self, id) / biscuits.FIELD
	if kind != "cups2": return super.cup_point(id)
	var slot := float(slots[id])
	var y := 0.48
	if phase == "shuffle" and id in [swap_a, swap_b]:
		var t := clampf(elapsed / swap_duration, 0, 1)
		var other := swap_b if id == swap_a else swap_a
		slot = lerpf(slot, float(slots[other]), smoothstep(0, 1, t))
		y += sin(t * PI) * (0.09 if id == swap_a else -0.09)
	return Vector2(0.2 + slot * 0.3, y)

func dog_point() -> Vector2:
	if kind == "tag": return Vector2(tag_x, 0.76)
	if home_round and kind == "cups":
		var pad: int = trail.lit_pad(self)
		return Vector2(trail.pad(pad).x if pad >= 0 else 0.5, 0.54)
	if kind == "cups2":
		return Vector2(cup_point(treat_cup).x if phase == "hint" or (phase == "guess" and assisted) else 0.5, 0.91)
	if kind == "frisbee":
		var t := 0.0
		if phase == "flight": t = minf(elapsed / flight_duration(), 1)
		elif phase in ["land", "result"]: t = 1.0
		if disk_attached(): t = minf(t, catch_at / flight_duration() + 0.08)
		return Vector2(disk_position_at(t).x - 0.075, 0.81)
	return super.dog_point()

func returning_disc() -> bool:
	return phase == "land" and not drill and rounds < 5 and elapsed > 0.28

func flight_duration() -> float: return 1.8 + disk_power * 1.2 + disk_loft * 0.16

func disk_point() -> Vector2:
	if phase in ["aim", "practice"]: return disk_position_at(0.0)
	if phase in ["land", "result"]: return disk_position_at(1.0)
	var t := clampf(elapsed / flight_duration(), 0, 1)
	return disk_position_at(t)

func _dance_judge(grade: int) -> void:
	if dance_index >= dance_notes.size(): return
	dance_grades[dance_index] = grade
	dance_combo = dance_combo + 1 if grade > 0 else 0
	dance_best_combo = maxi(dance_best_combo, dance_combo)
	score += grade
	var key := dance_notes[dance_index]
	dance_last_clip = DANCE_CLIPS.get(key, "tail_wag_stand" if key == "wag" else "head_tilt_stand") if grade > 0 else "head_tilt_stand"
	dance_action_at = total
	feedback = ["Spróbuj na linii", "Dobrze!", "Idealnie!"][grade]
	if home_round and grade == 1: feedback = "Ciut za wcześnie" if total < dance_note_time(dance_index) else "Ciut za późno"
	dance_index += 1

func cue() -> void:
	if is_home_match():
		if kind == "cups2": biscuits.cue(self)
		elif kind == "socks": socks.cue(self)
		return
	if home_round and kind == "cups":
		if phase == "found":
			score = trail.clean
			stars = maxi(1, score)
			_finish(true)
		else: trail.cue(self)
		return
	if kind == "cups2" and phase == "ready":
		phase = "show"
		return
	if kind == "frisbee" and phase == "practice":
		_begin_flight()
		return
	if kind == "bubbles":
		if phase == "ready": phase = "bubbles"
		return
	if kind == "freestyle":
		if phase == "ready":
			phase = "dance"
			total = 0
		elif dance_listening():
			var error := absf(total - dance_note_time(dance_index))
			_dance_judge(2 if error <= 0.18 else (1 if error <= 0.4 else 0))
		return
	if kind == "cups2" and phase == "guess":
		assisted = true
		phase = "hint"
		elapsed = 0
	elif kind == "frisbee" and phase == "flight" and not jumped:
		held = false
		jumped = true
		jump_at = elapsed
		shot_score = jump_grade(elapsed)
	elif kind not in EXTRA: super.cue()

func press(point: Vector2) -> void:
	if is_home_match():
		if kind == "cups2": biscuits.press(self, point)
		elif kind == "socks": socks.press(self, point)
		else: rope.press(self, point)
		return
	if kind == "leaves":
		if leaves.phase == "ready" and _valid_point(point):
			held = true
			leaves.begin(point)
		return
	if home_round and kind == "cups":
		trail.press(self, point)
		return
	if home_round and kind == "freestyle" and phase == "dance":
		if not held and _valid_point(point):
			held = true
			_press_point = point
		return
	if kind == "passes":
		if phase == "aim" and not held and _valid_point(point) and point.distance_to(passes.ORIGIN) < 0.15:
			held = true
			passes.pointer = point
		return
	if kind == "bubbles":
		if phase == "bubbles" and _valid_point(point): bubbles.press(point)
		return
	if kind not in EXTRA:
		super.press(point)
		return
	if held or not _valid_point(point) or phase == "result": return
	if kind == "frisbee":
		if phase == "aim" or (phase == "flight" and not jumped):
			held = true
			_press_point = point
		return
	if (kind == "tag" and phase in ["run", "bow", "feint"]) or (kind == "cups2" and phase == "guess"):
		held = true
		_press_point = point
		_pressed_cup = cup_at(point)

func move(point: Vector2) -> void:
	if is_home_match():
		if kind == "cups2": biscuits.move(self, point)
		elif kind == "socks": socks.move(self, point)
		else: rope.move(self, point)
		return
	if kind == "leaves":
		if held: leaves.move(point)
		return
	if kind == "frisbee" and held:
		if phase == "aim": _aim_disc(point)
		elif not _valid_point(point) or point.distance_to(_press_point) >= 0.10: held = false
		return
	if home_round and kind == "cups":
		trail.move(self, point)
		return
	if kind == "cups2" and held and point.distance_to(_press_point) >= 0.08: _pressed_cup = -1
	if kind == "passes" and held and _valid_point(point): passes.pointer = point
	if kind == "bubbles": bubbles.move(point)
	if kind not in EXTRA: super.move(point)

func release(point: Vector2, cancelled: bool = false) -> void:
	if is_home_match():
		if kind == "cups2": biscuits.release(self, point, cancelled)
		elif kind == "socks": socks.release(self, point, cancelled)
		else: rope.release(self, point, cancelled)
		return
	if kind == "leaves":
		if held: leaves.release(point, cancelled)
		held = false
		return
	if home_round and kind == "cups":
		trail.release(self, point, cancelled)
		return
	if home_round and kind == "freestyle":
		if held and not cancelled and _valid_point(point) and point.distance_to(_press_point) < 0.10 and phase == "dance":
			cue()
		held = false
		return
	if kind == "bubbles":
		bubbles.release(point, cancelled or not _valid_point(point))
		return
	if kind not in EXTRA:
		super.release(point, cancelled)
		return
	if not held: return
	held = false
	if kind == "frisbee":
		_release_disc(point, cancelled)
		return
	if cancelled or not _valid_point(point): return
	if kind == "passes" and point.distance_to(passes.ORIGIN) > 0.09:
		passes.launch(point)
		phase = "return"
	elif kind == "tag" and point.distance_to(_press_point) < 0.08:
		var bounds := Rect2(Vector2(tag_x - 0.14, 0.40), Vector2(0.28, 0.40))
		if not bounds.has_point(point) or not bounds.has_point(_press_point): return
		if phase == "bow":
			score += 1
			feedback = "Złapana! %d/3" % score
			if score == 3:
				result_time = total
				stars = 3 if total <= 20 else (2 if total <= 32 else 1)
				_finish(true)
				return
		else: feedback = "Unik! Poczekaj na ukłon."
		_tag_run()
	elif kind == "cups2" and phase == "guess" and point.distance_to(_press_point) < 0.08:
		if _pressed_cup < 0 or _pressed_cup == eliminated or cup_at(point) != _pressed_cup: return
		selected_cup = _pressed_cup
		stars = (2 if assisted or eliminated >= 0 else 3) if selected_cup == treat_cup else 0
		_finish(stars > 0)

func _frisbee_hint() -> String:
	if phase == "practice":
		if prior_tap >= 0: return "Ten sam tor i wiatr.\nKreska pokazuje poprzedni skok."
		return "Ten sam tor i wiatr.\nĆwicz bez zmiany rekordu."
	if phase == "result":
		if drill: return "Trening · " + feedback
		if rounds < 5: return "Czas minął. Spróbujemy jeszcze raz?"
		return "Wynik %d/10 pkt · rekord %d/10\nZłapane dyski · %d/5" % [score, int(best_record.get("score", 0)), rounds - throws.count(0)]
	if phase == "land": return feedback
	if phase == "aim":
		if throw_preview: return "Puść, żeby rzucić.\nCofnij palec, żeby anulować."
		return "Przeciągnij i puść.\nRuch w górę podnosi tor lotu."
	if jumped: return jump_hint() if caught or elapsed >= jump_at + JUMP_PEAK else "Gloria leci po dysk!"
	if jump_grade(elapsed) == 2: return "Teraz! Dotknij boiska lub „Skacz!”"
	if elapsed > jump_target(): return "Jeszcze zdążysz!" if jump_grade(elapsed) > 0 else "Dysk już minął cel."
	return "Dotknij boiska lub „Skacz!”,\ngdy znacznik trafi na gwiazdkę."

func hint() -> String:
	if kind == "leaves":
		if phase == "result": return "Hop w liście! %d pkt · gwiazdki %d/3." % [score, stars]
		return "Zgarnij liście jednym ruchem i puść palec."
	if home_round and kind == "cups": return trail.hint(phase)
	if is_home_match():
		if kind == "socks": return "Znalezione pary %d/12 · seria %d" % [socks.made, socks.best_run]
		if kind == "tug":
			if phase == "result": return "Udane wymiany %d/5 · w punkt %d" % [tug_good, rope.precise]
			return "Puść przy ukłonie." if phase != "warning" else "Teraz!"
		if phase == "result": return "Trafienia %d/3 · samodzielnie %d" % [score, biscuits.solo]
		return "Śledź oba ciasteczka." if biscuits.request < 0 else "Znajdź ciasteczko pod kubkiem."
	if kind == "passes":
		if phase == "result":
			if rounds < 3: return "Czas minął. Spróbujemy jeszcze raz?"
			return "Celne rzuty %d/3 · rekord %d/3" % [score, int(best_record.get("score", 0))]
		if phase == "return": return passes.tip if passes.elapsed >= passes.FLIGHT else "Już biegnę!"
		return "Przeciągnij piłkę do obręczy i puść." if rounds == 0 else "Obręcz się rusza. Puść piłkę nad celem."
	if kind == "frisbee": return _frisbee_hint()
	if kind == "bubbles":
		if alternate and phase == "ready": return "Przytrzymaj przez chwilę i puść w obręczy. Cel zmienia stronę po każdej bańce."
		if alternate and phase != "result":
			return "%d s · %d/10 · %s · Wiatr %s. Puść w obręczy." % [ceili(30 - bubbles.elapsed), bubbles.launched, "Lewo" if bubbles.side < 0 else "Prawo", "→" if wind >= 0 else "←"]
		if phase == "ready": return "Przytrzymaj palec na trawie, przesuń i puść bańkę w stronę pieska. Większe bańki lecą wolniej. Masz 30 s i 10 baniek."
		if phase == "result": return "%d/12 pkt · %d/3 gwiazdki. Rekord: %d pkt." % [score, stars, int(best_record.get("score", 0))]
		return "%d s · Bańki %d/10 · %d pkt · Wiatr %s. %s" % [ceili(30 - bubbles.elapsed), bubbles.launched, bubbles.score, "→" if wind >= 0 else "←", "Poczekaj, aż odlecą." if bubbles.items.size() >= 3 else "Przytrzymaj, przesuń i puść."]
	if kind == "freestyle":
		if home_round and phase == "ready": return "Dotknij planszy, gdy kółko trafi na linię. Ruchów %d · %d s." % [dance_notes.size(), int(dance_duration())]
		if phase == "ready": return "%d s · ruchów %d. Dotknij W rytm, gdy kółko jest na linii." % [int(dance_duration()), dance_notes.size()]
		if home_round and phase == "result": return "Twój wynik %d/%d pkt · rekord %d pkt" % [score, dance_notes.size() * 2, int(best_record.get("score", 0))]
		if phase == "result": return "%d/%d pkt · %d/3 gwiazdki · seria %d. Rekord układu: %d pkt." % [score, dance_notes.size() * 2, stars, dance_best_combo, int(best_record.get("score", 0))]
		if home_round: return "Seria %d · %d pkt · %d s" % [dance_combo, score, ceili(dance_duration() - total)]
		var next: String = dance_label(dance_notes[dance_index]) if dance_index < dance_notes.size() else "Finał"
		return "%s · %s · seria %d · %d s" % [next, feedback, dance_combo, ceili(dance_duration() - total)]
	if kind not in EXTRA: return super.hint()
	if phase == "result":
		var detail := "Złapania: %d/3" % score if kind == "tag" else ("Dobry kubek!" if success else "Smakołyk był pod innym kubkiem.")
		var record_detail := ""
		if kind == "tag" and float(best_record.get("seconds", 0)) > 0: record_detail = " · %.1f s" % best_record.seconds
		elif kind == "cups2": record_detail = " · poziom %d" % int(best_record.get("score", 0))
		return "%s · %d/3 gwiazdki. Rekord: %d/3%s." % [detail, stars, int(best_record.get("stars", 0)), record_detail]
	if kind == "tag" and phase == "run" and elapsed < 1.1 and not feedback.is_empty(): return feedback
	if kind == "cups2" and phase == "guess" and eliminated >= 0 and not assisted: return "Przekreślony jest pusty. Wybierz z dwóch lub poproś o nos."
	if kind == "tag": return "%d s · %d/3. %s" % [ceili(clock_left), score, "TERAZ! Dotknij pieska w ukłonie." if phase == "bow" else ("Zmyłka — poczekaj na napis TERAZ!" if phase == "feint" else "Poczekaj na pełny ukłon i napis TERAZ!")]
	if kind == "cups2": return {"show": "Zapamiętaj kubek ze smakołykiem.", "shuffle": "Śledź kubek podczas tasowania…", "guess": "Wskaż kubek lub poproś o podpowiedź (2 zamiast 3 gwiazdek).", "hint": "Piesek węszy przy właściwym kubku."}.get(phase, "")
	return ""

func reset() -> void:
	super.reset()
	home_best = {}
	home_record_failed = false
	difficulty = 0
	home_mood = ""
	rope.tap = false
	throw_preview = false
	throws.clear()
	prior_tap = -1.0
	caught = false
	catch_at = 0.0
	disk_power = 0.5
	disk_loft = 0.0
	best_record = {}
	score = 0
	rounds = 0
	stars = 0
	total = 0
	alternate = false
	eliminated = -1
	drill = false
	jumped = false
	shot_score = 0
	jump_at = 0.0
	last_throw = {}
	last_miss = {}
	streak = 0
	best_streak = 0
	bubbles.start(0)
