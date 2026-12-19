extends RefCounted
# Small unscripted moments. No owner, progress, needs or rewards are stored
# here. Only visible time on a quiet playfield drives the animation.
const STRIP := preload("res://assets/sprites/bobik/daily.png")
const HAY := Vector2(399,297)
const TURN := 1.64
const LAP := 2.64
const HOPS := 6
var rng := RandomNumberGenerator.new()
var action := ""
var elapsed := 0.0
var center := Vector2.ZERO
var next := 0.0
var last := ""
var requested := false
var can_visit := false
var walking := false
var lag := 0.0
var heading := 1
var rest := 0.0
var greeted := false
var hay_wait := 0.0
var orbiting := false
var radius := Vector2.ZERO

func reset() -> void:
	rng.randomize()
	action = ""
	last = ""
	requested = false
	can_visit = false
	walking = false
	next = rng.randf_range(5.5,10.5)
	hay_wait = 0

func stop(b) -> void:
	requested = false
	if action.is_empty(): return
	b.hop = 0
	b._pose(0)
	b.queue_redraw()
	last = action
	action = ""
	next = rng.randf_range(12,23)

func start(b, kind: String) -> void:
	action = kind
	elapsed = 0
	orbiting = false
	greeted = false
	rest = 0
	heading = 1 if rng.randi_range(0,1)==1 else -1
	if b.state not in ["rest","garden"]: b._rest(22)

# One decision per walk, independent of frame rate. The dog can turn around,
# stop or start another activity without waiting for the rabbit to arrive.
func follow(b, room: RoomView, delta: float, permitted: bool, moving: bool) -> bool:
	var began := moving and not walking
	walking = moving
	if not permitted:
		if action=="follow": stop(b)
		return false
	if began and room.pet_world.distance_to(room.target_world)>62 and rng.randf()<0.52:
		stop(b)
		start(b,"follow")
		lag = rng.randf_range(0.33,0.82)
		heading = 1 if room.target_world.x>room.pet_world.x else -1
	if action!="follow": return false
	elapsed += delta
	if moving and absf(room.target_world.x-room.pet_world.x)>16:
		heading = 1 if room.target_world.x>room.pet_world.x else -1
	if not moving: rest += delta
	if rest>3.1 or elapsed>22:
		stop(b)
		return false
	var at := room.pet_world
	var target := at-Vector2(heading*114,13)
	if target.x<104 or target.x>1334: target.x=at.x+heading*114
	target = RoomLayout.clamp_walk(target)
	if elapsed<lag:
		b._travel(b.position,delta)
		b._pose(2)
	elif b.hop>0 or b.position.distance_to(target)>28:
		b._travel(target,delta)
	else:
		b.sprite.flip_h = b.position.x<at.x
		b._pose(5 if fmod(elapsed,1.3)<0.43 else 2)
		if not moving and not greeted:
			greeted=true
			b._pose(13)
			b._respond(room,"head_tilt_stand")
	return true

func visit() -> void:
	if can_visit and action != "hay": requested = true

func idle(b, room: RoomView, delta: float, free: bool) -> bool:
	can_visit = not b.outside and b.can_interact and not b.stay_pending and not b.welcome and b.story.scene.is_empty()
	if requested and can_visit:
		stop(b)
		start(b,"hay")
	requested=false
	if not free and action!="hay":
		stop(b)
		return false
	if action=="follow": return false
	hay_wait = maxf(0,hay_wait-delta)
	if action.is_empty():
		next -= delta
		if next>0: return false
		var choices := ["twirl","lap"]
		if can_visit and hay_wait==0 and last!="hay" and room.pet_world.x>490:
			choices.append("hay")
			if room.pet_world.x<640: choices.append("hay")
		choices.erase(last)
		start(b,choices[rng.randi_range(0,choices.size()-1)])
	if action=="hay": return _nibble(b,delta)
	return _dance(b,room,delta)

func _nibble(b, delta: float) -> bool:
	if not b.position.is_equal_approx(HAY) or b.hop>0:
		b._travel(HAY,delta)
		return true
	elapsed += delta
	b.sprite.flip_h = false
	if elapsed<0.44:
		b._pose(5)
	elif elapsed<4.64:
		# Two mouthfuls. The blade gets shorter as the whiskers move.
		var beat := fmod(elapsed-0.44,2.1)
		b._daily([8,8,9,10,9,10,10,11,10,11,11,8][mini(11,int(beat/0.175))])
	elif elapsed<5.10: b._daily(12)
	elif elapsed<6.18:
		b._pose(18 if fmod(elapsed,0.38)<0.19 else 19)
	else:
		hay_wait = 55
		stop(b)
		return false
	return true

func _space(room: RoomView, side: int) -> float:
	var edge := room.render_rect.end if side>0 else room.render_rect.position
	var span := minf(205, (room.screen_to_world(edge).x-room.pet_world.x)*side-27)
	if not room.in_yard:
		for obstacle in [HomeDrink.BOWL,RoomLayout.STATIONS.food.position,room.ball_world]:
			var distance: float = (obstacle.x-room.pet_world.x)*side
			if distance>50: span = minf(span,distance-46)
	return span

func _dance(b, room: RoomView, delta: float) -> bool:
	var leaps := action=="lap"
	var duration := LAP if leaps else TURN
	if not orbiting:
		# Pick a patch of visible floor beside the dog. Avoid the bowls,
		# even when the rabbit approaches the rug from his hay corner.
		var side := 1 if b.position.x>=room.pet_world.x else -1
		var right_space := _space(room,1)
		var left_space := _space(room,-1)
		if absf(right_space-left_space)>1: side = 1 if right_space>left_space else -1
		var span := maxf(right_space,left_space)
		if span < 112:
			stop(b)
			return false
		radius = Vector2(clampf((span-95)*0.5,15,54),17) if leaps else Vector2(10,5)
		center = Vector2(room.pet_world.x+side*(97+radius.x),309)
		var stage := center-Vector2(0,radius.y)
		b._travel(stage,delta)
		if b.hop>0 or not b.position.is_equal_approx(stage): return true
		orbiting = true
		b.sprite.flip_h = heading<0
	if absf(center.x-room.pet_world.x)<radius.x+90:
		stop(b)
		return false
	elapsed += delta
	if elapsed<0.38:
		b._pose(7 if leaps else 2)
		return true
	var t := (elapsed-0.38)/duration
	if t>=1:
		b.sprite.flip_h = b.position.x<room.pet_world.x
		b._pose(13 if t<1.17 else 2)
		if not greeted:
			greeted=true
			b._respond(room,"tail_wag_stand" if leaps else "head_tilt_stand")
		if elapsed>duration+1.15: stop(b)
		return true
	var phase := fmod(t*HOPS,1.0)
	var u := (floorf(t*HOPS)+smoothstep(0.08,0.95,phase))/HOPS if leaps else smoothstep(0,1,t)
	var a := u*TAU
	b.position = center+Vector2(-heading*sin(a),-cos(a))*radius
	var direction := roundi(u*8)%8
	b.sprite.flip_h = (cos(a)*heading)<0
	var lift := 0.0
	if leaps:
		var air := clampf((phase-0.11)/0.76,0,1)
		lift = 4*air*(1-air)*(32 if floori(t*HOPS) in [1,4] else 22)
	var pose: int = [-1,2,0,2,-1,4,3,4][direction]
	if lift>7:
		if direction==2: b._daily(5)
		elif direction==6: b._daily(6)
		elif phase>0.38 and phase<0.66: b._daily(7)
		else: b._pose(8 if phase<0.5 else 9)
	elif pose<0: b._pose(7 if leaps else 0)
	else: b._daily(pose)
	b.sprite.position.y = -roundf(lift)
	b.queue_redraw()
	return true
