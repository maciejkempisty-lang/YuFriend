class_name TouchPlayView
extends Control

signal pressed_at(point: Vector2)
signal moved_to(point: Vector2)
signal released_at(point: Vector2, cancelled: bool)

var rhythm_enabled := true
var rhythm_player := AudioStreamPlayer.new()
var _last_beat := -1
var _last_dance_index := -1
var _last_dance_clip := ""
var model: TouchPlaySystem
var night := false
var outside := false
var puppy := PetAnimator.new()
var prop_layer := Node2D.new()
var _pointer := -1
var _last_phase := ""
var _last_kind := ""
var _mat := StyleBoxFlat.new()

func _ready() -> void:
	custom_minimum_size = Vector2(240, 260)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mat.bg_color = Color("e7ecd9")
	_mat.set_corner_radius_all(20)
	add_child(rhythm_player)
	var click := AudioStreamWAV.new()
	click.format = AudioStreamWAV.FORMAT_16_BITS
	click.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(2205 * 2)
	for i in 2205:
		var sample := int(sin(TAU * 660 * i / 22050.0) * exp(-i / 280.0) * 7000)
		samples.encode_s16(i * 2, sample)
	click.data = samples
	rhythm_player.stream = click
	add_child(puppy)
	RenderingServer.frame_pre_draw.connect(_sync_bubble_mouth)
	add_child(prop_layer)
	prop_layer.z_index = 5
	prop_layer.draw.connect(_draw_disk)
	puppy.set_skin(load("res://data/skins/puppy_pixel.tres"))
	puppy.request_clip("play_bow")
	gui_input.connect(_on_input)
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			rhythm_player.stop()
			_pointer = -1
			if model != null: model.release(Vector2.ZERO, true))

func _process(_delta: float) -> void:
	if model == null: return
	clip_contents = model.kind == "bubbles"
	puppy.modulate = Color("d4d7f0") if night and model.kind in ["bubbles", "tag", "frisbee"] else Color.WHITE
	puppy.visible = model.kind in ["tug", "cups", "cups2", "tag", "frisbee", "freestyle", "bubbles", "passes"]
	puppy.scale = Vector2.ONE * minf(size.x / 640.0, 0.55)
	var clip := "play_bow" if model.phase in ["warning", "demo_warning"] else ("shake" if model.phase == "dog_pull" else "idle")
	if model.kind == "passes":
		var game := model as SkillPlaySystem
		var point := game.passes.dog() * size
		puppy.scale *= 0.77
		puppy.position = point + Vector2(0, 0.07 * size.y)
		puppy.facing_left = game.passes.target().x < 0.5 if game.phase == "aim" else (game.passes.dog().x < 0.5 if game.passes.elapsed <= game.passes.FLIGHT else game.passes.dog().x > 0.5)
		clip = "run" if game.phase == "return" else "head_tilt_stand"
	elif model.kind == "bubbles":
		var game := model as SkillPlaySystem
		var b := game.bubbles
		puppy.scale = Vector2.ONE * _bubble_scale() * 0.85
		puppy.facing_left = b.facing < 0
		clip = "treat_take_stand" if b.jump_left > 0 else ("run" if b.moving else "idle")
	elif model.kind == "freestyle":
		var game := model as SkillPlaySystem
		puppy.position = Vector2(size.x * 0.5, size.y * 0.88)
		puppy.facing_left = false
		clip = game.dance_clip()
		var beat := floori(game.total * 2)
		if game.phase == "dance" and is_visible_in_tree() and rhythm_enabled:
			if beat != _last_beat:
				rhythm_player.pitch_scale = 1.3 if beat % 4 == 0 else 1.0
				rhythm_player.play()
		else: rhythm_player.stop()
		_last_beat = beat if game.phase == "dance" else -1
		if _last_dance_index != game.dance_index:
			_last_dance_index = game.dance_index
			puppy.remaining = 0
			puppy.request_clip(clip)
	elif model.kind in ["cups", "cups2"]:
		puppy.scale *= 0.75
		var point := model.dog_point() * size
		if model.phase == "search":
			if absf(point.x - puppy.position.x) > 0.01: puppy.facing_left = point.x < puppy.position.x
			clip = "walk" if model.elapsed < TouchPlaySystem.SEARCH_SECONDS * 0.6 else "head_tilt_stand"
		else: clip = "head_tilt_stand" if model.phase in ["found", "hint"] else "idle"
		puppy.position = point
	elif model.kind in ["tag", "frisbee"]:
		var game := model as SkillPlaySystem
		puppy.scale *= 0.85
		var point := game.dog_point() * size
		if absf(point.x - puppy.position.x) > 0.1: puppy.facing_left = point.x < puppy.position.x
		puppy.position = point
		if game.kind == "frisbee": puppy.facing_left = false
		clip = "head_tilt_stand" if game.phase == "feint" else "play_bow" if game.phase == "bow" else ("run" if game.phase in ["run", "flight"] else "idle")
	else:
		puppy.facing_left = false
		puppy.position = Vector2(size.x * (0.19 + (model.tug_handle.x - 0.60) * 0.16), size.y * 0.67)
	if model.phase == "result": clip = "tail_wag_stand" if model.success else "head_tilt_stand"
	if model.kind == "frisbee" and (model as SkillPlaySystem).disk_attached(): clip = "treat_take_stand"
	if _last_phase != model.phase or _last_kind != model.kind or (clip != _last_dance_clip if model.kind == "freestyle" else (puppy.current != clip and puppy.pending != clip)):
		_last_dance_clip = clip
		_last_phase = model.phase
		_last_kind = model.kind
		if model.kind in ["tag", "frisbee", "bubbles"]: puppy.remaining = 0
		puppy.request_clip(clip)
	_sync_bubble_mouth()
	queue_redraw()
	prop_layer.queue_redraw()

func _on_input(event: InputEvent) -> void:
	if model == null or event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch:
		if event.pressed: _down(event.position, event.index)
		else: _up(event.position, event.index, event.canceled)
		accept_event()
	elif event is InputEventScreenDrag:
		_move(event.position, event.index)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: _down(event.position, -2)
		else: _up(event.position, -2)
		accept_event()
	elif event is InputEventMouseMotion and _pointer == -2:
		_move(event.position, -2)
		accept_event()

func _down(point: Vector2, id: int) -> void:
	if _pointer != -1: return
	_pointer = id
	pressed_at.emit(_input_point(point))

func _move(point: Vector2, id: int) -> void:
	if _pointer == id: moved_to.emit(_input_point(point))

func _up(point: Vector2, id: int, cancelled: bool = false) -> void:
	if _pointer != id: return
	_pointer = -1
	released_at.emit(_input_point(point), cancelled)

func _draw() -> void:
	draw_style_box(_mat, Rect2(Vector2.ZERO, size))
	if model == null: return
	if model.kind == "tug": _draw_rope()
	elif model.kind in ["cups", "cups2"]: _draw_cups()
	elif model.kind in ["tag", "frisbee"]: _draw_yard_game()
	elif model.kind == "freestyle": _draw_dance()
	elif model.kind == "passes": _draw_passes()
	elif model.kind == "bubbles":
		_draw_yard_frame(Rect2(_bubble_origin(), BubblePlay.WORLD * _bubble_scale()))

func _draw_rope() -> void:
	var start := Vector2(puppy.position.x + size.x * 0.06, size.y * 0.49)
	var end := model.tug_handle * size
	var points := PackedVector2Array()
	for index in 21:
		var t := index / 20.0
		points.append(start.lerp(end, t) + Vector2(0, sin(t * PI) * (5 if model.held else 18)))
	draw_polyline(points, Color("8b6545"), 12, true)
	draw_polyline(points, Color("d4aa70"), 6, true)
	for index in range(2, 20, 2):
		draw_line(points[index] + Vector2(-2, -4), points[index] + Vector2(2, 4), Color("b38758"), 2, true)
	draw_circle(end + Vector2(0, 3), 24, Color("b8c2a9"))
	draw_circle(end, 24, Color("ddb778"))
	draw_circle(end, 15, Color("efcf93"))
	draw_arc(end, 18, 0, TAU, 24, Color("9a7246"), 3, true)
	var font := get_theme_default_font()
	draw_string(font, Vector2(size.x * 0.1, size.y * 0.87), "Pokaz" if model.phase.begins_with("demo") else "Wymiana %d/5 · udane %d" % [mini(5, model.tug_round + 1), model.tug_good], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("315d49"))
	var tension := 0.9 if model.phase == "dog_pull" and model.held else (0.6 if model.phase in ["warning", "demo_warning"] else 0.2)
	draw_rect(Rect2(20, 18, size.x - 40, 12), Color("c6cfb8"))
	draw_rect(Rect2(20, 18, (size.x - 40) * tension, 12), Color("a45f41") if tension > 0.5 else Color("779565"))
	if model.phase == "result":
		for star in 3:
			var shape := PackedVector2Array()
			var center := Vector2(size.x / 2 + (star - 1) * 38, 48)
			for vertex in 10:
				var angle := -PI / 2 + vertex * PI / 5
				shape.append(center + Vector2(cos(angle), sin(angle)) * (14 if vertex % 2 == 0 else 6))
			draw_colored_polygon(shape, Color("bd8b38") if star < model.tug_stars() else Color("bcc5ad"))
		return
	if model.phase in ["warning", "demo_warning"]:
		draw_string(font, Vector2(20, size.y * 0.97), "PUŚĆ PALEC", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40, 16, Color("8a4c30"))
		return
	if model.phase.begins_with("demo"): return
	var direction := -1.0 if model.phase == "dog_pull" else 1.0
	var arrow := end + Vector2(direction * 44, 0)
	draw_line(arrow - Vector2(direction * 10, 0), arrow, Color("315d49"), 3, true)
	draw_line(arrow, arrow - Vector2(direction * 6, 5), Color("315d49"), 3, true)
	draw_line(arrow, arrow - Vector2(direction * 6, -5), Color("315d49"), 3, true)

func _draw_cups() -> void:
	var font := get_theme_default_font()
	for id in 3:
		var base := model.cup_point(id) * size
		draw_ellipse_shadow(base)
		var reveal := (model.kind == "cups2" and (model.phase == "show" or (model.phase == "result" and id == model.treat_cup))) or model.phase == "hide" or (model.phase == "cover" and id == model.treat_cup) or (model.phase in ["found", "result"] and id == model.selected_cup)
		if id == model.treat_cup and reveal:
			var treat := Rect2(base - Vector2(14, 13), Vector2(28, 28))
			draw_texture_rect(GameIcons.texture("treat", Color("a56f39")), treat, false)
		var lift := size.y * 0.12 if reveal else 0.0
		if model.phase == "cover": lift *= 1.0 - clampf(model.elapsed / 0.7, 0, 1)
		var width := size.x * 0.20
		var height := size.y * 0.21
		var bottom := base - Vector2(0, lift)
		var shape := PackedVector2Array([bottom + Vector2(-width / 2, 0), bottom + Vector2(-width * 0.34, -height), bottom + Vector2(width * 0.34, -height), bottom + Vector2(width / 2, 0)])
		draw_colored_polygon(shape, Color("d9b67c") if id == model.selected_cup else Color("819c77"))
		draw_polyline(PackedVector2Array([shape[0], shape[1], shape[2], shape[3], shape[0]]), Color("42634d"), 3, true)
		draw_line(bottom + Vector2(-width * 0.4, -height * 0.3), bottom + Vector2(width * 0.4, -height * 0.3), Color("edf1dd"), 7, true)
		if model.kind == "cups2" and (model as SkillPlaySystem).eliminated == id and model.phase == "guess":
			var center := base - Vector2(0, height / 2)
			for sign_x in [-1, 1]:
				var diag := Vector2(sign_x * 13, 13)
				draw_line(center - diag, center + diag, Color("653d26"), 5, true)
		if model.kind != "cups2" and model.phase in ["hide", "ready", "found", "result"]:
			draw_string(font, base + Vector2(-5, 38), str(id + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("315d49"))

	if model.kind == "cups2" and (model.phase == "hint" or (model.phase == "guess" and (model as SkillPlaySystem).assisted)):
		var target := model.cup_point(model.treat_cup) * size
		draw_arc(target, 28, 0, TAU, 32, Color("bd8b38"), 4, true)
	if model.phase == "search":
		var target := model.cup_point(model.search_order[model.search_index]) * size
		draw_arc(target + Vector2(0, 13), 12 + sin(model.elapsed * 8) * 3, 0, PI, 16, Color("a56f39"), 2, true)
	if model.phase == "found":
		var target := model.cup_point(model.selected_cup) * size
		draw_string(font, Vector2(maxf(8, target.x - 25), size.y * 0.66), "Jest!", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("315d49"))

func draw_ellipse_shadow(base: Vector2) -> void:
	draw_set_transform(base + Vector2(0, 4), 0, Vector2(1, 0.2))
	draw_circle(Vector2.ZERO, size.x * 0.12, Color("c6cfb8"))
	draw_set_transform(Vector2.ZERO)

# Crop the backdrop only. The throw, catch and bubble coordinates stay in the
# original playfield even in a tall dialog.
func _draw_yard_frame(field: Rect2, indoor := false) -> void:
	if not field.has_area(): return
	var landscape := RoomArtwork.YARD_NIGHT if night else RoomArtwork.YARD_DAY
	if indoor: landscape = RoomArtwork.ROOM_NIGHT if night else RoomArtwork.ROOM_DAY
	var source := landscape.get_size()
	var factor := maxf(field.size.x / source.x, field.size.y / source.y)
	var crop := field.size / factor
	draw_texture_rect_region(landscape, field, Rect2((source - crop) * 0.5, crop))

func _draw_yard_game() -> void:
	var game := model as SkillPlaySystem
	_draw_yard_frame(Rect2(Vector2.ZERO, size))
	var font := get_theme_default_font()
	if game.kind == "tag":
		var center := Vector2(game.tag_x * size.x, size.y * 0.78)
		draw_arc(center, 30, PI, TAU, 24, Color("f6d877") if game.phase == "bow" else Color("e8eedb"), 4, true)
		draw_circle(center + Vector2(25, -22), 8, Color("d78952"))
		if game.phase == "bow": draw_string(font, Vector2(12, 28), "TERAZ!", HORIZONTAL_ALIGNMENT_CENTER, size.x - 24, 20, Color("fff5d8") if night else Color("244f3d"))
	elif game.kind == "frisbee":
		if game.phase in ["land", "result"] and game.jumped:
			var spot := game.disk_position_at(clampf((game.jump_at + 0.3) / game.flight_duration(), 0, 1)) * size
			draw_circle(spot, 8, Color("794021"))
			draw_circle(spot, 5, Color("ffce7e"))
		if game.phase in ["flight", "land", "result", "practice"]:
			var target := game.disk_position_at(game.catch_progress()) * size
			draw_arc(target, 22, 0, TAU, 32, Color("f7f3ce"), 3, true)
	if game.phase == "result" and not game.drill:
		draw_style_box(_mat, Rect2(8, 8, size.x - 16, 42))
		draw_string(font, Vector2(12, 36), "%d / 3 gwiazdki" % game.stars, HORIZONTAL_ALIGNMENT_CENTER, size.x - 24, 20, Color("315d49"))

func _draw_passes() -> void:
	var game := model as SkillPlaySystem
	var play := game.passes
	_draw_yard_frame(Rect2(Vector2.ZERO, size), not outside)
	var center := play.target() * size
	if game.phase != "result":
		var radius := play.RADIUS * minf(size.x, size.y)
		draw_circle(center, radius, Color("ffe9ab80"))
		draw_arc(center, radius, 0, TAU, 48, Color("315d49"), 8, true)
		draw_arc(center, radius, 0, TAU, 48, Color("ffdf80"), 4, true)
	if game.phase == "aim" and game.held:
		draw_line(play.ORIGIN * size, play.pointer * size, Color("fff3cf"), 4, true)
		draw_circle(play.pointer * size, 10, Color("315d49"))
	for i in 3:
		draw_circle(Vector2(24 + i * 19, 20), 7, Color("f6c054") if i < game.score else Color("fff4db"))

func _draw_disk() -> void:
	if model != null and model.kind == "passes":
		var play := (model as SkillPlaySystem).passes
		var center := play.ball() * size
		if play.elapsed >= play.FLIGHT:
			center = puppy.transform * puppy.mouth_point()
		prop_layer.draw_circle(center, 16, Color("75412a"))
		prop_layer.draw_circle(center, 13, Color("ee9255"))
		prop_layer.draw_arc(center + Vector2(6, 6), 13, PI, 1.5 * PI, 18, Color("fff4d5"), 3, true)
		return
	if model != null and model.kind == "bubbles":
		_draw_bubbles()
		return
	if model == null or model.kind != "frisbee": return
	var game := model as SkillPlaySystem
	var point := game.disk_point() * size
	if game.disk_attached():
		point = puppy.transform * puppy.mouth_point()
		if game.phase == "flight":
			var contact := game.disk_position_at(game.catch_at / game.flight_duration()) * size
			point = contact.lerp(point, clampf((game.elapsed - game.catch_at) / 0.10, 0, 1))
	elif game.phase in ["land", "result"]:
		point = Vector2(0.78, 0.82) * size
	prop_layer.draw_set_transform(point, 0.12 if game.disk_attached() else game.elapsed * 3, Vector2(1, 0.4))
	prop_layer.draw_circle(Vector2.ZERO, 15, Color("f3c565"))
	prop_layer.draw_arc(Vector2.ZERO, 11, 0, TAU, 32, Color("9a613b"), 3, true)
	prop_layer.draw_set_transform(Vector2.ZERO)

func _draw_dance() -> void:
	var game := model as SkillPlaySystem
	var font := get_theme_default_font()
	var target := size.x * 0.25
	var lane_y := 85.0
	if game.phase == "dance":
		var beat := 1.0 - fposmod(game.total, 0.5) * 2
		draw_circle(Vector2(target, lane_y), 13 + 13 * beat, Color("95bf87", 0.4 * beat))
		if game.dance_listening():
			draw_arc(Vector2(target, lane_y), 21, 0, TAU, 28, Color("508553"), 3, true)
	draw_line(Vector2(12, lane_y), Vector2(size.x - 12, lane_y), Color("9bb399"), 3)
	draw_rect(Rect2(target - 8, lane_y - 26, 16, 52), Color("f3d798"))
	draw_line(Vector2(target, lane_y - 28), Vector2(target, lane_y + 28), Color("315d49"), 3)
	for i in game.dance_notes.size():
		var x := target + (game.dance_note_time(i) - game.total) * size.x * 0.15
		if x < 12 or x > size.x - 12: continue
		var grade := game.dance_grades[i]
		var color := Color("315d49") if grade < 0 else (Color("b97654") if grade == 0 else Color("6a914d"))
		draw_circle(Vector2(x, lane_y), 13, color)
		draw_string(font, Vector2(x - 8, lane_y + 5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 16, 14, Color.WHITE)
	var next: String = TrainingSystem.LABELS[game.dance_notes[game.dance_index]] if game.dance_index < game.dance_notes.size() else "Brawo za wspólny taniec!"
	if game.phase == "result": next = "%d / 3 gwiazdki" % game.stars
	draw_string(font, Vector2(12, 30), next, HORIZONTAL_ALIGNMENT_CENTER, size.x - 24, 18, Color("315d49"))
	draw_string(font, Vector2(12, 125), "Kółko na linii → W rytm!", HORIZONTAL_ALIGNMENT_CENTER, size.x - 24, 14, Color("315d49"))

func _bubble_scale() -> float: return minf(size.x / BubblePlay.WORLD.x, size.y / BubblePlay.WORLD.y)
func _bubble_origin() -> Vector2: return (size - BubblePlay.WORLD * _bubble_scale()) * 0.5
func _input_point(point: Vector2) -> Vector2:
	if model.kind == "bubbles": return (point - _bubble_origin()) / _bubble_scale() / BubblePlay.WORLD
	return point / size

func _draw_bubbles() -> void:
	var b := (model as SkillPlaySystem).bubbles
	var scale_value := _bubble_scale()
	var origin := _bubble_origin()
	if b.sides and not b.finished and b.launched < 10:
		var goal := origin + b.goal() * scale_value
		prop_layer.draw_arc(goal, 68 * scale_value, 0, TAU, 40, Color("315d49"), 7, true)
		prop_layer.draw_arc(goal, 68 * scale_value, 0, TAU, 40, Color("fff0a0"), 4, true)
		if b.launched < 2:
			prop_layer.draw_line(goal, goal + Vector2(b.wind * 20, -44), Color("fff6db"), 3, true)
	for item in b.items:
		var where: Vector2 = origin + item.point * scale_value
		_bubble_circle(where, item.radius * scale_value, item.gold)
		if not item.get("valid", true): prop_layer.draw_line(where - Vector2(9, 9), where + Vector2(9, 9), Color("8f4728"), 4, true)
	if b.holding:
		_bubble_circle(origin + (b.pointer if b.sides else b.hold_point) * scale_value, b.radius() * scale_value, (b.launched + 1) % 5 == 0)
		prop_layer.draw_line(origin + b.hold_point * scale_value, origin + b.pointer * scale_value, Color("f8f3d5"), 2, true)
	for pop in b.pops:
		var center: Vector2 = origin + pop.point * scale_value
		var radius_value: float = (1 - pop.left / 0.25) * 30 + 8
		for ray in 6:
			var direction := Vector2.from_angle(ray * TAU / 6)
			prop_layer.draw_line(center + direction * radius_value, center + direction * (radius_value + 5), Color("f7e99c"), 2, true)
	if model.phase == "result":
		prop_layer.draw_string(get_theme_default_font(), Vector2(12, 30), "%d / 3 gwiazdki" % (model as SkillPlaySystem).stars, HORIZONTAL_ALIGNMENT_CENTER, size.x - 24, 20, Color("fff5d8") if night else Color("315d49"))

func _bubble_circle(point: Vector2, radius_value: float, gold: bool) -> void:
	prop_layer.draw_circle(point, radius_value, Color(1, 0.85, 0.35, 0.22) if gold else Color(0.65, 0.90, 1, 0.20))
	prop_layer.draw_arc(point, radius_value, 0, TAU, 40, Color("f5d16d") if gold else Color("e1f7fb"), 2, true)
	prop_layer.draw_arc(point, radius_value - 4, PI * 1.1, PI * 1.6, 12, Color.WHITE, 2, true)

func _sync_bubble_mouth() -> void:
	if model == null or model.kind != "bubbles": return
	# Sprite animation advances after the parent UI tick. Align again before
	# drawing, so collision and the visible mouth share the same frame.
	puppy.position = _bubble_origin() + (model as SkillPlaySystem).bubbles.mouth() * _bubble_scale() - puppy.mouth_point() * puppy.scale
