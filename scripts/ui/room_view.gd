class_name RoomView
extends Control

signal floor_tapped(world_position: Vector2)
signal care_requested(action: String)
signal destination_reached
signal performance_finished(trial_id: int)
signal station_reached(token: int)
signal sound_requested(effect: String)
signal room_viewed(point: Vector2)
signal pet_stroked(length: float, spot: int)
signal pet_stroke_ended(cancelled: bool)
signal first_pan
signal ball_thrown(target: Vector2)
signal yard_place_used(id: String)

const WALK_SPEED := 60.0 * RoomLayout.PUPPY_SCALE
const DRAG_THRESHOLD := 9.0
# The map groups everyday care, activities, and the three hiding spots.
const YARD_ORDER := ["gate", "shade", "garden", "outing", "puddle", "sprinkler", "dig", "fetch", "course", "bush_0", "bush_1", "bush_2"]
const SHORT_PLACES := {"outing":"Toaleta", "gate":"Dom", "garden":"Ogród", "dig":"Kop"}
# Small props first, so a sign or flag wins over a bush or lawn behind it.
const YARD_HIT_ORDER := ["outing", "sprinkler", "course", "fetch", "gate", "dig", "garden", "puddle", "shade", "bush_0", "bush_1", "bush_2"]
# The initial bowl-to-ball span, including both silhouettes, fits in 480 world units.
const HOME_FRAME_WIDTH := 480.0
const DECORATION_TOP := 15.0
var animator := PetAnimator.new()
var care_blanket := false
var blanket := Polygon2D.new()
var blanket_hem := Line2D.new()
var blanket_texture: Texture2D
var blanket_flipped := false
var wall := ColorRect.new()
var backdrop := RoomArtwork.new()
var decorations := RoomArtwork.new()
var guitar_notes := RoomArtwork.new()
var fence_visitor := FenceVisitorView.new()
var ambient_life := AmbientLifeView.new()
var bobik := preload("res://scripts/ui/bobik.gd").new()
var yard_water := YardWaterView.new()
var yard_weather := YardWeatherView.new()
var timed_run := false
var yard_course := YardCourseView.new()
var yard_rest := YardRestView.new()
var yard_potty := YardPottyView.new()
var jump_motion := PuppyJump.new()
var jump_lift := 0.0
var jump_clip := ""
var water_drops := YardWaterView.new()
var wall_clock := preload("res://scripts/ui/wall_clock.gd").new()
var ball_art := RoomArtwork.new()
var rope_art := RoomArtwork.new()
var shadow := RoomArtwork.new()
var viewport := SubViewport.new()
var display := Sprite2D.new()
var world := Node2D.new()
var actors := Node2D.new()
var puppy := Node2D.new()
var camera := Camera2D.new()
var yard_markers: Dictionary = {}
var yard_nodes: Dictionary = {}
var yard_sparkles: Dictionary = {}
# Places the player has already tried; untried ones get a quiet twinkle.
var yard_seen: Dictionary = {}
var hide_phase := ""
var hide_spot := -1
var hide_tail := RoomArtwork.new()
var catch_active := false
var catch_ring := Line2D.new()
var throw_power := Label.new()
var station_nodes: Dictionary = {}
var effect_label := Label.new()
var sleep_label := Label.new()
var return_button := Button.new()
var overview_button := Button.new()
var overview := false
var in_yard := false
var _render_pixel_size := RoomLayout.PIXEL_SIZE
var room_hint := Label.new()
var pet_world: Vector2 = RoomLayout.START
var target_world: Vector2 = RoomLayout.START
var carrying_ball := false
var ball_world: Vector2 = RoomLayout.STATIONS.ball.position
var ball_target: Vector2 = ball_world
var portal_speed := 0.0
var moving := false
var mood_walk_speed: float = 1.0
var presentation_scale: float = RoomLayout.PUPPY_DISPLAY_SCALE
var hud_bottom := 0.0
var content_bottom := 0.0
var training_area := Rect2()
var overlay_right := 0.0
var overlay_left := 12.0
var pan_hint_dismissed := false
var prop_bounces: Dictionary = {}
var prop_markers: Dictionary = {}
var render_rect := Rect2()
var walk_performance := 0
var walk_ready := false
var station_token := 0
var station_action := ""
var anchored_station := ""
var effect_left := 0.0
var camera_manual := false
var interaction_focus := false
var focus_left := 0.0
var pixel_scale := 1
var zoom_level := 1
var _view_size := Vector2i.ONE
var _scroll_offset := Vector2.ZERO
var _scroll_material := ShaderMaterial.new()
var _base_pixel_scale := 1
var _available_rect := Rect2()
var _follow_position := Vector2.ZERO
var _output_transform := Transform2D.IDENTITY
var _camera_initialized := false
var _pointer_id := -1
var _press_point := Vector2.ZERO
var _press_camera := Vector2.ZERO
var _press_zoom := 1.0
var _dragged := false
var _stroke_candidate := false
var _stroke_last := Vector2.ZERO
var _stroke_active := false
var _dispatching_stroke := false
var _pet_frame_bounds: Dictionary = {}
var _step_distance := 0.0
var _ball_was_rolling := false
var ball_throw_enabled := true
var throw_guide := Line2D.new()
var _drag_ball := false
var _throw_target := Vector2.ZERO
var ball_motion := BallMotion.new()
const BALL_HOLD_SECONDS := 2.4
var ball_hold_left := 0.0
var ball_catch_left := 0.0
var ball_catch_precise := false
var _ball_flight_left := 0.0
var _ball_flight_total := 0.0
var _ball_flight_from := Vector2.ZERO
var _ball_lift := 0.0

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wall.color = Color("eae9d2")
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wall)
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport.world_2d = World2D.new()
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	viewport.add_child(world)
	world.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.scale = Vector2.ONE / _render_pixel_size
	backdrop.z_index = -5
	world.add_child(backdrop)
	# Extra floor continues behind the floating controls; gameplay coordinates stay fixed.
	backdrop.configure(Vector2(RoomLayout.SIZE.x, 960))
	for id in RoomLayout.YARD_STATIONS:
		var station := YardStationView.new()
		station.configure(id)
		station.z_index = -1
		station.hide()
		world.add_child(station)
		yard_nodes[id] = station
	decorations.kind = "decor"
	decorations.z_index = -4
	world.add_child(decorations)
	guitar_notes.kind = "guitar_notes"
	guitar_notes.hide()
	decorations.add_child(guitar_notes)
	wall_clock.position = RoomArtwork.CLOCK_CENTER
	wall_clock.radius = RoomArtwork.CLOCK_RADIUS
	wall_clock.z_index = -4
	world.add_child(wall_clock)
	yard_water.z_index = -2
	yard_water.draw_ground_base = false
	yard_water.hide()
	world.add_child(yard_water)
	yard_weather.z_index = -1
	yard_weather.hide()
	world.add_child(yard_weather)
	yard_course.z_index = -1
	yard_course.draw_sign = false
	yard_course.hide()
	world.add_child(yard_course)
	yard_rest.z_index = -1
	yard_rest.draw_static = false
	yard_rest.hide()
	world.add_child(yard_rest)
	yard_potty.z_index = 2
	yard_potty.hide()
	world.add_child(yard_potty)
	water_drops.effects_only = true
	water_drops.z_index = 5
	water_drops.hide()
	world.add_child(water_drops)
	ambient_life.z_index = 0
	world.add_child(ambient_life)
	world.add_child(actors)
	fence_visitor.position = YardVisitors.FENCE
	fence_visitor.scale = Vector2.ONE * 1.5
	world.add_child(fence_visitor)
	throw_guide.width = 4
	throw_guide.default_color = Color("fff3be")
	throw_guide.z_index = 10
	world.add_child(throw_guide)
	throw_guide.hide()
	throw_power.hide()
	actors.y_sort_enabled = true
	for id in RoomLayout.STATIONS:
		if id == "ball": continue
		var node := RoomArtwork.new()
		node.kind = id
		node.position = RoomLayout.STATIONS[id].position
		if id in ["bed", "window", "door"]: node.z_index = -1
		actors.add_child(node)
		station_nodes[id] = node
	catch_ring.width = 4
	catch_ring.default_color = Color("ffe29a")
	var ring := PackedVector2Array()
	for i in 33:
		var angle := i * TAU / 32
		ring.append(Vector2(cos(angle) * 65, sin(angle) * 20 - 8))
	catch_ring.points = ring
	puppy.add_child(catch_ring)
	catch_ring.hide()
	actors.add_child(bobik)
	actors.add_child(bobik.story)
	bobik.story.z_index = 2
	actors.add_child(puppy)
	shadow.kind = "shadow"
	puppy.add_child(shadow)
	puppy.add_child(animator)
	blanket.color = Color("9cab93")
	blanket.hide()
	animator.sprite.add_child(blanket)
	blanket_hem.default_color = Color("e6ddbf")
	blanket.add_child(blanket_hem)
	ball_art.kind = "ball"
	actors.add_child(ball_art)
	rope_art.kind = "rope"
	rope_art.z_index = -1
	rope_art.hide()
	actors.add_child(rope_art)
	RenderingServer.frame_pre_draw.connect(_sync_held_ball)
	hide_tail.kind = "hide_tail"
	hide_tail.hide()
	actors.add_child(hide_tail)
	for label in [effect_label, sleep_label]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 23)
		label.add_theme_color_override("font_color", Color("758d77"))
		puppy.add_child(label)
		label.hide()
	effect_label.add_theme_color_override("font_color", Color("b9745b"))
	sleep_label.text = "z Z"
	viewport.add_child(camera)
	camera.position_smoothing_enabled = false
	camera.enabled = true
	display.texture = viewport.get_texture()
	_scroll_material.shader = preload("res://scripts/ui/room_scroll.gdshader")
	display.material = _scroll_material
	display.region_enabled = true
	# Control pixel snapping happens before UI stretch; a sprite preserves the
	# physical-pixel alignment computed below, even at e.g. 1080 / 390 scale.
	display.centered = false
	add_child(display)
	add_child(bobik.detail)
	throw_power.add_theme_font_size_override("font_size", 14)
	throw_power.add_theme_color_override("font_color", Color("24483d"))
	throw_power.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(throw_power)
	throw_power.hide()
	for id in RoomLayout.YARD_STATIONS:
		var marker := Button.new()
		var entry: Dictionary = RoomLayout.YARD_STATIONS[id]
		marker.accessibility_name = entry.label
		var icon_key: String = "bush" if id.begins_with("bush_") else (id if id in ["course", "dig", "shade"] else entry.icon)
		marker.icon = GameIcons.texture(icon_key)
		marker.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marker.expand_icon = true
		marker.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		marker.add_theme_constant_override("icon_max_width", 17)
		marker.add_theme_constant_override("h_separation", 1)
		marker.add_theme_constant_override("v_separation", 1)
		for state in ["normal", "hover", "pressed"]:
			var badge := StyleBoxFlat.new()
			badge.bg_color = {"normal": Color("fff9ed"), "hover": Color("e1e7d2"), "pressed": Color("356346")}[state]
			badge.set_corner_radius_all(10)
			badge.set_content_margin_all(1)
			marker.add_theme_stylebox_override(state, badge)
		marker.custom_minimum_size = Vector2(44, 44)
		marker.pressed.connect(func():
			mark_yard_place(id)
			care_requested.emit("yard_" + id))
		marker.hide()
		add_child(marker)
		yard_markers[id] = marker
		var sparkle := YardSparkle.new()
		sparkle.phase = yard_markers.size() * 0.37
		sparkle.hide()
		add_child(sparkle)
		yard_sparkles[id] = sparkle
	for id in ["food", "bed", "ball"]:
		var marker := PanelContainer.new()
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge := StyleBoxFlat.new()
		badge.bg_color = Color("fff9eddd")
		badge.set_corner_radius_all(12)
		badge.content_margin_left = 4
		badge.content_margin_right = 4
		badge.content_margin_top = 4
		badge.content_margin_bottom = 4
		marker.add_theme_stylebox_override("panel", badge)
		var tap := TextureRect.new()
		tap.texture = GameIcons.texture("gesture", Color("527c51"))
		tap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tap.custom_minimum_size = Vector2(16, 16)
		tap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marker.add_child(tap)
		add_child(marker)
		prop_markers[id] = marker
	room_hint.text = "Przesuń pokój ↔"
	room_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room_hint.add_theme_font_size_override("font_size", 12)
	room_hint.add_theme_color_override("font_color", Color("365643"))
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("fff9ebf5")
	paper.set_corner_radius_all(12)
	paper.content_margin_left = 9
	paper.content_margin_right = 9
	room_hint.add_theme_stylebox_override("normal", paper)
	room_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(room_hint)
	return_button.text = "Do pieska"
	return_button.add_theme_font_size_override("font_size", 12)
	return_button.pressed.connect(func(): focus_pet(false))
	add_child(return_button)
	return_button.hide()
	overview_button.text = "Cały pokój"
	overview_button.add_theme_font_size_override("font_size", 12)
	overview_button.pressed.connect(func():
		if overview: focus_pet()
		else: show_overview())
	add_child(overview_button)
	animator.set_skin(load("res://data/skins/puppy_pixel.tres"))
	animator.request_completed.connect(_on_animation_completed)
	animator.clip_started.connect(_on_clip_started)
	resized.connect(update_placement)
	get_viewport().size_changed.connect(update_placement.call_deferred)
	gui_input.connect(_on_input)
	update_placement()

func _on_input(event: InputEvent) -> void:
	if timed_run: return
	if event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch:
		if event.pressed: _pointer_down(event.position, event.index)
		else: _pointer_up(event.position, event.index, event.canceled)
		accept_event()
	elif event is InputEventScreenDrag:
		_pointer_move(event.position, event.index)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: _pointer_down(event.position, -2)
		else: _pointer_up(event.position, -2)
		accept_event()
	elif event is InputEventMouseMotion and _pointer_id == -2:
		_pointer_move(event.position, -2)
		accept_event()

func _pointer_down(point: Vector2, id: int) -> void:
	if _pointer_id != -1 or not render_rect.has_point(point): return
	_pointer_id = id
	_press_point = point
	_press_camera = camera_center()
	_press_zoom = screen_scale().x
	_dragged = false
	if bobik.story.down(self, point): return
	_drag_ball = not overview and ball_throw_enabled and action_at(point) == "play"
	_stroke_candidate = not overview and action_at(point) == "pet" and _hits_pet(screen_to_world(point))
	_stroke_active = false
	_stroke_last = point
	_throw_target = ball_world

func _pointer_move(point: Vector2, id: int) -> void:
	if id != _pointer_id: return
	if bobik.story.dragging:
		bobik.story.move_leaf(self, point)
		return
	if _stroke_candidate:
		if not _stroke_active and point.distance_to(_press_point) < 3: return
		_dragged = true
		_stroke_active = true
		var stroke := animator.sample_stroke(screen_to_world(_stroke_last) / _render_pixel_size, screen_to_world(point) / _render_pixel_size)
		if stroke.fraction > 0 and point != _stroke_last:
			_dispatching_stroke = true
			pet_stroked.emit(point.distance_to(_stroke_last) * stroke.fraction, stroke.spot)
			_dispatching_stroke = false
		_stroke_last = point
		return
	if point.distance_to(_press_point) >= DRAG_THRESHOLD: _dragged = true
	if not _dragged or overview: return
	if _drag_ball:
		var drag := (point - _press_point) / _press_zoom
		_throw_target = YardFetch.target(ball_world, drag) if in_yard else RoomLayout.clamp_walk(ball_world + Vector2(drag.x * 2.0, 0))
		if in_yard:
			throw_power.text = ("Siła %d%% · %.1f m" % [roundi(minf(1, drag.length() * 3 / YardFetch.MAX_DISTANCE) * 100), ball_world.distance_to(_throw_target) / 100]).replace(".", ",")
			throw_power.position = Vector2(clampf(point.x - 65, 8, size.x - 145), maxf(hud_bottom + 8, point.y - 50))
			throw_power.show()
		var points := PackedVector2Array()
		for index in 13:
			var t := index / 12.0
			points.append(ball_world.lerp(_throw_target, t) - Vector2(0, sin(t * PI) * 65))
		throw_guide.points = points
		throw_guide.show()
		return
	if not pan_hint_dismissed:
		pan_hint_dismissed = true
		room_hint.hide()
		first_pan.emit()
	camera_manual = true
	_set_camera_center(_press_camera - Vector2((point.x - _press_point.x) / _press_zoom, 0))
	return_button.visible = not (in_yard and hide_phase in ["hiding", "guess"])

func _pointer_up(point: Vector2, id: int, cancelled: bool = false) -> void:
	if id != _pointer_id: return
	if bobik.story.dragging:
		bobik.story.release(self, point, cancelled)
		_pointer_id = -1
		return
	if not cancelled: _pointer_move(point, id)
	_pointer_id = -1
	throw_guide.hide()
	throw_power.hide()
	var ball_drag := _drag_ball
	_drag_ball = false
	if _stroke_active:
		_end_stroke(cancelled)
		return
	_stroke_candidate = false
	if cancelled: return
	if ball_drag and not _dragged and bobik.stop_pass(self): return
	if ball_drag and _dragged:
		if bobik.gentle_return(self,_throw_target): return
		if _throw_target.distance_to(ball_world) >= 40: ball_thrown.emit(_throw_target)
		return
	if _dragged and not overview: room_viewed.emit(Vector2(camera_center().x, RoomLayout.FLOOR_Y + 50))
	if not _dragged and render_rect.has_point(point): _interact(point)

func cancel_stroke() -> void:
	if _stroke_candidate and not _dispatching_stroke:
		_pointer_id = -1
		_end_stroke()

func _end_stroke(cancelled: bool = true) -> void:
	_stroke_candidate = false
	if _stroke_active:
		_stroke_active = false
		pet_stroke_ended.emit(cancelled)

func _interact(point: Vector2) -> void:
	if in_yard and hide_phase in ["choose", "guess", "walk", "sniff"]:
		var where := screen_to_world(point)
		for spot in 3:
			if Rect2(350 + spot * 400 - 100, 195, 200, 100).has_point(where):
				care_requested.emit("yard_bush_%d" % spot)
				return
	if overview:
		look_at_world(screen_to_world(point))
		return
	var action := action_at(point)
	if action == "bobik":
		bobik.tap()
		return
	if action=="hay":
		bobik.daily.visit()
		return
	if action == "guitar":
		_play_guitar()
		return
	if action.begins_with("yard_") and RoomLayout.YARD_STATIONS.has(action.trim_prefix("yard_")):
		mark_yard_place(action.trim_prefix("yard_"))
	if not action.is_empty():
		var id := RoomLayout.station_id(action)
		if not id.is_empty(): prop_bounces[id] = 0.36
		care_requested.emit(action)
	elif screen_to_world(point).y >= RoomLayout.FLOOR_Y:
		floor_tapped.emit(RoomLayout.clamp_walk(screen_to_world(point)))

func _play_guitar() -> void:
	if guitar_notes.visible: return
	sound_requested.emit("guitar")
	guitar_notes.position = RoomArtwork.GUITAR_RECT.get_center() + Vector2(0, 18)
	guitar_notes.modulate.a = 1.0
	guitar_notes.show()
	var rise := guitar_notes.create_tween()
	var phrase := float(SoundEffects.GROUPS.guitar[3])
	bobik.music(phrase)
	rise.tween_property(guitar_notes, "position:y", guitar_notes.position.y - 96, phrase)
	rise.parallel().tween_property(guitar_notes, "modulate:a", 0.0, 0.7).set_delay(phrase - 0.7)
	rise.tween_callback(guitar_notes.hide)

func action_at(point: Vector2) -> String:
	if not render_rect.has_point(point): return ""
	if rope_art.visible and point.distance_to(world_to_screen(rope_art.transform * RoomArtwork.ROPE_HANDLE)) <= 24:
		return "tug"
	for id in prop_markers:
		if prop_markers[id].visible and prop_markers[id].get_rect().has_point(point):
			return RoomLayout.STATIONS[id].action
	var where := screen_to_world(point)
	if in_yard:
		if fence_visitor.visible and visitor_touch_rect().has_point(point): return "visitor"
		if yard_potty.mess and _screen_rect(Rect2(YardPottyView.SPOT - Vector2(24, 36), Vector2(48, 42))).grow(12).has_point(point): return "yard_outing"
		if catch_active and Rect2(pet_world - Vector2(90, 170) * presentation_scale, Vector2(180, 190) * presentation_scale).has_point(where): return "catch"
		if ball_touch_rect().has_point(point): return "play"
		if _hits_pet(where): return "pet"
		if bobik.can_interact and bobik.touch_rect(self).has_point(point): return "bobik"
		var place := yard_place_at(point)
		return "" if place.is_empty() else "yard_" + place
	if ball_touch_rect().has_point(point): return "play"
	var water_center := world_to_screen(HomeDrink.BOWL)
	if water_touch_rect().has_point(point) and point.distance_to(water_center) < point.distance_to(world_to_screen(RoomLayout.STATIONS.food.position - Vector2(0, 22))): return "drink"
	# Crate/bowl in front of the puppy keep the same priority as Y-sorted rendering.
	for id in ["toys", "food"]:
		if RoomLayout.STATIONS[id].position.y > pet_world.y and station_bounds(id).has_point(where):
			return RoomLayout.STATIONS[id].action
	if _hits_pet(where): return "rest" if animator.pose == "sleep" else "pet"
	# The painted door extends behind the guitar. Leave its handle accessible.
	if guitar_rect().has_point(point): return "guitar"
	if bobik.daily.can_visit and RoomArtwork.HAY_RECT.has_point(where): return "hay"
	if bobik.can_interact and bobik.touch_rect(self).has_point(point): return "bobik"
	for id in RoomLayout.STATIONS:
		if id != "ball" and station_touch_rect(id).has_point(point): return RoomLayout.STATIONS[id].action
	if Rect2(pet_world - Vector2(100, 190) * presentation_scale, Vector2(200, 200) * presentation_scale).has_point(where): return "pet"
	return ""

func yard_place_at(point: Vector2) -> String:
	if not in_yard or overview or yard_course.playing or not yard_water.kind.is_empty() or catch_active or not hide_phase.is_empty(): return ""
	for id in YARD_HIT_ORDER:
		# Small props keep a finger-sized target without growing the large bushes.
		var place := _screen_rect(RoomLayout.YARD_STATIONS[id].bounds)
		var target := place.size.max(Vector2(44, 44))
		if Rect2(place.get_center() - target / 2, target).has_point(point): return id
	return ""

func mark_yard_place(id: String) -> void:
	if yard_seen.has(id): return
	yard_seen[id] = true
	yard_place_used.emit(id)
	_sync_layers()

func _hits_pet(where: Vector2) -> bool:
	if not puppy.visible: return false
	return animator.hits_sprite(where / _render_pixel_size)

func camera_center() -> Vector2:
	return (camera.position + _scroll_offset) * _render_pixel_size

func screen_scale() -> Vector2:
	return render_rect.size / Vector2(_view_size) / _render_pixel_size

func world_to_screen(point: Vector2) -> Vector2:
	return render_rect.get_center() + (point - camera_center()) * screen_scale()

func screen_to_world(point: Vector2) -> Vector2:
	return camera_center() + (point - render_rect.get_center()) / screen_scale()

func pet_position() -> Vector2:
	return world_to_screen(pet_world)

func pet_screen_bounds() -> Rect2:
	var sprite := animator.sprite
	if sprite.sprite_frames == null: return Rect2(pet_position(), Vector2.ZERO)
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null: return Rect2(pet_position(), Vector2.ZERO)
	# Cache the alpha bounds: reading the texture on every UI frame is expensive.
	if not _pet_frame_bounds.has(texture):
		_pet_frame_bounds[texture] = Rect2(texture.get_image().get_used_rect())
	var used: Rect2 = _pet_frame_bounds[texture]
	if sprite.flip_h: used.position.x = texture.get_width() - used.end.x
	var transformed := sprite.get_global_transform() * used
	return _screen_rect(Rect2(transformed.position * _render_pixel_size, transformed.size * _render_pixel_size))

func station_bounds(id: String) -> Rect2:
	var data: Dictionary = RoomLayout.STATIONS[id]
	return Rect2(data.position + data.bounds.position, data.bounds.size)

func _screen_rect(rect: Rect2) -> Rect2:
	return Rect2(world_to_screen(rect.position), rect.size * screen_scale())

func bowl_rect() -> Rect2:
	return _screen_rect(station_bounds("food"))

func guitar_rect() -> Rect2:
	return _screen_rect(RoomArtwork.GUITAR_RECT)

func bed_rect() -> Rect2:
	return _screen_rect(station_bounds("bed"))

func ball_center() -> Vector2:
	return world_to_screen(ball_world - Vector2(0, _ball_lift))

func station_touch_rect(id: String) -> Rect2:
	var bounds := _screen_rect(station_bounds(id))
	var target_size := bounds.size.max(Vector2(48, 48))
	return Rect2(bounds.get_center() - target_size / 2, target_size)

func ball_touch_rect() -> Rect2:
	var diameter := maxf(48, 36 * screen_scale().x)
	return Rect2(ball_center() - Vector2.ONE * diameter / 2, Vector2.ONE * diameter)

func station_point(action: String) -> Vector2:
	if action in ["play", "bored"]:
		var direction := 1.0 if ball_target.x >= pet_world.x else -1.0
		return RoomLayout.clamp_walk(ball_target + Vector2(-direction * 70 * presentation_scale, 10))
	return RoomLayout.station(action).get("stand", pet_world)

func update_placement() -> void:
	if not is_inside_tree() or size.x <= 0: return
	if not _dispatching_stroke:
		bobik.story.clear_input()
		_pointer_id = -1
		_end_stroke()
	_drag_ball = false
	throw_guide.hide()
	throw_power.hide()
	_available_rect = Rect2(Vector2.ZERO, size)
	# Work in actual window pixels, including the outer UI stretch transform.
	# Only the room is rasterized at low resolution; UI text stays sharp.
	_output_transform = get_viewport().get_final_transform() * get_global_transform_with_canvas()
	var output_scale := _output_transform.get_scale().abs()
	var stage_height := content_bottom if content_bottom > 0 else size.y
	_render_pixel_size = RoomLayout.PIXEL_SIZE
	# Frame roughly two to three room sections instead of filling the height
	# with a small horizontal slice. Interaction still offers a 2x close-up.
	_base_pixel_scale = maxi(1, roundi(size.x * output_scale.x / 200.0))
	if size.y > size.x:
		# Use the largest whole-pixel magnification that still fits both care props.
		_base_pixel_scale = maxi(1, floori(size.x * output_scale.x / (HOME_FRAME_WIDTH / RoomLayout.PIXEL_SIZE)))
	if overview:
		var available_width := size.x * output_scale.x
		# Both panoramas use the full screen width, with integer magnification
		# even when 480 logical art pixels cannot fit on a narrow phone.
		_base_pixel_scale = maxi(1, floori(available_width * RoomLayout.PIXEL_SIZE / RoomLayout.SIZE.x))
		var map_width := maxf(1, floorf(available_width / _base_pixel_scale))
		_render_pixel_size = RoomLayout.SIZE.x / map_width
		var top := _layout_yard_map(stage_height) if in_yard else hud_bottom + 54
		_available_rect = Rect2(0, top, size.x, maxf(1, stage_height - top - 12))
	world.scale = Vector2.ONE / _render_pixel_size
	_apply_pixel_scale(_wanted_zoom())
	animator.scale = Vector2.ONE * presentation_scale
	shadow.scale = Vector2.ONE * presentation_scale
	var weather: String = YardWeather.LABELS[yard_weather.kind]
	room_hint.text = "Dotknij miejsca, aby przybliżyć" if overview else "Przesuń pokój ↔"
	room_hint.position = Vector2(overlay_left, hud_bottom + 5)
	if in_yard:
		room_hint.text = weather + ("\nWybierz miejsce" if overview else " · przesuń ↔")
		room_hint.position.x = overlay_left + 122
	var right := overlay_right if overlay_right > 0 else size.x - 12
	room_hint.size = Vector2(minf(maxf(1, right - room_hint.position.x), room_hint.get_combined_minimum_size().x), 34)
	if in_yard and overview:
		room_hint.position.y = hud_bottom
		room_hint.size.y = 44
	overview_button.text = "Do pieska" if overview else ("Całe podwórko" if in_yard else "Cały pokój")
	if overview_button.get_parent() == self:
		overview_button.position = Vector2(overlay_left, hud_bottom)
		overview_button.size = Vector2(112, 44)
	_update_room_hint()
	return_button.position = Vector2((overlay_right if overlay_right > 0 else size.x - 12) - 100, hud_bottom)
	return_button.size = Vector2(100, 44)
	if not _camera_initialized:
		_follow_position = Vector2(pet_world.x, _world_bottom() - _visible_world_size().y * 0.5)
		_camera_initialized = true
	else:
		# Panning is horizontal. Recompose vertically after a tab/device resize,
		# even when the player has paused automatic horizontal following.
		_follow_position.y = _world_bottom() - _visible_world_size().y * 0.5
	_set_camera_center(_follow_position)
	_sync_layers()

func _update_room_hint() -> void:
	var can_pan := not pan_hint_dismissed and not camera_manual and not interaction_focus and focus_left <= 0
	room_hint.visible = not timed_run and (overview or can_pan)

func _layout_yard_map(stage_height: float) -> float:
	var top := hud_bottom + 54
	var left := maxf(12, overlay_left)
	var span := (overlay_right if overlay_right > 0 else size.x - 12) - left
	var width := minf(552, span)
	left += (span - width) / 2.0
	var columns := 4 if stage_height - top >= 216 and width < 500 else 6
	var gap := 4.0
	var cell_width := (width - gap * (columns - 1)) / columns
	var cell_height := 48.0 if columns == 4 else 44.0
	for i in YARD_ORDER.size():
		var id: String = YARD_ORDER[i]
		var marker: Button = yard_markers[id]
		marker.add_theme_font_size_override("font_size", 11 if cell_width < 60 else 12)
		var label: String = RoomLayout.YARD_STATIONS[id].label
		marker.text = SHORT_PLACES.get(id, label) if cell_width < 68 else label
		marker.position = Vector2(left + (i % columns) * (cell_width + gap), top + floorf(float(i) / columns) * (cell_height + gap)).round()
		marker.size = Vector2(floorf(cell_width), cell_height)
	return top + ceilf(YARD_ORDER.size() / float(columns)) * (cell_height + gap)

func _wanted_zoom() -> int:
	if overview or bobik.story.scene=="choose": return 1
	var focused := interaction_focus or focus_left > 0
	var height_pixels := (content_bottom if content_bottom > 0 else size.y) * _output_transform.get_scale().y
	# Keep the whole puppy visible on short screens, even during an interaction.
	var fits := height_pixels / (_base_pixel_scale * 2) >= 60 and size.x * _output_transform.get_scale().x / (_base_pixel_scale * 2) >= 68
	if camera_manual: return 2 if zoom_level == 2 and fits else 1
	return 2 if focused and fits else 1

func _apply_pixel_scale(level: int) -> void:
	zoom_level = level
	pixel_scale = _base_pixel_scale * zoom_level
	var transform := _output_transform
	var output_scale := transform.get_scale().abs()
	if training_area.has_area() and not overview and animator.framing_bounds.has_area():
		# Leave one art pixel on each side for world/camera rounding.
		var art_size := animator.framing_bounds.size * presentation_scale / _render_pixel_size + Vector2(2, 2)
		var fits := training_area.size * output_scale / art_size
		pixel_scale = mini(pixel_scale, maxi(1, floori(minf(fits.x, fits.y))))
	var origin := (transform * _available_rect.position).ceil()
	var end := (transform * _available_rect.end).floor()
	var available := (end - origin).max(Vector2.ONE)
	var logical_size := (available / pixel_scale).floor().max(Vector2.ONE)
	logical_size.x = minf(logical_size.x, RoomLayout.SIZE.x / _render_pixel_size)
	if overview:
		# Continue the floor or lawn to the care panel. Stay inside the
		# existing painted ground below the center of the panorama.
		var max_height := 2.0 * (backdrop.area.y - RoomLayout.SIZE.y * 0.5)
		logical_size.y = minf(logical_size.y, max_height / _render_pixel_size)
	_view_size = Vector2i(logical_size)
	viewport.size = _view_size + Vector2i(2, 2)
	display.region_rect = Rect2(Vector2.ONE, Vector2(_view_size))
	var physical_size := Vector2(_view_size) * pixel_scale
	var physical_origin := (origin + (available - physical_size) * 0.5).floor()
	render_rect = Rect2(transform.affine_inverse() * physical_origin, physical_size / output_scale)
	display.position = render_rect.position
	display.scale = render_rect.size / Vector2(_view_size)
	# Magnification happens after rasterization, so zoom never invents smaller pixels.
	camera.zoom = Vector2.ONE

func _visible_world_size() -> Vector2:
	return Vector2(_view_size) * _render_pixel_size

func _clamp_camera(point: Vector2) -> Vector2:
	if overview: return RoomLayout.SIZE * 0.5
	var half := _visible_world_size() * 0.5
	# The wall may continue above world zero on tall screens. Keep the floor
	# above the action panel instead of forcing the entire room to the top.
	return Vector2(clampf(point.x, half.x, RoomLayout.SIZE.x - half.x),
		_world_bottom() - half.y)

func _world_bottom() -> float:
	if content_bottom <= 0: return RoomLayout.SIZE.y
	if training_area.has_area() and not overview:
		var center_y := pet_world.y + animator.framing_bounds.get_center().y * presentation_scale
		return center_y + (render_rect.end.y - training_area.get_center().y) / screen_scale().y
	var scene_bottom := content_bottom
	if not overview and size.y > size.x:
		# Bring the puppy closer to the care panel, with a cap on empty wall
		# so tall phones keep the decorated room in the usable scene.
		var scene_top := hud_bottom + 72.0
		var art_height := (RoomLayout.SIZE.y - DECORATION_TOP) * screen_scale().y
		var spare_height := maxf(0, scene_bottom - scene_top - art_height)
		scene_bottom -= spare_height * 0.40
		scene_bottom = minf(scene_bottom, hud_bottom + 160.0 + (RoomLayout.SIZE.y - 75.0) * screen_scale().y)
	return RoomLayout.SIZE.y + maxf(0, size.y - scene_bottom) / screen_scale().y

func _set_camera_center(point: Vector2) -> void:
	_follow_position = _clamp_camera(point)
	var half := Vector2(_view_size) * 0.5
	# Rasterize on the art grid, then scroll inside the gutter in physical pixels.
	var origin := _follow_position / _render_pixel_size - half
	var screen_origin := (origin * pixel_scale).round() / pixel_scale
	camera.position = screen_origin.floor() + half
	_scroll_offset = screen_origin - screen_origin.floor()
	_scroll_material.set_shader_parameter("camera_offset", _scroll_offset)
	camera.force_update_scroll()

func _clear_ball_from_pet() -> void:
	if absf(ball_world.x - pet_world.x) >= 120: return
	var direction := 1.0 if ball_world.x >= pet_world.x else -1.0
	var x := pet_world.x + direction * 140
	if x < RoomLayout.WALK_AREA.position.x or x > RoomLayout.WALK_AREA.end.x:
		x = pet_world.x - direction * 140
	ball_target = RoomLayout.clamp_walk(Vector2(x, ball_world.y))

func show_overview() -> void:
	overview = true
	camera_manual = false
	focus_left = 0
	update_placement()
	return_button.hide()

func focus_pet(close_up: bool = false) -> void:
	bobik.yield_focus()
	overview = false
	camera_manual = false
	if close_up:
		focus_left = 3.5
		_clear_ball_from_pet()
	update_placement()
	return_button.hide()

func set_interaction_focus(value: bool) -> void:
	if value and not interaction_focus:
		focus_pet(false)
		_clear_ball_from_pet()
	interaction_focus = value

func look_at_world(point: Vector2) -> void:
	if overview:
		overview = false
		update_placement()
	camera_manual = true
	_set_camera_center(Vector2(point.x, _world_bottom() - _visible_world_size().y * 0.5))
	return_button.visible = not (in_yard and hide_phase in ["hiding", "guess"])
	_update_room_hint()

func _update_camera(delta: float) -> void:
	if not _camera_initialized or _pointer_id != -1: return
	var wanted_zoom := _wanted_zoom()
	if zoom_level != wanted_zoom: _apply_pixel_scale(wanted_zoom)
	if not camera_manual:
		var y := _world_bottom() - _visible_world_size().y * 0.5
		var follow_x := pet_world.x
		# Frame the two animals only during their little pass. Manual camera,
		# close-ups, walks and care keep the normal camera immediately.
		if zoom_level == 1 and not moving and bobik.sharing():
			var half := _visible_world_size().x*0.5
			follow_x += clampf(bobik.DEN.x+46-half-pet_world.x,0,maxf(0,half-104))
		var desired := _clamp_camera(Vector2(follow_x, y))
		_set_camera_center(_follow_position.lerp(desired, 1.0 - exp(-6.0 * delta)))
	else:
		_set_camera_center(_follow_position)
	return_button.visible = camera_manual and not overview and not (in_yard and hide_phase in ["hiding", "guess"])
	_update_room_hint()

func move_to(point: Vector2) -> void:
	cancel_activity()
	target_world = RoomLayout.clamp_walk(point)
	moving = true

func approach_station(action: String, token: int) -> void:
	cancel_activity()
	station_action = action
	station_token = token
	if action == "play":
		ball_target = RoomLayout.clamp_walk(Vector2(clampf(pet_world.x + (230 if pet_world.x < RoomLayout.SIZE.x * 0.58 else -230), 280, 1180), 317))
		animator.request_clip("play_bow")
	target_world = station_point(action)
	moving = true
	animator.request_clip("walk")

func throw_ball(target: Vector2, token: int) -> void:
	cancel_activity()
	station_action = "play"
	station_token = token
	ball_target = RoomLayout.clamp_walk(target)
	_ball_flight_from = ball_world
	ball_motion.start(ball_world, ball_target)
	_ball_flight_total = ball_motion.duration
	_ball_flight_left = _ball_flight_total
	target_world = station_point("play")
	moving = true
	animator.request_clip("run" if in_yard else "walk")
	sound_requested.emit("ball_roll")

func present_invitation(kind: String) -> void:
	if camera_manual and _pointer_id == -1: focus_pet()
	if kind in ["tug", "cups"]:
		effect_label.text = "↔" if kind == "tug" else "?"
		effect_left = 2.5

func place_at_station(action: String) -> void:
	anchored_station = action
	pet_world = station_point(action)
	target_world = pet_world
	animator.facing_left = RoomLayout.station(action).get("facing_left", false)
	_sync_layers()
	if not camera_manual:
		_set_camera_center(Vector2(pet_world.x, _world_bottom() - _visible_world_size().y * 0.5))
	update_placement()

func start_course_jump(target: Vector2) -> void:
	cancel_activity()
	jump_motion.start(pet_world, target)
	jump_clip = ""

func cancel_activity() -> void:
	if ball_catch_left > 0 or ball_hold_left > 0 or carrying_ball:
		ball_world = RoomLayout.clamp_walk(Vector2(ball_world.x, pet_world.y))
	carrying_ball = false
	rope_art.hide()
	ball_catch_left = 0
	ball_hold_left = 0
	ball_motion.cancel()
	animator.rotation = 0
	jump_motion.cancel()
	jump_lift = 0
	animator.position.y = 0
	moving = false
	_step_distance = 0.0
	_ball_was_rolling = false
	station_token = 0
	station_action = ""
	anchored_station = ""
	walk_performance = 0
	walk_ready = false
	ball_target = ball_world
	if not _dispatching_stroke:
		bobik.story.clear_input()
		_pointer_id = -1
		_end_stroke()
	_drag_ball = false
	throw_guide.hide()
	throw_power.hide()
	_ball_flight_left = 0
	_ball_lift = 0

func play_performance(clip: String, trial_id: int) -> void:
	if clip == "walk" and not moving: move_to(RoomLayout.come_target(pet_world))
	walk_performance = trial_id if clip == "walk" else 0
	walk_ready = false
	animator.request_clip(clip, trial_id)

func _on_animation_completed(trial_id: int) -> void:
	if trial_id == walk_performance: walk_ready = true
	else: performance_finished.emit(trial_id)

func _on_clip_started(clip: String) -> void:
	# Wait for pose transitions and use one trigger for every barking action.
	if clip == "bark_stand": sound_requested.emit("bark")

func play_clip(clip: String) -> void:
	if clip not in ["walk", "run"]:
		moving = false
		walk_performance = 0
	animator.request_clip(clip)
	if clip in ["tail_wag_sit", "tail_wag_stand", "petted_stand", "chin_lift", "nuzzle"]:
		effect_label.text = "♥"
		effect_left = 1.7
	elif clip == "head_tilt_stand":
		effect_label.text = "?"
		effect_left = 1.4

func _process(delta: float) -> void:
	if jump_motion.active():
		var landed := jump_motion.advance(delta)
		var sample := jump_motion.sample()
		pet_world = sample.point
		jump_lift = sample.lift
		if jump_clip != sample.clip:
			jump_clip = sample.clip
			animator.remaining = 0
			animator.request_clip(jump_clip)
		if landed:
			jump_motion.cancel()
			jump_lift = 0
			destination_reached.emit()
	if hide_tail.visible:
		hide_tail.roll_phase += delta
		hide_tail.queue_redraw()
	if moving and animator.current in ["walk", "run"]:
		var difference := target_world - pet_world
		if absf(difference.x) > 0.1: animator.facing_left = difference.x < 0
		var speed := portal_speed if portal_speed > 0 else WALK_SPEED * mood_walk_speed * (2.5 if animator.current == "run" else 1.0)
		var previous := pet_world
		pet_world = pet_world.move_toward(target_world, speed * delta)
		_step_distance += previous.distance_to(pet_world)
		if _step_distance >= WALK_SPEED * 0.25:
			_step_distance = fmod(_step_distance, WALK_SPEED * 0.25)
			sound_requested.emit("step")
		if pet_world.is_equal_approx(target_world) and _ball_flight_left <= 0:
			moving = false
			if station_token > 0:
				var token := station_token
				station_token = 0
				if station_action not in ["play", "bored"]:
					anchored_station = station_action
					animator.facing_left = RoomLayout.station(station_action).get("facing_left", false)
				elif station_action == "bored":
					ball_target.x = clampf(ball_world.x + (35 if not animator.facing_left else -35), 200, 1230)
				station_reached.emit(token)
			else:
				if walk_performance > 0 and walk_ready:
					var completed := walk_performance
					walk_performance = 0
					performance_finished.emit(completed)
				destination_reached.emit()
	# Match the walk cycle to the small mood-dependent change in movement speed.
	animator.sprite.speed_scale = mood_walk_speed if animator.current == "walk" else 1.0
	if ball_motion.running:
		var before := ball_world.x
		var sample := ball_motion.advance(delta)
		_ball_flight_left = maxf(0, ball_motion.duration - ball_motion.elapsed)
		ball_world = sample.point
		_ball_lift = sample.lift
		ball_art.roll_phase += (ball_world.x - before) / 12
		ball_art.queue_redraw()
	elif not ball_world.is_equal_approx(ball_target):
		if not _ball_was_rolling: sound_requested.emit("ball_roll")
		_ball_was_rolling = true
		var before := ball_world.x
		var speed:=290.0
		if bobik.rolling_to_gloria(): speed=65.0 if bobik.cautious else 92.0
		ball_world = ball_world.move_toward(ball_target, delta * speed)
		ball_art.roll_phase += (ball_world.x - before) / 12
		ball_art.queue_redraw()
	else:
		_ball_was_rolling = false
	var hold_delta := delta
	if ball_catch_left > 0:
		hold_delta = maxf(0, delta - ball_catch_left)
		ball_catch_left = maxf(0, ball_catch_left - delta)
		if ball_catch_left == 0:
			ball_hold_left = BALL_HOLD_SECONDS
			animator.remaining = 0
			animator.request_clip("tail_wag_stand")
			animator.rotation = 0
	if ball_hold_left > 0:
		ball_hold_left = maxf(0, ball_hold_left - hold_delta)
		if ball_hold_left == 0 and not carrying_ball:
			_drop_ball(25)
			animator.remaining = 0
			animator.request_clip("idle")
	effect_left = maxf(0, effect_left - delta)
	focus_left = maxf(0, focus_left - delta)
	for id in prop_bounces:
		prop_bounces[id] = maxf(0, float(prop_bounces[id]) - delta)
	_update_camera(delta)
	_sync_layers()

func present_toys(holding_ball: bool, holding_rope: bool) -> void:
	if carrying_ball and not holding_ball: _drop_ball(55)
	carrying_ball = holding_ball
	rope_art.visible = holding_rope

func _drop_ball(roll: float) -> void:
	var ground := RoomLayout.clamp_walk(Vector2(ball_world.x, pet_world.y))
	ball_target = RoomLayout.clamp_walk(ground + Vector2(-roll if animator.facing_left else roll, 0))
	ball_motion.drop(ground, ball_target, maxf(1, pet_world.y - ball_world.y))
	ball_world = ground
	_ball_flight_total = ball_motion.duration
	_ball_flight_left = ball_motion.duration
	_ball_lift = ball_motion.drop_height

func _sync_layers() -> void:
	bobik.present(self)
	for id in yard_nodes:
		yard_nodes[id].visible = in_yard and not timed_run and (id not in ["shade", "puddle", "sprinkler"] or not yard_course.playing)
	ball_art.visible = not timed_run
	var garden_art: RoomArtwork = yard_nodes.garden.art
	if garden_art.garden_key != backdrop.garden_key:
		garden_art.garden_key = backdrop.garden_key
		garden_art.garden_state = backdrop.garden_state
		garden_art.queue_redraw()
	yard_potty.visible = in_yard and not yard_course.playing
	yard_rest.visible = in_yard and not yard_course.playing
	yard_course.visible = in_yard
	var catch_t := 1.0 - ball_catch_left / 0.9
	var catch_lift := sin(clampf(catch_t / 0.7, 0, 1) * PI) * (24 if ball_catch_precise else 8) if ball_catch_left > 0 else 0.0
	animator.position.y = -roundf((jump_lift + catch_lift + bobik.story.lift) / 3) * 3
	if ball_catch_left > 0: animator.rotation = sin(catch_t * PI) * (-0.06 if animator.facing_left else 0.06)
	yard_weather.visible = in_yard
	yard_water.wet = yard_weather.kind != "sun" or yard_water.kind == "puddle"
	yard_nodes.puddle.set_puddle_wet(yard_water.wet)
	yard_water.visible = in_yard and not yard_course.playing
	yard_water.pet_world = pet_world
	water_drops.big = yard_water.big
	water_drops.kind = yard_water.kind
	water_drops.phase = yard_water.phase
	water_drops.pet_world = pet_world
	water_drops.visible = in_yard and yard_water.phase in ["splash", "shake"]
	puppy.position = (pet_world / RoomLayout.PIXEL_SIZE).round() * RoomLayout.PIXEL_SIZE
	if carrying_ball or ball_catch_left > 0 or ball_hold_left > 0:
		ball_world = puppy.position + animator.transform * animator.ball_grip_point()
		ball_target = ball_world
		_ball_lift = 0
	_set_ball_held(carrying_ball or ball_catch_left > 0 or ball_hold_left > 0)
	ball_art.position = ((ball_world - Vector2(0, _ball_lift)) / RoomLayout.PIXEL_SIZE).round() * RoomLayout.PIXEL_SIZE
	for id in prop_bounces:
		var node: Node2D = ball_art if id == "ball" else station_nodes[id]
		var origin: Vector2 = ball_world if id == "ball" else RoomLayout.STATIONS[id].position
		var lift := sin((1 - float(prop_bounces[id]) / 0.36) * PI) * 10
		if id == "ball": lift += _ball_lift
		node.position = ((origin - Vector2(0, lift)) / RoomLayout.PIXEL_SIZE).round() * RoomLayout.PIXEL_SIZE
	# A badge is also a tap target. Keep it off the puppy during close-ups,
	# walks and wake-up transitions so a stroke cannot activate a prop.
	var dog_bounds := pet_screen_bounds().grow(4)
	for id in prop_markers:
		var marker: Control = prop_markers[id]
		if (id == "ball" and carrying_ball) or (id == "bed" and animator.pose == "sleep"):
			marker.hide()
			continue
		var bounds := ball_touch_rect() if id == "ball" else _screen_rect(station_bounds(id))
		marker.position = Vector2(bounds.get_center().x - 12, bounds.position.y - 28)
		var limit := content_bottom if content_bottom > 0 else size.y
		var badge := Rect2(marker.position, Vector2(24, 24))
		marker.visible = not timed_run and not training_area.has_area() and (not in_yard or id == "ball") and not overview and (
			badge.position.x >= 4 and badge.end.x <= size.x - 4
			and badge.position.y >= hud_bottom + 44 and badge.end.y < limit
			and not badge.intersects(dog_bounds))
	puppy.visible = not (in_yard and hide_phase in ["hiding", "guess"])
	if not puppy.visible: return_button.hide()
	hide_tail.visible = in_yard and hide_phase == "guess" and hide_spot >= 0
	if hide_tail.visible: hide_tail.position = Vector2(350 + hide_spot * 400 + 70, 250)
	catch_ring.visible = in_yard and catch_active
	# Places are touched directly in the scene. Labelled buttons appear only on the
	# whole-yard map; in the normal view an untried place gets a quiet twinkle.
	var yard_free := in_yard and not yard_course.playing and yard_water.kind.is_empty() and not catch_active and hide_phase.is_empty()
	for id in yard_nodes:
		yard_nodes[id].highlight.visible = yard_free and not overview and not yard_seen.has(id)
	var lower_limit := (content_bottom - 52 if fence_visitor.visible else content_bottom) if content_bottom > 0 else size.y
	for id in yard_markers:
		var marker: Button = yard_markers[id]
		if id == "outing":
			marker.text = "Sprzątnij" if yard_potty.mess else "Toaleta"
		marker.accessibility_name = "Sprzątnij kupę" if id == "outing" and yard_potty.mess else RoomLayout.YARD_STATIONS[id].label
		marker.visible = overview and in_yard and not yard_course.playing and yard_water.kind.is_empty() and not catch_active and marker.position.x >= 2 and marker.get_rect().end.x <= size.x - 2 and marker.position.y >= hud_bottom + 54 and marker.get_rect().end.y < lower_limit
		var sparkle: Control = yard_sparkles[id]
		var place := _screen_rect(RoomLayout.YARD_STATIONS[id].bounds)
		sparkle.position = Vector2(place.get_center().x - sparkle.size.x / 2, place.position.y - sparkle.size.y - 2)
		sparkle.visible = yard_free and not overview and not yard_seen.has(id) and sparkle.position.x >= 2 and sparkle.position.x + sparkle.size.x <= size.x - 2 and sparkle.position.y >= hud_bottom + 8 and sparkle.position.y + sparkle.size.y < lower_limit
	effect_label.visible = effect_left > 0
	effect_label.position = Vector2(55, -150) * presentation_scale - Vector2(0, (1.7 - effect_left) * 12)
	effect_label.modulate.a = minf(1, effect_left)
	sleep_label.visible = animator.current == "sleep"
	sleep_label.position = Vector2(55, -100) * presentation_scale

# The bath uses the same evening and night phases. Only a phase or scene
# change repaints the two static panoramas. Clock hands stay independent.
func set_night(value: bool) -> void:
	if backdrop.night == value: return
	backdrop.night = value
	yard_weather.night = value
	yard_weather.queue_redraw()
	backdrop.queue_redraw()
	_apply_lighting()

func _apply_lighting() -> void:
	var night := backdrop.night
	wall.color = (Color("192146") if in_yard else Color("26203e")) if night else (Color("a7d8f6") if in_yard else Color("f6dcba"))
	wall_clock.modulate = Color("a289a9") if night else Color.WHITE
	decorations.modulate = Color("bfabc6") if night else Color.WHITE
	for id in station_nodes:
		var node: RoomArtwork = station_nodes[id]
		node.night = night
		node.modulate = {"bed": Color("8784ae"), "food": Color("e4bfb8"),
			"toys": Color("e2bcac")}.get(id, Color.WHITE) if night else Color.WHITE
		if id == "door" and node.portal_open: node.queue_redraw()
	for id in yard_nodes:
		var station: YardStationView = yard_nodes[id]
		station.sprite.modulate = Color("9294c3") if night else Color.WHITE
		if station.art != null: station.art.modulate = Color("bebedc") if night else Color.WHITE
	animator.modulate = (Color("d4d7f0") if in_yard else Color("efdae3")) if night else Color.WHITE
	ball_art.modulate = Color("c2d6f5") if night else Color.WHITE

func set_yard(enabled: bool) -> void:
	cancel_activity()
	in_yard = enabled
	if not enabled: fence_visitor.present("")
	backdrop.kind = "yard" if enabled else "room"
	_apply_lighting()
	backdrop.queue_redraw()
	wall_clock.visible = not enabled
	decorations.visible = not enabled
	for node in station_nodes.values(): node.visible = not enabled
	pet_world = RoomLayout.START
	target_world = pet_world
	ball_world = RoomLayout.STATIONS.ball.position
	ball_target = ball_world
	camera_manual = false
	animator.request_clip("idle")
	_sync_layers()
	_set_camera_center(Vector2(pet_world.x, _world_bottom() - _visible_world_size().y * 0.5))
	update_placement()

func present_hide(phase: String, spot: int) -> void:
	var previous := hide_phase
	hide_phase = phase
	hide_spot = spot
	if previous != phase:
		if phase == "choose": show_overview()
		elif phase == "hiding": look_at_world(Vector2(750, 310))
		elif phase == "walk" and previous == "choose": focus_pet(false)
	_sync_layers()

func reveal_hide(spot: int) -> void:
	cancel_activity()
	pet_world = Vector2(350 + spot * 400, 302)
	target_world = pet_world
	hide_phase = ""
	hide_spot = -1
	look_at_world(pet_world)
	_sync_layers()

func animate_ball_catch(precise: bool) -> void:
	ball_motion.cancel()
	_ball_flight_left = 0
	_ball_lift = 0
	ball_hold_left = 0
	ball_catch_left = 0.9
	ball_catch_precise = precise
	moving = false
	animator.remaining = 0
	animator.request_clip("treat_take_stand")
	_sync_layers()

func water_touch_rect() -> Rect2:
	var center := world_to_screen(HomeDrink.BOWL)
	return Rect2(center - Vector2(22, 22), Vector2(44, 44))

func visitor_touch_rect() -> Rect2:
	var rect := _screen_rect(Rect2(YardVisitors.FENCE - Vector2(35, 95), Vector2(80, 95)))
	var target := rect.size.max(Vector2(44, 44))
	return Rect2(rect.get_center() - target / 2, target)

func _set_ball_held(held: bool) -> void:
	# The muzzle occludes the top of the ball: it is gripped, not floating in front.
	ball_art.z_index = -1 if held else 0
	if ball_art.ball_held != held:
		ball_art.ball_held = held
		ball_art.queue_redraw()

func _sync_held_ball() -> void:
	_sync_care_blanket()
	if rope_art.visible:
		rope_art.position = puppy.position + animator.transform * animator.ball_grip_point()
		rope_art.scale.x = -1 if animator.facing_left else 1
	var held := carrying_ball or ball_catch_left > 0 or ball_hold_left > 0
	_set_ball_held(held)
	if not held: return
	ball_world = puppy.position + animator.transform * animator.ball_grip_point()
	ball_target = ball_world
	_ball_lift = 0
	ball_art.position = (ball_world / RoomLayout.PIXEL_SIZE).round() * RoomLayout.PIXEL_SIZE

func _sync_care_blanket() -> void:
	var sprite := animator.sprite
	blanket.visible = care_blanket and sprite.sprite_frames != null and animator.current == "idle_lie"
	if not blanket.visible: return
	var frame := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if frame == null:
		blanket.hide()
		return
	if frame == blanket_texture and sprite.flip_h == blanket_flipped: return
	blanket_texture = frame
	blanket_flipped = sprite.flip_h
	if not _pet_frame_bounds.has(frame):
		_pet_frame_bounds[frame] = Rect2(frame.get_image().get_used_rect())
	var bounds: Rect2 = _pet_frame_bounds[frame]
	var points := PackedVector2Array()
	for corner: Vector2 in [Vector2(0.13, 0.56), Vector2(0.28, 0.39), Vector2(0.54, 0.42), Vector2(0.65, 0.74), Vector2(0.58, 0.89), Vector2(0.20, 0.86)]:
		var point := (bounds.position + bounds.size * corner).round()
		if sprite.flip_h: point.x = frame.get_width() - point.x
		points.append(point)
	blanket.polygon = points
	blanket_hem.width = maxf(1, roundf(bounds.size.y * 0.045))
	var hem := PackedVector2Array()
	for corner: Vector2 in [Vector2(0.19, 0.73), Vector2(0.32, 0.75), Vector2(0.54, 0.77), Vector2(0.61, 0.71)]:
		var point := (bounds.position + bounds.size * corner).round()
		if sprite.flip_h: point.x = frame.get_width() - point.x
		hem.append(point)
	blanket_hem.points = hem
