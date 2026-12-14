class_name CareEpisode
extends RefCounted

const SAD := "sad"
const WEAK := "weak"
const SICK := "sick"
const LABELS := {SAD: "Smutna", WEAK: "Osłabiona", SICK: "Chora"}
const DURATION := {SAD: 45 * 60, WEAK: 2 * 3600}
const COOLDOWN := {SAD: 86400, WEAK: 3 * 86400, SICK: 7 * 86400}
const MEDICINE_REST_SECONDS := 60.0
const COMPANY_SECONDS := 7.0
const REST_SECONDS := 10.0
var checked_slot := -1.0
var check_left := 0.0
var bring_ball := false
var reaction_left := 0.0
var greeted_sadness_until := -1.0

static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	if data.is_empty(): return true
	if data.get("kind") not in ["", SAD, WEAK, SICK] or not data.get("helping") is bool: return false
	if data.has("sick_after") and (not PetState.valid_number(data.sick_after) or data.sick_after < 0): return false
	if data.has("from_absence") and (not data.from_absence is bool or data.kind != SAD): return false
	for key in ["until", "slot", "sad_after", "weak_after", "stage", "elapsed"]:
		if not PetState.valid_number(data.get(key)) or data[key] < 0: return false
	var last_stage := 2 if data.kind == WEAK else (0 if data.kind == "" else 1)
	if floor(data.stage) != data.stage or data.stage > last_stage or data.elapsed > REST_SECONDS: return false
	if data.kind == "" and (data.until != 0 or data.helping): return false
	if data.kind == WEAK and data.helping and data.stage != 2: return false
	if data.kind == SICK:
		if data.stage == 0 and (data.until != 0 or data.helping): return false
		if data.stage == 1 and data.until <= 0: return false
	return data.helping or data.elapsed == 0

static func kind(pet: PetState, now: float = -1.0) -> String:
	if pet == null or pet.care_episode.get("kind", "") == "": return ""
	if pet.care_episode.kind == SICK and pet.care_episode.stage == 0: return SICK
	if now < 0: now = Time.get_unix_time_from_system()
	return str(pet.care_episode.kind) if now < float(pet.care_episode.until) else ""

static func refusal(pet: PetState) -> String:
	match kind(pet):
		SAD:
			if pet.care_episode.stage == 1: return "Już mi lepiej. Z piłką poczekajmy jeszcze chwilkę."
			if pet.care_episode.helping: return "Jeszcze nie chcę się bawić. Poleżmy razem."
			return "Nie mam teraz ochoty na piłkę. Posiedzisz ze mną chwilę?"
		WEAK: return "Dziś wolę poleżeć. Zostań przy mnie."
		SICK:
			if pet.care_episode.stage == 0: return "Źle się czuję. Podasz mi lek?"
			return "Lek już dostałam. Poleżę jeszcze chwilę."
	return ""

static func request(pet: PetState) -> Array:
	var e := pet.care_episode
	if kind(pet) == SAD:
		if e.helping:
			return ["Masz moją łapkę. Już mi lepiej. Zostań jeszcze chwilkę." if e.stage == 1 else "Poleżmy razem przez chwilę.", "", ""]
		var message := "Tęskniłam za Tobą. Posiedzisz ze mną chwilę?" if e.get("from_absence", false) else "Jakoś mi smutno. Posiedzisz ze mną?"
		return [message, "sit", "Posiedź ze mną"]
	if kind(pet) == WEAK:
		if e.stage == 0: return ["Apsik… Dziś wolę poleżeć. Podasz mi wodę?", "water", "Podaj wodę"]
		if e.stage == 1: return ["Już się napiłam. Otulisz mnie kocykiem?", "blanket", "Otul kocykiem"]
		if e.helping: return ["Ciepło mi. Jeszcze chwilę poleżę przy Tobie.", "", ""]
		return ["Pod kocykiem jest przyjemnie. Zostaniesz?", "sit", "Zostań przy mnie"]
	if kind(pet) == SICK:
		if e.stage == 0: return ["Źle się czuję. Podasz mi lek?", "medicine", "Podaj lek"]
		if e.helping: return ["Dobrze, że jesteś obok. Odpocznę przy Tobie.", "", ""]
		return ["Już połknęłam lek. Zostaniesz, gdy odpoczywam?", "sit", "Zostań przy mnie"]
	return ["", "", ""]

static func settled(e: Dictionary) -> void:
	e.erase("from_absence")
	e.merge({"kind": "", "until": 0.0, "stage": 0, "elapsed": 0.0, "helping": false}, true)

func _save(s: GameSession, before: Dictionary) -> bool:
	if s.flush(): return true
	s.pet.care_episode = before
	s.say("Nie udało się zapisać tej chwili. Spróbuj ponownie.")
	s.changed.emit()
	return false

static func _new_state(pet: PetState, which: String, now: float, slot: float) -> Dictionary:
	var before := pet.care_episode
	var e := {"kind": which, "until": 0.0 if which == SICK else now + float(DURATION[which]), "slot": slot,
		"sad_after": before.get("sad_after", 0.0), "weak_after": before.get("weak_after", 0.0), "sick_after": before.get("sick_after", 0.0),
		"stage": 0, "elapsed": 0.0, "helping": false}
	e[which + "_after"] = maxf(float(e[which + "_after"]), now + float(COOLDOWN[which]))
	return e

static func _remember_recovery(pet: PetState, at: float) -> void:
	pet.remember("medicine_recovery", "Pierwsze wyzdrowienie", "Po leku i odpoczynku piesek znów poczuł się dobrze.", at)

func note_absence(s: GameSession, seen: float, now: float, local_now: float) -> void:
	var old := s.pet.care_episode
	if s.writable and old.get("kind") == SICK and old.stage == 1 and now >= float(old.until):
		_remember_recovery(s.pet, old.until)
	if not s.writable or s.is_care_trial() or s.pet.emotion.is_empty() or not kind(s.pet, now).is_empty(): return
	var since := maxf(seen, float(s.pet.emotion.at))
	if WellbeingSystem.awake_since(s.pet, since, now, local_now) < WellbeingSystem.SAD_AFTER: return
	var e := _new_state(s.pet, SAD, now, DailyRhythm.wake_slot(s.pet, local_now))
	e.from_absence = true
	if DailyRhythm.should_sleep(s.pet, local_now): e.until += DailyRhythm.next_wake(s.pet, local_now) - local_now
	s.pet.care_episode = e
	bring_ball = false

func _begin(s: GameSession, which: String, now: float, slot: float) -> bool:
	var before := s.pet.care_episode.duplicate(true)
	s.pet.care_episode = _new_state(s.pet, which, now, slot)
	if not _save(s, before): return false
	bring_ball = false
	s._cancel_invitation()
	s._cancel_motion()
	s.activity = "idle"
	s.activity_left = 0
	s.wake_report_left = 0
	reaction_left = 0.9 if which != SAD else 0.0
	if which != SAD: s.clip_requested.emit("shake")
	else: present(s)
	s.say(request(s.pet)[0])
	s.changed.emit()
	return true

func force_on_copy(s: GameSession, which: String) -> bool:
	if which not in LABELS or not s.active or not s.writable or s.suspended or not s.is_care_trial(): return false
	if s.busy() and not s.cuddle.running(): return false
	s.cancel_cuddle()
	if s.in_yard and not s.change_yard(false): return false
	# A practice visit is immediately playable even when the real dog is asleep.
	var was_asleep := s.is_sleeping()
	var previous_awake: float = s.pet.rhythm.awake_until
	var previous_fatigue := s.pet.fatigue
	var previous_needs := s.pet.needs.duplicate()
	s.pet.rhythm.awake_until = s._local_now() + DailyRhythm.VISIT_SECONDS
	s.pet.fatigue = minf(s.pet.fatigue, 35)
	for key in ["energy", "fullness", "hygiene"]: s.pet.needs[key] = maxf(s.pet.needs[key], 65)
	s.wellbeing.rebase(s.pet)
	if not _begin(s, which, Time.get_unix_time_from_system(), DailyRhythm.wake_slot(s.pet, s._local_now())):
		s.pet.rhythm.awake_until = previous_awake
		s.pet.needs = previous_needs
		s.pet.fatigue = previous_fatigue
		s.wellbeing.rebase(s.pet)
		return false
	if was_asleep:
		s._wake(true)
		s.wake_report_left = 0
		s.say(request(s.pet)[0])
	s.sleep_warning = false
	s.changed.emit()
	return true

func consider(s: GameSession, now: float, local_now: float) -> void:
	if not s.active or not s.writable or s.suspended or not s.emotional_foreground or not kind(s.pet, now).is_empty(): return
	if s.is_care_trial() or not s.attention_available or s.in_yard or s.busy() or s.is_sleeping() or s.sleep_warning: return
	if not s.invitation.is_empty() or not s.play.kind.is_empty() or not s.care_before_company().is_empty() or SharedActivities.quiet(s.pet, now): return
	if DailyRhythm.scheduled_sleep(s.pet, local_now): return
	var slot := DailyRhythm.wake_slot(s.pet, local_now)
	if slot <= maxf(checked_slot, float(s.pet.care_episode.get("slot", 0))): return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s.pet.personality_seed, int(slot), "care"])
	if local_now - slot < rng.randf_range(20, 200): return
	checked_slot = slot
	# One stable draw per scheduled wake window, including repeated cold launches.
	var roll := rng.randf()
	var which := ""
	if roll < 0.07: which = WEAK
	elif roll < 0.23: which = SAD
	elif roll < 0.27: which = SICK
	if which.is_empty() or now < float(s.pet.care_episode.get(which + "_after", 0)): return
	_begin(s, which, now, slot)

func present(s: GameSession) -> void:
	if s.is_sleeping(): return
	var e := s.pet.care_episode
	if kind(s.pet).is_empty(): return
	if e.kind == SAD and not e.helping and not s.in_yard and not s.busy() and greeted_sadness_until != float(e.until):
		greeted_sadness_until = e.until
		s._sequence_id = "seek_company"
		s.activity = "walk"
		s.approach_for_contact()
		return
	if e.kind == SAD and e.stage == 1:
		s.pose = "sit"
		s.clip_requested.emit("give_paw")
	else:
		s.pose = "lie"
		s.clip_requested.emit("idle_lie")

func care(s: GameSession, action: String) -> bool:
	if not s.active or not s.writable or s.suspended or s.is_sleeping() or s.busy() or kind(s.pet).is_empty(): return false
	if action != request(s.pet)[1] or action.is_empty(): return false
	if action == "water":
		return s.home_drink.start(s)
	var before := s.pet.care_episode.duplicate(true)
	var e := s.pet.care_episode
	if action == "medicine":
		if s.in_yard: return false
		e.stage = 1
		e.until = Time.get_unix_time_from_system() + MEDICINE_REST_SECONDS
	elif action == "blanket": e.stage = 2
	else: e.helping = true
	if not _save(s, before): return false
	s._cancel_motion()
	s.activity = "idle"
	s.activity_left = 0
	s.player_activity()
	if action == "medicine":
		s.pose = "stand"
		s.clip_requested.emit("treat_take_stand")
		reaction_left = 0.9
	else: present(s)
	s.say(request(s.pet)[0])
	s.changed.emit()
	return true

func tick(s: GameSession, delta: float) -> void:
	if not s.active or not s.writable or s.suspended or not s.emotional_foreground or delta <= 0: return
	var now := Time.get_unix_time_from_system()
	var e := s.pet.care_episode
	if reaction_left > 0:
		reaction_left = maxf(0, reaction_left - delta)
		if reaction_left == 0 and not s.busy() and not s.is_sleeping():
			if kind(s.pet, now) == SICK and e.stage == 1 and not e.helping and not s.in_yard and s.activity == "idle":
				s._sequence_id = "medicine_rest"
				s._sequence = [{"point": RoomLayout.STATIONS.bed.stand}, {"clip": "idle_lie", "seconds": 1.0}]
				s._advance_behavior()
			else: present(s)
	if e.get("kind", "") == "":
		if bring_ball and s.attention_available and not s.busy() and not s.is_sleeping() and not s.in_yard:
			bring_ball = false
			if s.care_before_company().is_empty() and not s.sleep_warning:
				s.bring_recovery_ball()
			return
		check_left -= delta
		if check_left <= 0:
			check_left = 4
			consider(s, now, s._local_now())
		return
	if kind(s.pet, now).is_empty():
		var before := e.duplicate(true)
		settled(e)
		if _save_recovery(s, before, now) and not s.is_sleeping() and not s.busy():
			s.pose = "stand"
			s.clip_requested.emit("idle")
			if before.kind == SICK: s.say("Lek pomógł. Już mi lepiej!")
			s.changed.emit()
		return
	if not e.helping or not s.attention_available or s.is_sleeping() or s.busy(): return
	var duration := COMPANY_SECONDS if e.kind == SAD else REST_SECONDS
	var previous: float = e.elapsed
	e.elapsed = minf(duration, previous + delta)
	if float(e.elapsed) < duration: return
	var before := e.duplicate(true)
	before.elapsed = previous
	e.elapsed = 0.0
	if e.kind == SAD and e.stage == 0:
		e.stage = 1
		if _save(s, before):
			present(s)
			s.say(request(s.pet)[0])
			s.changed.emit()
		return
	var was_sad: bool = e.kind == SAD
	settled(e)
	s.wellbeing.shared_time("care_company")
	s.wellbeing.comfort(was_sad)
	var previous_social := s.pet.social.duplicate(true)
	SharedActivities.rest_after(s.pet, now)
	if not _save_recovery(s, before, now):
		s.pet.social = previous_social
		return
	bring_ball = was_sad and s.care_before_company().is_empty() and not s.sleep_warning
	s.pose = "stand"
	s.clip_requested.emit("tail_wag_stand" if was_sad else "get_up")
	if bring_ball: s.say("Dziękuję. Mam już ochotę na piłkę!")
	elif was_sad: s.say("Dziękuję. Dobrze mi przy Tobie.")
	elif before.kind == SICK: s.say("Lek pomógł. Dobrze mi było przy Tobie!")
	else: s.say("Już mi lepiej. Mogę wstać!")
	s.changed.emit()


func _save_recovery(s: GameSession, before: Dictionary, now: float) -> bool:
	if before.kind != SICK: return _save(s, before)
	var old_journal := s.pet.journal.duplicate(true)
	var old_milestones := s.pet.milestones.duplicate()
	_remember_recovery(s.pet, now)
	if _save(s, before): return true
	s.pet.journal = old_journal
	s.pet.milestones = old_milestones
	return false
