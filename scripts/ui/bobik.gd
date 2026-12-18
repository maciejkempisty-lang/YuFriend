extends Node2D
# A housemate, never a second pet. Only shared memories go in the save.
# No timers accrue while the scene is hidden, paused or in the background.
const STRIP := preload("res://assets/sprites/bobik/bobik.png")
const DEN := Vector2(979,305)
const RUG := Vector2(808,325)
const GARDEN := Vector2(574,339)
const WINDOW := Vector2(789,298)
const BED := Vector2(326,322)
const HOP := 0.39
const NOSE := 39.0
const SCALE := 1.23
var sprite := Sprite2D.new()
var detail := Sprite2D.new()
var pet_key := ""
var outside := false
var state := ""
var clock := 0.0
var age := 0.0
var hop := 0.0
var origin := Vector2.ZERO
var goal := Vector2.ZERO
var landing := Vector2.ZERO
var pause := 0.0
var song := 0.0
var stay_pending := false
var waiting := false
var can_interact := false
var round_trip := false
var return_spot := Vector2.ZERO

func _ready() -> void:
	sprite.texture = STRIP
	sprite.hframes = 12
	sprite.offset = Vector2(0,-18)
	sprite.scale = Vector2.ONE*SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	detail.texture = STRIP
	detail.hframes = 12
	detail.offset = sprite.offset
	detail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail.hide()
	hide()

# The room rasterizes at one pixel per 3 world units. On retina displays draw
# the whole 44 px cel after that pass, except when we need depth sorting.
func present(room: RoomView) -> void:
	detail.hide()
	sprite.show()
	if not visible or not detail.is_inside_tree() or not room.render_rect.has_area(): return
	if not sharing() and pause<=0 and song<=0 and state!="paw": return
	var feet := room.world_to_screen(position+sprite.position)
	var span := 44.0*sprite.scale*room.screen_scale()
	var bounds := Rect2(feet-span*Vector2(0.5,0.91),span)
	if not room.render_rect.encloses(bounds) or room.pet_screen_bounds().intersects(bounds): return
	if not outside and position.y<316 and position.x>1010: return
	detail.frame = sprite.frame
	detail.flip_h = sprite.flip_h
	detail.scale = span/44.0
	detail.position = feet
	detail.modulate = room.world.modulate
	sprite.hide()
	detail.show()

func _draw() -> void:
	var shadow := Color("59382b47")
	draw_rect(Rect2(-23,-4,46,6),shadow)
	draw_rect(Rect2(-17,-7,34,3),shadow)
	if not outside:
		# Woven tunnel, with a folded rim and two lighter reed bands.
		var at := DEN-position
		draw_rect(Rect2(at+Vector2(-30,-4),Vector2(78,8)),shadow)
		for i in range(7,-1,-1):
			for k in 10:
				var half_width := roundf(sqrt(100.0 - k*k))*3
				var start := at + Vector2(3*i-half_width,-5*k-5)
				var color := ("f4c580" if i in [1,5] else "b77a48") if k>2 else "976039"
				if i == 0: color = "e9ad68"
				draw_rect(Rect2(start,Vector2(half_width*2,5)),Color(color))
		for k in 8:
			var w := roundf(sqrt(64.0-k*k))*3
			draw_rect(Rect2(at+Vector2(-w,-5*k-5),Vector2(w*2,5)),Color("573331") if k>0 else Color("8c5743"))

func _reset(pet_id: String, yard: bool) -> void:
	pet_key = pet_id
	outside = yard
	position = GARDEN if yard else DEN
	goal = position
	landing = position
	clock = 0
	hop = 0
	pause = 0
	song = 0
	round_trip = false
	stay_pending = false
	_enter_state("garden" if yard else "peek")
	queue_redraw()

func _enter_state(next: String) -> void:
	state = next
	age = 0
	waiting = false

func _travel(to: Vector2, delta: float) -> void:
	goal = to
	if hop <= 0 and not position.is_equal_approx(goal):
		origin = position
		landing = position.move_toward(goal,42)
		hop = HOP
		sprite.flip_h = landing.x > origin.x
	if hop > 0:
		hop = maxf(0,hop-delta)
		var t := 1.0-hop/HOP
		position = origin.lerp(landing,smoothstep(0.10,0.93,t))
		sprite.position.y = -roundf(sin(t*PI)*11)
		sprite.frame = 7 if t<0.14 or t>0.82 else (8 if t<0.48 else 9)
		if hop == 0: position = landing
		queue_redraw()

func _pose(frame: int) -> void:
	if hop <= 0:
		sprite.frame = frame
		sprite.position.y = 0

func touch_rect(room: RoomView) -> Rect2:
	var span := (room.screen_scale()*Vector2(40,38)*SCALE).max(Vector2(44,44))
	return Rect2(room.world_to_screen(position+Vector2(0,-18*SCALE)+sprite.position)-span*0.5,span)

func tap() -> void:
	if can_interact: pause = 1.6

func yield_focus() -> void:
	if not outside and state in ["peek","approach","offer","receive","return"]:
		_enter_state("rest")

func sharing() -> bool:
	return can_interact and not outside and state in ["peek","approach","offer","receive","return"] and clock>=0.65

func music(seconds: float) -> void:
	if visible: song = seconds

func gentle_return(room: RoomView, target: Vector2) -> bool:
	if not can_interact or not waiting or outside or state!="return": return false
	var dx := target.x-room.ball_world.x
	if dx < 12 or dx > 144 or position.x < room.ball_world.x+35: return false
	room.ball_target = Vector2(position.x-NOSE,room.ball_world.y)
	round_trip = true
	_enter_state("receive")
	return true

func _quiet(room: RoomView, s: GameSession) -> bool:
	return s.writable and not s.busy() and not room.moving and not room._drag_ball and not room.carrying_ball and room.ball_hold_left<=0 and room.ball_catch_left<=0 and not room.ball_motion.running and s.invitation.is_empty() and s.activity=="idle" and not s.is_sleeping() and CareEpisode.priority(s.pet).is_empty()

func _remember(pet: PetState, spot: String) -> void:
	var data: Dictionary = pet.social.get("bobik",{})
	if not data.has("first"): data.first = "gloria" if round_trip else "bobik"
	data.spot = spot
	data.wait = round_trip or data.get("wait",false)
	pet.social.bobik = data

func _respond(room: RoomView, clip: String) -> void:
	if room.moving or room.animator.pose=="sleep" or room.animator.current in ["wake_up","get_up","stand_up","lie_down","walk","run"]: return
	if absf(room.pet_world.x-position.x)>350 or room.pet_world.x>room.ball_world.x and clip=="idle_lie": return
	room.animator.facing_left = position.x < room.pet_world.x
	room.animator.request_clip(clip)

func update(room: RoomView, s: GameSession, delta: float, watching: bool) -> void:
	visible = watching and s.active and s.pet!=null and not s.suspended and not s.portal_active and not s.in_bath and not s.visitors.active() and not s.timed_course.active() and not s.course.active() and not s.hide_game.active()
	can_interact = false
	if not visible:
		if state in ["approach","offer","receive","return"]: _enter_state("rest")
		song = 0
		return
	if pet_key != s.pet.pet_id or outside != s.in_yard: _reset(s.pet.pet_id,s.in_yard)
	var memory: Dictionary = s.pet.social.get("bobik",{})
	var calm := _quiet(room,s)
	var lonely := s.wellbeing.misses_company() or CareEpisode.kind(s.pet) == CareEpisode.SAD
	clock += delta
	age += delta
	can_interact = calm and not lonely
	var idle := 1 if fmod(clock,4.2) < 0.13 else (3 if fmod(clock,3.8) < 0.5 else 0)
	if room.camera_manual: yield_focus()
	if not calm or lonely:
		if not room._drag_ball:
			if state != "rest": _enter_state("rest")
			pause = 0
			song = 0
			_travel(GARDEN if outside else (BED if lonely or s.is_sleeping() else DEN),delta)
			_pose(11 if age>1 else 10)
		return
	if song>0 or pause>0:
		var remaining := maxf(song,pause)
		_travel(position,delta)
		_pose(2 if remaining>0.88 else 3)
		if remaining<0.43 and hop<=0:
			sprite.frame = 8 if remaining>0.24 else 9
			sprite.position.y = -roundf(16*sin(PI*remaining/0.43))
			if remaining <= delta: _respond(room,"head_tilt_stand" if song>0 else "play_bow")
		song = maxf(0,song-delta)
		pause = maxf(0,pause-delta)
		return
	if outside:
		_travel(GARDEN + Vector2(12 if fmod(clock,12)<5 else -23,0),delta)
		_pose(5 if fmod(clock,6)<2 else idle)
		return
	if stay_pending:
		stay_pending = false
		_enter_state("paw")
	if state=="paw":
		var side := 1 if room.pet_world.x < 1140 else -1
		var point := RoomLayout.clamp_walk(room.pet_world+Vector2(94*side,2))
		_travel(point,delta)
		_pose(5)
		if position.is_equal_approx(point):
			if not waiting:
				waiting = true
				age = 0
			elif age > 1.7: _enter_state("rest")
		return
	if state=="peek":
		if room.pet_world.x<565 or room.pet_world.x>room.ball_world.x-95 or room.animator.pose=="sleep":
			_enter_state("rest")
			return
		_pose(2 if age<0.85 else 4)
		if age>0.65 and not waiting:
			waiting = true
			_respond(room,"idle_lie" if memory.get("wait",false) else "head_tilt_stand")
		if age>1.45:
			_respond(room,"idle_lie")
			_enter_state("approach")
		return
	if state=="approach":
		if room.ball_world.x < 580 or room.ball_world.x > 936 or room.pet_world.distance_to(room.ball_world)<100:
			_enter_state("rest")
			return
		var nose := Vector2(room.ball_world.x+NOSE,room.ball_world.y+6)
		_travel(nose,delta)
		if position.is_equal_approx(nose):
			sprite.flip_h = false
			_enter_state("offer")
		return
	if state in ["receive","offer"]:
		_pose(4 if age < 0.42 else 6)
		if age>0.65 and room.ball_world.is_equal_approx(room.ball_target):
			if absf(position.x-room.ball_world.x-NOSE)>6:
				_enter_state("rest")
				return
			if not round_trip: return_spot = RoomLayout.clamp_walk(room.ball_world-Vector2(61,0))
			room.ball_target = return_spot
			_remember(s.pet,"rug")
			_enter_state("return")
		return
	if state=="return":
		_travel(Vector2(room.ball_target.x+122,position.y),delta)
		if hop<=0 and position.is_equal_approx(goal):
			sprite.flip_h = false
			_pose(idle)
			waiting = true
		if age>4.0:
			if not round_trip and room.pet_world.x < room.ball_world.x:
				room.ball_target = Vector2(position.x-NOSE,room.ball_world.y)
				round_trip = true
				_enter_state("receive")
			else:
				_respond(room,"tail_wag_stand")
				_enter_state("rest")
		return
	var morning := DailyRhythm.phase(s.pet,s._local_now())=="morning"
	var bird: bool = room.ambient_life.visible and room.ambient_life.sprites.window_bird.visible
	var shared := WINDOW if morning or bird or memory.get("spot","")=="window" else RUG
	var place := shared if age<8 or fmod(clock,24)<12 else DEN
	if absf(place.x-room.pet_world.x)<96: place = DEN if place!=DEN else RUG
	_travel(place,delta)
	if hop<=0:
		sprite.flip_h = room.pet_world.x>position.x
		_pose(2 if bird else (11 if fmod(age,8)>4 else idle))
		if bird and not waiting:
			_respond(room,"sniff")
			waiting = true
			if not memory.is_empty(): _remember(s.pet,"window")
		if age>18 and not room.camera_manual and room.ball_world.x>=660 and room.ball_world.x<934 and room.pet_world.x>=565 and room.pet_world.x<room.ball_world.x-95:
			round_trip = false
			_enter_state("peek")
