extends SceneTree

var app: GameUI
var now := 20000 * 86400.0 + 12 * 3600.0
var passed := 0
var errors := 0

func _initialize() -> void:
	create_timer(50).timeout.connect(func(): quit(1))
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		errors += 1
		push_error("FAIL JAPANDI " + label)

func settle() -> void:
	app.app_foreground = true
	app._refresh()
	for tick in 5:
		await process_frame
		app.app_foreground = true
		app._process(0.0)
	RenderingServer.force_draw()

func shot(label: String) -> void:
	var folder := ProjectSettings.globalize_path("res://test-results/japandi")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join(label + ".png"))

func _run() -> void:
	root.size = Vector2i(430, 932)
	root.content_scale_size = root.size
	var scratch := preload("res://tests/helper_paths.gd").data_root().path_join("japandi-%s" % Time.get_ticks_usec())
	app = load("res://scenes/Main.tscn").instantiate()
	DirAccess.make_dir_recursive_absolute(scratch)
	var preferences := ConfigFile.new()
	preferences.set_value("tutorial", "room_dragged", true)
	preferences.save(scratch.path_join("ui.cfg"))
	app.save_path_override = scratch.path_join("pet.json")
	var room := app.room
	var game := app.session
	room.ambient_life.life.autoplay = false
	game.local_clock = func(): return now
	root.add_child(app)
	for node in [app, game, room, room.animator]: node.set_process(false)
	game.initiatives_enabled = false
	game.pet.pet_name = "Gloria"
	game.pet.rhythm.offset_minutes = 0
	game.pet.decor = ["cushion", "flower", "poppy"]
	game.pet.yard_routines.outday = PersonalitySystem.day_of(now)
	game.wake_report_left = 0
	for key in PetState.NEED_KEYS: game.pet.needs[key] = 85.0
	game.weather.override_kind = "sun"
	check(room.pan_hint_dismissed and not (app.bubble_left > 0 and app.message_label.text == GameSession.ROOM_HINT), "no repeated tutorial after learning to pan")
	app.bubble_left = 0
	await settle()
	for layout in [Vector2i(430, 932), Vector2i(320, 640), Vector2i(1024, 768)]:
		root.size = layout
		root.content_scale_size = layout
		await process_frame
		await process_frame
		app.safe_area_override = Rect2(0, 54, 430, 844) if layout.x == 430 else Rect2()
		for yard: bool in [false, true]:
			game.in_yard = yard
			room.set_yard(yard)
			room.focus_pet()
			app._fit_room()
			room._update_camera(2)
			await settle()
			var prefix := ("yard" if yard else "room") + "-%d-" % layout.x
			var camera := room.camera_center()
			var start := room.pet_position()
			for hour: int in [12, 20, 7]:
				now = 20000 * 86400.0 + hour * 3600.0
				await settle()
				var dark := hour == 20
				check(room.backdrop.night == dark and room.yard_weather.night == dark, prefix + "lighting follows the bath")
				check(app.play_view.night == dark, prefix + "yard minigames follow the same light")
				check(room.wall_clock.visible != yard, prefix + "only one indoor clock")
				check(room.camera_center() == camera and room.pet_position() == start, prefix + "light change does not move the puppy")
				var bounds := room.pet_screen_bounds()
				check(bounds.end.y < room.content_bottom and bounds.position.y > room.hud_bottom, prefix + "visible dog")
				check(room.animator.modulate == Color.WHITE if not dark else room.animator.modulate != Color.WHITE, prefix + "puppy light")
				check(room.backdrop.decor == game.pet.decor and room.decorations.decor == game.pet.decor and room.decorations.visible != yard, prefix + "saved decorations")
				if hour != 7: shot(prefix + ("night" if dark else "day"))
				var count := room.backdrop.draw_count
				await settle()
				check(count == room.backdrop.draw_count, prefix + "no background redraw at rest")
			if layout.x != 430: continue
			if yard:
				game.weather.override_kind = "rain"
				await settle()
				check(room.yard_weather.kind == "rain" and room.yard_nodes.puddle.visible, "wet weather layered")
				shot(prefix + "rain")
				game.weather.override_kind = "sun"
			else:
				check(not app.care_status.visible, "idle mood already present in header")
				for id: String in ["window", "door"]:
					var point := room.station_bounds(id).get_center()
					room.look_at_world(point)
					await settle()
					check(room.action_at(room.world_to_screen(point)) == id, id + " still responds")
			for x in [220, 1220]:
				room.look_at_world(Vector2(x, 300))
				await settle()
				shot(prefix + str(x))
			room.show_overview()
			await settle()
			shot(prefix + "map")
			room.focus_pet()
			room._update_camera(4)
	await preload("res://tests/helper_scene.gd").close(app)
	print("JAPANDI UI RESULTS: ", passed, " passed, ", errors, " failed")
	quit(1 if errors else 0)
