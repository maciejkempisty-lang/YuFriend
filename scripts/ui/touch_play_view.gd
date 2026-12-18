class_name TouchPlayView
extends Control

signal effect(kind: String)
signal pressed_at(point: Vector2)
signal moved_to(point: Vector2)
signal released_at(point: Vector2, cancelled: bool)

var rhythm_enabled := true
var rhythm_player := AudioStreamPlayer.new()
var _last_pad := -1
var _returning := false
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
var _badge := StyleBoxFlat.new()
var _pad := StyleBoxFlat.new()

func _ready() -> void:
	custom_minimum_size = Vector2(240, 212)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mat.bg_color = Color("e7ecd9")
	_mat.set_corner_radius_all(20)
	_badge.set_corner_radius_all(15)
	_pad.set_corner_radius_all(15)
	_pad.shadow_size = 3
	_pad.shadow_offset = Vector2(0, 3)
	_pad.shadow_color = Color("70463255")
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

func begin_round() -> void:
	_pointer = -1
	_last_pad = -1
	_last_phase = ""
	_last_kind = ""
	_last_dance_index = -1
	_last_beat = -1
	_returning = false
	puppy.remaining = 0
	puppy.pose = "stand"
	puppy.request_clip("idle")
	puppy.position = size * Vector2(0.5, 0.54)

func _process(delta: float) -> void:
	if model == null or not is_visible_in_tree() or model.kind.is_empty(): return
	clip_contents = model.kind == "bubbles" or model.home_round
	puppy.modulate = Color("d4d7f0") if night and model.kind in ["bubbles", "tag", "frisbee"] else Color.WHITE
	puppy.visible = model.kind in ["tug", "cups", "cups2", "tag", "frisbee", "freestyle", "bubbles", "passes"]
	puppy.scale = Vector2.ONE * minf(size.x / 640.0, 0.55)
	var clip := "play_bow" if model.phase in ["warning", "demo_warning"] else ("shake" if model.phase == "dog_pull" else "idle")
	if model.kind == "passes":
		var game := model as SkillPlaySystem
		var play := game.passes
		play.field = size
		var point := play.dog() * size
		puppy.scale *= 0.77
		puppy.position = point + Vector2(0, 0.07 * size.y)
		var returning := play.elapsed >= play.FLIGHT
		if returning and not _returning: effect.emit("ball_bounce")
		_returning = returning
		puppy.facing_left = play.target().x < 0.5 if game.phase == "aim" else (play.landing.x > 0.5 if returning else play.landing.x < 0.5)
		clip = "run" if game.phase == "return" and play.elapsed < play.FLIGHT + play.RETURN - 0.24 else "head_tilt_stand"
	elif model.kind == "bubbles":
		var game := model as SkillPlaySystem
		var b := game.bubbles
		puppy.scale = Vector2.ONE * _bubble_scale() * 0.85
		puppy.facing_left = b.facing < 0
		clip = "treat_take_stand" if b.jump_left > 0 else ("run" if b.moving else "idle")
	elif model.kind == "freestyle":
		var game := model as SkillPlaySystem
		puppy.position = Vector2(size.x * 0.5, size.y * 0.91)
		puppy.scale = Vector2.ONE * minf(puppy.scale.x, size.y * 0.0019)
		puppy.facing_left = false
		clip = game.dance_clip()
		var beat := floori(game.total * 2)
		if game.phase == "dance" and is_visible_in_tree() and rhythm_enabled:
			if beat != _last_beat:
				var accent := beat % 5 == 3 if game.home_round else beat % 4 == 0
				rhythm_player.pitch_scale = 1.45 if accent else 1.0
				rhythm_player.play()
		else: rhythm_player.stop()
		_last_beat = beat if game.phase == "dance" else -1
		if _last_dance_index != game.dance_index:
			_last_dance_index = game.dance_index
			puppy.remaining = 0
			puppy.request_clip(clip)
	elif model.home_round and model.kind == "cups":
		var game := model as SkillPlaySystem
		var lit := game.trail.lit_pad(game)
		if lit >= 0 and lit != _last_pad and game.phase in ["watch", "repeat"]: effect.emit("step")
		if game.phase == "found" and _last_phase != "found": effect.emit("treat")
		_last_pad = lit
		puppy.scale *= 0.80
		var point := game.dog_point() * size
		if lit == -1 and game.phase == "watch": point.x = puppy.position.x
		var walking := absf(point.x - puppy.position.x) > 2
		if walking: puppy.facing_left = point.x < puppy.position.x
		puppy.position = puppy.position.move_toward(point, delta * size.x * 2.4)
		clip = "run" if walking else ("sniff" if game.phase == "watch" else ("tail_wag_stand" if game.phase in ["next", "found"] else "idle"))
	elif model.kind in ["cups", "cups2"]:
		puppy.scale *= 0.75
		var point := model.dog_point() * size
		if model.phase == "search":
			if absf(point.x - puppy.position.x) > 0.01: puppy.facing_left = point.x < puppy.position.x
			clip = "walk" if model.elapsed < TouchPlaySystem.SEARCH_SECONDS * 0.6 else "head_tilt_stand"
		else: clip = "head_tilt_stand" if model.phase in ["found", "hint"] else "idle"
		if model.home_round:
			if model.phase == "shuffle":
				var game := model as SkillPlaySystem
				puppy.facing_left = model.cup_point(game.swap_a).x < 0.5
			elif model.phase == "hint": puppy.facing_left = point.x < 0.5
			if model.phase == "hint" and absf(point.x - puppy.position.x) > 2:
				clip = "walk"
				point = puppy.position.move_toward(point, delta * size.x * 0.9)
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
	if model.kind == "tug" and _last_phase != model.phase and model.phase in ["warning", "demo_warning"]:
		effect.emit("ui")
	if model.phase == "result": clip = "tail_wag_stand" if model.success else "head_tilt_stand"
	if model.kind == "frisbee":
		var disc := model as SkillPlaySystem
		if disc.disk_attached(): clip = "treat_take_stand"
		elif disc.phase == "flight" and not disc.jumped and absf(disc.elapsed-disc.jump_target()) < 0.22: clip = "play_bow"
	if _last_phase != model.phase or _last_kind != model.kind or (clip != _last_dance_clip if model.kind == "freestyle" else (puppy.current != clip and puppy.pending != clip)):
		_last_dance_clip = clip
		_last_phase = model.phase
		_last_kind = model.kind
		if model.kind in ["tag", "frisbee", "bubbles", "tug", "passes"]: puppy.remaining = 0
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
	if model.home_round and model.kind != "passes": _draw_room()
	if model.kind == "tug": _draw_rope()
	elif model.home_round and model.kind == "cups": _draw_trail()
	elif model.kind in ["cups", "cups2"]: _draw_cups()
	elif model.kind in ["tag", "frisbee"]: _draw_yard_game()
	elif model.kind == "freestyle": _draw_dance()
	elif model.kind == "passes": _draw_passes()
	elif model.kind == "bubbles":
		_draw_yard_frame(Rect2(_bubble_origin(), BubblePlay.WORLD * _bubble_scale()))

func _draw_rope() -> void:
	var start := puppy.transform * puppy.ball_grip_point() - Vector2(5, 0)
	var end := model.tug_handle * size
	var points := PackedVector2Array()
	for index in 21:
		var t := index / 20.0
		points.append(start.lerp(end, t) + Vector2(0, sin(t * PI) * (5 if model.held else 18)))
	draw_polyline(points, Color("8b6545"), 12, true)
	draw_polyline(points, Color("d4aa70"), 6, true)
	for index in range(2, 20, 2):
		draw_line(points[index] + Vector2(-2, -4), points[index] + Vector2(2, 4), Color("b38758"), 2, true)
	# Keep the release cue above the hand, with both a word and a ring.
	var target := Vector2(size.x * 0.83, end.y)
	var warning := model.phase in ["warning", "demo_warning"]
	if model.phase in ["pull", "demo_pull"] and not model.tug_pulled and not model.tug_bad:
		draw_circle(target, 23, Color("fff9e4"))
		draw_arc(target, 23, 0, TAU, 30, Color("315d49"), 3, true)
		_icon("arrow", target, 23)
	var handle_color := Color("f6bb65") if not model.tug_pulled else Color("81c18c")
	draw_circle(end + Vector2(0, 4), 23, Color("805235"))
	draw_circle(end, 23, handle_color)
	draw_arc(end, 22, 0, TAU, 30, Color("78482e"), 3, true)
	_icon("gesture", end, 24)
	var label := "Przeciągnij w prawo"
	match model.phase:
		"demo_done": label = "Udało się!"
		"pull":
			if model.tug_pulled: label = "Trzymaj"
			if model.tug_bad: label = "Za wcześnie"
		"warning", "demo_warning":
			label = "PUŚĆ!" if model.held and model.tug_pulled else ("W sam raz!" if model.tug_released and model.tug_pulled else "Zaczekaj")
		"dog_pull": label = "Moja kolej"
		"recover": label = "Brawo!" if model.tug_outcomes.back() else "Jeszcze raz"
		"result": label = "Idealny rytm!" if model.tug_good == 5 else ("Razem nam się udało!" if model.tug_good > 0 else "Poćwiczmy gest")
	_banner(label, warning and model.held)
	if warning and model.held:
		draw_arc(end, 29, -PI/2, -PI/2 + TAU * (1.0 - model.elapsed), 40, Color("b24624"), 5, true)
	if model.phase.begins_with("demo"):
		_text("Próba", size.y * 0.91, 15)
	elif model.phase == "result":
		_stars(model.tug_stars(), size.y * 0.86)
	else:
		_progress(model.tug_outcomes, 5, size.y * 0.86)

func _draw_room() -> void:
	var field := Rect2(Vector2.ZERO, size)
	var room := RoomArtwork.ROOM_NIGHT if night else RoomArtwork.ROOM_DAY
	var source := room.get_size()
	# Leave more floor for play, while keeping the window over the rug.
	var crop := Vector2(size.x * source.y / (size.y * 0.64), source.y)
	crop.x = minf(crop.x, source.x)
	draw_texture_rect_region(room, Rect2(0, 0, size.x, size.y * 0.64), Rect2((source - crop) * 0.5, crop))
	draw_rect(Rect2(0, size.y * 0.64, size.x, size.y * 0.36), Color("766156") if night else Color("eab474"))
	draw_rect(field, Color("fff4df37") if not night else Color("292b4355"))
	var rug := Rect2(0, size.y * 0.48, size.x, size.y * 0.52)
	draw_style_box(_mat, rug)
	draw_line(Vector2(15, rug.position.y + 9), Vector2(size.x - 15, rug.position.y + 9), Color("c4d2b6"), 2)

func _text(label: String, y: float, font_size: int, color := Color("24483d")) -> void:
	draw_string(get_theme_default_font(), Vector2(5, y), label, HORIZONTAL_ALIGNMENT_CENTER, size.x - 10, font_size, color)

func _banner(label: String, alert := false) -> void:
	var w := minf(size.x - 14, maxf(120, get_theme_default_font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 32))
	_badge.bg_color = Color("a44725") if alert else Color("28533f")
	draw_style_box(_badge, Rect2((size.x - w) * 0.5, 9, w, 31))
	_text(label, 30, 16, Color("fff9e8"))

func _icon(key: String, center: Vector2, width: float, color := Color("24483d")) -> void:
	draw_texture_rect(GameIcons.texture(key, color), Rect2(center - Vector2.ONE * width / 2, Vector2.ONE * width), false)

func _progress(history: Array[bool], count: int, y: float) -> void:
	for i in count:
		var p := Vector2(size.x * 0.5 + (i - (count - 1) * 0.5) * 30, y)
		draw_circle(p, 11, Color("fff8e6"))
		if i >= history.size():
			draw_arc(p, 9, 0, TAU, 20, Color("66886f") if i == history.size() else Color("c3c4a8"), 2, true)
		elif history[i]:
			draw_circle(p, 11, Color("397155"))
			_icon("check", p, 16, Color.WHITE)
		else:
			draw_line(p - Vector2(4, 0), p + Vector2(4, 0), Color("a04c2f"), 3)

func _stars(count: int, y: float) -> void:
	for star in 3:
		var shape := PackedVector2Array()
		var center := Vector2(size.x / 2 + (star - 1) * 38, y)
		for vertex in 10:
			var angle := -PI / 2 + vertex * PI / 5
			shape.append(center + Vector2(cos(angle), sin(angle)) * (15 if vertex % 2 == 0 else 7))
		draw_colored_polygon(shape, Color("ffc554") if star < count else Color("fff8df"))
		shape.append(shape[0])
		draw_polyline(shape, Color("905e25") if star < count else Color("997e62"), 2, true)

func _draw_trail() -> void:
	var game := model as SkillPlaySystem
	var trail := game.trail
	var lit := trail.lit_pad(game)
	var title := "Gdzie schowamy przysmak?"
	match game.phase:
		"ready": title = "Tu jest przysmak"
		"watch": title = "Patrz  ·  trop %d/3" % (trail.stage + 1)
		"repeat": title = "Twoja kolej  ·  %d/%d" % [trail.index, trail.route.size()]
		"retry": title = "Raz jeszcze"
		"next": title = "Trop %d/3 ukończony!" % trail.stage
		"found": title = "Jest!"
		"result": title = "Trzy tropy!"
	_banner(title)
	var side := minf(size.x * 0.24, size.y * 0.23)
	for id in 3:
		var center := trail.pad(id) * size
		var active := lit == id or trail.pressed == id
		var pad_color: Color = [Color("f1ac87"), Color("a1cbc9"), Color("c5b4df")][id]
		_pad.bg_color = Color("ffed89") if active else pad_color
		_pad.set_border_width_all(4 if active else 2)
		_pad.border_color = Color("804321") if active else pad_color.darkened(0.42)
		if active: center.y -= 5
		draw_style_box(_pad, Rect2(center - Vector2.ONE * side / 2, Vector2.ONE * side))
		_icon(["heart", "flower", "moon"][id], center, side * 0.51)
		if active:
			_icon("treat" if game.phase in ["ready", "found", "result"] else "paw", center - Vector2(0, side * 0.5 + 13), 22)
		if game.phase == "retry" and trail.last_pad == id:
			draw_arc(center, side * 0.56, 0, TAU, 32, Color("b34e2c"), 3, true)
	if game.phase == "repeat" or game.phase == "watch":
		for i in trail.route.size():
			var step := Vector2(size.x / 2 + (i - (trail.route.size() - 1) * 0.5) * 19, size.y * 0.94)
			draw_circle(step, 5, Color("397155") if i < trail.index else Color("b6c4a2"))

func _draw_cups() -> void:
	var font := get_theme_default_font()
	var game := model as SkillPlaySystem
	var order := [0, 1, 2]
	if model.phase == "shuffle":
		order.erase(game.swap_a)
		order.erase(game.swap_b)
		order.push_front(game.swap_b)
		order.append(game.swap_a)
	if model.home_round:
		# A solid surface keeps the crossing silhouettes readable.
		draw_style_box(_mat, Rect2(0, 0, size.x, size.y * 0.60))
		var title := "Poziom %d/5" % (game.level + 1)
		if game.phase == "shuffle": title = "Zamiany  %d/%d" % [game.level + 4 - game.swaps_left, game.level + 3]
		if game.phase == "guess": title = "Gdzie jest przysmak?"
		if game.phase == "result": title = "Jest!" if game.success else "Tu był przysmak"
		_banner(title)
	for id in order:
		var base := model.cup_point(id) * size
		draw_ellipse_shadow(base)
		var reveal: bool = (model.kind == "cups2" and (model.phase in ["ready", "show"] or (model.phase == "result" and id == model.treat_cup))) or model.phase == "hide" or (model.phase == "cover" and id == model.treat_cup) or (model.phase in ["found", "result"] and id == model.selected_cup)
		if id == model.treat_cup and reveal:
			var treat := Rect2(base - Vector2(14, 13), Vector2(28, 28))
			draw_texture_rect(GameIcons.texture("treat", Color("a56f39")), treat, false)
		var lift := size.y * 0.12 if reveal else 0.0
		if model.home_round and model.phase == "show":
			lift *= 1.0 - smoothstep(0.75, 1.22, model.elapsed)
		if model.phase == "cover": lift *= 1.0 - clampf(model.elapsed / 0.7, 0, 1)
		var width := size.x * 0.20
		var height := minf(size.y * 0.21, size.y * 0.36 - 44.0) if model.home_round else size.y * 0.21
		var bottom := base - Vector2(0, lift)
		var shape := PackedVector2Array([bottom + Vector2(-width / 2, 0), bottom + Vector2(-width * 0.34, -height), bottom + Vector2(width * 0.34, -height), bottom + Vector2(width / 2, 0)])
		draw_colored_polygon(shape, Color("d9b67c") if id == model.selected_cup else Color("819c77"))
		if model.home_round:
			draw_line(shape[1], shape[2], Color("cbe4a8"), 6)
			draw_line(shape[0], shape[3], Color("42634d"), 6)
			if model.phase == "guess" and game.held and game._pressed_cup == id:
				draw_arc(base - Vector2(0, height / 2), width * 0.64, 0, TAU, 30, Color("976926"), 3, true)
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
		var radius := size.x * 0.13
		draw_arc(target - Vector2(0, size.y * 0.10), radius, 0, TAU, 32, Color("a96d25"), 4, true)
		_icon("paw", target + Vector2(0, 17), 20)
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
		var preview := game.phase == "aim" and game.held and game.throw_preview
		if preview or game.phase in ["practice", "flight", "land", "result"]:
			for i in range(1,21):
				var dot := game.disk_position_at(i/21.0)*size
				draw_circle(dot,3,Color("3a5249"))
				draw_circle(dot,2,Color("fff1c8"))
			if game.phase == "flight" and not game.disk_attached():
				var floor_point := Vector2(game.disk_point().x*size.x,0.84*size.y)
				draw_line(floor_point-Vector2(12,0),floor_point+Vector2(12,0),Color("27483b88"),5)
				var remaining := game.jump_target() - game.elapsed
				if not game.jumped and absf(remaining)<0.20:
					draw_arc(game.dog_point()*size-Vector2(0,20),37,0,TAU,32,Color("fffad4"),4,true)
		if game.phase in ["land", "result"] and game.jumped:
			var spot := game.disk_position_at(clampf((game.jump_at + 0.3) / game.flight_duration(), 0, 1)) * size
			draw_circle(spot, 8, Color("794021"))
			draw_circle(spot, 5, Color("ffce7e"))
		if preview or game.phase in ["flight", "land", "result", "practice"]:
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
		var radius := play.radius()
		var aimed := game.held and play.distance(play.pointer) <= radius
		var precise := game.held and play.distance(play.pointer) <= radius * 0.4
		var landed := game.phase == "return" and play.elapsed >= play.FLIGHT
		draw_circle(center, radius, Color("bce8a8df") if aimed else Color("ffe9abbb"))
		draw_arc(center, radius, 0, TAU, 48, Color("315d49"), 8, true)
		draw_arc(center, radius, 0, TAU, 48, Color("99ee97") if aimed else Color("ffdf80"), 4, true)
		draw_circle(center, radius * 0.4, Color("398055") if precise else Color("c67639"))
		if landed:
			draw_arc(center, radius + 7, 0, TAU, 48, Color("31764e") if play.hit else Color("9b4431"), 3, true)
	if game.phase == "aim" and game.held:
		for i in range(1, 10):
			var dot := play.arc(play.pointer, i / 10.0) * size
			draw_circle(dot, 3.5, Color("805235"))
			draw_circle(dot, 2.5, Color("fff3cf"))
		draw_arc(play.pointer * size, 14, 0, TAU, 24, Color("315d49"), 3, true)
	elif game.phase == "aim":
		draw_arc(play.ORIGIN * size, 23 + 2 * sin(play.aim_time * 5), 0, TAU, 32, Color("fff3cf"), 3, true)
	if game.phase == "result":
		_banner("Trafienia w środek  %d/3" % play.centers if game.rounds == 3 else "Koniec czasu")
		_stars(game.stars, 68)
	else: _progress(play.history, 3, 22)

func _draw_disk() -> void:
	if model != null and model.kind == "passes":
		var play := (model as SkillPlaySystem).passes
		var center := play.ball() * size
		if play.elapsed >= play.FLIGHT:
			center = play.delivered_ball((puppy.transform * puppy.ball_grip_point()) / size) * size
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
		point = Vector2(game.disk_position_at(1.0).x, 0.82) * size
	prop_layer.draw_set_transform(point, 0.12 if game.disk_attached() else game.elapsed * 3, Vector2(1, 0.4))
	prop_layer.draw_circle(Vector2.ZERO, 15, Color("f3c565"))
	prop_layer.draw_arc(Vector2.ZERO, 11, 0, TAU, 32, Color("9a613b"), 3, true)
	prop_layer.draw_set_transform(Vector2.ZERO)

func _draw_dance() -> void:
	var game := model as SkillPlaySystem
	var font := get_theme_default_font()
	if game.phase == "result":
		_banner("Najlepsza seria  %d" % game.dance_best_combo)
		_stars(game.stars, 70)
		return
	var target := size.x * 0.25
	var lane_y := 75.0
	var speed := size.x * (0.32 if game.home_round else 0.15)
	var next := game.dance_label(game.dance_notes[game.dance_index]) if game.dance_index < game.dance_notes.size() else "Finał"
	if game.total - game.dance_action_at < 0.8: next = game.feedback
	_banner(next)
	draw_style_box(_mat, Rect2(0, 48, size.x, 54))
	draw_line(Vector2(12, lane_y), Vector2(size.x - 12, lane_y), Color("9bb399"), 3)
	var width := speed * 0.36
	draw_rect(Rect2(target - width/2, lane_y - 23, width, 46), Color("f3d798"))
	draw_line(Vector2(target, lane_y - 23), Vector2(target, lane_y + 23), Color("315d49"), 3)
	if game.phase == "dance":
		var beat := 1.0 - fposmod(game.total, 0.5) * 2
		draw_circle(Vector2(target, lane_y), 13 + 13 * beat, Color("95bf87", 0.4 * beat))
		if game.dance_listening():
			draw_arc(Vector2(target, lane_y), 21, 0, TAU, 28, Color("508553"), 3, true)
	for i in game.dance_notes.size():
		var x := target + (game.dance_note_time(i) - game.total) * speed
		if x < 12 or x > size.x - 12: continue
		var grade := game.dance_grades[i]
		var color := Color("315d49") if grade < 0 else (Color("a85239") if grade == 0 else Color("46703b"))
		draw_circle(Vector2(x, lane_y), 14, color)
		draw_string(font, Vector2(x - 11, lane_y + 5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 22, 14, Color.WHITE)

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
