extends SceneTree
var app: Control
var failed := 0
func _initialize() -> void:
	create_timer(40).timeout.connect(func(): quit(1))
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		push_error(label)
	else: print("PASS EXTRA " + label)
func shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/yuf-extra-" + name + ".png")
func wait_for_photo(box: Control) -> void:
	# Decoding runs only in the foreground and takes one frame per nearby PNG.
	for i in 12:
		if not box.has_meta("preview"): return
		if not app.app_foreground: app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		await process_frame

func active_window() -> AcceptDialog:
	for panel in app.get_children():
		if panel is AcceptDialog and panel.visible: return panel
	return null
func remove_button(panel: Window) -> Button:
	for button in panel.find_children("*", "Button", true, false):
		if button.text == "Usuń z Albumu": return button
	return null
func tap(control: Button) -> void:
	var viewport := control.get_viewport()
	check(viewport.get_visible_rect().encloses(control.get_global_rect()), "touch target visible in dialog or album " + control.text)
	if viewport is Window and viewport != root:
		check(root.get_visible_rect().encloses(Rect2(viewport.position, viewport.size)), "dialog actually fits on screen " + control.text)
	var point := control.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = down
		viewport.push_input(event, true)
	for i in 5: await process_frame
func close_windows() -> void:
	for child in app.get_children():
		if child is AcceptDialog: child.hide()
func run() -> void:
	root.size = Vector2i(390, 844)
	root.content_scale_size = root.size
	app = load("res://scenes/Main.tscn").instantiate()
	app.save_path_override = preload("res://tests/helper_paths.gd").data_root() + "/yuf-extra-%s/pet.json" % Time.get_ticks_usec()
	app.room.ambient_life.life.autoplay = false
	app.session.local_clock = func(): return 100 * 86400.0 + 12 * 3600.0
	root.add_child(app)
	var game: GameSession = app.session
	game.set_process(false)
	game.pet.yard_routines.flowers = ["daisy", "poppy", "lavender"]
	game.pet.bond = 320 # This suite previews every unlocked decoration, including heart five.
	game.pet.skills.sit.mastery = 100
	game.pet.skills.bow.mastery = 100
	game.pet.skills.lie.mastery = 100
	game.pet.skills.paw.mastery = 57
	game.pet.remember("yard_find_0", "Kamyk", "Znalezisko")
	await create_timer(0.5).timeout
	for key in KeepsakeSystem.DECOR:
		check(KeepsakeSystem.toggle_decor(game, key), "decoration toggles: " + key)
	check(app.room.backdrop.decor == game.pet.decor, "scene receives selected decorations")
	app._show_decor()
	await shot("decor-menu")
	close_windows()
	app.room.show_overview()
	await shot("decor-room")
	await app._capture_photo(false)
	check(game.pet.photos.size() == 1, "camera saves actual scene")
	check(app.photos_list.get_child_count() == 0, "Home does not build the photo list")
	var photo: Dictionary = game.pet.photos[0]
	print("PHOTO_PATH ", KeepsakeSystem.photo_path(game.storage.path, photo.id))
	app._select_tab("journal")
	await shot("album")
	check(app.photos_list.get_child_count() == 1, "album renders captured photo")
	var first_box: Control = app.photos_list.get_child(0)
	await wait_for_photo(first_box)
	check(first_box.find_children("*", "TextureRect", true, false)[0].texture != null, "visible photo is decoded")
	app._select_tab("care")
	app._toggle_yard(false)
	await app._capture_photo(false)
	check(game.pet.photos.size() == 2 and game.pet.photos[0].caption.ends_with("Podwórko"), "camera also saves outdoor scene")
	app._select_tab("training")
	for key in ["spin", "roll"]:
		app._choose_trick(key)
		check(game.begin_training(key, true), "new trick starts: " + key)
		check(app.room.animator.current == key or app.room.animator.pending == key, "correct generated clip requested")
		for i in 40:
			app.room.animator._process(0.1)
			app.room._process(0.1)
			game._process(0.1)
			if game.training.phase == "reward": break
		check(game.training.phase == "reward", "new trick waits for performance then permits reward")
		check(game.give_reward("praise") and float(game.pet.skills[key].mastery) > 0, "new trick earns progress")
		game._process(2)
		game.activity = "idle"
		game.activity_left = 0
		game._cancel_motion()
	root.size = Vector2i(320, 640)
	root.content_scale_size = root.size
	await process_frame
	app._show_tricks()
	await shot("tricks-narrow")
	for child in app.get_children():
		if child is AcceptDialog and child.title == "Sztuczki pieska":
			check(child.size.y <= 576 and not child.find_children("*", "ScrollContainer", true, false).is_empty(), "nine tricks use scrollable phone catalogue")
	close_windows()
	app._show_decor()
	await shot("decor-narrow")
	for child in app.get_children():
		if child is AcceptDialog and child.title == "Dekoracje pokoju": check(child.size.x <= 320 and child.size.y <= 576, "decorations fit narrow phone")
	close_windows()
	game.flush()
	var loaded: PetState = game.storage.load_pet().pet
	check(loaded.photos.size() == 2 and loaded.decor.size() == KeepsakeSystem.DECOR.size() and loaded.skills.paw.mastery == 57, "reload keeps new extras and old partial mastery")
	# Native dialogs can leave the window in the background. The album is
	# expected to postpone decoding until the app regains focus.
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	app._select_tab("journal")
	var outdoor_box: Control = app.photos_list.get_child(0)
	for i in 6:
		app.app_foreground = false
		await process_frame
	check(outdoor_box.has_meta("preview"), "background album defers photo decoding")
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await wait_for_photo(outdoor_box)
	var thumb := outdoor_box.find_children("*", "Button", true, false)[0] as Button
	check(thumb.accessibility_name.contains("Podwórko") and not thumb.disabled, "photo thumbnail has a descriptive name")
	for action in app.photos_list.find_children("*", "Button", true, false):
		check(not action.text.contains("Usuń"), "no destructive action in list")
	await tap(thumb)
	var viewer := active_window()
	check(viewer != null and viewer.title.ends_with("Podwórko"), "tapping thumbnail opens the right photo")
	if viewer == null:
		quit(1)
		return
	await shot("preview")
	var full := viewer.find_children("*", "TextureRect", true, false)[0] as TextureRect
	check(full.texture != null and full.size.y > 150 and full.get_global_rect().end.y < remove_button(viewer).global_position.y, "full preview above removal button")
	await tap(remove_button(viewer))
	var removal := active_window() as ConfirmationDialog
	check(removal != null and removal.visible and removal.size.x <= 320, "photo removal requires readable confirmation")
	if removal == null:
		quit(1)
		return
	await shot("confirm")
	await tap(removal.get_cancel_button())
	check(game.pet.photos.size() == 2, "cancel confirmation preserves both photos")
	viewer = active_window()
	check(viewer != null and viewer.title.ends_with("Podwórko"), "cancel reopens the same preview")
	if viewer == null:
		quit(1)
		return
	await tap(remove_button(viewer))
	await tap(active_window().get_ok_button())
	check(game.pet.photos.size() == 1 and app.photos_list.get_child_count() == 1, "confirmed removal updates album immediately")
	check(game.storage.load_pet().pet.photos.size() == 1, "confirmed removal persists")
	check(app.photos_list.get_child(0) == first_box, "unchanged photo keeps its texture and controls")
	app._select_tab("care")
	var file := KeepsakeSystem.photo_path(game.storage.path, photo.id)
	for index in 23:
		var id := "abc%02d" % index
		check(DirAccess.copy_absolute(file, KeepsakeSystem.photo_path(game.storage.path, id)) == OK, "synthetic photo copy")
		game.pet.photos.append({"id": id, "caption": "Wspomnienie", "at": photo.at})
	app._refresh()
	check(app.photos_list.get_child_count() == 1, "new album entries deferred while at home")
	var start := Time.get_ticks_usec()
	app._select_tab("journal")
	print("ALBUM 24, open tab before layout (microseconds) ", Time.get_ticks_usec()-start)
	for i in 7:
		if not app.app_foreground: app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		await process_frame
	var decoded := 0
	for box in app.photos_list.get_children():
		if not box.has_meta("preview"): decoded += 1
	print("ALBUM decoded near top ", decoded)
	check(app.photos_list.get_child_count() == 24 and decoded > 0 and decoded < 6, "only photos near the viewport decoded")
	var scroll: ScrollContainer = app.photos_list.get_parent().get_parent()
	var last: Control = app.photos_list.get_child(23)
	scroll.scroll_vertical = int(last.position.y + app.photos_list.position.y)
	await process_frame
	await wait_for_photo(last)
	await process_frame
	check(not last.has_meta("preview") and last.find_children("*", "TextureRect", true, false)[0].texture != null, "last photo decoded after scrolling")
	# A missing PNG must not permanently consume a slot in a full album.
	scroll.scroll_vertical = 100000
	await process_frame
	await process_frame
	check(scroll.get_global_rect().intersects(app.journal_list.get_global_rect()), "memories remain reachable beyond all 24 photos")
	var missing_id: String = game.pet.photos.back().id
	game.pet.photos.back().caption = "Nieobecny plik"
	check(DirAccess.remove_absolute(KeepsakeSystem.photo_path(game.storage.path, missing_id)) == OK, "simulate missing PNG in isolated album")
	app._refresh()
	last = app.photos_list.get_child(23)
	for i in 3: await process_frame
	scroll.scroll_vertical = int(last.position.y + app.photos_list.position.y)
	await process_frame
	await wait_for_photo(last)
	await process_frame
	var missing := last.find_children("*", "Button", true, false)[0] as Button
	check(not missing.disabled and missing.text.contains("Brak zdjęcia"), "entry without PNG remains accessible")
	await tap(missing)
	viewer = active_window()
	check(viewer != null and viewer.title == "Nieobecny plik", "missing photo has a preview with an explanation")
	if viewer != null:
		await tap(remove_button(viewer))
		await tap(active_window().get_ok_button())
		check(game.pet.photos.size() == 23 and game.pet.photos[0].id == photo.id, "only the selected missing entry was removed")
	app.music.stop()
	app.effects.stop_all()
	app.queue_free()
	await create_timer(0.25).timeout
	print("EXTRAS FAILURES: ", failed)
	quit(1 if failed else 0)
