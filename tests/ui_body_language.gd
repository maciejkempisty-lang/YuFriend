extends SceneTree

var passed := 0
var failed := 0
var app: GameUI

func _initialize() -> void:
	create_timer(50).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func capture(label: String) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var screenshot := root.get_texture().get_image()
	var folder := OS.get_environment("YUFRIEND_CARE_SCREENSHOTS")
	if not folder.is_empty(): screenshot.save_png(folder.path_join(label + ".png"))
	return screenshot

func _run() -> void:
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = preload("res://tests/helper_paths.gd").data_root().path_join("gestures-%d/pet.json" % Time.get_ticks_usec())
	var s := app.session
	s.local_clock = func(): return 100 * 86400.0 + 12 * 3600.0
	root.add_child(app)
	s.set_process(false)
	app.set_process(false)
	app.room.ambient_life.life.autoplay = false
	s.pet.life.quirks = ["dream_runner", "window_watch", "toy_sorter"]
	s.pet.pet_name = "Gloria"
	s.pet.personality_seed = 51
	s.player_activity()
	s.attention_available = true
	s.wake_report_left = 0
	await process_frame
	var actor := app.room.animator
	var now := Time.get_unix_time_from_system()
	for condition in [CareEpisode.SAD, CareEpisode.WEAK, CareEpisode.SICK]:
		s.pet.care_episode = CareEpisode._new_state(s.pet, condition, now, 0)
		s.episode.present(s)
		if condition == CareEpisode.SAD:
			s.destination_reached()
			check(actor.current == "chin_lift" and s.can_pet(), "chin is offered without blocking touch")
		else:
			for i in 45: actor._process(0.1)
			check(actor.current == ("idle_lie" if condition == CareEpisode.SICK else "sit_idle"), "distinct resting posture " + condition)
		app._refresh()
		app._refresh_companion()
		await capture("pose-" + condition)
		check(actor.resting_cue == condition, "live posture follows " + condition)
		s.pet.needs.fullness = 20
		app._refresh()
		app._show_wellbeing()
		var help: String = "medicine" if condition == CareEpisode.SICK else "feed"
		var first := TodayPlan.suggestions(s.pet, 100 * 86400.0 + 2 * 3600, s.wellbeing)[0]
		check(first.action == help and CompanionVoice.new().describe(s).action.ends_with(help), "same first help after waking at night " + condition)
		check(app.wellbeing_dialog.dialog_text == first.detail, "face and Today agree " + condition)
		app.wellbeing_dialog.hide()
		s.pet.needs.fullness = 86
		await process_frame
	# Native popup focus can return a frame after the close signal.
	app.app_foreground = true
	app._update_attention()
	s.emotional_foreground = true
	s.pet.care_episode = {}
	s.pet.life.mood = "playful"
	for i in 3: SharedActivities.record(s.pet, "tug", now - 1000 + i * 60)
	var before := s.pet.to_dict()
	s.episode.queue_recovery(s)
	check(s.episode.recovery_choice == "tug" and s.attention_available, "ready to recover after leaving the dialog")
	s.episode.tick(s, 0.1)
	check(s._sequence_id == "recovery_tug", "learned rope replaces default ball after comfort")
	for i in 30: actor._process(0.1)
	app.room.pet_world = app.room.target_world
	app.room._process(0.1)
	app.room._process(0.1)
	app.room.focus_pet()
	app._refresh()
	check(s.carried_toy == "tug" and app.room.rope_art.visible and not app.room.carrying_ball, "only rope visible in mouth")
	await capture("lina")
	check(app.room.rope_art.is_visible_in_tree() and s.carried_toy == "tug", "rope still gripped on return trip")
	check(not s.busy() and s.can_pet() and s.pet.to_dict() == before, "carrying is interruptible and free")
	check(s.start_cuddle(), "player can interrupt delivery")
	app._refresh()
	check(not app.room.rope_art.visible and s.carried_toy.is_empty(), "no prop left on the dog")
	s.cancel_cuddle()
	app.cuddle_dialog.hide()
	s._enter_sleep("nap", false)
	app._refresh()
	for i in 45: actor._process(0.1)
	for i in 12: app.room._process(0.1)
	app.room.set_process(false)
	actor.set_process(false)
	actor.sprite.pause()
	actor.pose_seconds = 7.9
	actor._apply_transform()
	var sleeping := await capture("sen-spokojny")
	actor.pose_seconds = 8.16
	actor._apply_transform()
	var moving := await capture("sen-lapki")
	var box := Rect2i(app.room.pet_screen_bounds()).intersection(Rect2i(Vector2i.ZERO, moving.get_size()))
	check(box.has_area() and sleeping.get_region(box).get_data() != moving.get_region(box).get_data(), "dream changes rendered pixels on the sleeping dog")
	check(s.is_sleeping() and actor.current == "sleep" and actor._paw_motion.x > 0 and not s.pet.milestones.has("comfort_ball"), "sleep stays asleep with no reward")
	actor.dream_runner = false
	actor._apply_transform()
	check(actor._paw_motion == Vector2.ZERO, "ordinary dog has no dream gesture")
	s._wake(false)
	check(not s.is_sleeping() and actor.pending == "stretch", "dream runner stretches after a daytime nap")
	app.music.stop()
	app.effects.stop_all()
	app.queue_free()
	await create_timer(0.25).timeout
	print("BODY LANGUAGE UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
