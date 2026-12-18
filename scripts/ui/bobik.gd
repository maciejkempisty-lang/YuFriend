extends Node2D
# A housemate, never a second pet. Only shared memories go in the save.
# No timers accrue while the scene is hidden, paused or in the background.
signal moment(id: String, caption: String)
signal asked(game: String)
const Memory := preload("res://scripts/systems/bobik_memory.gd")
const LEFT := Vector2(933,317)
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
var photo_pending := false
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
var last_scene := ""
var next_meeting := 0.0
var window_seen := false
var garden_seen := false
var snoozing := false
var napped_together := false
var welcome := false
var pending_check := false
var reply := ""
var character := ""
var beat_at := -1
var tune := ""
var once := {}
var invitation := ""
var invitation_left := 0.0
var dance_start := 0.0
var deferred_offer := false
var had_rest := false
var watched_ball := Vector2.ZERO
var contact := false
var paw_action := false
var walking_away := Vector2.INF

func _ready() -> void:
	sprite.texture = STRIP
	sprite.hframes = 24
	sprite.offset = Vector2(0,-18)
	sprite.scale = Vector2.ONE*SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	detail.texture = STRIP
	detail.hframes = 24
	detail.offset = sprite.offset
	detail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail.hide()
	hide()

# The album takes its image from the room viewport. Keep the rabbit there
# even if the room resyncs its layers several times before the next draw.
func include_in_photo() -> void:
	if photo_pending or not visible: return
	photo_pending=true
	detail.hide()
	sprite.show()
	RenderingServer.frame_post_draw.connect(_photo_done, CONNECT_ONE_SHOT)

func _photo_done() -> void:
	photo_pending=false

# The room rasterizes at one pixel per 3 world units. On retina displays draw
# the whole 44 px cel after that pass, except when we need depth sorting.
func present(room: RoomView) -> void:
	detail.hide()
	sprite.show()
	if photo_pending or not visible or not detail.is_inside_tree() or not room.render_rect.has_area(): return
	if sprite.frame<12 and not sharing() and pause<=0 and song<=0 and state!="paw": return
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
	walking_away=Vector2.INF
	welcome = pet_key==pet_id and outside and not yard
	if pet_key!=pet_id:
		once.clear()
		had_rest=false
		next_meeting=0
		last_scene=""
		snoozing=false
		napped_together=false
	pending_check=not yard
	window_seen=false
	garden_seen=false
	invitation=""
	invitation_left=0.0
	tune=""
	beat_at=-1
	reply=""
	deferred_offer=false
	pet_key = pet_id
	outside = yard
	position = GARDEN if yard else DEN
	goal = position
	landing = position
	clock = 0
	next_meeting=0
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
	if not can_interact: return
	pause=1.6
	asked.emit(invitation if invitation_left>0 else "")

func yield_focus() -> void:
	if not outside and state in ["peek","invite","bring","approach","offer","receive","return","paw_pass"]:
		_rest(22)

func sharing() -> bool:
	return can_interact and not outside and state in ["peek","invite","bring","approach","offer","receive","return","paw_pass"] and clock>=0.65

func music(seconds: float) -> void:
	if visible:
		song=seconds
		tune=""
		beat_at=-1

func gentle_return(room: RoomView, target: Vector2) -> bool:
	if not can_interact or not waiting or outside or state!="return": return false
	var dx := target.x-room.ball_world.x
	if dx < 12 or dx > 144 or position.x < room.ball_world.x+35: return false
	room.ball_target = Vector2(position.x-NOSE,room.ball_world.y)
	round_trip = true
	reply="player"
	_enter_state("receive")
	return true

func calm_or_rest(s: GameSession) -> bool:
	return s.is_sleeping() or s.activity=="idle"

func _quiet(room: RoomView, s: GameSession) -> bool:
	return s.writable and not s.busy() and not room.moving and not room._drag_ball and not room.carrying_ball and room.ball_hold_left<=0 and room.ball_catch_left<=0 and not room.ball_motion.running and s.invitation.is_empty() and s.activity=="idle" and not s.is_sleeping() and CareEpisode.priority(s.pet).is_empty()

func _moment(id: String, caption: String) -> void:
	if once.has(id): return
	once[id]=true
	moment.emit(id,caption)

func _suggest(game: String) -> void:
	invitation=game
	invitation_left=6.0

func _rest(seconds := 45.0) -> void:
	next_meeting=clock+seconds
	_enter_state("rest")

func _rhythm(room: RoomView, delta: float) -> void:
	var index:=floori((clock-dance_start)/0.55)
	if index>=tune.length():
		tune=""
		beat_at=-1
		return
	if index!=beat_at:
		beat_at=index
		if tune[index]=="p": _respond(room,"give_paw")
		room.sound_requested.emit("step" if tune[index]=="p" else "ball_bounce")
	_travel(position,delta)
	_pose(2 if tune[index]=="p" else (14 if fmod(clock-dance_start,0.55)<0.22 else 15))

func _dance(sequence: String) -> void:
	tune=sequence
	beat_at=-1
	dance_start=clock

func _close_to(room: RoomView, side: int = 1) -> Vector2:
	return RoomLayout.clamp_walk(room.pet_world+Vector2(94*side,2))

func _ritual(room: RoomView, s: GameSession, delta: float) -> void:
	var side := 1 if room.pet_world.x<1140 else -1
	var point:=_close_to(room,side)
	_travel(point,delta)
	if not position.is_equal_approx(point): return
	sprite.flip_h=side<0
	var m:=Memory.of(s.pet)
	if not waiting:
		waiting=true
		age=0
		_respond(room,"give_paw" if state=="paw" and m.get("paw",0)>0 else ("play_bow" if state=="hello" and m.get("hello",0)>0 else "sniff"))
	if state=="hello" and m.get("hello",0)>0 and age<0.92:
		var t:=fmod(age,0.46)/0.46
		_pose(16 if t<0.55 else 17)
		sprite.position.y=-roundf(sin(t*PI)*11)
	else: _pose(5 if state=="paw" else 13)
	if age>1.3 and last_scene!=state:
		Memory.note(s.pet,state)
		last_scene=state
		if state=="hello":
			_moment("hello","Bobik przywitał mnie noskiem!")
			if m.has("rhythm"): _dance(m.rhythm)
		else: _moment("paw","Bobik obwąchał moją łapkę.")
	if age>2.2:
		_respond(room,"tail_wag_stand")
		_rest(18)

func _start_gloria(room: RoomView, s: GameSession) -> void:
	character=Memory.approach(s.pet)
	deferred_offer=not had_rest and Memory.of(s.pet).get("rounds",0)>=1
	_enter_state("bring")
	var point:=RoomLayout.clamp_walk(room.ball_world-Vector2(81,0))
	room.move_to(point)
	room.animator.request_clip("walk")

# Wait for the paw clip at the ball. A timeout, pan or new throw
# cancels the invitation instead of manufacturing a return.
func _paw_pass(room: RoomView) -> void:
	_pose(2)
	if room.ball_target.distance_to(watched_ball)>3 or age>9:
		_rest()
		return
	if room.moving: return
	if not waiting:
		if room.pet_world.distance_to(room.ball_world)>115:
			_rest()
			return
		waiting=true
		age=0
		room.animator.remaining=0
		room.animator.request_clip("idle")
		if character=="feint": _respond(room,"play_bow")
	var wait_time:=1.0 if character=="feint" else (0.85 if character=="gentle" else 0.3)
	if not paw_action and age>wait_time:
		paw_action=true
		_respond(room,"give_paw")
	if room.animator.current=="give_paw":
		contact=true
	if contact and age>wait_time+0.9:
		room.ball_target=Vector2(position.x-NOSE,room.ball_world.y)
		round_trip=true
		reply="paw"
		_enter_state("receive")
	elif age>wait_time+4: _rest()

func _bring(room: RoomView, s: GameSession, delta: float) -> void:
	_travel(DEN,delta)
	_pose(11 if deferred_offer else 2)
	if room.moving: return
	if not waiting:
		if absf(room.ball_world.x-room.pet_world.x-81)>9:
			_rest()
			return
		waiting=true
		age=0
		room.animator.facing_left=false
		room.animator.request_clip("play_bow")
	if age>0.42 and room.ball_hold_left==0 and age<1:
		room.ball_hold_left=2.5
	if age<1.50: return
	room.ball_hold_left=0
	room.ball_world=RoomLayout.clamp_walk(room.pet_world+Vector2(81,0))
	room.ball_target=LEFT
	Memory.offer(s.pet,"gloria")
	if deferred_offer:
		var data:=Memory.ensure(s.pet)
		data.left=true
		data.reply="later"
		had_rest=true
		walking_away=RoomLayout.clamp_walk(room.pet_world-Vector2(109,0))
		room.move_to(walking_away)
		room.ball_target=LEFT
		room.animator.request_clip("walk")
		_rest(16)
	else:
		reply="nose"
		round_trip=true
		return_spot=RoomLayout.clamp_walk(room.pet_world+Vector2(106,0))
		_enter_state("approach")

func _respond(room: RoomView, clip: String) -> void:
	if room.moving or room.animator.pose=="sleep" or room.animator.current in ["wake_up","get_up","stand_up","lie_down","walk","run"]: return
	if absf(room.pet_world.x-position.x)>350 or room.pet_world.x>room.ball_world.x and clip=="idle_lie": return
	room.animator.facing_left = position.x < room.pet_world.x
	room.animator.request_clip(clip)

func update(room: RoomView, s: GameSession, delta: float, watching: bool) -> void:
	visible = watching and s.active and s.pet!=null and not s.suspended and not s.portal_active and not s.in_bath and not s.visitors.active() and not s.timed_course.active() and not s.course.active() and not s.hide_game.active()
	var same := s.pet!=null and pet_key==s.pet.pet_id
	if s.active and s.pet!=null and (not same or outside!=s.in_yard):
		_reset(s.pet.pet_id,s.in_yard)
	can_interact=false
	s.bobik_acting=false
	if walking_away!=Vector2.INF:
		if room.target_world!=walking_away or s.activity!="idle":
			walking_away=Vector2.INF
		elif not room.moving:
			if room.animator.current=="walk": room.animator.request_clip("idle")
			walking_away=Vector2.INF
	if not visible:
		if state not in ["peek","garden","rest"]: _rest(16)
		song=0
		pause=0
		tune=""
		invitation_left=0
		return
	var memory := Memory.of(s.pet)
	if not outside and memory.get("left",false) and s.writable and not s.suspended:
		if pending_check and room.ball_world==RoomLayout.STATIONS.ball.position and room.ball_target==room.ball_world:
			room.ball_world=LEFT
			room.ball_target=LEFT
		elif room._drag_ball or room.ball_target.distance_to(LEFT)>4:
			memory.erase("left")
	elif pending_check and not memory.is_empty() and not outside and not welcome:
		if Memory.invites(s.pet,randf()): _enter_state("invite")
	pending_check=false
	var sleeping:=s.is_sleeping()
	var lonely:=s.wellbeing.misses_company() or not CareEpisode.kind(s.pet).is_empty()
	var calm:=_quiet(room,s)
	clock+=delta
	age+=delta
	invitation_left=maxf(0,invitation_left-delta)
	var idle:=1 if fmod(clock,4.2)<0.13 else (3 if fmod(clock,3.8)<0.5 else 0)
	if room.camera_manual: yield_focus()
	if state=="paw_pass" and not room.camera_manual and not room._drag_ball and s.activity=="idle" and not sleeping and not lonely and s.invitation.is_empty() and s.writable and not s.busy() and CareEpisode.priority(s.pet).is_empty():
		s.bobik_acting=true
		_paw_pass(room)
		return
	if state=="bring" and not room.camera_manual and not room._drag_ball and s.activity=="idle" and not sleeping and not lonely and s.invitation.is_empty() and s.writable and not s.busy() and CareEpisode.priority(s.pet).is_empty():
		s.bobik_acting=true
		_bring(room,s,delta)
		return
	if room._drag_ball and state=="return" and not lonely and not sleeping and not s.busy() and CareEpisode.priority(s.pet).is_empty():
		can_interact=true
		return
	if not calm or lonely or sleeping:
		if sleeping or lonely: stay_pending=false
		if not room._drag_ball:
			if state!="rest": _rest(13)
			pause=0
			song=0
			tune=""
			invitation_left=0
			var beside:=BED
			if lonely and not sleeping:
				beside=_close_to(room,1 if room.pet_world.x<1150 else -1)
			var to:=GARDEN if outside else (beside if lonely or sleeping else DEN)
			_travel(to,delta)
			_pose(22 if age>1.5 and (sleeping or lonely) else (11 if age>1 else 10))
			if not outside and position.distance_to(to)<2 and calm_or_rest(s):
				sprite.flip_h=position.x<room.pet_world.x
				if sleeping and not napped_together and room.pet_world.distance_to(position)<165:
					napped_together=true
					snoozing=true
					if s.writable: Memory.note(s.pet,"nap")
					_moment("nap","Nasza pierwsza wspólna drzemka")
				elif lonely and not sleeping and age<4 and not waiting and s.activity=="idle":
					waiting=true
					_respond(room,"head_tilt_stand")
		return
	can_interact=true
	if snoozing:
		snoozing=false
		napped_together=false
		_enter_state("wake")
		_respond(room,"head_tilt_stand")
	if state=="wake":
		_pose(23 if age<0.7 else (20 if age<1.1 else 21))
		if age>1.9: _rest(15)
		return
	if song>0 or pause>0:
		var remaining:=maxf(song,pause)
		_travel(position,delta)
		_pose(2 if remaining>0.88 else 3)
		if remaining<0.43 and hop<=0:
			sprite.frame=16 if remaining>0.24 else 17
			sprite.position.y=-roundf(16*sin(PI*remaining/0.43))
		if remaining<=delta:
			_respond(room,"head_tilt_stand" if song>0 else "play_bow")
			if song>0:
				_dance(memory.get("rhythm","bbp"))
				_suggest("music")
		song=maxf(0,song-delta)
		pause=maxf(0,pause-delta)
		return
	if not tune.is_empty():
		_rhythm(room,delta)
		return
	if outside:
		_travel(GARDEN+Vector2(12 if fmod(clock,12)<5 else -23,0),delta)
		_pose(5 if fmod(clock,6)<2 else idle)
		var butterfly:bool=room.ambient_life.visible and room.ambient_life.sprites.butterfly.visible
		if butterfly and room.pet_world.distance_to(position)<280:
			_pose(2)
			if not garden_seen:
				garden_seen=true
				_respond(room,"head_tilt_stand")
				Memory.note(s.pet,"garden")
				_suggest("detective")
				_moment("garden","Razem obserwowaliśmy motyla.")
		return
	if stay_pending or welcome:
		last_scene=""
		_enter_state("paw" if stay_pending else "hello")
		stay_pending=false
		welcome=false
	if state in ["paw","hello"]:
		s.bobik_acting=true
		_ritual(room,s,delta)
		return
	if state in ["peek","invite"]:
		if room.pet_world.x<565 or room.pet_world.x>room.ball_world.x-95 or room.animator.pose=="sleep":
			_rest(18)
			return
		s.bobik_acting=true
		if state=="invite":
			_pose(11 if not had_rest and memory.get("rounds",0)>0 else 2)
			if age>0.5: _start_gloria(room,s)
			return
		_pose(12 if age<0.55 and position.distance_to(DEN)<5 else (2 if age<0.85 else 4))
		if age>0.65 and not waiting:
			waiting=true
			_respond(room,"idle_lie" if memory.get("wait",false) else "head_tilt_stand")
		if age>1.45:
			_respond(room,"idle_lie")
			reply=""
			round_trip=false
			_enter_state("approach")
		return
	if state in ["approach","offer","receive","return","paw_pass"]:
		s.bobik_acting=true
	if state=="approach":
		if reply=="nose" and not room.ball_world.is_equal_approx(room.ball_target):
			_pose(2)
			return
		if room.ball_world.x<580 or room.ball_world.x>943 or room.pet_world.distance_to(room.ball_world)<88:
			_rest()
			return
		var nose:=Vector2(room.ball_world.x+NOSE,room.ball_world.y+6)
		_travel(nose,delta)
		if position.is_equal_approx(nose) and room.ball_world==room.ball_target:
			sprite.flip_h=false
			_enter_state("offer")
		return
	if state in ["receive","offer"]:
		_pose(4 if age<0.42 else 6)
		if age>0.65 and room.ball_world.is_equal_approx(room.ball_target):
			if absf(position.x-room.ball_world.x-NOSE)>6:
				_rest()
				return
			if not round_trip:
				Memory.offer(s.pet,"bobik")
				memory.erase("left")
				return_spot=RoomLayout.clamp_walk(room.ball_world-Vector2(61,0))
				if memory.get("rounds",0)>=2: return_spot.y-=12
				_suggest("tunnel")
				_moment("ball","Dziś to on mnie zaprosił.")
			else:
				Memory.answer(s.pet,reply)
			room.ball_target=return_spot
			_enter_state("return")
		return
	if state=="return":
		_travel(Vector2(room.ball_target.x+122,position.y),delta)
		if hop<=0 and position.is_equal_approx(goal):
			sprite.flip_h=false
			_pose(idle)
			waiting=true
		if age>4:
			if not round_trip and room.pet_world.x<room.ball_world.x and not room.camera_manual:
				character=Memory.approach(s.pet)
				_enter_state("paw_pass")
				contact=false
				paw_action=false
				watched_ball=room.ball_world
				if room.ball_world.x-room.pet_world.x>104:
					room.move_to(room.ball_world-Vector2(89,0))
					room.animator.request_clip("walk")
			else:
				_respond(room,"tail_wag_stand")
				_rest()
		return
	var morning:=DailyRhythm.phase(s.pet,s._local_now())=="morning"
	var bird:bool=room.ambient_life.visible and room.ambient_life.sprites.window_bird.visible
	var shared:=WINDOW if morning or bird or memory.get("spot","")=="window" else RUG
	var place:=shared if age<8 or fmod(clock,24)<12 else DEN
	if memory.get("left",false): place=DEN
	elif absf(place.x-room.pet_world.x)<96: place=DEN if place!=DEN else RUG
	_travel(place,delta)
	if hop>0: return
	sprite.flip_h=room.pet_world.x>position.x
	var cycle:=fmod(age,16)
	if bird: _pose(2)
	elif memory.get("left",false): _pose(11)
	elif cycle>=9 and cycle<12: _pose(18 if fmod(age,0.8)<0.4 else 19)
	else: _pose(11 if cycle>4 and cycle<8 else idle)
	if (morning or bird) and not window_seen and position==WINDOW and room.pet_world.distance_to(position)<245:
		window_seen=true
		_respond(room,"idle_lie" if memory.get("window",0)>=2 else "sniff")
		Memory.note(s.pet,"window")
		_moment("window","Nasze miejsce przy oknie")
	if clock>=next_meeting and not room.camera_manual and room.ball_world.x>=660 and room.ball_world.x<944 and room.pet_world.x>=565 and room.pet_world.x<room.ball_world.x-95:
		_enter_state("invite" if Memory.invites(s.pet,randf()) else "peek")
