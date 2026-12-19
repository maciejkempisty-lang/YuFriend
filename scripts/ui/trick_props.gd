extends RefCounted

const Challenge := preload("res://scripts/systems/trick_challenge.gd")
const STRIP := preload("res://assets/art/home/sztuczki.png")
const CREAM := Color("fffcdf")
const PLUM := Color("6640a5")
const MINT := Color("107a67")
const GOLD := Color("ffb01d")
const NOSE := Vector2(230,201)
const TAKEOFF := Vector2(278,97)

static func prop(c: CanvasItem, at: Vector2, frame: int, size: float, tint := Color.WHITE) -> void:
	var box := Rect2((at-Vector2.ONE*size/2).round(),Vector2.ONE*size)
	c.draw_texture_rect_region(STRIP,box,Rect2(frame*21,0,21,21),tint)

static func butterfly(c: CanvasItem, at: Vector2, clock: float, size := 49.0, resting := false) -> void:
	var pose: int = [0,0,1,2,1][int(clock*(5 if resting else 15))%5]
	prop(c,at,pose,size)

static func rating(c: CanvasItem, center: Vector2, count: int, size: float) -> void:
	for i in 3:
		prop(c,center+Vector2((i-1)*size,0),3,size,Color.WHITE if count>i else Color(0.52,0.44,0.66,0.34))

static func halo(c: CanvasItem, at: Vector2, r: float, color: Color, pulse: float) -> void:
	c.draw_circle(at,r+5+pulse*4,Color(Color.WHITE,0.44-0.18*pulse))
	c.draw_circle(at,r+3,Color.WHITE)
	c.draw_circle(at,r,CREAM if color==PLUM else Color("bdf8df"))
	c.draw_arc(at,r,0,TAU,60,color,3,true)

static func trail(c: CanvasItem, game: Challenge, progress: float, clock: float, held: bool) -> void:
	var path := PackedVector2Array()
	for i in 61: path.append(game.track(i/60.0))
	c.draw_polyline(path,Color("fffbecdd"),11,true)
	if progress>0.02: c.draw_polyline(path.slice(0,1+roundi(progress*60)),MINT,5,true)
	for i in range(0,60,2):
		if i>=60*progress: c.draw_circle(path[i],2.6,PLUM)
	var end := game.track(1)
	var ready := progress>=Challenge.FINISH
	var pulse := 0.5+0.5*sin(clock*5)
	halo(c,end,19,MINT if ready else PLUM,pulse if ready else 0.0)
	var dir := -1 if game.from_right else 1
	var arrow := Vector2(8*dir,0)
	var tip := end+arrow*(0.6+pulse*0.4)
	if ready:
		c.draw_polyline([end+Vector2(-10,0),end+Vector2(-3,7),end+Vector2(11,-7)],MINT,5,true)
	else:
		c.draw_line(tip-arrow*2,tip,PLUM,4,true)
		c.draw_polyline([tip-arrow+Vector2.UP*9,tip,tip-arrow+Vector2.DOWN*9],PLUM,4,true)
	for i in 3:
		var at := game.track(Challenge.TARGETS[i])
		var got: bool = game.collected[i]
		c.draw_circle(at,15,Color.WHITE)
		c.draw_circle(at,13,MINT if got else PLUM)
		prop(c,at,3,31 if got else 22,Color.WHITE if got else Color("fff7cf"))
		if got: c.draw_circle(at+Vector2(10,-10),3,Color.WHITE)
	var at := game.track(progress)
	if held: at = game.pointer.clamp(Vector2(24,52),Vector2(376,297))
	halo(c,at,23,MINT if ready else PLUM,pulse)
	prop(c,at,3,47)

static func bloom(c: CanvasItem, game: Challenge, seconds: float, clock: float, guided: bool, progress: float) -> void:
	var point := game.flight(seconds)
	var distance := point.distance_to(Challenge.FLOWER)
	if guided and progress==0:
		var open := distance<=Challenge.LANDING
		var pulse := 0.5+0.5*sin(clock*5)
		halo(c,Challenge.FLOWER,Challenge.LANDING,MINT if open else PLUM,pulse if open else 0.0)
		prop(c,Challenge.FLOWER,4,50,Color.WHITE if not open else Color(1,1,1,0.36))
		if open:
			for i in 8:
				var at := Challenge.FLOWER+Vector2.from_angle(i*PI/4+clock*0.65)*(40+3*pulse)
				c.draw_circle(at,4 if distance<=10 else 2.4,GOLD if distance<=10 else Color.WHITE)
	if progress>0:
		point = point.lerp(NOSE,smoothstep(0,0.26,progress))
		point = point.lerp(TAKEOFF,smoothstep(0.65,1,progress))
	else:
		for i in range(1,5):
			var q := game.flight(maxf(0,seconds-0.09*i))
			c.draw_circle(q,5-i,Color("fff7b2"))
	butterfly(c,point,clock,49,progress>0.25 and progress<0.68)

static func finale(c: CanvasItem, key: String, clock: float, age: float, origin: Vector2, gold: bool) -> void:
	if age>1.55: return
	if key=="bow":
		var u := smoothstep(0,1.55,age)
		butterfly(c,TAKEOFF+Vector2(sin(u*TAU)*34+157*u,-105*u),clock)
	if gold:
		for i in 6:
			var t := (age-i*0.065)/1.12
			if t<0 or t>1: continue
			var to := Vector2(34+i*66,310)
			var pos := (origin+Vector2((i-2.5)*17,-39)).lerp(to,t)-Vector2(0,sin(t*PI)*(105+18*sin(4*i)))
			if key=="roll": prop(c,pos,3,30*(1-t*t))
			else: butterfly(c,pos,clock+i*0.11,36*(1-t*t))
