class_name TimedCourse
extends RefCounted

const CUE_AT := 1.5
const WINDOW := 0.35
const PENALTY := 1.5
const COMMANDS := ["Slalom", "Skacz", "Stój"]
var phase := ""
var phase_time := 0.0
var elapsed := 0.0
var segment := 0
var step := 0
var mistakes := 0
var inputs := 0
var tip := ""
var precision := 0.0
var longer := false
const LONG_PATH := [Vector2(800, 325), Vector2(860, 287), Vector2(920, 325), Vector2(860, 287), Vector2(920, 325), Vector2(980, 287), Vector2(1040, 315)]
var judged := false
var missed := false
var stars := 0
var grades: Array[int] = []
var prior_best := 0.0
var record_time := 0.0
var record_saved := false
var signalled := false
const PERFECT := 0.13
const STATIONS := ["Slalom", "Skok", "Meta"]
var settled := false
var feedback := ""
var practice := -1
var hardest := 0
var worst_error := -1.0
var splits := []
var taps := []
var previous := []
var ghost := []
var show_ghost := true
var split_start := 0.0
const TARGETS := [1.50,1.25,1.45]
const GUIDE := ["Poprowadź przez slalom", "Przeskocz płotek", "Zatrzymaj na macie"]
const RULE := "Stuknij w tor, gdy łapka trafi na złote pole."

func in_target() -> bool:
	return can_cue() and absf(phase_time - contact()) <= WINDOW + 0.000001

# Better timing brings the obstacle forward, up to 0.35 s per station.
# Early and late taps at the same distance from the centre cost the same.
static func launch_time(target: float, tap: float) -> float:
	var error := absf(tap - target)
	if error > WINDOW + 0.000001: return target + WINDOW + PENALTY
	return target + error

func contact() -> float: return CUE_AT if longer else TARGETS[segment]

# Approximate the saved run along the actual course, including the recorded
# wait before each command. No extra movement or collision is simulated.
func ghost_point() -> Vector2:
	if not active() or not show_ghost or longer or practice>=0 or previous.size()!=3 or ghost.size()!=3 or elapsed<=0: return Vector2.INF
	var t := elapsed
	for i in 2:
		var start: Vector2 = YardCourse.PATH[0] if i==0 else YardCourse.PATH.back()
		var delay := launch_time(TARGETS[i], ghost[i])
		if t < delay: return start
		if t < previous[i]:
			var progress := clampf((t-delay)/maxf(0.01,previous[i]-delay),0,1)
			if i==0:
				var pos := progress*(YardCourse.PATH.size()-1)
				var j := mini(YardCourse.PATH.size()-2, floori(pos))
				return YardCourse.PATH[j].lerp(YardCourse.PATH[j+1],pos-j)
			if progress<0.58: return start.lerp(YardCourse.LANDING,progress/0.58)-Vector2(0,60*sin(PI*progress/0.58))
			return YardCourse.LANDING.lerp(YardCourse.PODIUM,(progress-0.58)/0.42)
		t -= previous[i]
	return YardCourse.PODIUM

func active() -> bool: return not phase.is_empty()
func can_cue() -> bool: return phase == "cue" and not judged
func cancel() -> void:
	phase = ""
	phase_time = 0
func start(s: GameSession, extended := false, drill := -1) -> bool:
	if drill < -1 or drill > 2 or active(): return false
	var reason := s.course.readiness(s)
	if not reason.is_empty():
		s.say(reason)
		return false
	var before := s.pet.to_dict()
	practice = drill
	if practice < 0: NeedsSystem.change(s.pet, {"energy": -3, "hygiene": -2})
	if not s.flush():
		s.pet = PetState.from_dict(before)
		return false
	s._cancel_invitation()
	s._cancel_motion()
	s._follow_target = Vector2.INF
	s.player_activity()
	elapsed = 0
	segment = maxi(0,practice)
	split_start = 0.0
	worst_error = -1
	splits = []
	taps = []
	previous = SkillRecords.course_trace(s.storage.path, "splits") if not extended else []
	ghost = SkillRecords.course_trace(s.storage.path, "taps") if not extended else []
	step = 0
	longer = extended
	inputs = 0
	tip = ""
	precision = 0
	mistakes = 0
	stars = 0
	grades.clear()
	prior_best = SkillRecords.read(s.storage.path, "agility_long" if longer else "agility_87").seconds
	record_time = 0
	record_saved = false
	settled = false
	feedback = ""
	_set_phase("countdown")
	s.activity = "timed_course"
	s.activity_left = 0
	s.clip_requested.emit("idle")
	s.attention_requested.emit(false)
	s.say(RULE if practice < 0 else "Ćwiczenie · " + STATIONS[segment] + " · bez rekordu")
	s.changed.emit()
	return true
func _set_phase(value: String) -> void:
	phase = value
	phase_time = 0
func _move(s: GameSession, point: Vector2) -> void:
	s.activity_cancelled.emit()
	s.destination_requested.emit(point)
	s.clip_requested.emit("run")
func _offer(s: GameSession) -> void:
	if segment > 0 and practice < 0:
		splits.append(elapsed-split_start)
		split_start = elapsed
	judged = false
	signalled = false
	missed = false
	feedback = ""
	_set_phase("cue")
	s.clip_requested.emit("idle")
	s.changed.emit()
func cue(s: GameSession) -> bool:
	if not can_cue() or not s.course.safe(s): return false
	inputs += 1
	taps.append(phase_time)
	var error := absf(phase_time - contact())
	precision += error
	if error > worst_error:
		worst_error = error
		hardest = segment
	judged = true
	missed = error > WINDOW + 0.000001
	if missed:
		mistakes += 1
		if tip.is_empty(): tip = STATIONS[segment] + " · poczekaj na złote pole."
	var grade := 0 if missed else (2 if error <= PERFECT else 1)
	grades.append(grade)
	feedback = ["Za wcześnie · +1,5 s", "Brawo!", "Idealnie!"][grade]
	if grade > 0: s.sound_requested.emit("success" if grade == 2 else "step")
	s.player_activity()
	s.changed.emit()
	return true
func arrived(s: GameSession) -> void:
	match phase:
		"approach": _offer(s)
		"slalom":
			step += 1
			var route: Array = LONG_PATH if longer else YardCourse.PATH
			if step < route.size(): _move(s, route[step])
			else:
				segment = 1
				_offer(s)
		"jump":
			_set_phase("podium")
			_move(s, YardCourse.PODIUM)
		"podium":
			segment = 2
			_offer(s)
func advance(s: GameSession, delta: float) -> void:
	if not active() or not is_finite(delta) or delta <= 0: return
	if not s.course.safe(s):
		finish(s, "Tor poczeka. Czas na spokojną przerwę.")
		return
	var left := minf(delta, 64)
	while left > 0 and active():
		var dt := minf(left, 0.01)
		left -= dt
		if phase not in ["countdown", "approach"]: elapsed += dt
		phase_time += dt
		if elapsed >= 60 or (phase == "approach" and phase_time >= 60):
			finish(s, "Limit 60 s. Spróbujemy ponownie po odpoczynku.")
			return
		if phase == "countdown" and phase_time >= 3:
			_set_phase("approach")
			_move(s, [YardCourse.PATH[0],YardCourse.PATH.back(),YardCourse.PODIUM][segment])
		elif phase == "cue" and judged and not missed and phase_time >= launch_time(contact(), taps.back()):
			_proceed(s)
		elif phase == "cue" and phase_time >= contact() + WINDOW:
			if not judged:
				taps.append(0.0)
				hardest = segment
				worst_error = INF
				judged = true
				missed = true
				mistakes += 1
				grades.append(0)
				if tip.is_empty(): tip = STATIONS[segment] + " · stuknij trochę wcześniej."
				feedback = "Za późno · +1,5 s"
			if missed:
				_set_phase("penalty")
				s.clip_requested.emit("head_tilt_stand")
			else: _proceed(s)
		elif in_target() and not signalled:
			signalled = true
			s.sound_requested.emit("ui")
		elif phase == "penalty" and phase_time >= PENALTY: _proceed(s)
		elif phase == "finish" and phase_time >= 0.6: _complete(s)
func _proceed(s: GameSession) -> void:
	if practice >= 0:
		var message := "Ćwiczenie · %s\n%s\nBez zmiany rekordu." % [STATIONS[segment], feedback]
		finish(s,message)
		s.timed_course_finished.emit(message)
		return
	match segment:
		0:
			step = 1
			_set_phase("slalom")
			_move(s, YardCourse.PATH[step])
		1:
			_set_phase("jump")
			s.course_jump_requested.emit(YardCourse.LANDING)
		2:
			_set_phase("finish")
			s.clip_requested.emit("sit_down")
	s.changed.emit()
func _complete(s: GameSession) -> void:
	if settled or phase != "finish": return
	settled = true
	if inputs == 0:
		var demo := "Pokaz trasy · bez wyniku\n" + RULE
		finish(s, demo)
		s.timed_course_finished.emit(demo)
		return
	stars = 3 if mistakes == 0 else (2 if mistakes == 1 else 1)
	var before := s.pet.to_dict()
	var now := Time.get_unix_time_from_system()
	s.pet.social.games.ball = mini(PetState.MAX_EVENT_COUNT, int(s.pet.social.games.ball) + 1)
	if now - float(s.pet.social.last_reward_at) >= TouchPlaySystem.REWARD_INTERVAL:
		s.pet.social.last_reward_at = now
		NeedsSystem.change(s.pet, {"play": 12, "contact": 4})
		BondLevels.add(s.pet, 0.35, s._local_now())
		s._note("play")
	s.pet.remember("timed_course", "Pierwszy tor na czas", "Slalom, skok i zatrzymanie na mecie — wspólny przejazd.", now)
	s.wellbeing.shared_time("timed_course")
	SharedActivities.record(s.pet, "timed_course")
	if not s.flush():
		s.pet = PetState.from_dict(before)
		finish(s, "Nie zapisano wyniku. Nagroda nie została naliczona.")
		return
	splits.append(elapsed-split_start)
	var section := "agility_long" if longer else "agility_87"
	var written := SkillRecords.write_course(s.storage.path, elapsed, stars, section, splits, taps)
	var record := SkillRecords.read(s.storage.path, section)
	record_time = record.seconds
	record_saved = written
	var message := "Meta! %.1f s · %d/3 gwiazdki · błędy: %d.\nCzas zawiera postoje za błędy.\n%s" % [elapsed, stars, mistakes, "Rekord: %.1f s." % record.seconds if written else "Nie udało się zapisać rekordu."]
	if mistakes == 0:
		var clean := section + "_clean"
		var best := SkillRecords.read(s.storage.path, clean)
		var offset := roundi(precision * 1000 / 3)
		tip = "Czysty przejazd! Średnio %d ms od środka." % offset
		if best.seconds > 0: tip += " Poprzedni najlepszy %.1f s." % best.seconds
		if not SkillRecords.write_course(s.storage.path, elapsed, stars, clean): tip += " Nie zapisano czasu."
	message += "\n" + tip
	for i in 3:
		message += "\n%s  %.2f s" % [COMMANDS[i], splits[i]]
		if previous.size() == 3: message += "  (%+.2f s)" % (splits[i]-previous[i])
	s.yard_rest.note_play()
	s.sound_requested.emit("success")
	finish(s, message)
	s.timed_course_finished.emit(message)
func finish(s: GameSession, message: String) -> void:
	cancel()
	s._cancel_motion()
	s.activity = "idle"
	s.activity_left = 0
	s._brain_left = maxf(s._brain_left, 8)
	s.clip_requested.emit("idle")
	s.say(message)
	s.changed.emit()
func hint() -> String:
	if phase == "countdown" or phase == "approach": return RULE
	if can_cue():
		return "Teraz! Stuknij w tor" if in_target() else "Poczekaj na złote pole"
	if phase == "penalty" or phase == "cue": return feedback
	if phase == "slalom": return "Biegnij! Za chwilę płotek"
	if phase == "jump" or phase == "podium": return "Jeszcze tylko meta!"
	return "Meta!"
