class_name GameSession
extends Node

signal changed
signal feedback(text: String)
signal clip_requested(clip: String)
signal destination_requested(world_position: Vector2)
signal performance_requested(clip: String, trial_id: int)
signal save_status(ok: bool)
signal approach_requested(action: String, token: int)
signal place_requested(action: String)
signal activity_cancelled
signal attention_requested(close_up: bool)
signal sound_requested(effect: String)
signal away_report_ready
signal care_completed(action: String, gains: Dictionary)
signal initiative_requested(kind: String)
signal ball_aim_requested
signal ball_caught(precise: bool)
signal ball_throw_requested(target: Vector2, token: int)
signal touch_game_opened(kind: String)
signal touch_game_closed
signal cuddle_opened
signal cuddle_closed

var wellbeing := WellbeingSystem.new()
var cuddle := CuddleSystem.new()
var room_cuddle := false
var _nuzzle_left := 0.0
var _nuzzle_cooldown := 0.0
var episode := CareEpisode.new()
var trial_live_path := ""
var last_issue := ""
var carried_toy := ""
var ball_position: Callable = func(): return RoomLayout.STATIONS.ball.position
var emotional_foreground := true

var pet: PetState
var training := TrainingSystem.new()
var storage: SaveSystem
var writable: bool = true
var save_ok: bool = true
var suspended: bool = false
var active: bool = false
var newly_created := false
var pose: String = "stand"
var activity: String = "idle"
var activity_left: float = 0.0
var cooldowns: Dictionary = {}
const ROOM_HINT := "Dotknij, by pogłaskać. Przycisk „Cały pokój” pokaże miskę i legowisko."
var last_message: String = ROOM_HINT
var _refresh_left: float = 0.0
var _save_left: float = 25.0
var _brain_left: float = 8.0
signal timed_course_finished(message: String)
signal course_jump_requested(target: Vector2)
signal visitor_appeared
signal hide_revealed(spot: int)
var hide_game := YardHide.new()
var fetch := YardFetch.new()
var visitors := YardVisitors.new()
const Growth := preload("res://scripts/systems/social_growth.gd")
const Social := preload("res://scripts/systems/neighborhood.gd")
signal social_visit_requested(guest: String)
var last_habit := ""
var home_idea := ""

func can_answer_idea() -> bool:
	return not home_idea.is_empty() and active and writable and not suspended and not in_yard and not is_sleeping() and not busy() and not sleep_warning and invitation.is_empty() and CareEpisode.priority(pet).is_empty() and cooldowns.get("idea",0)>0

func answer_idea(id: String) -> bool:
	if not can_answer_idea() or id not in ["trail","lead","mischief"]: return false
	var before := pet.to_dict()
	var day := PersonalitySystem.day_of(_local_now())
	Growth.grow(pet,day,Growth.Dev.observe(pet,day,[id]))
	if not commit_action(before,"Nie udało się zapisać zabawy."): return false
	home_idea = ""
	player_activity()
	_cancel_motion()
	_sequence_id = "idea"
	_sequence = Growth.home_sequence(pet,{"trail":"trail","lead":"gift","mischief":"hide"}[id],"",ball_position.call())
	_advance_behavior()
	say({"trail":"Zajrzyjmy razem za kosz!","lead":"Patrz, tutaj ją schowałam!","mischief":"Jeszcze jedna kryjówka!"}[id])
	return true
var just_woke := false
var club := preload("res://scripts/systems/team_round.gd").new()
signal home_drink_started
var home_drink := HomeDrink.new()
var yard_rest := YardRest.new()
var course := YardCourse.new()
var timed_course := TimedCourse.new()
var water := YardWater.new()
var weather := YardWeather.new()
var outdoor_commands := OutdoorCommands.new()
var portal_active := false
var in_yard := false
var _yard_dark_idle := 0.0
var in_bath := false
var bath := BathSystem.new()
var sniff_spot := -1
var learn_sniff := false
var place_visit_at := 0.0
const YARD_FINDS := ["Gładki kamyk", "Złoty liść", "Ulubiony patyk"]
var performance_done: bool = true
var _approach_token: int = 0
var _pending_action: String = ""
var _pending_by_player: bool = false
var _sleep_elapsed: float = 0.0
var _discovery_message: String = ""
# A discovery is announced only after the save that contains it succeeds.
var _pending_discovery: String = ""
var invitation: Dictionary = {}
var attention_available := true
const BobikMemory := preload("res://scripts/systems/bobik_memory.gd")
var bobik_acting := false
var bobik_play := false
# Presentation switch for the archived neighbourhood, never a save field.
var friends_enabled := false
# The top bubble may temporarily show a more urgent need instead of this offer.
var invitation_presented := true
var initiatives_enabled := true
var _initiative_wait := InitiativeSystem.VISIT_DELAY
var _emotional_play_engaged := false
var pregame_idle := 0.0
const PREGAME_WARNING := 15.0
const PREGAME_TIMEOUT := 35.0
var play := SkillPlaySystem.new()
# Injectable local clock; inactivity uses elapsed foreground time, not wall time.
var local_clock: Callable = PersonalitySystem.local_now
var _trick_wait := 10.0
var studio_open := false
var comfort_open := false
var training_view_active := false
var _reward_from_training := false
var night_sleep := false
var automatic_nap := false
var scheduled_sleep := false
var wake_report_left := 0.0
var _bedtime_seconds := 0.0
var groggy_left := 0.0
var sleep_warning := false
var _idle_seconds := 0.0
var _woken_at_night := false
var _attention_shown := false
var _recent_behaviors: Array = []
var _last_behavior_place := ""
var _sequence: Array = []
var _sequence_id := ""
var _travel_left := 0.0
var _follow_target := Vector2.INF
var _follow_left := 0.0

const SATISFIED_NEED := 95.0
const CARE_COOLDOWNS := {"feed": 10.0, "play": 8.0, "clean": 12.0, "pet": 4.0}

func _apply_care_effects(action: String, changes: Dictionary, by_player: bool = true) -> void:
	wellbeing.observe(pet, not is_sleeping() and emotional_foreground)
	var before := pet.needs.duplicate()
	NeedsSystem.change(pet, changes)
	var gains := {}
	for key in changes:
		var gain := float(pet.needs[key]) - float(before[key])
		if gain > 0: gains[key] = gain
	wellbeing.observe(pet, not is_sleeping() and emotional_foreground)
	if by_player:
		if action in ["pet", "play"]: wellbeing.shared_time(action)
		elif action in ["feed", "clean"]:
			var need := "fullness" if action == "feed" else "hygiene"
			if float(before[need]) < 60 and gains.has(need): wellbeing.shared_time(action, 3.0)
	care_completed.emit(action, gains)

func start(save_path: String = "user://pet.json", allow_new: bool = true) -> void:
	if not play.home_sound.is_connected(sound_requested.emit): play.home_sound.connect(sound_requested.emit)
	home_idea = ""
	storage = SaveSystem.new(save_path)
	var loaded := storage.load_pet()
	if not allow_new and loaded.status == "new":
		loaded.status = "invalid"
		loaded.writable = false
	newly_created = loaded.status == "new"
	pet = loaded.pet
	# Seed only a new mobile playtest pet; existing saves keep their name.
	if loaded.status == "new" and OS.has_feature("gloria_playtest"):
		pet.pet_name = "Gloria"
	writable = loaded.writable
	if writable: BobikMemory.restore_sleep(pet)
	var now := Time.get_unix_time_from_system()
	var seen := pet.last_seen_at
	var was_resting := pet.resting
	var away := maxf(0, now - seen)
	if place_visit_at == 0 or away > SharedActivities.VISIT_GAP:
		place_visit_at = SharedActivities.visit_start(pet, now, away)
	episode.note_absence(self, seen, now, _local_now())
	NeedsSystem.catch_up_rhythm(pet, now, _local_now())
	wellbeing.begin(pet, away)
	episode.reconcile(self, now, _local_now())
	PracticeSystem.sync(pet, _local_now())
	var news := _reflect()
	var report := _update_life(seen, now, was_resting)
	if writable and (loaded.status == "new" or away > 300): _note("visit")
	if loaded.status == "migration_failed":
		last_message = storage.last_error
	elif not writable:
		last_message = "Nie udało się odczytać postępu. Dotychczasowy zapis pozostaje zachowany."
	elif loaded.status == "recovered":
		last_message = "Postęp został odzyskany z kopii. Możecie grać dalej."
	elif away > 300:
		last_message = reunion_greeting(away).text
	elif not news.is_empty():
		last_message = news
	active = true
	if pet.resting:
		activity = "sleep"
		place_requested.emit("rest")
		clip_requested.emit("sleep")
	_sync_rhythm_on_return(away)
	flush()
	changed.emit()
	if report: away_report_ready.emit()

func _process(delta: float) -> void:
	if not active or suspended: return
	var emotional_awake := emotional_foreground and not is_sleeping()
	wellbeing.observe(pet, emotional_awake)
	wellbeing.advance(delta, emotional_awake)
	if cuddle.phase != "idle": cuddle.advance(delta)
	_nuzzle_cooldown = maxf(0, _nuzzle_cooldown - delta)
	if _nuzzle_left > 0: _tick_nuzzle(delta)
	var was_idle := activity == "idle"
	home_drink.advance(self, delta)
	yard_rest.advance(self, delta)
	course.advance(self, delta)
	timed_course.advance(self, delta)
	weather.advance(self, delta)
	water.advance(self, delta)
	club.advance(self, delta)
	visitors.advance(self, delta)
	_tick_travel(delta)
	if in_yard: _tick_yard(delta)
	if not in_bath: _tick_rhythm(delta)
	episode.tick(self, delta)
	_tick_invitations(delta)
	outdoor_commands.advance(self, delta)
	_tick_hide(delta)
	if fetch.advance(delta):
		play.finish_ball()
		_settle_touch_game()
	if play.running():
		play.advance(delta)
		_settle_touch_game()
	wake_report_left = maxf(0, wake_report_left - delta)
	if scheduled_sleep: NeedsSystem.advance_sleep(pet, delta)
	elif pet.resting and pet.rhythm.has("manual_left"):
		NeedsSystem.advance_manual_nap(pet, delta)
		if not pet.resting: _wake(false)
	else: NeedsSystem.advance(pet, delta)
	wellbeing.observe(pet, emotional_awake and not is_sleeping())
	if is_sleeping():
		_sleep_elapsed += delta
		if scheduled_sleep:
			pass # Full energy does not end a scheduled sleep.
		elif automatic_nap:
			if _sleep_elapsed >= 180 or (_sleep_elapsed >= 60 and float(pet.needs.energy) >= NeedsSystem.WAKE_ENERGY): _wake(false)
		elif _sleep_elapsed >= 6 and float(pet.needs.energy) >= NeedsSystem.WAKE_ENERGY:
			_wake(false)
	for key in cooldowns:
		cooldowns[key] = maxf(0, float(cooldowns[key]) - delta)
	var result := training.advance(delta, performance_done)
	if not result.is_empty():
		say(result.message)
		record_training_outcome(result.event)
		if result.event == "marker_start":
			performance_requested.emit("sit_down", training.trial_id)
		elif result.event == "ready":
			clip_requested.emit("sit_idle" if pose == "sit" else "idle")
		elif result.event in ["miss", "expired"]:
			clip_requested.emit("sit_idle" if pose == "sit" else "head_tilt_stand")
		changed.emit()
	if activity_left > 0:
		activity_left -= delta
		if activity_left <= 0:
			if activity == "digging":
				DiggingSystem.finish(self)
			elif activity == "outing_pause":
				YardRoutines.finish_outing(self)
			elif activity == "sniff":
				_finish_sniff()
			elif not _sequence_id.is_empty():
				_advance_behavior()
			elif activity in ["feed", "play", "happy"] and not _reward_from_training and not training_view_active and not in_yard and play.kind.is_empty():
				_start_behavior("carpet")
			else:
				activity = "idle"
				clip_requested.emit(PetAnimator.BASE.get(pose, "idle"))
	if was_idle and not studio_open and training_view_active and emotional_foreground and activity == "idle" and not busy() \
			and writable and not is_sleeping() and not in_yard and not DailyRhythm.quiet(pet, _local_now()) \
			and care_before_company().is_empty() and CareEpisode.kind(pet).is_empty() and pet.fatigue < 50:
		_trick_wait -= delta
		if _trick_wait <= 0:
			_trick_wait = 48
			var trick := Growth.Style.best_trick(pet)
			if not trick.is_empty():
				clip_requested.emit(Growth.Style.SHOW[trick])
				say(pet.pet_name + " sama pokazuje „" + TrainingSystem.LABELS[trick] + "”!")
	if was_idle and not training_view_active and training.phase == "idle" and activity == "idle" and not is_sleeping() and play.kind.is_empty() and invitation.is_empty():
		_brain_left -= delta
		if _brain_left <= 0:
			_brain_left = randf_range(9, 15)
			_spontaneous()
	if not _discovery_message.is_empty() and not busy():
		say(_discovery_message)
		_discovery_message = ""
		_brain_left = maxf(_brain_left, 8.0)
	_refresh_left -= delta
	if _refresh_left <= 0:
		_refresh_left = 0.15
		if writable:
			var practice_changed := PracticeSystem.sync(pet, _local_now())
			if LifeSystem.refresh_mood(pet, _local_now()) or practice_changed: flush()
		changed.emit()
	_save_left -= delta
	if _save_left <= 0:
		# Gra otwarta przez północ też zamyka poprzedni dzień.
		var news := _reflect()
		if not news.is_empty() and not busy(): say(news)
		flush()

func _local_now() -> float:
	return float(local_clock.call())

func is_care_trial() -> bool:
	return not trial_live_path.is_empty() and storage != null and pet != null and storage.path == CareTrial.copy_path(trial_live_path, pet.pet_id)

func feeling_state() -> int:
	var which := CareEpisode.kind(pet)
	if which.is_empty():
		if not is_sleeping() and not care_before_company().is_empty(): return 1
		return maxi(1, WellbeingSystem.state(wellbeing.score()))
	return 1 if pet.care_episode.stage > 0 else 0

func feeling_label() -> String:
	var which := CareEpisode.kind(pet)
	if which.is_empty():
		if not is_sleeping() and not care_before_company().is_empty() and not wellbeing.misses_company(): return "Markotna"
		return wellbeing.display_label(is_sleeping())
	var label: String = CareEpisode.LABELS[which]
	if which == CareEpisode.SICK and pet.care_episode.stage == 1: label = "Zdrowieję"
	if pet.care_episode.get("from_absence", false): label = "Stęskniona"
	if which == CareEpisode.SAD and pet.care_episode.stage == 1: label = "Spokojniejsza"
	return "Śpi · " + label.to_lower() if is_sleeping() else label

func approach_for_contact() -> void:
	pose = "stand"
	clip_requested.emit("walk")
	destination_requested.emit(RoomLayout.clamp_walk(RoomLayout.START + Vector2(0, 35)))

func show_favorite_stroke() -> void:
	pose = "stand"
	clip_requested.emit("head_tilt_stand" if WellbeingSystem.favorite(pet) == CuddleSystem.EAR else "chin_lift")

func enjoy_recovery(choice: String) -> void:
	_cancel_motion()
	if choice == "rest":
		_start_behavior("carpet")
	elif choice == "cuddle":
		_sequence_id = "seek_company"
		activity = "walk"
		approach_for_contact()
	else:
		_sequence_id = "recovery_" + choice
		_sequence = _fetch_toy(choice)
		_advance_behavior()

func _fetch_toy(toy: String) -> Array:
	var origin: Vector2 = ball_position.call() if toy == "ball" else RoomLayout.STATIONS.toys.stand
	return [{"point": RoomLayout.clamp_walk(origin)}, {"carry": toy},
		{"point": RoomLayout.START}, {"carry": ""}, {"clip": "play_bow", "seconds": 2.0}]

# observe=false records temperament events without revealing quirks whose
# descriptions belong to another activity (e.g. digging is not ball play).
func _note(event: String, observe: bool = true) -> void:
	if writable:
		PersonalitySystem.record(pet, event, _local_now())
		if observe: _observe(event)

func record_training_start(guided: bool, tired: bool) -> void:
	_note("train_guided" if guided else "train_free")
	if tired: _note("train_tired")

func record_training_outcome(event: String) -> void:
	if event == "miss": _note("miss")
	elif event == "expired": _note("reward_missed")

func _observe(event: String) -> void:
	if not writable: return
	var found := LifeSystem.observe(pet, event, Time.get_unix_time_from_system())
	if not found.is_empty():
		_pending_discovery = "Poznajesz małe dziwactwo: %s. Zajrzyj do Albumu." % ", ".join(PackedStringArray(found))

func _update_life(seen: float, now: float, was_resting: bool) -> bool:
	if not writable: return false
	LifeSystem.refresh_mood(pet, now + float(Time.get_time_zone_from_system().bias) * 60.0)
	return LifeSystem.report_away(pet, seen, now, was_resting, wellbeing.misses_company())

func _reflect() -> String:
	if not writable: return ""
	var notes := PersonalitySystem.reflect(pet, _local_now())
	DailyRhythm.adapt(pet, _local_now())
	return "" if notes.is_empty() else "%s: %s" % [notes[0].title, notes[0].detail]

func reunion_greeting(away: float) -> Dictionary:
	var which := CareEpisode.kind(pet)
	if pet.resting and not which.is_empty():
		return {"text": "%s śpi. %s" % [pet.pet_name, CareEpisode.summary(pet)], "clip": "sleep"}
	if not pet.resting and CareEpisode.priority(pet) == "care":
		if which == CareEpisode.SAD:
			if pet.care_episode.stage == 1:
				return {"text": "Dobrze, że znów jesteś. Posiedźmy jeszcze chwilkę.", "clip": "give_paw"}
		return {"text": CareEpisode.request(pet)[0], "clip": "idle_lie"}
	if not pet.resting and not care_before_company().is_empty():
		return {"text": "Dobrze, że jesteś. " + str(CompanionVoice.NEEDS[care_before_company()][0]), "clip": "head_tilt_stand"}
	if not pet.resting and wellbeing.lonely_seconds >= WellbeingSystem.SAD_AFTER:
		return {"text": "Tęskniłam za Tobą. Pogłaszczesz mnie %s?" % WellbeingSystem.favorite_label(pet), "clip": "sit_down"}
	if not pet.resting and wellbeing.settling_left > 0:
		return {"text": "O, jesteś! Już mi lepiej. Chodź bliżej.", "clip": "tail_wag_stand"}
	var style := Growth.Style.dominant(pet)
	if not style.is_empty() and not pet.resting and not wellbeing.misses_company() and away >= 600 and away < 3*86400 \
			and not DailyRhythm.quiet(pet, _local_now()) and pet.fatigue < 50 and pet.needs.energy >= 40:
		return Growth.Style.greeting(style)
	return LifeSystem.greeting(pet, away, wellbeing.label() if wellbeing.misses_company() else "")

# Samodzielna decyzja psa: odpoczynek, zachowanie wynikające z nawyku albo spacer.
func _spontaneous(roll: float = -1.0) -> void:
	if portal_active or bobik_play or studio_open or comfort_open: return
	if not writable or suspended or training_view_active or is_sleeping(): return
	if not CareEpisode.kind(pet).is_empty():
		episode.present(self)
		return
	if bobik_acting and care_before_company().is_empty(): return
	if in_yard:
		if _return_tired(): return
		move_to(RoomLayout.random_walk_point(), false)
		return
	if float(pet.needs.energy) < 28:
		act("rest", false)
		return
	if DailyRhythm.phase(pet, _local_now()) == "morning" and YardRoutines.due(self) and float(cooldowns.get("outing", 0)) <= 0:
		cooldowns["outing"] = 3600
		move_to(RoomLayout.STATIONS.door.stand, false)
		say("Chcę wyjść się załatwić. Czekam przy drzwiach — pójdziemy na podwórko?")
		return
	for need in [["fullness", "hungry"], ["play", "bored"]]:
		# Do not ask for a game during quiet time or after an unanswered offer.
		if need[0] == "play" and (DailyRhythm.quiet(pet, _local_now()) or InitiativeSystem.resting_after_offer(pet) or SharedActivities.quiet(pet)): continue
		if float(pet.needs[need[0]]) < 30 and float(cooldowns.get(need[1], 0)) <= 0:
			cooldowns[need[1]] = 60.0
			_approach(need[1], false)
			return
	if attention_available and not DailyRhythm.quiet(pet, _local_now()) and not sleep_warning and care_before_company().is_empty() and not InitiativeSystem.resting_after_offer(pet) and not SharedActivities.quiet(pet) and cooldowns.get("own_habit", 0) <= 0:
		if just_woke or (randf() if roll < 0 else roll) < 0.32:
			var best := Social.favorite(pet)
			last_habit = Growth.habit_choice(pet, best, randi(), last_habit, just_woke)
			just_woke = false
			_cancel_motion()
			_sequence_id = "own_" + last_habit
			_sequence = Growth.home_sequence(pet, last_habit, best, ball_position.call())
			cooldowns["own_habit"] = 65.0
			if last_habit == "lookout" and not best.is_empty():
				say("Kto czeka przy płocie? Może " + Social.NAMES[best] + "?")
			elif last_habit == "gift": say("Przyniosłam zabawkę. Pobawimy się?")
			elif last_habit == "rest": say("Poleżymy razem przez chwilę?")
			else: say(pet.pet_name + " · " + Growth.QUIRKS[last_habit])
			_advance_behavior()
			return
	var options := BehaviorSystem.weights(pet, _local_now(), _recent_behaviors, _last_behavior_place)
	var feeling := WellbeingSystem.state(wellbeing.score())
	if feeling <= 1:
		options.carpet *= 2.0
		options.approach *= 2.0 if feeling == 0 else 1.0
		options.ball *= 0.5
		options.toys *= 0.5
	elif feeling == 3:
		options.ball *= 1.3
		options.toys *= 1.3
	if InitiativeSystem.resting_after_offer(pet) or SharedActivities.quiet(pet) or not care_before_company().is_empty():
		options.ball = 0.0
		options.approach = 0.0
	_start_behavior(BehaviorSystem.choose(options, randf() if roll < 0 else roll))

func show_habit(id: String) -> void:
	activity = "habit"
	activity_left = 1.5
	match id:
		"cuddler":
			pose = "stand"
			clip_requested.emit("tail_wag_stand")
			say("%s macha ogonem i czeka na głaskanie." % pet.pet_name)
		"playful":
			_approach("toys", false)
			return
		"student":
			pose = "sit"
			clip_requested.emit("sit_down")
			say("%s siada z własnej inicjatywy i czeka na komendę." % pet.pet_name)
		"explorer":
			_approach("window", false)
			return
		"quiet":
			pose = "sit"
			clip_requested.emit("sit_down")
			say("%s przysiada na chwilę. Dziś dobrze jest zwolnić." % pet.pet_name)
		_:
			activity = "idle"
			activity_left = 0
			return
	changed.emit()

func say(text: String) -> void:
	last_message = text
	feedback.emit(text)

func _inviting() -> bool:
	return activity in ["habit", "need", "initiative", "behavior"] or (activity == "approach" and not _pending_by_player)

func busy(include_visitors: bool = true) -> bool:
	# Player readiness passes false so visitors yield; autonomy still waits.
	# A floor walk or an autonomous invitation can always yield to the player.
	# A care approach, care animation and a training trial must finish or be cancelled.
	return club.active() or home_drink.active() or cuddle.phase != "idle" or portal_active or yard_rest.active() or course.active() or timed_course.active() or water.active() or (include_visitors and visitors.active()) or outdoor_commands.running() or activity in ["dig_walk", "digging", "outing_walk", "outing_pause", "outing_praise"] or hide_game.active() or in_bath or activity == "sniff_walk" or play.running() or training.phase != "idle" or (not _inviting() and ((activity_left > 0 and activity != "pet") or activity == "approach"))

func can_pet() -> bool:
	return writable and not suspended and not is_sleeping() and not cuddle.running() and not play.running() and training.phase == "idle" and (activity in ["idle", "pet", "habit", "need", "walk", "visitor"] or _inviting())

func _cancel_motion() -> void:
	_nuzzle_left = 0.0
	carried_toy = ""
	episode.recovery_choice = ""
	home_drink.cancel()
	yard_rest.cancel(self)
	course.cancel()
	timed_course.cancel()
	if str(invitation.get("kind", "")).begins_with("yard_"):
		invitation.clear()
		_initiative_wait = InitiativeSystem.VISIT_DELAY
	water.cancel()
	club.abort(self)
	visitors.cancel()
	outdoor_commands.cancel()
	sniff_spot = -1
	learn_sniff = false
	_reward_from_training = false
	_sequence.clear()
	_sequence_id = ""
	_travel_left = 0
	_approach_token += 1
	_pending_action = ""
	_pending_by_player = false
	activity_cancelled.emit()

func _approach(action: String, by_player: bool) -> void:
	_cancel_motion()
	_pending_action = action
	_pending_by_player = by_player
	activity = "approach"
	activity_left = 0
	pose = "stand"
	var messages := {
		"feed": "Już idzie do miski. Za chwilę mały posiłek.",
		"rest": "Czas na drzemkę. Drepcze do swojego legowiska.",
		"play": "Piłka w ruch! Małe łapki ruszają za nią.",
		"hungry": "%s zerka na miskę i podchodzi bliżej." % pet.pet_name,
		"bored": "%s szuka piłki. Ma ochotę na wspólną zabawę." % pet.pet_name,
		"toys": "%s zagląda do swojego kosza z zabawkami." % pet.pet_name,
		"window": "%s idzie sprawdzić, co słychać za oknem." % pet.pet_name,
		"door": "%s nasłuchuje przy drzwiach." % pet.pet_name
	}
	say(messages[action])
	if by_player: attention_requested.emit(false)
	approach_requested.emit(action, _approach_token)
	changed.emit()

# Only the current arrival may grant care effects; pause or a new action invalidates it.
func arrive_at(token: int) -> void:
	if suspended or not writable or activity != "approach" or token != _approach_token or _pending_action.is_empty(): return
	var action := _pending_action
	var by_player := _pending_by_player
	_pending_action = ""
	_pending_by_player = false
	var refusal := ""
	if action == "feed": refusal = CareEpisode.appetite_issue(pet)
	if action in ["play", "toys", "bored"]: refusal = CareEpisode.play_issue(pet)
	if not refusal.is_empty():
		_cancel_invitation()
		activity = "idle"
		activity_left = 0
		_travel_left = 0
		episode.present(self)
		say(refusal)
		changed.emit()
		return
	if not by_player and invitation.get("kind") in ["ball", "tug"] and action in ["bored", "toys"]:
		activity = "initiative"
		invitation.carrying = true
		destination_requested.emit(InitiativeSystem.TOY_DELIVERY)
		clip_requested.emit("run")
		changed.emit()
		return
	activity = action
	activity_left = 2.0
	match action:
		"touch_ball":
			_travel_left = 0
			if fetch.active:
				fetch.arrive()
				activity = "catch"
				activity_left = 0
				clip_requested.emit("play_bow")
				say("Teraz! Dotknij pieska przy złapaniu piłki.")
				changed.emit()
				return
			play.finish_ball()
			_settle_touch_game()
			return
		"rest":
			pet.rhythm.awake_until = 0.0
			scheduled_sleep = DailyRhythm.should_sleep(pet, _local_now())
			night_sleep = DailyRhythm.phase(pet, _local_now()) == "night"
			DailyRhythm.note_nap(pet, _local_now())
			pet.resting = true
			if not scheduled_sleep: NeedsSystem.begin_manual_nap(pet)
			_sleep_elapsed = 0
			activity = "sleep"
			activity_left = 0
			clip_requested.emit("sleep")
			say("Miękkie legowisko i spokojny odpoczynek. Po drzemce przyjdzie czas na nowe zajęcia.")
			pet.remember("rest", "Własne miejsce", "Pierwsza spokojna drzemka w nowym domu.")
		"feed":
			_apply_care_effects("feed", RoomLayout.station("feed").effects, by_player)
			cooldowns.feed = CARE_COOLDOWNS.feed
			clip_requested.emit("eat_loop")
			sound_requested.emit("eat")
			say("Mała porcja. %s zajada z apetytem." % pet.pet_name)
			pet.remember("feed", "Pierwsza wspólna miska", "Małe rytuały budują poczucie bezpieczeństwa.")
		"play":
			_apply_care_effects("play", RoomLayout.station("play").effects, by_player)
			cooldowns.play = CARE_COOLDOWNS.play
			clip_requested.emit("play_bow")
			say("Piłka złapana! Ukłon i zaproszenie do kolejnej rundy.")
			pet.remember("play", "Zabawa we dwoje", "Pierwszy wspólny czas na zabawę.")
		"hungry", "bored":
			activity = "need"
			clip_requested.emit("bark_stand" if action == "hungry" else "play_bow")
			say("%s szczeka przy misce. Ma ochotę na jedzenie." % pet.pet_name if action == "hungry" else "%s trąca piłkę i zaprasza Cię do zabawy." % pet.pet_name)
		"toys", "window", "door":
			activity = "need"
			activity_left = 3.0
			var station := RoomLayout.station(action)
			clip_requested.emit(station.clip)
			if by_player:
				_apply_care_effects(action, station.effects)
				cooldowns[action] = 30.0
			say({"toys": "%s wybiera zabawkę i zaprasza Cię do zabawy.", "window": "%s z ciekawością patrzy na świat za oknem.", "door": "%s nadstawia uszu. Kto tam idzie?"}[action] % pet.pet_name)
	if by_player and action in ["feed", "rest", "play", "toys"]: _note("play" if action == "toys" else action)
	if action in ["window", "door"]: _observe(action)
	elif not by_player and action in ["rest", "toys"]: _observe("play" if action == "toys" else action)
	flush(true)
	changed.emit()

func _wake(by_player: bool = true) -> void:
	if yard_rest.active(): yard_rest.cancel(self)
	var was_night := night_sleep
	var was_scheduled := scheduled_sleep
	scheduled_sleep = false
	_bedtime_seconds = 0
	if by_player:
		pet.rhythm.awake_until = _local_now() + DailyRhythm.VISIT_SECONDS
	night_sleep = false
	automatic_nap = false
	if by_player: player_activity()
	_woken_at_night = was_night and DailyRhythm.phase(pet, _local_now()) == "night"
	if _woken_at_night: groggy_left = 180.0
	_brain_left = 12.0
	pet.resting = false
	BobikMemory.wake(pet)
	pet.rhythm.erase("manual_left")
	_sleep_elapsed = 0
	activity = "idle"
	activity_left = 0
	pose = "stand"
	var stretch: bool = pet.life.quirks.has("dream_runner") and not _woken_at_night and CareEpisode.kind(pet).is_empty() and care_before_company().is_empty() and not episode.welcome_pending
	clip_requested.emit("stretch" if stretch else "idle")
	_announce_wake(by_player or not was_scheduled)
	episode.present(self)
	if by_player and DailyRhythm.scheduled_sleep(pet, _local_now()):
		say(last_message + " Mamy dziesięć minut razem, potem wrócę do snu.")
	flush()
	changed.emit()

func _pet() -> bool:
	if not can_pet():
		if activity == "feed":
			say("Teraz zajada. Za chwilę znów będzie czas na głaskanie.")
		elif training.phase != "idle":
			say("Skupia się na komendzie. Po ćwiczeniu będzie czas na głaskanie.")
		elif pet.resting:
			say("Śpi spokojnie. Dotknij legowiska, aby zakończyć drzemkę.")
		else:
			say("Kończy swoją czynność. Zaraz będzie czas na głaskanie.")
		return false
	_answer_action("cuddle")
	_cancel_motion()
	pose = "stand"
	activity = "pet"
	activity_left = 0.7
	var previous_feeling := wellbeing.label()
	# Touch always gets a response; only stat gains have a cooldown.
	if float(cooldowns.get("pet", 0)) <= 0:
		_apply_care_effects("pet", {"contact": 18, "play": 3})
		BondLevels.add(pet, BondLevels.petting_gain(pet, _local_now()), _local_now())
		cooldowns.pet = CARE_COOLDOWNS.pet
		pet.remember("pet", "Coraz bliżej", "Pierwsze głaskanie i odrobina zaufania.")
		_note("pet")
		flush(true)
	attention_requested.emit(true)
	clip_requested.emit("petted_stand")
	sound_requested.emit("pet")
	sound_requested.emit("pet_happy")
	say("Już mi lepiej. Lubię, kiedy mnie tak głaszczesz." if previous_feeling in ["Smutna", "Stęskniona"] and wellbeing.label() != previous_feeling else "Przymyka oczy. Lubi być blisko Ciebie.")
	changed.emit()
	return true

func act(action: String, by_player: bool = true) -> bool:
	if not writable or suspended: return false
	if action in ["play", "toys"] and not CareEpisode.play_issue(pet).is_empty():
		say(CareEpisode.play_issue(pet))
		return false
	if by_player and action in ["pet", "feed", "rest", "play", "toys", "window", "door", "clean"]:
		player_activity()
		if action == "pet" and is_sleeping():
			_wake()
			return true
	if in_yard and action == "rest":
		if yard_rest.active():
			yard_rest.finish(self)
			return true
		return yard_rest.start(self, "bed", false, by_player)
	if in_yard and action in ["feed", "rest", "toys", "window", "door", "clean"]:
		say("Wróćmy do domu, żeby się tym zająć.")
		return false
	if action == "cuddle": return start_cuddle()
	if action == "pet":
		if wellbeing.reunion_left > 0 and can_pet(): return start_cuddle()
		return _pet()
	if busy(not by_player) and not (training.phase == "idle" and _inviting()):
		say("Jeszcze chwilka — kończymy tę czynność.")
		return false
	if action == "rest" and is_sleeping():
		_wake()
		return true
	if is_sleeping():
		say("Najpierw delikatnie obudź pieska.")
		return false
	if action == "feed" and not CareEpisode.appetite_issue(pet).is_empty():
		say(CareEpisode.appetite_issue(pet))
		if by_player and not pet.care_episode.helping: sound_requested.emit("whine")
		return false
	var satisfied := _satisfied_message(action)
	if not satisfied.is_empty():
		say(satisfied)
		return false
	if float(cooldowns.get(action, 0)) > 0:
		say("Jeszcze chwila radości z tej czynności.")
		return false
	if action not in ["feed", "rest", "play", "toys", "window", "door", "clean"]: return false
	if by_player: _answer_action("ball" if action in ["play", "toys"] else action)
	if action in ["feed", "rest", "play", "toys", "window", "door"]:
		_approach(action, by_player)
		return true
	if action != "clean": return false
	_cancel_motion()
	pose = "stand"
	activity = "clean"
	activity_left = 2.0
	_apply_care_effects("clean", {"hygiene": 25, "contact": 5}, by_player)
	cooldowns.clean = CARE_COOLDOWNS.clean
	clip_requested.emit("petted_stand")
	sound_requested.emit("brush")
	say("Kilka ruchów szczotką i sierść znów jest miękka.")
	pet.remember("clean", "Mały rytuał pielęgnacji", "Spokojne czesanie i chwila bliskości.")
	if by_player: _note(action)
	flush(true)
	changed.emit()
	return true

func _satisfied_message(action: String) -> String:
	var need: String = {"feed": "fullness", "play": "play", "toys": "play", "clean": "hygiene"}.get(action, "")
	if need.is_empty() or float(pet.needs[need]) < SATISFIED_NEED: return ""
	return {
		"fullness": "Brzuszek jest pełny. Miska poczeka na później.",
		"play": "Na razie wystarczy zabawy. Ma ochotę na spokojną chwilę razem.",
		"hygiene": "Sierść jest już czysta. Może zamiast szczotki trochę głaskania?"
	}[need]

func move_to(world_position: Vector2, announce: bool = true) -> void:
	if not writable or busy(not announce) or is_sleeping() or suspended: return
	if announce: _answer_action("walk")
	_cancel_motion()
	pose = "stand"
	activity = "walk"
	activity_left = 0
	destination_requested.emit(RoomLayout.clamp_walk(world_position))
	if announce: attention_requested.emit(false)
	clip_requested.emit("walk")
	_travel_left = 90.0
	if announce: say("Już idę! Małe łapki odkrywają podwórko." if in_yard else "Już idę! Małe łapki odkrywają pokój.")
	changed.emit()

func destination_reached() -> void:
	if portal_active: return
	if suspended or not writable: return
	if invitation.get("carrying", false):
		invitation.carrying = false
		invitation.delivered = true
		clip_requested.emit("play_bow" if invitation.kind == "ball" else "idle")
		changed.emit()
		return
	if invitation.get("kind") == "cuddle" or _sequence_id == "seek_company":
		if invitation.get("kind") == "cuddle": invitation.arrived = true
		if _sequence_id == "seek_company":
			_travel_left = 0.0
			_sequence_id = ""
			activity = "idle"
			_brain_left = 6.0
			if CareEpisode.kind(pet) == CareEpisode.SAD: episode.reaction_left = 1.35
		show_favorite_stroke()
		return
	if str(invitation.get("kind", "")).begins_with("yard_"):
		_travel_left = 0
		invitation.arrived = true
		if YardInvitations.is_place(invitation.kind): clip_requested.emit("head_tilt_stand")
		else: clip_requested.emit("sniff" if invitation.kind == "yard_hide" else "tail_wag_stand")
		changed.emit()
		return
	if home_drink.active():
		home_drink.arrived(self)
		return
	if yard_rest.active():
		yard_rest.arrived(self)
		return
	if timed_course.active():
		timed_course.arrived(self)
		return
	if course.active():
		course.arrived(self)
		return
	if water.active():
		water.arrived(self)
		return
	if visitors.active():
		visitors.arrived(self)
		return
	if in_yard and outdoor_commands.phase == "perform" and outdoor_commands.key == "come":
		outdoor_commands.arrived = true
		_travel_left = 0
		return
	if in_yard and activity == "dig_walk":
		_travel_left = 0
		activity = "digging"
		activity_left = 4
		clip_requested.emit("dig")
		return
	if in_yard and activity == "outing_walk":
		_travel_left = 0
		activity = "outing_pause"
		activity_left = 4
		clip_requested.emit("sit_idle")
		say("Chwila prywatności w trawie…")
		changed.emit()
		return
	if in_yard and activity == "hide_walk" and hide_game.arrive():
		_travel_left = 0
		activity = "hide_sniff"
		clip_requested.emit("sniff")
		say(hide_game.hint())
		changed.emit()
		return
	if in_yard and activity == "sniff_walk" and sniff_spot >= 0:
		_travel_left = 0
		activity = "sniff"
		activity_left = 3.0
		clip_requested.emit("sniff")
		say("Ciekawe, co kryje ten zapach…")
		changed.emit()
		return
	if activity != "walk": return
	_travel_left = 0
	if not _sequence_id.is_empty():
		_advance_behavior()
		return
	activity = "idle"
	clip_requested.emit("idle")
	changed.emit()

func performance_finished(trial_id: int) -> void:
	if trial_id == training.trial_id and training.phase == "attempt" and not suspended:
		performance_done = true

func begin_training(key: String, guided: bool, marker: bool = false, gentle: bool = false) -> bool:
	if not writable or suspended: return false
	player_activity()
	if is_sleeping():
		say("Najpierw spokojnie obudź pieska.")
		return false
	if busy(false) and not (training.phase == "idle" and _inviting()):
		say("Poczekaj, aż piesek skończy tę czynność.")
		return false
	var tired := pet.fatigue >= 50
	var before := pet.to_dict()
	var result := training.begin(pet, key, guided, -1, marker, gentle)
	if not result.ok:
		say(result.message)
		return false
	_answer_action("training")
	_cancel_motion()
	activity_left = 0
	record_training_start(guided, tired)
	activity = "idle"
	if not commit_action(before, "Nie udało się zapisać początku ćwiczenia. Spróbuj ponownie."):
		training.cancel()
		changed.emit()
		return false
	performance_done = false
	pose = "sit" if key in ["sit", "paw", "stay"] and training.will_succeed else "stand"
	var clip: String = {"come": "walk", "sit": "sit_down", "paw": "give_paw", "lie": "lie_down", "bow": "play_bow", "bark": "bark_stand", "stay": "sit_down", "spin": "spin", "roll": "roll"}[key] if training.will_succeed else "head_tilt_stand"
	attention_requested.emit(true)
	if not training.marker_mode: performance_requested.emit(clip, training.trial_id)
	say(result.message)
	changed.emit()
	return true

func mark_sit() -> bool:
	if suspended or not writable or not training_view_active: return false
	var result := training.mark_sit()
	say(result.message)
	if result.ok: sound_requested.emit("ui")
	changed.emit()
	return result.ok

func give_reward(kind: String) -> bool:
	if suspended or not writable: return false
	player_activity()
	var before := pet.to_dict()
	var result := training.reward(pet, kind, _local_now())
	if not result.ok:
		say(result.message)
		return false
	var daily_bonus := PracticeSystem.record(pet, training.trick, _local_now())
	if daily_bonus: result.message = "Miło poćwiczyć razem! +2 więzi."
	wellbeing.shared_time("training")
	SharedActivities.record(pet, "training")
	var adventure_completed := DailyAdventure.record(pet, "trick", _local_now())
	_note("reward_" + kind)
	if not commit_action(before, "Nie udało się zapisać ćwiczenia. Postęp pozostaje bez zmian."): return false
	if adventure_completed: result.message += " Przygoda ukończona! Pamiątka w Albumie."
	sound_requested.emit("success")
	if kind == "treat": sound_requested.emit("treat")
	_reward_from_training = true
	activity = "happy"
	activity_left = 1.4
	if pose == "sit":
		clip_requested.emit("tail_wag_sit")
	else:
		clip_requested.emit("treat_take_stand" if kind == "treat" else "tail_wag_stand")
	say(result.message)
	changed.emit()
	return true

func rename_pet(value: String) -> bool:
	var clean := value.strip_edges().replace("\n", " ").replace("\t", " ")
	if not writable or clean.is_empty(): return false
	pet.pet_name = clean.left(24)
	var saved := flush(true)
	changed.emit()
	return saved

# Rewards and attempts must commit once or roll back the entire action.
func commit_action(before: Dictionary, failure: String) -> bool:
	if flush(): return true
	pet = PetState.from_dict(before)
	wellbeing.begin(pet, 0, false)
	say(failure)
	changed.emit()
	return false

# Ordinary care is retryable. Keep its emotions and time with its needs.
func flush(keep_pending: bool = false) -> bool:
	if pet == null or storage == null: return false
	# A late focus-out/close after pause must not move either absence watermark.
	if suspended: return save_ok
	_save_left = 25.0
	if not writable:
		save_ok = false
		return false
	var emotion_before := pet.emotion.duplicate(true)
	var seen_before := pet.last_seen_at
	if not pet.resting: pet.rhythm.erase("manual_left")
	wellbeing.save_into(pet, _local_now())
	pet.last_seen_at = maxf(pet.last_seen_at, Time.get_unix_time_from_system())
	save_ok = storage.save_pet(pet)
	if not save_ok: last_issue = "write_failed"
	if not save_ok and not keep_pending:
		pet.emotion = emotion_before
		pet.last_seen_at = seen_before
		wellbeing.begin(pet, 0, false)
	# A failed save is usually rolled back by the caller; never announce its discovery.
	if save_ok and not _pending_discovery.is_empty(): _discovery_message = _pending_discovery
	_pending_discovery = ""
	save_status.emit(save_ok)
	return save_ok

func suspend_session() -> void:
	if in_bath: cancel_bath()
	home_idea = ""
	if not active or suspended: return
	wellbeing.observe(pet, not is_sleeping() and emotional_foreground)
	_cancel_invitation()
	cancel_cuddle()
	cancel_touch_game()
	training.cancel()
	if in_yard: change_yard(false)
	_cancel_motion()
	activity_left = 0
	activity = "sleep" if is_sleeping() else "idle"
	flush(true)
	suspended = true

func resume_session() -> void:
	if not active or not suspended: return
	var now := Time.get_unix_time_from_system()
	var seen := pet.last_seen_at
	var was_resting := pet.resting
	var away := maxf(0, now - seen)
	if place_visit_at == 0 or away > SharedActivities.VISIT_GAP:
		place_visit_at = SharedActivities.visit_start(pet, now, away)
	episode.note_absence(self, seen, now, _local_now())
	NeedsSystem.catch_up_rhythm(pet, now, _local_now())
	wellbeing.returned(pet, away)
	episode.reconcile(self, now, _local_now())
	PracticeSystem.sync(pet, _local_now())
	suspended = false
	activity = "sleep" if is_sleeping() else "idle"
	if pet.resting: place_requested.emit("rest")
	clip_requested.emit("sleep" if pet.resting else "idle")
	pose = "stand"
	var news := _reflect()
	var report := _update_life(seen, now, was_resting)
	if away > 300:
		_note("visit")
		say(reunion_greeting(away).text)
	elif not news.is_empty():
		say(news)
	if not in_yard and not in_bath: _sync_rhythm_on_return(away)
	flush()
	changed.emit()
	if report: away_report_ready.emit()

func care_before_company() -> String:
	return CareEpisode.urgent(pet)

func _tick_invitations(delta: float) -> void:
	if bobik_acting and invitation.is_empty(): return
	if not attention_available or is_sleeping() or busy(): return
	if not invitation.is_empty():
		if not invitation_presented or sleep_warning or not care_before_company().is_empty(): return
		invitation.remaining -= delta
		if float(invitation.remaining) <= 0:
			_finish_invitation("ignored")
		elif not in_yard and not invitation.get("follow_up", false):
			var elapsed := InitiativeSystem.RESPONSE_SECONDS - float(invitation.remaining)
			if elapsed < InitiativeSystem.SECOND_GESTURE_AT: return
			if activity == "approach" or invitation.get("carrying", false): return
			if invitation.kind == "cuddle" and not invitation.get("arrived", false): return
			invitation.follow_up = true
			clip_requested.emit(InitiativeSystem.FOLLOW_UP[invitation.kind][1])
			changed.emit()
		return
	if not initiatives_enabled or not writable or training_view_active or sleep_warning: return
	_initiative_wait = maxf(0, _initiative_wait - delta)
	if _initiative_wait <= 0.000001:
		_initiative_wait = InitiativeSystem.VISIT_DELAY
		offer_initiative()

func offer_initiative(kind: String = "", now: float = -1.0) -> bool:
	if _sequence_id.begins_with("recovery_") or _sequence_id == "seek_company" or not carried_toy.is_empty() or not episode.recovery_choice.is_empty(): return false
	if pet == null or sleep_warning or not care_before_company().is_empty(): return false
	if not CareEpisode.kind(pet).is_empty(): return false
	if SharedActivities.quiet(pet, now): return false
	if in_yard: return YardInvitations.offer(self, kind, now)
	if in_bath: return false
	if not active or not writable or suspended or not initiatives_enabled or not attention_available or busy() or is_sleeping() or not invitation.is_empty() or not play.kind.is_empty(): return false
	if now < 0: now = Time.get_unix_time_from_system()
	if not is_finite(now) or now - float(pet.social.last_offer_at) < InitiativeSystem.home_interval(pet): return false
	var quiet_hours := DailyRhythm.quiet(pet, _local_now())
	if kind.is_empty():
		var wants_contact := float(pet.needs.contact) < CompanionVoice.NEED_LIMIT
		var would_play := float(pet.needs.play) < CompanionVoice.NEED_LIMIT or (wellbeing.misses_company() and not wants_contact)
		var friend := Social.favorite(pet)
		var may_visit: bool = friends_enabled and not friend.is_empty() and not wants_contact and not quiet_hours and not DailyRhythm.should_sleep(pet,_local_now()) and pet.fatigue < 55 and pet.needs.energy >= 40
		kind = "friend" if may_visit and randf() < 0.30 else InitiativeSystem.choose(pet, -1, quiet_hours, would_play, now)
	elif kind == "friend":
		if not friends_enabled or quiet_hours or Social.favorite(pet).is_empty() or pet.fatigue >= 55 or pet.needs.energy < 40: return false
	elif float(InitiativeSystem.weights(pet, quiet_hours, now).get(kind, 0)) <= 0:
		return false
	var previous_offer: float = pet.social.last_offer_at
	pet.social.last_offer_at = now
	if not flush():
		pet.social.last_offer_at = previous_offer
		return false
	_cancel_motion()
	_follow_target = Vector2.INF
	activity = "initiative"
	activity_left = 0
	pose = "sit" if kind == "cuddle" else "stand"
	invitation = {"kind": kind, "remaining": InitiativeSystem.RESPONSE_SECONDS}
	if kind == "friend":
		invitation.guest = Social.favorite(pet)
		destination_requested.emit(RoomLayout.STATIONS.door.stand)
		clip_requested.emit("walk")
	elif kind == "cuddle":
		approach_for_contact()
	else:
		_approach("bored" if kind == "ball" else "toys", false)
		if kind in ["ball", "tug"]: clip_requested.emit("run")
	initiative_requested.emit(kind)
	say(InitiativeSystem.invitation_text(pet, kind))
	changed.emit()
	return true

func _cancel_invitation() -> void:
	_initiative_wait = InitiativeSystem.VISIT_DELAY
	if invitation.is_empty(): return
	var was_inviting := _inviting()
	invitation.clear()
	if was_inviting:
		_cancel_motion()
		activity = "idle"
		activity_left = 0
		clip_requested.emit("sit_idle" if pose == "sit" else "idle")

func _finish_invitation(response: String) -> void:
	if invitation.is_empty() or not writable: return
	var before := pet.to_dict()
	var kind: String = invitation.kind
	_cancel_invitation()
	if kind.begins_with("yard_"):
		# Skipping an outdoor invitation never changes interest, needs or bond.
		if response == "accepted" and kind in ["yard_ball", "yard_hide"]:
			InitiativeSystem.record(pet, "ball" if kind == "yard_ball" else "cups", response, Time.get_unix_time_from_system())
	elif kind != "friend":
		InitiativeSystem.record(pet, kind, response, Time.get_unix_time_from_system())
	if not flush():
		pet = PetState.from_dict(before)
		wellbeing.begin(pet, 0, false)
	elif response == "ignored" and not kind.begins_with("yard_"):
		# The puppy moves on. This quiet moment can be interrupted by any care action.
		activity = "behavior"
		activity_left = 5.0
		pose = "lie" if kind == "cuddle" else "stand"
		clip_requested.emit("idle_lie" if kind == "cuddle" else "sniff")
		_brain_left = 6.0
	changed.emit()

func _answer_action(kind: String) -> void:
	player_activity()
	if invitation.is_empty(): return
	if kind == invitation.kind:
		_finish_invitation("accepted")
	else:
		# Caring in another way is not a rejection of the dog.
		_cancel_invitation()

func decline_invitation() -> void:
	if suspended or invitation.is_empty(): return
	_finish_invitation("declined")
	say("Dobrze, może później. Teraz chwila własnych spraw.")

func accept_invitation() -> bool:
	if suspended or invitation.is_empty(): return false
	var kind: String = invitation.kind
	if kind.begins_with("yard_"): return YardInvitations.accept(self)
	if kind == "friend":
		var who: String = invitation.guest
		var issue := ActivityAccess.reason(self,"club")
		if not issue.is_empty():
			say(issue)
			return false
		_finish_invitation("accepted")
		social_visit_requested.emit(who)
		return true
	if kind == "cuddle": return start_cuddle()
	if kind == "ball":
		if not play_readiness().is_empty():
			say(play_readiness())
			return false
		_finish_invitation("accepted")
		ball_aim_requested.emit()
		return true
	return start_touch_game(kind)

func play_readiness() -> String:
	return ActivityAccess.play(self)

func start_touch_game(request: String, options := {}) -> bool:
	var kind := str(SkillPlaySystem.VARIANTS.get(request, request))
	if kind not in ["tug", "cups"] and kind not in SkillPlaySystem.EXTRA: return false
	if in_yard and kind == "socks": return false
	if not in_yard and (request not in ActivityAccess.HOME_SUPPORTED or options.get("alternate", false)):
		say("W tę zabawę zagramy na podwórku. Wyjdźmy najpierw na zewnątrz.")
		return false
	if play.phase == "result" and activity == "happy" and writable and not suspended:
		activity = "idle"
		activity_left = 0
	if request in SkillPlaySystem.VARIANTS: options = {"alternate": true}
	return _begin_touch_game(kind, options)

func _begin_touch_game(kind: String, options := {}) -> bool:
	if not PetState.PLAY_KEYS.has(kind) and kind not in SkillPlaySystem.EXTRA: return false
	var reason := play_readiness()
	if not reason.is_empty():
		last_issue = "play_blocked"
		say(reason)
		return false
	if kind == "freestyle":
		play.dance_skills = SkillPlaySystem.known_dance_skills(pet)
		if play.dance_skills.is_empty() and not in_yard:
			play.dance_skills.assign(SkillPlaySystem.WARM_UP.keys())
		if play.dance_skills.is_empty():
			say("Najpierw poćwiczmy Siad lub inną sztuczkę do 50%. Potem zatańczymy razem!")
			return false
	# A pass with the same ball also answers the dog's invitation.
	_answer_action("ball" if kind == "passes" else kind)
	_cancel_motion()
	if kind == "tug":
		var record := TugRecord.read(storage.path, options.get("alternate", false))
		play.tug_best = record.best
		play.tug_demo_seen = record.seen or play.tug_demo_seen
	_emotional_play_engaged = false
	pregame_idle = 0
	play.start(kind, options.get("layout", 0) if kind == "leaves" else 0)
	if options.get("alternate", false): play.set_alternate()
	if kind == "cups2" and options.has("level"):
		var best := SkillRecords.read(storage.path, "cups2")
		play.select_cups(clampi(options.level, 0, int(best.score)))
	if kind == "freestyle" and options.has("steps"): play.set_dance(options.steps, options.get("finale", ""))
	if kind == "frisbee" and options.has("shot"): play.repeat_throw(options.shot)
	if not in_yard and kind in ActivityAccess.HOME_SUPPORTED:
		var mood := str(pet.life.mood)
		if "playful" in pet.habits and mood not in ["calm","sleepy"]: mood = "playful"
		var mode := int(options.get("mode", 1 if mood == "playful" else 0))
		play.prepare_home(mode, mood)
		if play.is_home_match():
			play.rope.tap = options.get("tap", false)
			play.home_best = SkillPlaySystem.HomeScores.read(storage.path, kind, play.difficulty)
	if play.uses_skill_record():
		play.best_record = SkillRecords.read(storage.path, play.record_key())
	activity = "touch_play"
	activity_left = 0
	pose = "stand"
	clip_requested.emit("play_bow")
	attention_requested.emit(false)
	if kind != "ball": touch_game_opened.emit(kind)
	changed.emit()
	return true

func throw_ball(target: Vector2, origin: Vector2 = RoomLayout.STATIONS.ball.position) -> bool:
	if not target.is_finite() or not origin.is_finite(): return false
	origin = RoomLayout.clamp_walk(origin)
	target = RoomLayout.clamp_walk(origin + (target - origin).limit_length(YardFetch.MAX_DISTANCE)) if in_yard else RoomLayout.clamp_walk(target)
	if in_yard and origin.distance_to(target) < 40: return false
	if not _begin_touch_game("ball"): return false
	_emotional_play_engaged = true
	if in_yard: fetch.start(origin, target)
	_travel_left = 90.0
	activity = "approach"
	_pending_action = "touch_ball"
	_pending_by_player = true
	say("Piłka w ruch! %s biegnie ją złapać." % pet.pet_name)
	ball_throw_requested.emit(RoomLayout.clamp_walk(target), _approach_token)
	changed.emit()
	return true

func catch_ball() -> bool:
	if not writable or suspended or not in_yard or not fetch.tap(): return false
	player_activity()
	play.finish_ball()
	_settle_touch_game()
	return true

func play_cue() -> void:
	if not writable or suspended: return
	pregame_idle = 0
	# Starting a timer or asking for a hint alone is not participation.
	if play.dance_listening(): _emotional_play_engaged = true
	if play.phase == "found": _emotional_play_engaged = true
	var demo_complete := play.kind == "tug" and play.phase == "demo_done"
	play.cue()
	if demo_complete and not TugRecord.write(storage.path, play.tug_best, true, play.playful):
		say("Nie zapisano ukończenia pokazu. Postępy pieska są bez zmian.")
	_settle_touch_game()
	changed.emit()

func play_press(point: Vector2) -> void:
	if writable and not suspended:
		play.press(point)
		if play.held: pregame_idle = 0

func play_move(point: Vector2) -> void:
	if not writable or suspended: return
	play.move(point)
	_settle_touch_game()

func play_release(point: Vector2, cancelled: bool = false) -> void:
	if not writable or suspended: return
	var phase := play.phase
	var held := play.held
	var before_dance := play.dance_index
	var launches := play.bubbles.launched
	var offers := play.tag_offers
	play.release(point, cancelled)
	if not cancelled:
		match play.kind:
			"leaves":
				if held and play.leaves.phase == "rush": _emotional_play_engaged = true
			"socks":
				if held and play.phase == "roll": _emotional_play_engaged = true
			"freestyle":
				if play.dance_index > before_dance: _emotional_play_engaged = true
			"cups2":
				if phase == "guess" and play.phase in ["reveal", "result"] and play.selected_cup >= 0: _emotional_play_engaged = true
			"cups":
				if phase == "hide" and play.phase == "cover": _emotional_play_engaged = true
			"tug":
				if held and play.tug_pulled and (play.is_home_match() or (play._valid_point(point) and phase in ["pull", "warning", "dog_pull", "recover"])): _emotional_play_engaged = true
			"passes":
				if phase == "aim" and play.phase == "return":
					_emotional_play_engaged = true
					sound_requested.emit("ball_roll")
			"frisbee":
				if phase == "aim" and play.phase == "flight": _emotional_play_engaged = true
			"tag":
				if play.tag_offers > offers or play.phase == "result" or (phase != play.phase and play.phase == "run"): _emotional_play_engaged = true
			"bubbles":
				if play.bubbles.launched > launches: _emotional_play_engaged = true
	_settle_touch_game()

func _settle_touch_game() -> void:
	if play.phase != "result" or play.settled or suspended or not writable: return
	play.settled = true
	var before := pet.to_dict()
	var kind := play.kind
	var unfinished := kind == "passes" and play.rounds < 3
	if unfinished or play.drill or (not _emotional_play_engaged and not play.success and not (kind == "tug" and play.strokes > 0)):
		activity = "idle"
		activity_left = 0
		say(play.hint() if play.drill else "Możemy spróbować jeszcze raz, gdy zechcesz.")
		changed.emit()
		return
	wellbeing.shared_time("round_" + kind)
	# Accuracy and distance are distinct scores for the same favorite toy.
	SharedActivities.record(pet, "ball" if kind == "passes" else kind)
	var memory := SkillPlaySystem.memory_key(kind)
	# Leaves and socks have their own activity history, with no legacy toy counter.
	if memory in pet.social.games:
		pet.social.games[memory] = mini(PetState.MAX_EVENT_COUNT, int(pet.social.games[memory]) + 1)
	var now := Time.get_unix_time_from_system()
	var bonus := false
	var fetch_origin := fetch.origin
	var fetch_distance := fetch.distance
	var fetch_precise := fetch.precise
	var fetch_round := fetch.active and kind == "ball"
	var record := fetch_round and fetch_distance > pet.yard_record
	if record: pet.yard_record = fetch_distance
	var shared := play.success or (in_yard and kind == "tug" and play.strokes > 0)
	if shared and now - float(pet.social.last_reward_at) >= TouchPlaySystem.REWARD_INTERVAL:
		if in_yard: NeedsSystem.change(pet, {"hygiene": -9})
		pet.social.last_reward_at = maxf(float(pet.social.last_reward_at), now)
		_apply_care_effects("play", {"play": 18, "contact": 6, "energy": -3, "hygiene": -1})
		if fetch_round:
			var award := FetchRewards.award(pet, fetch_precise, _local_now())
			BondLevels.add(pet, float(award.bond), _local_now())
			bonus = award.bonus
		else: BondLevels.add(pet, 0.35, _local_now())
		_note("play")
	pet.remember("touch_play_" + kind, "Wspólna zabawa: " + play.display_name(), "Pierwsza runda zabawy sterowanej dotykiem.", now)
	if kind == "bubbles" and play.stars == 3:
		pet.remember("bubbles_three_stars", "Łapaczka baniek", "Pierwsze trzy gwiazdki za wspólne bańki mydlane.", now)
	if kind == "freestyle" and "wag" not in play.dance_skills and not play.dance_grades.has(0):
		pet.remember("freestyle_full", "Pierwszy wspólny taniec", "Cały układ poznanych sztuczek bez pominięcia komendy.", now)
	_reward_from_training = false
	activity = "happy"
	activity_left = 1.4
	clip_requested.emit("tail_wag_stand" if shared else "head_tilt_stand")
	if play.success:
		wellbeing.add_joy(memory, float(play.tug_stars()) * 4.0 if kind == "tug" else 10.0)
		sound_requested.emit("success")
		if in_yard: yard_rest.note_play()
	say(play.hint())
	if fetch_round:
		say(("Aport %.1f m! " % fetch_distance).replace(".", ",") + "%s%s" % [ "Nowy rekord! " if record else "", ("Celnie! +1 więzi." if bonus else ("Celnie! Dobry chwyt." if int(pet.fetch_rewards.precise) >= FetchRewards.DAILY_LIMIT else "Celnie! Premia odpoczywa 30 s.") if fetch_precise else "Następnym razem dotknij pieska przy złapaniu.")])
	fetch.reset()
	if fetch_round: outdoor_commands.offer_recall(fetch_origin)
	if kind == "ball": play.reset()
	var saved := commit_action(before, "Nie udało się zapisać rundy. Postęp pozostał bez zmian.")
	if saved and play.uses_skill_record():
		if SkillRecords.write(storage.path, play):
			play.best_record = SkillRecords.read(storage.path, play.record_key())
			say(play.hint())
		else:
			play.home_record_failed = true
			say("Runda zakończona, ale nie udało się zapisać rekordu.")
	if kind == "ball": ball_caught.emit(fetch_precise)
	if kind == "tug" and saved:
		if TugRecord.write(storage.path, play.tug_good, play.tug_demo_seen, play.playful, play):
			play.tug_best = maxi(play.tug_best, play.tug_good)
		else:
			play.home_record_failed = true
			say("Wynik rundy jest widoczny, ale nie udało się zapisać rekordu.")
	if play.is_home_match():
		play.home_record_failed = not saved or play.home_record_failed
		play.home_best = SkillPlaySystem.HomeScores.read(storage.path, kind, play.difficulty)
	changed.emit()

func cancel_touch_game() -> void:
	pregame_idle = 0
	outdoor_commands.cancel()
	if hide_game.active(): cancel_hide()
	fetch.reset()
	if play.kind.is_empty(): return
	play.reset()
	_cancel_motion()
	activity = "idle"
	activity_left = 0
	pose = "stand"
	clip_requested.emit("idle")
	touch_game_closed.emit()
	changed.emit()

func is_sleeping() -> bool:
	return night_sleep or pet.resting

func walk_speed() -> float:
	return LifeSystem.walk_speed(pet) * ([0.85, 0.90, 1.0, 1.08][feeling_state()]) * (0.75 if groggy_left > 0 else (0.85 if DailyRhythm.quiet(pet, _local_now()) else 1.0))

func set_training_view(value: bool) -> void:
	if training_view_active == value: return
	training_view_active = value
	_trick_wait = 10.0
	if not value:
		if training.marker_mode: training.cancel()
		return
	player_activity()
	if not _sequence_id.is_empty():
		_cancel_motion()
		activity = "idle"
		activity_left = 0
		clip_requested.emit(PetAnimator.BASE.get(pose, "idle"))

func player_activity() -> void:
	wake_report_left = 0
	_yard_dark_idle = 0
	_idle_seconds = 0
	sleep_warning = false
	_attention_shown = false
	_follow_target = Vector2.INF

func follow_room(point: Vector2) -> void:
	if not writable or suspended: return
	player_activity()
	_follow_target = RoomLayout.clamp_walk(point)
	_follow_left = 3.0

func _announce_wake(force: bool = false) -> void:
	var slot := DailyRhythm.wake_slot(pet, _local_now())
	if not force and slot <= float(pet.rhythm.wake_notice_at): return
	pet.rhythm.wake_notice_at = maxf(float(pet.rhythm.wake_notice_at), slot)
	just_woke = true
	wake_report_left = 60
	say(CompanionVoice.wake_report(self).text)

func _sync_rhythm_on_return(away: float = 0.0) -> void:
	if not writable: return
	DailyRhythm.adapt(pet, _local_now())
	if float(pet.rhythm.awake_until) > _local_now() + DailyRhythm.VISIT_SECONDS: pet.rhythm.awake_until = 0.0
	if DailyRhythm.should_sleep(pet, _local_now()):
		_enter_sleep("night" if DailyRhythm.phase(pet, _local_now()) == "night" else "nap", false)
		place_requested.emit("rest")
	elif pet.resting and pet.rhythm.has("manual_left"):
		scheduled_sleep = false
		night_sleep = false
		automatic_nap = false
		activity = "sleep"
		pose = "sleep"
		place_requested.emit("rest")
		clip_requested.emit("sleep")
	else:
		scheduled_sleep = false
		night_sleep = false
		pet.resting = false
		BobikMemory.wake(pet)
		activity = "idle"
		activity_left = 0
		var greeting_clip: String = reunion_greeting(away).clip if away > 300 else "idle"
		pose = PetAnimator.CLIPS[greeting_clip][1]
		clip_requested.emit(greeting_clip)
		if not DailyRhythm.scheduled_sleep(pet, _local_now()): _announce_wake()
		episode.present(self)
	_bedtime_seconds = 0
	sleep_warning = false

func _tick_rhythm(delta: float) -> void:
	if portal_active: return
	if cuddle.phase != "idle" and DailyRhythm.should_sleep(pet, _local_now()):
		cancel_cuddle()
	groggy_left = maxf(0, groggy_left - delta)
	if not writable: return
	var due := DailyRhythm.should_sleep(pet, _local_now())
	var waiting := play.phase == "practice" or (play.kind in ["bubbles", "freestyle"] and play.phase == "ready") or (play.kind == "cups" and play.phase == "hide") or (play.kind == "tug" and play.phase in ["demo_pull", "demo_warning", "demo_done"])
	if play.is_home_match():
		waiting = play.phase in ["ready", "guess", "between", "pull", "drag", "match"]
	elif play.home_round:
		waiting = waiting or play.phase in ["ready", "repeat", "found"] or (play.kind == "tug" and not play.tug_started)
	if due and waiting:
		pregame_idle += delta
		if pregame_idle < PREGAME_TIMEOUT: return
		cancel_touch_game()
		say("Zabawa poczeka do pobudki.")
	else: pregame_idle = 0
	if scheduled_sleep:
		if not due: _wake(false)
		return
	if is_sleeping():
		if due and pet.rhythm.has("manual_left"):
			_enter_sleep("night" if DailyRhythm.phase(pet, _local_now()) == "night" else "nap", false)
		return
	# A started action finishes; an open training tab or repeated strokes do not
	# postpone the whole day's sleep. Manual wake grants one bounded visit.
	if not due:
		_bedtime_seconds = 0
		sleep_warning = false
	elif training.phase == "idle" and (play.kind.is_empty() or play.phase == "result") and not busy():
		if not sleep_warning:
			sleep_warning = true
			say("Chce mi się spać. Za chwilę samodzielnie pójdę do legowiska.")
		_bedtime_seconds += delta
		if _bedtime_seconds >= 20 and _sequence_id not in ["night", "nap"]:
			if play.phase == "result": cancel_touch_game()
			if in_yard and not change_yard(false): return
			_start_behavior("night" if DailyRhythm.phase(pet, _local_now()) == "night" else "nap")
		return
	if in_yard or training_view_active or not attention_available or busy() or is_sleeping(): return
	_idle_seconds += delta
	if not due and _idle_seconds >= 60 and not _attention_shown and invitation.is_empty() and _sequence_id.is_empty() and CareEpisode.kind(pet).is_empty():
		_attention_shown = true
		_start_behavior("wait")

func _start_behavior(id: String) -> void:
	if not invitation.is_empty(): _cancel_invitation()
	_cancel_motion()
	_sequence_id = id
	if id == "ball" and not DailyRhythm.quiet(pet, _local_now()) and pet.needs.energy >= 45 and pet.fatigue < 65:
		_sequence = _fetch_toy(SharedActivities.favorite_toy(pet))
	else:
		_sequence = BehaviorSystem.steps(id, pet, DailyRhythm.quiet(pet, _local_now()))
	if BehaviorSystem.BEHAVIORS.has(id):
		_recent_behaviors.push_front(id)
		if _recent_behaviors.size() > 3: _recent_behaviors.resize(3)
		_last_behavior_place = BehaviorSystem.BEHAVIORS[id][1]
	_advance_behavior()

func _advance_behavior() -> void:
	if _sequence.is_empty():
		if _sequence_id.begins_with("own_") and writable and not suspended:
			var id := _sequence_id.trim_prefix("own_")
			Growth.notice(pet, id)
			if id == "hide":
				home_idea = id
				cooldowns["idea"] = 35.0
			Growth.grow(pet, PersonalitySystem.day_of(_local_now()), ["independent"] if id != "gift" else ["empathy"])
		var event: String = {"window": "window", "door": "door", "toys": "play"}.get(_sequence_id, "")
		_sequence_id = ""
		activity = "idle"
		activity_left = 0
		_brain_left = randf_range(9, 15)
		if not event.is_empty():
			_observe(event)
			if not _pending_discovery.is_empty(): flush()
		clip_requested.emit(PetAnimator.BASE.get(pose, "idle"))
		return
	var step: Dictionary = _sequence.pop_front()
	if step.has("carry"):
		if carried_toy == "ball" and step.carry == "" and _sequence_id == "recovery_ball":
			var before := pet.to_dict()
			if pet.remember("comfort_ball", "Znów mam ochotę na piłkę", "Po wspólnej chwili pocieszenia piesek przyniósł Ci piłkę.") and not flush():
				pet = PetState.from_dict(before)
		carried_toy = step.carry
		_advance_behavior()
	elif step.has("point"):
		activity = "walk"
		activity_left = 0
		pose = "stand"
		_travel_left = 90.0
		destination_requested.emit(step.point)
		clip_requested.emit("walk")
	elif step.has("sleep"):
		if not DailyRhythm.should_sleep(pet, _local_now()):
			_cancel_motion()
			activity = "idle"
			clip_requested.emit("idle")
		else:
			_enter_sleep(step.sleep)
	else:
		activity = "behavior"
		activity_left = float(step.seconds)
		pose = PetAnimator.CLIPS[step.clip][1]
		clip_requested.emit(step.clip)
	changed.emit()

func _enter_sleep(kind: String, observe: bool = true) -> void:
	_cancel_invitation()
	_cancel_motion()
	night_sleep = kind == "night"
	automatic_nap = kind == "nap"
	scheduled_sleep = DailyRhythm.should_sleep(pet, _local_now())
	_follow_target = Vector2.INF
	pet.resting = true
	wake_report_left = 0
	sleep_warning = false
	_sleep_elapsed = 0
	activity = "sleep"
	activity_left = 0
	pose = "sleep"
	pet.rhythm.erase("manual_left")
	if automatic_nap: DailyRhythm.note_nap(pet, _local_now())
	clip_requested.emit("sleep")
	say(DailyRhythm.sleep_label(pet, _local_now()))
	if observe: _observe("rest")
	flush()
	changed.emit()

func change_yard(enabled: bool) -> bool:
	return YardActivities.change_yard(self, enabled)

func start_sniff(spot: int = -1) -> bool:
	return YardActivities.start_sniff(self, spot)

func _finish_sniff() -> void:
	YardActivities._finish_sniff(self)

func bath_readiness() -> String:
	return BathCare.bath_readiness(self)

func start_bath() -> bool:
	return BathCare.start_bath(self)

func finish_bath() -> bool:
	return BathCare.finish_bath(self)

func cancel_bath() -> void:
	BathCare.cancel_bath(self)

func _tick_travel(delta: float) -> void:
	if not writable or suspended: return
	if _travel_left > 0:
		_travel_left -= delta
		if _travel_left <= 0:
			if hide_game.active(): cancel_hide()
			if play.kind == "ball": cancel_touch_game()
			_cancel_invitation()
			_cancel_motion()
			activity = "idle"
			clip_requested.emit("idle")
	if _follow_target.is_finite() and not busy():
		_follow_left -= delta
		if _follow_left <= 0:
			var target := _follow_target
			_follow_target = Vector2.INF
			move_to(target, false)

func _tick_yard(delta: float) -> void:
	YardActivities._tick_yard(self, delta)

func start_hide(kind: String, seed_value: int = 0) -> bool:
	return YardActivities.start_hide(self, kind, seed_value)

func choose_hide_bush(spot: int) -> bool:
	return YardActivities.choose_hide_bush(self, spot)

func _tick_hide(delta: float) -> void:
	YardActivities._tick_hide(self, delta)

func _handle_hide_event(event: String) -> void:
	YardActivities._handle_hide_event(self, event)

func _finish_hide() -> void:
	YardActivities._finish_hide(self)

func cancel_hide() -> void:
	YardActivities.cancel_hide(self)

func _return_tired() -> bool:
	return YardActivities._return_tired(self)

func start_cuddle(in_room: bool = false) -> bool:
	if not writable or suspended or is_sleeping() or not can_pet():
		say("Przytulimy się, gdy skończę tę chwilę i będę na jawie.")
		return false
	_answer_action("cuddle")
	_cancel_motion()
	room_cuddle = in_room
	cuddle.start(WellbeingSystem.favorite(pet))
	activity = "cuddle"
	activity_left = 0
	if not in_room:
		pose = "lie"
		clip_requested.emit("idle_lie")
		attention_requested.emit(true)
		cuddle_opened.emit()
	changed.emit()
	return true

func stroke_in_room(length: float, spot: int = CuddleSystem.BODY) -> void:
	if not is_finite(length) or length <= 0 or not emotional_foreground or not attention_available: return
	if not room_cuddle and (not can_pet() or not start_cuddle(true)): return
	cuddle_stroke(length, spot)

func end_room_stroke(cancelled: bool = false) -> void:
	if not room_cuddle: return
	end_cuddle_stroke(cancelled)
	cancel_cuddle()

func end_cuddle_stroke(cancelled: bool = false) -> void:
	if not cancelled and cuddle.favorite_hit and cuddle.settled and save_ok and _nuzzle_cooldown <= 0:
		_nuzzle_left = 1.2
	cuddle.release()

func _tick_nuzzle(delta: float) -> void:
	var in_dialog := cuddle.phase == "result" and not room_cuddle
	var available := attention_available and activity == "idle" and not busy() and invitation.is_empty()
	var needs_rest := is_sleeping() or sleep_warning or not CareEpisode.kind(pet).is_empty()
	if not emotional_foreground or not (in_dialog or available) or needs_rest or not episode.recovery_choice.is_empty():
		_nuzzle_left = 0.0
		return
	_nuzzle_left = maxf(0.0, _nuzzle_left - delta)
	if _nuzzle_left > 0: return
	_nuzzle_cooldown = 30.0
	var question := "Pogłaszczesz mnie jeszcze?"
	if in_dialog:
		cuddle.reaction = "nuzzle"
		cuddle.feedback = question
		changed.emit()
	else:
		clip_requested.emit("nuzzle")
		say(question)

func cuddle_stroke(length: float, spot: int = CuddleSystem.BODY) -> void:
	if not active or not writable or suspended or is_sleeping() or not emotional_foreground: return
	if cuddle.phase == "idle" or not is_finite(length) or length <= 0: return
	_nuzzle_left = 0.0
	var previous := cuddle.reaction
	var was_favorite := cuddle.favorite_hit
	var purr := cuddle.stroke(length, spot)
	if purr: sound_requested.emit("purr")
	if cuddle.favorite_hit and not was_favorite and CareEpisode.kind(pet).is_empty():
		sound_requested.emit("pet_happy")
	var animate := purr or previous != cuddle.reaction
	if room_cuddle and animate: clip_requested.emit(cuddle.reaction)
	if cuddle.phase == "result" and not cuddle.settled:
		_finish_cuddle()
	elif animate or was_favorite != cuddle.favorite_hit:
		changed.emit()

func _finish_cuddle() -> void:
	cuddle.settled = true
	var before := pet.to_dict()
	var needs_before := pet.needs.duplicate()
	var now := Time.get_unix_time_from_system()
	var last: float = pet.social.get("activities", {}).get("last_cuddle_at", 0.0)
	var soothed := CareEpisode.kind(pet) == CareEpisode.SAD
	if now - last < WellbeingSystem.REWARD_INTERVAL and not soothed:
		changed.emit()
		return
	NeedsSystem.change(pet, {"contact": 24, "play": 4})
	if cuddle.favorite_hit:
		pet.remember("cuddle_favorite", "Ulubione głaski", "Najbardziej lubię głaski " + WellbeingSystem.favorite_label(pet) + ".")
	_note("pet")
	wellbeing.observe(pet)
	wellbeing.shared_time("cuddle", 12)
	SharedActivities.record(pet, "cuddle", now)
	pet.social.activities.last_cuddle_at = now
	wellbeing.comfort(soothed)
	if soothed: CareEpisode.settled(pet.care_episode)
	if not flush():
		pet = PetState.from_dict(before)
		wellbeing.begin(pet, 0, false)
		cuddle.feedback = "Nie udało się zapisać przytulania. Spróbuj ponownie za chwilę."
		say(cuddle.feedback)
		changed.emit()
		return
	care_completed.emit("pet", {"contact": float(pet.needs.contact) - float(needs_before.contact)})
	if soothed: episode.queue_recovery(self)
	say(cuddle.feedback)
	changed.emit()

func cancel_cuddle() -> void:
	if not room_cuddle: _nuzzle_left = 0.0
	if cuddle.phase == "idle": return
	var in_room := room_cuddle
	var was_happy := cuddle.phase == "result"
	room_cuddle = false
	cuddle.cancel()
	activity = "idle"
	activity_left = 0
	pose = "stand"
	if not in_room or not was_happy: clip_requested.emit("idle")
	if not in_room: cuddle_closed.emit()
	changed.emit()
