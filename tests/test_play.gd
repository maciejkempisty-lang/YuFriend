extends SceneTree

var passed := 0
var failed := 0
var directory: String
var serial := 0

func _initialize() -> void:
	var test_root := OS.get_environment("YUFRIEND_TEST_ROOT")
	directory = ("user://" if test_root.is_empty() else test_root).path_join("qa-play-%s" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	_test_memory()
	_test_invitations()
	_test_home_gestures()
	_test_games()
	_test_rewards_and_interruptions()
	_test_migration()
	for file in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory.path_join(file))
	DirAccess.remove_absolute(directory)
	print("PLAY RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS " + label)
	else:
		failed += 1
		push_error("FAIL " + label)

func _game() -> GameSession:
	var game := GameSession.new()
	game.local_clock = func(): return 100 * 86400.0 + 12 * 3600.0
	game.pet = PetState.create(42)
	game.pet.pet_name = "Gloria"
	game.active = true
	game._brain_left = INF
	serial += 1
	game.storage = SaveSystem.new(directory.path_join("pet-%d.json" % serial))
	game.flush()
	return game

func _test_memory() -> void:
	var pet := PetState.create(42, 1000)
	var weights := InitiativeSystem.weights(pet)
	var bond := pet.bond
	var traits := pet.traits.duplicate()
	for index in 3: InitiativeSystem.record(pet, "ball", "accepted", 1000 + index)
	InitiativeSystem.record(pet, "cups", "declined", 1010)
	InitiativeSystem.record(pet, "tug", "ignored", 1020)
	var after := InitiativeSystem.weights(pet)
	check(float(after.ball) > float(weights.ball) and is_equal_approx(float(pet.social.responses.cups.interest), 0.5) and is_equal_approx(float(pet.social.responses.tug.interest), 0.5), "accepted invitations strengthen preferences; refusal and silence preserve interest")
	check(pet.bond == bond and pet.traits == traits, "declining or ignoring does not punish bond or temperament")
	check(pet.milestones.has("initiative_ball") and pet.social.responses.ball.accepted == 3, "three accepted invitations form a remembered ritual")
	check(InitiativeSystem.profile_text(pet).contains("Piłka") and InitiativeSystem.profile_text(pet).contains("później"), "profile explains recent responses")
	for index in 60: InitiativeSystem.record(pet, "ball", "ignored", 1100 + index)
	check(pet.social.recent.size() == 12 and float(pet.social.responses.ball.interest) >= 0.15, "response history and preference adaptation are bounded")
	var restored := PetState.from_dict(pet.to_dict())
	check(restored != null and restored.social == pet.social, "personal response memory survives serialization")
	pet.needs.energy = 20
	check(InitiativeSystem.choose(pet, 0.0) == "cuddle" and InitiativeSystem.choose(pet, 0.99) == "cuddle", "a tired dog proposes quiet contact instead of energetic play")
	var before := pet.social.duplicate(true)
	check(not InitiativeSystem.record(pet, "unknown", "accepted", 2000) and not InitiativeSystem.record(pet, "ball", "invalid", 2000) and pet.social == before, "unknown reactions cannot modify memory")
	for invalid in ["missing", "unknown", "negative", "fraction", "nonfinite", "oversized"]:
		var data := pet.to_dict()
		match invalid:
			"missing": data.erase("social")
			"unknown": data.social.recent = [{"kind": "fly", "response": "accepted", "at": 1000}]
			"negative": data.social.games.ball = -1
			"fraction": data.social.responses.ball.accepted = 1.5
			"nonfinite": data.social.last_reward_at = NAN
			"oversized": data.social.recent.resize(13)
		check(PetState.from_dict(data) == null, "reject malformed response state: " + invalid)

func _test_invitations() -> void:
	var autonomous := _game()
	autonomous._initiative_wait = 0
	autonomous._brain_left = 0.01
	autonomous._process(0.1)
	check(not autonomous.invitation.is_empty() and autonomous.pet.social.last_offer_at > 0, "idle session initiates an invitation without a player action")
	autonomous.free()
	var game := _game()
	check(game.offer_initiative("cuddle"), "an idle dog can initiate contact")
	check(game.accept_invitation() and game.pet.social.responses.cuddle.accepted == 1 and game.invitation.is_empty(), "accepting the invitation performs care and records exactly one response")
	check(not game.accept_invitation() and game.pet.social.responses.cuddle.accepted == 1, "double acceptance cannot duplicate a response")
	check(not game.offer_initiative("ball"), "invitations respect a persistent spacing limit")
	check(game.cuddle.running(), "accepted contact opens the cuddle ritual")
	game.cancel_cuddle()
	game._process(2)
	game.pet.social.last_offer_at = 0
	game.offer_initiative("cups")
	check(game.activity == "approach" and game._pending_action == "toys" and not game.busy(), "an invitation approaches the toys and remains interruptible")
	game.attention_available = false
	game._process(60)
	check(not game.invitation.is_empty() and game.pet.social.responses.cups.ignored == 0, "hidden invitations do not count as ignored")
	game.attention_available = true
	game.invitation_presented = false
	game._process(60)
	check(not game.invitation.is_empty() and game.pet.social.responses.cups.ignored == 0, "an invitation replaced by a need does not count as ignored")
	game.invitation_presented = true
	game._process(InitiativeSystem.RESPONSE_SECONDS + 1)
	check(game.invitation.is_empty() and game.pet.social.responses.cups.ignored == 1, "visible unanswered invitation is remembered once")
	game._process(50)
	check(game.pet.social.responses.cups.ignored == 1, "elapsed time cannot repeat the same ignored response")
	game.pet.social.last_offer_at = 0
	game.offer_initiative("tug")
	game.decline_invitation()
	check(game.pet.social.responses.tug.declined == 1 and game.pet.social.responses.tug.ignored == 0, "later is recorded separately from silence")
	check(game.activity == "idle" and game._pending_action.is_empty(), "declining also cancels the invitation approach")
	game.pet.social.last_offer_at = 0
	game.offer_initiative("ball")
	var before: Dictionary = game.pet.social.responses.duplicate(true)
	game.suspend_session()
	game._process(120)
	game.resume_session()
	check(game.invitation.is_empty() and game.pet.social.responses == before, "backgrounding cancels an invitation without inventing a response")
	game.pet.social.last_offer_at = 0
	game.offer_initiative("ball")
	game.pet.needs.energy = 15
	check(not game.accept_invitation() and not game.invitation.is_empty() and game.pet.social.responses.ball.accepted == 0, "rejected play does not record a false acceptance")
	game.pet.needs.energy = 70
	game.act("clean")
	check(game.invitation.is_empty() and game.pet.social.responses.ball.ignored == 0, "another accepted activity cancels without a negative response")
	game._process(3)
	game.pet.social.last_offer_at = 0
	game.offer_initiative("cuddle")
	var memory: Dictionary = game.pet.social.responses.cuddle.duplicate(true)
	check(game.act("feed") and game.invitation.is_empty() and game.pet.social.responses.cuddle == memory, "feeding during a cuddle invitation leaves response counts and interest unchanged")
	game.arrive_at(game._approach_token)
	game._process(3)
	var last_offer := float(game.pet.social.last_offer_at)
	check(not game.offer_initiative("cuddle", last_offer + 299), "restarting cannot bypass the five minute invitation interval")
	check(game.offer_initiative("cuddle", last_offer + 300), "an invitation is eligible after five minutes")
	game._cancel_invitation()
	game.pet.social.last_offer_at = 0
	game.attention_available = false
	check(not game.offer_initiative("ball"), "no invitation is issued behind a dialog or another tab")
	game.attention_available = true
	game.writable = false
	check(not game.offer_initiative("ball"), "a blocked save cannot mutate invitation memory")
	game.free()

func _test_home_gestures() -> void:
	var voice := CompanionVoice.new()
	var eager := _game()
	var now := Time.get_unix_time_from_system()
	eager.offer_initiative("ball", now)
	eager.accept_invitation()
	check(not eager.offer_initiative("tug", now + 179), "acceptance leaves at least three minutes of quiet")
	check(eager.offer_initiative("tug", now + 180), "another home invitation can follow a shared activity sooner")
	eager.decline_invitation()
	check(not eager.offer_initiative("cups", now + 479), "later keeps the full five-minute interval")
	eager.free()
	for kind in ["ball", "tug", "cuddle", "cups"]:
		var game := _game()
		var clips: Array[String] = []
		game.clip_requested.connect(func(clip: String): clips.append(clip))
		check(game.offer_initiative(kind), "offer starts " + kind)
		if kind != "cuddle": game.arrive_at(game._approach_token)
		if kind in ["ball", "tug"]:
			check(game.invitation.get("carrying", false) and not game.busy(), "return with toy remains interruptible " + kind)
		game.destination_reached()
		var first := voice.describe(game)
		game.invitation_presented = false
		game._tick_invitations(20)
		check(not game.invitation.get("follow_up", false), "hidden offer waits " + kind)
		game.invitation_presented = true
		game._tick_invitations(12)
		var again := voice.describe(game)
		check(again.text != first.text and again.action == first.action and clips.back() == InitiativeSystem.FOLLOW_UP[kind][1], "one specific second gesture " + kind)
		var count := clips.size()
		game._tick_invitations(17)
		check(clips.size() == count, "gesture never loops " + kind)
		var original := game.pet.to_dict()
		game._tick_invitations(1)
		check(game.invitation.is_empty() and not game.busy() and game.pet.social.responses[kind].ignored == 1, "unanswered offer ends quietly " + kind)
		check(game.pet.needs == original.needs and game.pet.bond == original.bond and not game.pet.milestones.has("comfort_ball"), "no reward or penalty " + kind)
		game.free()
	var interrupted := _game()
	interrupted.offer_initiative("ball")
	interrupted.arrive_at(interrupted._approach_token)
	interrupted.act("feed")
	interrupted.destination_reached()
	check(interrupted.invitation.is_empty() and interrupted._pending_action == "feed" and interrupted.pet.social.recent.is_empty(), "feeding interrupts delivery without a rejection")
	interrupted.free()

func _win_tug(play: TouchPlaySystem) -> void:
	if play.home_round:
		var g := play as SkillPlaySystem
		for i in 5:
			g.press(g.tug_handle)
			g.move(g.rope.END/g.rope.FIELD)
			g.advance(g.rope.beat(g).x + 0.25)
			g.release(g.tug_handle)
			g.advance(2)
		return
	if play.phase == "demo_pull":
		play.press(play.tug_handle)
		play.move(Vector2(0.84, 0.54))
		play.release(Vector2(0.84, 0.54))
		play.cue()
	for index in 5:
		play.press(play.tug_handle)
		play.move(Vector2(0.84, 0.54))
		play.advance(2)
		play.release(Vector2(0.84, 0.54))
		play.advance(2)

func _hide_treat(play: TouchPlaySystem, cup: int) -> void:
	var point := (play as SkillPlaySystem).trail.pad(cup) if play.home_round else play.cup_point(cup) - Vector2(0, 0.1)
	play.press(point)
	play.release(point)

func _test_games() -> void:
	var play := TouchPlaySystem.new()
	check(play.start("tug", 42), "tug starts with teaching demonstration")
	play.advance(500)
	check(play.phase == "demo_pull" and play.strokes == 0, "demo waits without costs or timer")
	play.press(Vector2(0.1, 0.1))
	check(not play.held, "visible knot must be grabbed")
	_win_tug(play)
	check(play.phase == "result" and play.tug_good == 5 and play.tug_stars() == 3, "five properly timed exchanges earn three stars")
	play.advance(100)
	check(play.tug_good == 5, "finished round cannot score twice")
	play.start("tug")
	play.advance(20)
	check(play.phase == "result" and play.tug_good == 0 and not play.success, "idle round earns neither stars nor care reward")
	play.start("tug")
	play.press(play.tug_handle)
	play.move(Vector2(0.84, 0.54))
	play.advance(4)
	check(play.tug_good == 0 and play.phase == "pull", "holding through a jerk loses one exchange and allows recovery")
	for i in 4:
		play.press(play.tug_handle)
		play.move(Vector2(0.84, 0.54))
		play.advance(2)
		play.release(Vector2(0.84, 0.54))
		play.advance(2)
	check(play.tug_good == 4 and play.tug_stars() == 2, "recovering from one mistake still earns two stars")
	play.start("tug")
	play.press(play.tug_handle)
	play.move(Vector2(0.84, 0.54))
	play.release(Vector2(0.84, 0.54))
	play.advance(4)
	check(play.tug_good == 0, "releasing before the warning does not earn a timing point")
	play.press(play.tug_handle)
	play.move(Vector2(0.84, 0.54))
	play.advance(2)
	play.release(Vector2(0.84, 0.54), true)
	play.advance(2)
	check(play.tug_good == 0, "cancelled touch cannot count as an intentional release")
	var record_path := directory.path_join("record-test.json")
	check(TugRecord.write(record_path, 4, true) and TugRecord.read(record_path).best == 4, "record persists independently of pet save")
	check(TugRecord.write(record_path, 1, false) and TugRecord.read(record_path).best == 4 and TugRecord.read(record_path).seen, "weaker rounds never erase record or completed tutorial")
	for cup in 3:
		play.start("cups", 62 + cup)
		play.advance(100)
		play.cue()
		check(play.phase == "hide" and play.treat_cup == -1, "cups wait for the player to hide the treat")
		var target := play.cup_point(cup) - Vector2(0, 0.1)
		play.press(target)
		play.move(target + Vector2(0.15, 0))
		play.release(target)
		check(play.phase == "hide", "dragging across cups does not accidentally hide the treat")
		play.press(target)
		play.release(target, true)
		check(play.phase == "hide", "cancelled hiding gesture has no effect")
		_hide_treat(play, cup)
		check(play.phase == "cover" and play.treat_cup == cup, "player chooses the hiding place")
		play.advance(10)
		check(play.phase == "ready", "dog waits for the search command")
		play.cue()
		play.advance(0.5)
		check(play.phase == "search" and play.selected_cup == -1 and play.dog_point().is_finite(), "search animates before revealing a result")
		_hide_treat(play, (cup + 1) % 3)
		check(play.phase == "search" and play.treat_cup == cup, "player cannot choose a result for the searching dog")
		play.advance(10)
		check(play.phase == "found" and play.selected_cup == cup and not play.success, "dog finds the hidden treat and waits for praise")
		play.cue()
		check(play.phase == "result" and play.success, "praising the dog completes the shared game")
	play.start("tug")
	play.press(Vector2(NAN, 0.5))
	check(not play.held, "nonfinite input does not enter a gesture")
	play.reset()
	play.cue()
	play.finish_ball()
	check(play.phase.is_empty(), "stale actions cannot complete a cancelled game")

func _test_rewards_and_interruptions() -> void:
	var game := _game()
	var initial := game.pet.needs.duplicate()
	check(not game.throw_ball(Vector2(NAN, 300)) and game.pet.needs == initial, "invalid ball destinations have no effects")
	check(game.throw_ball(Vector2(1200, 317)) and game.pet.needs == initial, "throwing starts a chase without granting its reward early")
	var token := game._approach_token
	game.arrive_at(token - 1)
	check(game.pet.needs == initial, "an old arrival token cannot finish the ball game")
	game.arrive_at(token)
	var earned := game.pet.to_dict()
	check(game.pet.needs.play > initial.play and game.pet.social.games.ball == 1 and game.pet.social.last_reward_at > 0, "the confirmed catch grants a bounded play reward")
	game.arrive_at(token)
	check(game.pet.needs == earned.needs and game.pet.bond == earned.bond and game.pet.social.games.ball == 1, "duplicate catch cannot grant duplicate rewards")
	game._process(2)
	game.start_touch_game("tug")
	_win_tug(game.play)
	var before := game.pet.needs.duplicate()
	game._settle_touch_game()
	check(game.pet.needs == before and game.pet.social.games.tug == 1, "shared reward cooldown allows another game without farming needs")
	check(game.pet.social.activities.counts == {"ball": 1, "tug": 1} and game.pet.bond == earned.bond, "two different games are learned for one reward")
	game._settle_touch_game()
	check(game.pet.social.games.tug == 1, "a result is settled exactly once")
	game.cancel_touch_game()
	game.start_touch_game("cups")
	before = game.pet.needs.duplicate()
	_hide_treat(game.play, 2)
	game.play.advance(1)
	game.play_cue()
	for stage in 3:
		game.play.advance(1.0)
		game.play.advance(5.0)
		check(game.play.phase == "repeat" and game.play.trail.route.size() == stage + 2, "repeat a longer trail")
		for id in game.play.trail.route:
			var pad := game.play.trail.pad(id)
			game.play_press(pad)
			game.play_release(pad)
	check(game.play.phase == "found" and game.pet.social.games.cups == 0 and game.pet.needs == before, "finding without praise has no early reward")
	game.play_cue()
	check(game.pet.needs == before and game.pet.social.games.cups == 1, "cups completion respects the shared reward cooldown")
	game.play_cue()
	check(game.pet.social.games.cups == 1, "repeated praise cannot settle the round twice")
	game.cancel_touch_game()
	game.throw_ball(Vector2(1000, 317))
	token = game._approach_token
	before = game.pet.needs.duplicate()
	game.suspend_session()
	game.arrive_at(token)
	game.resume_session()
	check(game.play.kind.is_empty() and game.pet.social.games.ball == 1 and absf(game.pet.needs.play - float(before.play)) < 0.01, "pause invalidates an unfinished throw without granting it on resume")
	game.start_touch_game("tug")
	game.play_press(game.play.tug_handle)
	game.suspend_session()
	game.play_move(Vector2(0.44, 0.54))
	game.resume_session()
	check(not game.play.held and game.play.kind.is_empty() and game.pet.social.games.tug == 1, "backgrounding clears a held rope and does not complete it")
	game.start_touch_game("cups")
	_hide_treat(game.play, 0)
	game.play.advance(1)
	game.play_cue()
	game.suspend_session()
	game.play.advance(10)
	game.play_cue()
	game.resume_session()
	check(game.play.kind.is_empty() and game.pet.social.games.cups == 1, "backgrounding cancels the dog's search without a reward")
	var loaded := game.storage.load_pet()
	check(loaded.status == "loaded" and loaded.pet.social.games == game.pet.social.games and absf(float(loaded.pet.social.last_reward_at) - float(game.pet.social.last_reward_at)) < 0.001, "game totals and the shared reward timestamp survive reload")
	game.free()

func _test_migration() -> void:
	var old := PetState.create(62, 1000)
	LifeSystem.observe(old, LifeSystem.QUIRKS[old.life.quirks[0]].event, 1010)
	LifeSystem.refresh_mood(old, 2000000)
	var data := old.to_dict()
	data.erase("social")
	var path := directory.path_join("v3.json")
	var raw := JSON.stringify({"schema_version": 3, "pet": data})
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(raw)
	file.close()
	var store := SaveSystem.new(path)
	var loaded := store.load_pet()
	check(loaded.writable and loaded.pet.pet_id == old.pet_id and loaded.pet.life.quirks == old.life.quirks and loaded.pet.life.discovered == old.life.discovered and loaded.pet.life.mood == old.life.mood and loaded.pet.life.mood_day == old.life.mood_day and loaded.pet.life.observations[old.life.quirks[0]] == old.life.observations[old.life.quirks[0]], "v3 migration preserves identity, quirks, discoveries and daily mood")
	check(loaded.pet.social == PetState.initial_social() and FileAccess.get_file_as_string(path + ".v3") == raw, "v3 original is retained and response memory starts empty")
	check(store.save_pet(loaded.pet) and store.load_pet().writable, "migrated v3 state saves and reloads in the current schema")
	data.erase("life")
	check(PetState.from_dict(SaveSystem.migrate(data, 3)) == null, "v3 missing life data is rejected instead of silently rerolling the dog")
