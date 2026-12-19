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
# One Bobik pixel is five device pixels next to Gloria's seven at 3x.
# 22 painted columns, with the feet just above the bottom margin.
const SCALE := 3.0 * 5.0 / 7.0
const OFFSET := Vector2(0.5, -11.5)
const FEET := Vector2(12, 24)
var daily := preload("res://scripts/ui/bobik_daily.gd").new()
var story:=preload("res://scripts/ui/bobik_story.gd").new()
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
var shared_once:=false
var encore:=false
var touches:=0
var cautious:=false

func _ready() -> void:
	sprite.texture = STRIP
	sprite.hframes = STRIP.get_width() / STRIP.get_height()
	sprite.offset = OFFSET
	sprite.scale = Vector2.ONE*SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	detail.texture = STRIP
	detail.hframes = sprite.hframes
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
# the original cel after that pass, except when we need depth sorting.
func present(room: RoomView) -> void:
	detail.hide()
	sprite.show()
	if photo_pending or not visible or not detail.is_inside_tree() or not room.render_rect.has_area(): return
	var feet := room.world_to_screen(position+sprite.position)
	var pixel := sprite.scale * room.screen_scale()
	var bounds := Rect2(feet - FEET * pixel, Vector2.ONE * STRIP.get_height() * pixel)
	if not room.render_rect.encloses(bounds) or room.pet_screen_bounds().intersects(bounds): return
	if not outside and position.y<316 and position.x>1010: return
	if detail.texture!=sprite.texture:
		detail.texture = sprite.texture
		detail.hframes = sprite.hframes
	detail.frame = sprite.frame
	detail.flip_h = sprite.flip_h
	detail.scale = pixel
	detail.position = feet
	detail.modulate = room.world.modulate
	sprite.hide()
	detail.show()

func _draw() -> void:
	var shadow := Color("59382b47")
	var half := 23.0+minf(0,sprite.position.y)*0.27
	draw_rect(Rect2(-half,-4,half*2,6),shadow)
	draw_rect(Rect2(6-half,-7,half*2-12,3),shadow)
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
	daily.reset()
	_use_strip(STRIP)
	sprite.position=Vector2.ZERO
	story.reset()
	walking_away=Vector2.INF
	shared_once=false
	encore=false
	cautious=false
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
		_use_strip(STRIP)
		hop = maxf(0,hop-delta)
		var t := 1.0-hop/HOP
		position = origin.lerp(landing,smoothstep(0.10,0.93,t))
		sprite.position.y = -roundf(sin(t*PI)*11)
		sprite.frame = 7 if t<0.14 or t>0.82 else (8 if t<0.48 else 9)
		if hop == 0: position = landing
		queue_redraw()

func _use_strip(sheet: Texture2D) -> void:
	if sprite.texture==sheet: return
	sprite.texture = sheet
	sprite.hframes = sheet.get_width()/25

func _daily(frame: int) -> void:
	_use_strip(daily.STRIP)
	sprite.frame=frame
	sprite.position.y=0

func _pose(frame: int) -> void:
	if hop <= 0:
		_use_strip(STRIP)
		sprite.frame = frame
		sprite.position.y = 0

# Use visible time at the bedside. The ear stirs during the pause after
# an exhale, alternately three and four breaths apart.
func _sleep_pose() -> int:
	if not napped_together or age < 1.8: return 30
	var elapsed := age - 1.8
	var breath := 3.2
	var phase := fmod(elapsed, breath)
	if phase < 0.3: return 31
	if phase < 0.7: return 32
	if phase < 1.4: return 33
	if phase < 2.2: return 32
	if floori(elapsed / breath) % 7 in [1, 5]:
		if phase >= 2.55 and phase < 2.73: return 35
		if phase >= 2.45 and phase < 2.9: return 34
	return 31

func touch_rect(room: RoomView) -> Rect2:
	var span := (room.screen_scale()*Vector2(23,22)*SCALE).max(Vector2(44,44))
	return Rect2(room.world_to_screen(position+Vector2(0,-11*SCALE)+sprite.position)-span*0.5,span)

func tap() -> void:
	if not can_interact: return
	pause=1.6
	asked.emit(invitation if invitation_left>0 else "")

func yield_focus() -> void:
	# A pass that came due during a pan must not pull the camera back
	# to the tunnel as soon as the player presses “Do pieska”.
	if state == "rest": next_meeting = maxf(next_meeting, clock + 6.0)
	if not outside and state in ["peek","invite","bring","approach","offer","receive","return","paw_pass","again","enough","pause_ball"]:
		_rest(22)

func sharing() -> bool:
	if story.scene in ["choose","den","placed"]: return true
	return can_interact and not outside and state in ["peek","invite","bring","approach","offer","receive","return","paw_pass","again","enough","pause_ball"] and clock>=0.65

func music(seconds: float) -> void:
	if visible:
		song=seconds
		tune=""
		beat_at=-1

func rolling_to_gloria() -> bool:
	return can_interact and not outside and state=="return" and not round_trip

func stop_pass(room: RoomView) -> bool:
	if not rolling_to_gloria() or room.ball_world.is_equal_approx(room.ball_target): return false
	room.ball_target=room.ball_world
	return_spot=room.ball_world
	_pause_ball(room)
	return true

func _pause_ball(room: RoomView) -> void:
	_enter_state("pause_ball")
	cautious=true
	_respond(room,"idle_lie")
	invitation_left=0

func gentle_return(room: RoomView, target: Vector2) -> bool:
	if not can_interact or not waiting or outside or state!="return": return false
	var dx := target.x-room.ball_world.x
	if position.x<room.ball_world.x+35: return false
	# A quick pass just beyond the nose startles Bobik. Longer throws
	# still go straight to the regular fetch game.
	if dx>144 and dx<200 and not cautious:
		_pause_ball(room)
		return true
	if dx<12 or dx>144: return false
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
		room.sound_requested.emit("duo_"+tune[index])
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
	else: _pose((28 if m.get("paw",0)>0 else 5) if state=="paw" else 13)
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
		if character=="feint" and encore: _respond(room,"play_bow")
	var wait_time:=1.0 if character=="feint" else (0.85 if character=="gentle" else 0.3)
	if not paw_action and age>wait_time:
		paw_action=true
		_respond(room,"give_paw")
	if room.animator.current=="give_paw":
		contact=true
	if contact and age>wait_time+0.9:
		room.ball_target=Vector2(position.x-NOSE,room.ball_world.y)
		if cautious: room.ball_target.x=lerpf(room.ball_world.x,room.ball_target.x,0.55)
		round_trip=true
		reply="paw"
		_enter_state("approach" if cautious else "receive")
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
		if outside and room.pet_world.x<340:
			position=Vector2(210,315)
			goal=position
	can_interact=false
	daily.can_visit=false
	s.bobik_acting=false
	if walking_away!=Vector2.INF:
		if room.target_world!=walking_away or s.activity!="idle":
			walking_away=Vector2.INF
		elif not room.moving:
			if room.animator.current=="walk": room.animator.request_clip("idle")
			walking_away=Vector2.INF
	if not visible:
		daily.stop(self)
		daily.walking=false
		story.interrupt(room)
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
	if not sleeping and s.writable and memory.get("asleep",false): Memory.wake(s.pet)
	if sleeping and napped_together and s.writable and not memory.get("asleep",false):
		napped_together=false
	var free:=not room.camera_manual and not room._drag_ball and s.activity=="idle" and not sleeping and not lonely and s.invitation.is_empty() and s.writable and not s.busy() and CareEpisode.priority(s.pet).is_empty()
	var spare := state in ["rest","garden","peek","invite"] and not stay_pending and not welcome and story.scene.is_empty() and story.walking==Vector2.INF and song<=0 and pause<=0 and tune.is_empty() and not room.camera_manual
	var walking := room.moving and s.activity=="walk"
	var join := spare and (walking or free) and not room._drag_ball and not room.carrying_ball and not room.ball_motion.running and not s.busy() and not sleeping and not lonely and not s.sleep_warning and s.writable and s.invitation.is_empty() and CareEpisode.priority(s.pet).is_empty()
	if daily.follow(self,room,delta,join,walking): return
	if not calm or lonely or sleeping or not (state in ["rest","garden"]) or stay_pending or welcome or song>0 or pause>0 or not tune.is_empty() or s.sleep_warning or not CareEpisode.priority(s.pet).is_empty():
		daily.stop(self)
	if state=="paw_pass" and free:
		s.bobik_acting=true
		_paw_pass(room)
		return
	if state=="bring" and free:
		s.bobik_acting=true
		_bring(room,s,delta)
		return
	if room._drag_ball and state=="return" and not lonely and not sleeping and not s.busy() and CareEpisode.priority(s.pet).is_empty():
		can_interact=true
		return
	if story.walking!=Vector2.INF and story.walking==room.target_world and free:
		s.bobik_acting=story.advance(self,room,s,delta)
		return
	if not free or not calm or song>0 or pause>0:
		story.interrupt(room)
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
			if lonely and not sleeping: story.rest_with_leaf(self,room,s)
			if not outside and position.distance_to(to)<2 and calm_or_rest(s):
				sprite.flip_h=position.x<room.pet_world.x
				if sleeping and room.pet_world.distance_to(position)<165:
					if not napped_together:
						napped_together=true
						snoozing=true
						age=0
						if s.writable and Memory.share_nap(s.pet):
							_moment("nap","Nasza pierwsza wspólna drzemka")
					_pose(_sleep_pose())
				elif lonely and not sleeping and age<4 and not waiting and s.activity=="idle" and CareEpisode.kind(s.pet).is_empty():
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
	if free and not stay_pending and not welcome and state in ["rest","garden","peek","invite"] and story.advance(self,room,s,delta):
		daily.stop(self)
		s.bobik_acting=true
		return
	if state in ["rest","garden"] and not stay_pending and not welcome and not s.sleep_warning and CareEpisode.priority(s.pet).is_empty() and daily.idle(self,room,delta,free):
		# Let the bite or turn finish before a spontaneous walk. Input,
		# urgent needs, sleep and the next care episode remain interruptible.
		s.bobik_acting=true
		return
	if outside:
		var at_gate:=clock<3 and room.pet_world.x<340 and s.weather.kind(s)!="sun"
		_travel(Vector2(190,315) if at_gate else GARDEN+Vector2(12 if fmod(clock,12)<5 else -23,0),delta)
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
	if state in ["again","enough","pause_ball"]:
		s.bobik_acting=true
		_follow_up(room,s,delta)
		return
	if state in ["peek","invite"]:
		shared_once=false
		encore=false
		cautious=Memory.familiar(s.pet)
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
	if state in ["approach","offer","receive","return","paw_pass","again","enough","pause_ball"]:
		s.bobik_acting=true
	if state=="approach":
		if round_trip and not room.ball_world.is_equal_approx(room.ball_target):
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
				if cautious:
					return_spot.y-=8
					return_spot.x+=16
				_suggest("tunnel")
				_moment("ball","Dziś to on mnie zaprosił.")
			elif not shared_once:
				Memory.answer(s.pet,reply)
				shared_once=true
			room.ball_target=return_spot
			_enter_state("return")
		return
	if state=="return":
		_travel(Vector2(room.ball_target.x+(95 if cautious else 122),position.y),delta)
		if hop<=0 and position.is_equal_approx(goal):
			sprite.flip_h=false
			_pose(idle)
			waiting=true
		if waiting and round_trip and age>1.85 and not encore and (s.pet.needs.energy<45 or Memory.familiar(s.pet)):
			touches=0
			encore=true
			if s.pet.needs.energy<45:
				_respond(room,"idle_lie")
				_enter_state("enough")
			else: _enter_state("again")
			return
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

# Only actual contact changes the ball target. A retreat never earns credit.
func _follow_up(room: RoomView, s: GameSession, delta: float) -> void:
	if age>10 or room.ball_motion.running:
		_rest()
		return
	if state=="pause_ball":
		var retreat:=RoomLayout.clamp_walk(room.ball_world+Vector2(156,0))
		_travel(retreat if age<1.6 else room.ball_world+Vector2(96,0),delta)
		_pose(24 if age<1.6 else 25)
		sprite.flip_h=false
		if age>3:
			round_trip=false
			_enter_state("return")
		return
	if state=="enough":
		invitation_left=0
		if touches==0:
			var nose:=room.ball_world-Vector2(NOSE,0)
			_travel(nose,delta)
			if not position.is_equal_approx(nose): return
			sprite.flip_h=true
			_pose(6)
			if not waiting:
				waiting=true
				age=0
			elif age>0.5:
				room.ball_target=RoomLayout.clamp_walk(room.ball_world+Vector2(94,0))
				touches=1
				age=0
		else:
			_travel(_close_to(room),delta)
			sprite.flip_h=false
			_pose(30)
			if age>4: _rest(80)
		return
	if touches<2:
		var to:=room.ball_world+Vector2(NOSE,0)
		_travel(to,delta)
		if not position.is_equal_approx(to): return
		sprite.flip_h=false
		if not waiting:
			waiting=true
			age=0
		_pose(6 if age>0.24 else 4)
		if age>0.39:
			room.ball_target=RoomLayout.clamp_walk(room.ball_world-Vector2(13,0))
			touches+=1
			waiting=false
			age=0
	else:
		return_spot=room.ball_target
		_travel(return_spot+Vector2(94,0),delta)
		if age<1.3 and hop>0: sprite.frame=29
		if not waiting and age>0.7:
			waiting=true
			_respond(room,"play_bow")
			_suggest("tunnel")
		if age>1.4:
			cautious=true
			round_trip=false
			_enter_state("return")
