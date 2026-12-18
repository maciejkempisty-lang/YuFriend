extends Node2D

# One trace survives a change of scene. Movement and input belong to this visit.
const Memory:=preload("res://scripts/systems/bobik_memory.gd")
const Leaf:=preload("res://scripts/ui/bobik_leaf.gd")
const PLACE:=Vector2(809,276)
const SILL:=Vector2(773,198)
const TUNNEL:=Vector2(968,283)
const PATH:=[Vector2(320,312),Vector2(334,286),Vector2(521,286),Vector2(575,316)]
var scene:=""
var age:=0.0
var step:=0
var visited:=false
var placed_here:=false
var dragging:=false
var selected:=""
var carried:=Vector2.INF
var shadow:=Vector2.INF
var wind:=0.0
var tracks:=0.0
var leaf_pet: PetState
var walking:=Vector2.INF
var lift:=0.0

func reset() -> void:
	finish()
	visited=false
	placed_here=false
	tracks=0.0

func finish() -> void:
	scene=""
	age=0.0
	step=0
	dragging=false
	selected=""
	leaf_pet=null
	walking=Vector2.INF
	carried=Vector2.INF
	shadow=Vector2.INF
	wind=0
	lift=0
	queue_redraw()

func _begin(key: String) -> void:
	finish()
	scene=key

func _draw() -> void:
	if tracks>0:
		for i in 8:
			var place:=Vector2(700+34*i,348+(5 if i%2 else -4))
			var tint:=Color("59443a")
			tint.a=clampf(tracks*0.17,0.0,0.52)
			draw_circle(place,5,tint)
			for j in 3: draw_circle(place+Vector2(-6,5*(j-1)),2.5,tint)
			var small:=place-Vector2(12,33)
			for y in [-4,4]: draw_rect(Rect2(small+Vector2(0,y),Vector2(8,4)),tint)
	if scene=="choose":
		for at in [SILL,TUNNEL]:
			var r:=23+2*sin(4*age)
			draw_circle(at,r,Color("fff1bfdb"))
			draw_arc(at,r,0,TAU,20,Color("94573a"),3)
			Leaf.draw(self,at,1.9,0,true)
	if shadow!=Vector2.INF: Leaf.draw(self,shadow,2.1,-wind,true)
	if carried!=Vector2.INF: Leaf.draw(self,carried,2.4,wind)

func _place_at(room: RoomView, point: Vector2) -> String:
	for at in [SILL,TUNNEL]:
		if room.world_to_screen(at).distance_to(point)<maxf(24,room.screen_scale().x*29):
			return "sill" if at==SILL else "den"
	return ""

func down(room: RoomView, point: Vector2) -> bool:
	if not visible or scene!="choose" or room.overview or room.camera_manual or leaf_pet==null: return false
	selected=_place_at(room,point)
	dragging=not selected.is_empty() or room.world_to_screen(PLACE).distance_to(point)<=24
	return dragging

func move_leaf(room: RoomView, point: Vector2) -> void:
	if dragging and selected.is_empty():
		carried=room.screen_to_world(point)
		queue_redraw()

func release(room: RoomView, point: Vector2, canceled: bool) -> void:
	if not dragging: return
	dragging=false
	carried=PLACE
	var direct:=_place_at(room,point)
	if not canceled and not direct.is_empty() and (selected.is_empty() or direct==selected):
		_place(direct)
	selected=""
	queue_redraw()

func _place(where: String) -> void:
	if not is_instance_valid(leaf_pet) or scene!="choose": return
	Memory.set_story(leaf_pet,where)
	Memory.ensure(leaf_pet).leaf_seen=true
	placed_here=true
	carried=SILL if where=="sill" else TUNNEL
	leaf_pet=null
	scene="placed"
	age=0.0

func clear_input() -> void:
	if dragging:
		carried=PLACE
		dragging=false
		selected=""
		queue_redraw()

func interrupt(room: RoomView) -> void:
	if not visible and scene.is_empty(): return
	if dragging: room._pointer_id=-1
	if walking!=Vector2.INF and room.target_world==walking and room.station_action.is_empty():
		room.moving=false
		if room.animator.current in ["walk","run"]: room.animator.request_clip("idle")
	finish()
	tracks=0
	hide()

func rest_with_leaf(b, room: RoomView, s: GameSession) -> void:
	if s.in_yard or Memory.of(s.pet).get("story","") not in ["leaf","choose"]: return
	if b.position.distance_to(room.pet_world)>185 or not s.writable: return
	show()
	carried=b.position+Vector2(-32 if not b.sprite.flip_h else 32,-5)
	queue_redraw()

func _walk(room: RoomView, target: Vector2) -> void:
	walking=target
	room.move_to(target)
	room.animator.request_clip("run" if room.pet_world.distance_to(target)>240 else "walk")

func _cross(b, room: RoomView, s: GameSession, delta: float) -> void:
	var leads:bool=Memory.of(s.pet).get("shortcut",false)
	var end:Vector2=PATH[step]
	var next:=end+Vector2(62 if leads else -64,0)
	if not leads:
		next.x=minf(next.x,room.pet_world.x-65)
		if step==0: next.y=315
	b._travel(next,delta)
	b._pose(26 if leads else 25)
	if b.hop<=0: b.sprite.flip_h=not leads
	if room.moving: return
	if walking!=Vector2.INF:
		walking=Vector2.INF
		room.animator.request_clip("idle")
		if not leads:
			room.animator.facing_left=true
			room.animator.request_clip("head_tilt_stand")
		age=0
	if room.pet_world.distance_to(end)>0.1:
		if leads and b.position.distance_to(next)>3: return
		if age>0.45: _walk(room,end)
	elif age>=0.65 and b.position.distance_to(next)<3:
		step+=1
		age=0
		if step==PATH.size():
			Memory.ensure(s.pet).shortcut=true
			Memory.set_story(s.pet,"wet")
			b._respond(room,"tail_wag_stand")
			finish()

func _garden(b, room: RoomView, s: GameSession, delta: float) -> void:
	var paw:=room.pet_world-Vector2(63,1)
	var end:=paw-Vector2(57,0)
	b._travel(end,delta)
	b.sprite.flip_h=true
	var t:=smoothstep(0.55,2.6,age)
	carried=Vector2(551,264).lerp(paw,t)-Vector2(sin(t*TAU)*17,sin(t*PI)*38)
	wind=sin(age*4)*0.45
	b._pose(25 if age<1.6 else 4)
	if age>0.65 and step==0:
		b._respond(room,"head_tilt_stand")
		step=1
	if age>1.8 and step==1:
		b._respond(room,"give_paw")
		step=2
	if age>2.65 and step==2:
		Memory.set_story(s.pet,"leaf")
		Memory.ensure(s.pet).leaf_seen=true
		step=3
	if age>4:
		b._suggest("detective")
		finish()

func _leaf_at_home(b, room: RoomView, s: GameSession, delta: float) -> void:
	if scene=="choose":
		b._travel(Vector2(849,318),delta)
		b.sprite.flip_h=false
		b._pose(25)
		if not dragging:
			carried=PLACE
			wind=0.22*sin(4*age)
			if age>9: _place("sill" if Memory.of(s.pet).get("spot","rug")=="window" else "den")
		return
	if scene=="placed":
		if age>1.1:
			b._moment("leaf","Nasz pierwszy czerwony listek.")
			finish()
		return
	if scene=="sill":
		b._travel(Vector2(807,307),delta)
		b._pose(25 if age<2 else 28)
		carried=SILL+Vector2(43*sin(age*2.7),-absf(sin(age*4))*34)
		shadow=Vector2(carried.x,308)
		wind=0.6*cos(age*3)
		if step==0:
			step=1
			b._respond(room,"head_tilt_stand")
		if age>1.9 and step==1:
			b._respond(room,"give_paw")
			step=2
	else:
		var to:=room.pet_world+Vector2(76,0)
		b._travel(TUNNEL+Vector2(30,0) if age<1.7 else to+Vector2(46,0),delta)
		b.sprite.flip_h=false
		b._pose(27 if age<2.1 else 28)
		var t:=smoothstep(1.7,3.55,age)
		carried=TUNNEL.lerp(to,t)-Vector2(0,32*sin(PI*t))
		wind=sin(t*TAU)*0.7
		if age>2.9 and step==0:
			b._respond(room,"sniff")
			step=1
	if age>5:
		Memory.set_story(s.pet,"")
		b._rest(24)
		finish()

func _show_trick(b, room: RoomView, s: GameSession, delta: float) -> void:
	var lead:bool=Memory.of(s.pet).get("imitated",false)
	var place:Vector2=b._close_to(room)
	b._travel(place,delta)
	if b.position.distance_to(place)>1:
		age=0
		return
	b.sprite.flip_h=false
	var bounce:=age-(0.3 if lead else 1.65)
	if bounce>=0 and bounce<0.7:
		b._pose(29 if bounce<0.4 else 17)
		b.sprite.position.y=-roundf(26*sin(PI*bounce/0.7))
	else: b._pose(25)
	if age>(1.4 if lead else 0.1) and step==0:
		b._respond(room,"play_bow" if lead else "spin")
		step=1
	if lead and age>1.9 and age<2.42:
		lift=sin((age-1.9)/0.52*PI)*24
	if age>=2.42 and lead: lift=0
	if age>3.1:
		Memory.ensure(s.pet).imitated=true
		Memory.set_story(s.pet,"")
		b._moment("show","Występ dla Bobika!")
		b._rest(24)
		finish()

func advance(b, room: RoomView, s: GameSession, delta: float) -> bool:
	var m:=Memory.of(s.pet)
	var trace:String=m.get("story","")
	if tracks>0:
		tracks=maxf(0,tracks-delta)
		queue_redraw()
	if scene.is_empty():
		if placed_here and trace in ["sill","den"]:
			if carried==Vector2.INF:
				show()
				carried=SILL if trace=="sill" else TUNNEL
				queue_redraw()
			return false
		if carried!=Vector2.INF:
			carried=Vector2.INF
			queue_redraw()
		if b.outside:
			if visited or b.clock<3 or not trace.is_empty(): return false
			visited=true
			if s.weather.kind(s) in ["rain","after_rain"]:
				_begin("cross")
			else:
				_begin("garden")
				if absf(room.pet_world.x-650)>105: _walk(room,Vector2(650,318))
		else:
			if trace.is_empty(): return false
			if trace=="wet":
				tracks=6
				Memory.set_story(s.pet,"")
				_begin("tracks")
			elif trace in ["leaf","choose"]: _begin("choose")
			else: _begin(trace)
			if trace!="trick" and room.pet_world.distance_to(RoomLayout.START)>115:
				_walk(room,RoomLayout.START)
		show()
	if scene!="cross" and walking!=Vector2.INF:
		b._travel(walking+Vector2(105,0),delta)
		if room.moving: return true
		walking=Vector2.INF
		room.animator.request_clip("idle")
		if scene=="tracks": tracks=6
	age+=delta
	match scene:
		"garden": _garden(b,room,s,delta)
		"cross": _cross(b,room,s,delta)
		"trick": _show_trick(b,room,s,delta)
		"tracks":
			b._travel(b._close_to(room),delta)
			if tracks<=0: finish()
		_:
			if scene=="choose" and leaf_pet==null:
				leaf_pet=s.pet
				Memory.set_story(leaf_pet,"choose")
				s.say("Przenieś listek na parapet lub przed tunel.")
			_leaf_at_home(b,room,s,delta)
	queue_redraw()
	return true
