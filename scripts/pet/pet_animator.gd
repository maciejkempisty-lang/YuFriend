class_name PetAnimator
extends Node2D

signal request_completed(request_id: int)
signal clip_started(clip: String)
signal sitting_contact(request_id: int)
const SIT_CONTACT_FRAME := 3 # First authored sit_down frame with the rump on the floor.
var _sit_contact_sent := false

# start pose, end pose, seconds, loop. These IDs match the sprite brief.
const CLIPS := {
	"dig": ["stand", "stand", 0.75, true],
	"spin": ["stand", "stand", 0.8, false], "roll": ["stand", "stand", 0.8, false],
	"shake": ["stand", "stand", 0.9, false],
	"run": ["stand", "stand", 0.45, true], "sniff": ["stand", "stand", 0.8, true],
	"idle": ["stand", "stand", 2.0, true], "walk": ["stand", "stand", 0.8, true],
	"sit_down": ["stand", "sit", 0.6, false], "sit_idle": ["sit", "sit", 1.6, true],
	"stand_up": ["sit", "stand", 0.6, false], "tail_wag_stand": ["stand", "stand", 0.8, true],
	"tail_wag_sit": ["sit", "sit", 0.8, true], "give_paw": ["sit", "sit", 1.5, false],
	"bark_stand": ["stand", "stand", 0.5, false], "head_tilt_stand": ["stand", "stand", 1.0, false],
	"petted_stand": ["stand", "stand", 1.0, false], "lie_down": ["stand", "lie", 0.8, false],
	"idle_lie": ["lie", "lie", 2.0, true], "fall_asleep": ["lie", "sleep", 1.0, false],
	"sleep": ["sleep", "sleep", 3.0, true], "wake_up": ["sleep", "lie", 0.8, false],
	"get_up": ["lie", "stand", 0.8, false], "eat_enter": ["stand", "eat", 0.6, false],
	"eat_loop": ["eat", "eat", 0.8, true], "eat_exit": ["eat", "stand", 0.6, false],
	"treat_take_stand": ["stand", "stand", 1.0, false], "play_bow": ["stand", "stand", 1.0, false]
}
# Reuse the authored muzzle lift and forward reach without triggering a bark or a treat.
const AFFECTION_POSES := {"chin_lift": "bark_stand", "nuzzle": "treat_take_stand", "stretch": "play_bow"}
const BASE := {"stand": "idle", "sit": "sit_idle", "lie": "idle_lie", "sleep": "sleep", "eat": "eat_loop"}
const TRANSITIONS := {"stand": {"sit": "sit_down", "lie": "lie_down", "eat": "eat_enter"},
	"sit": {"stand": "stand_up"}, "lie": {"stand": "get_up", "sleep": "fall_asleep"},
	"sleep": {"lie": "wake_up"}, "eat": {"stand": "eat_exit"}}
var _touch_masks: Dictionary = {}
var sprite := AnimatedSprite2D.new()
var skin: PetSkin
var framing_bounds := Rect2()
var pose: String = "stand"
var current: String = "idle"
var pending: String = ""
var remaining: float = 0.0
var clock: float = 0.0
var facing_left: bool = false
var real_clip: bool = false
var dream_runner := false
var resting_cue := ""
var pose_seconds := 0.0
var _paw_motion := Vector2.ZERO
var pending_id: int = 0
var current_id: int = 0

func _ready() -> void:
	add_child(sprite)
	sprite.centered = false
	sprite.frame_changed.connect(_apply_transform)
	sprite.frame_changed.connect(_check_sitting_contact)

func set_skin(value: PetSkin) -> void:
	skin = value.duplicate()
	if skin.frames == null and not skin.animation_pack_path.is_empty() and ResourceLoader.exists(skin.animation_pack_path):
		var pack: Resource = load(skin.animation_pack_path)
		if pack is PetAnimationSet:
			skin.frames = pack.frames
			skin.frame_anchor = pack.anchor
			skin.frame_height = pack.frame_size.y
			skin.display_height = pack.display_height
			skin.clip_layouts = pack.clip_layouts
	# Partial packs can fall back to their own poses, without loading old references.
	if skin.frames != null:
		if skin.standing == null and skin.frames.has_animation("idle") and skin.frames.get_frame_count("idle") > 0:
			skin.standing = skin.frames.get_frame_texture("idle", 0)
		if skin.sitting == null and skin.frames.has_animation("sit_idle") and skin.frames.get_frame_count("sit_idle") > 0:
			skin.sitting = skin.frames.get_frame_texture("sit_idle", 0)
	framing_bounds = _measure_frames()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if skin.pixel_art else CanvasItem.TEXTURE_FILTER_LINEAR
	if skin.alpha_cutoff > 0:
		var material := ShaderMaterial.new()
		material.shader = preload("res://scripts/pet/sprite_alpha.gdshader")
		material.set_shader_parameter("cutoff", skin.alpha_cutoff)
		sprite.material = material
	else:
		sprite.material = null
	_start(current, current_id)

func request_clip(name: String, request_id: int = 0) -> void:
	if not CLIPS.has(name) and not AFFECTION_POSES.has(name): name = "idle"
	pending = name
	pending_id = request_id
	if remaining <= 0:
		_route()

func _route() -> void:
	if pending.is_empty(): return
	var wanted: String = CLIPS[AFFECTION_POSES.get(pending, pending)][0]
	if wanted != pose:
		# The pose graph is tiny; route through standing or lying as needed.
		var next_pose := wanted
		if not TRANSITIONS[pose].has(wanted):
			next_pose = "lie" if pose == "sleep" or (pose == "stand" and wanted == "sleep") else "stand"
		_start(TRANSITIONS[pose][next_pose])
	else:
		var next := pending
		var next_id := pending_id
		pending = ""
		pending_id = 0
		_start(next, next_id)

func _start(name: String, request_id: int = 0) -> void:
	if skin == null: return
	current = name
	pose_seconds = 0.0
	current_id = request_id
	_sit_contact_sent = false
	var source: String = AFFECTION_POSES.get(name, name)
	var spec: Array = CLIPS[source]
	remaining = 0.0 if spec[3] else float(spec[2])
	real_clip = skin.frames != null and skin.frames.has_animation(source) and skin.frames.get_frame_count(source) > 0
	if real_clip:
		sprite.sprite_frames = skin.frames
		sprite.play(source)
		sprite.set_frame_and_progress(0, 0)
		# Authored frame timing controls one-shot transitions when supplied.
		if not bool(spec[3]):
			var duration := 0.0
			for index in skin.frames.get_frame_count(source):
				duration += skin.frames.get_frame_duration(source, index) / maxf(0.01, skin.frames.get_animation_speed(source))
			remaining = duration
	else:
		var frames := SpriteFrames.new()
		var texture: Texture2D = skin.sitting if str(spec[1]) in ["sit", "lie", "sleep"] else skin.standing
		frames.add_frame("default", texture)
		sprite.sprite_frames = frames
		sprite.play("default")
	_apply_transform()
	clip_started.emit(current)
	if remaining <= 0 and current_id > 0:
		var finished := current_id
		current_id = 0
		request_completed.emit(finished)

func _check_sitting_contact() -> void:
	if current == "sit_down" and current_id > 0 and sprite.animation == "sit_down" and sprite.frame >= SIT_CONTACT_FRAME and not _sit_contact_sent:
		_sit_contact_sent = true
		sitting_contact.emit(current_id)

func _process(delta: float) -> void:
	clock += delta
	pose_seconds += delta
	if remaining > 0:
		remaining -= delta
		if remaining <= 0:
			var finished := current_id
			pose = CLIPS[AFFECTION_POSES.get(current, current)][1]
			if pending.is_empty(): _start(BASE[pose])
			else: _route()
			if finished > 0: request_completed.emit(finished)
	_apply_transform()

func _frame_rect(texture: Texture2D, clip: StringName = &"", frame: int = 0) -> Rect2:
	var tex_size := texture.get_size()
	var ratio := skin.display_height / tex_size.y
	var anchor := tex_size * Vector2(0.5, 0.85)
	if clip != &"":
		var layout: Dictionary = skin.clip_layouts.get(clip, {})
		ratio = skin.display_height / skin.frame_height * float(layout.get("scale", 1.0))
		var anchors: Array = layout.get("anchors", [])
		anchor = anchors[frame] if frame < anchors.size() else skin.frame_anchor
	return Rect2(-anchor * ratio, tex_size * ratio)

func _measure_frames() -> Rect2:
	# All poses share one camera frame, including transitions and rewards.
	var bounds := Rect2()
	for texture: Texture2D in [skin.standing, skin.sitting]:
		if texture != null: bounds = bounds.merge(_frame_rect(texture))
	if skin.frames != null:
		for clip in skin.frames.get_animation_names():
			for index in skin.frames.get_frame_count(clip):
				var texture := skin.frames.get_frame_texture(clip, index)
				if texture != null: bounds = bounds.merge(_frame_rect(texture, clip, index))
	return bounds

func _apply_transform() -> void:
	if skin == null or sprite.sprite_frames == null: return
	if not sprite.sprite_frames.has_animation(sprite.animation): return
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null: return
	var rect := _frame_rect(texture, sprite.animation if real_clip else &"", sprite.frame)
	var ratio := rect.size.y / texture.get_height()
	var breath := 1.0 if real_clip else 1.0 + sin(clock * 2.2) * 0.009
	sprite.scale = Vector2(ratio, ratio * breath)
	sprite.flip_h = facing_left
	sprite.position = Vector2(-rect.end.x if facing_left else rect.position.x, rect.position.y * breath)
	if not real_clip and current == "walk": sprite.position.y -= absf(sin(clock * 10.0)) * 3.0
	if not real_clip and current.begins_with("tail_wag"):
		sprite.rotation = sin(clock * 9.0) * 0.015
	else:
		sprite.rotation = 0
	_body_language()
	sprite.modulate = Color(0.8, 0.85, 0.9) if current == "sleep" and not real_clip else Color.WHITE

# The sleeping clip stays in control. Two alternating steps move only
# the visible paws of the original 512 px frame, with no gameplay events.
static func dream_steps(seconds: float) -> Vector2:
	var t := fposmod(seconds, 32.0) - 8.0
	var motion := Vector2.ZERO
	for start in [0.0, 0.5]:
		motion.x += sin(PI * clampf((t - start) / 0.32, 0, 1))
		motion.y += sin(PI * clampf((t - start - 0.19) / 0.31, 0, 1))
	return motion.snapped(Vector2(0.125, 0.125))

func _body_language() -> void:
	var motion := Vector2.ZERO
	if real_clip and current == "sleep" and dream_runner and skin.animation_pack_path == "res://data/animations/puppy_pixel.res":
		motion = dream_steps(pose_seconds)
	if motion != _paw_motion and sprite.material is ShaderMaterial:
		_paw_motion = motion
		sprite.material.set_shader_parameter("paw_motion", motion)
	if resting_cue == "sad" and current == "sit_idle":
		# A slow sigh, followed by a small dip towards the paws.
		var t := fposmod(pose_seconds, 5.2)
		var dip := smoothstep(0.7, 1.65, t) - smoothstep(2.8, 4.1, t)
		sprite.rotation = (-1 if facing_left else 1) * (0.025 + 0.058 * dip)
		sprite.position = sprite.position.rotated(sprite.rotation)
	elif resting_cue == "weak" and current == "sit_idle":
		# Fold down at the hips while keeping both feet planted.
		var slump := 0.09 + 0.025 * sin(pose_seconds * 2.4)
		sprite.scale.y *= 1.0 - slump
		sprite.position.y *= 1.0 - slump
		sprite.rotation = (-1 if facing_left else 1) * 0.062
	elif resting_cue == "sick" and current == "idle_lie":
		var t := fposmod(pose_seconds, 6.0)
		if t < 0.85: sprite.position.x += sin(t * TAU * 6) * sin(t / 0.85 * PI) * 1.8

# Prop attachment follows the actual current frame, including mirrored poses.
var _prop_bounds: Dictionary = {}
func mouth_point() -> Vector2:
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation): return Vector2.ZERO
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null: return Vector2.ZERO
	if not _prop_bounds.has(texture): _prop_bounds[texture] = Rect2(texture.get_image().get_used_rect())
	var bounds: Rect2 = _prop_bounds[texture]
	var point := bounds.position + bounds.size * Vector2(0.88, 0.48)
	if facing_left: point.x = texture.get_width() - point.x
	return sprite.position + point * sprite.scale

# Pixel coordinates in the authored frames, just below the nose. The ball is
# drawn behind the muzzle, so the lips cover its upper/inner edge.
const BALL_GRIPS := {
	"idle": [Vector2(420, 244), Vector2(420, 238), Vector2(420, 238), Vector2(420, 243), Vector2(420, 244), Vector2(420, 244)],
	"walk": [Vector2(395, 202), Vector2(395, 210), Vector2(395, 200), Vector2(395, 195), Vector2(395, 207), Vector2(395, 207), Vector2(395, 218), Vector2(395, 216)],
	"run": [Vector2(342, 277), Vector2(342, 277), Vector2(342, 277), Vector2(342, 277)],
	"tail_wag_stand": [Vector2(429, 239), Vector2(429, 239), Vector2(429, 239), Vector2(429, 239), Vector2(429, 239), Vector2(429, 239)],
	"treat_take_stand": [Vector2(321, 243), Vector2(323, 258), Vector2(334, 286), Vector2(333, 285), Vector2(323, 267), Vector2(324, 250), Vector2(324, 237), Vector2(324, 237)]
}
func ball_grip_point() -> Vector2:
	if not real_clip or not BALL_GRIPS.has(sprite.animation): return mouth_point()
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var points: Array = BALL_GRIPS[sprite.animation]
	var point: Vector2 = points[mini(sprite.frame, points.size() - 1)]
	if facing_left: point.x = texture.get_width() - point.x
	return sprite.transform * point

func hits_sprite(canvas_point: Vector2) -> bool:
	return _fur_pixel(canvas_point) != Vector2.INF

# Normalized texture coordinates always face right, even when the sprite is mirrored.
func _fur_pixel(canvas_point: Vector2) -> Vector2:
	if sprite.sprite_frames == null: return Vector2.INF
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null: return Vector2.INF
	var pixel := Vector2i(sprite.to_local(canvas_point).floor())
	if pixel.x < 0 or pixel.y < 0 or pixel.x >= texture.get_width() or pixel.y >= texture.get_height(): return Vector2.INF
	if sprite.flip_h: pixel.x = texture.get_width() - 1 - pixel.x
	if not _touch_masks.has(texture):
		var mask := BitMap.new()
		mask.create_from_image_alpha(texture.get_image(), 0.5)
		_touch_masks[texture] = mask
	if not _touch_masks[texture].get_bitv(pixel): return Vector2.INF
	return (Vector2(pixel) + Vector2(0.5, 0.5)) / texture.get_size()

func _fur_spot(point: Vector2) -> int:
	# The muzzle sits lower in lying poses. Paws below it still count as body.
	var chin_y := 0.37
	match sprite.animation:
		"idle_lie": chin_y = 0.49
		"lie_down": chin_y = 0.44 + 0.02 * sprite.frame
		"get_up": chin_y = 0.61 - 0.03 * sprite.frame
		"sniff", "play_bow": chin_y = 0.55
		"treat_take_stand": chin_y = 0.41
	if point.x >= 0.64 and point.y >= chin_y and point.y <= chin_y + 0.17:
		return CuddleSystem.CHIN
	if point.x >= 0.41 and point.x < 0.64 and point.y <= chin_y + 0.11:
		return CuddleSystem.EAR
	return CuddleSystem.BODY

# Measure only the portion of a drag that crosses visible fur, including fast swipes.
func sample_stroke(start: Vector2, finish: Vector2) -> Dictionary:
	var steps := clampi(ceili(sprite.to_local(start).distance_to(sprite.to_local(finish)) / 3), 1, 128)
	var hits := 0
	var counts := [0, 0, 0]
	var spot := CuddleSystem.BODY
	for i in steps:
		var point := _fur_pixel(start.lerp(finish, (float(i) + 0.5) / steps))
		if not point.is_finite(): continue
		hits += 1
		var area := _fur_spot(point)
		counts[area] += 1
		if counts[area] > counts[spot]: spot = area
	return {"fraction": float(hits) / steps, "spot": spot}
