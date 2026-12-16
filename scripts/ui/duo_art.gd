extends RefCounted

const Pair := preload("res://scripts/systems/duo_adventure.gd")
const GREEN := Color("255749")
const GOLD := Color("ffdb75")
const CREAM := Color("fff3cf")
const ORANGE := Color("ce6846")
const WOOD := Color("80523d")

# Positions in fractions of the yard. Keep the two actors separate from
# the objects on the grass, so paths and jumps can be played from either side.
static func actors(a: Pair) -> Dictionary:
	var g := Vector2(0.23,0.78)
	var f := Vector2(0.77,0.78)
	var t := a.age
	var u := a.fraction()
	var doing := a.effect > 0
	var arc := sin(u * PI)
	var size := 1.0
	var pup := "tail_wag_stand"
	var other := "stand"
	var left := false
	var right := false
	var move := a.action
	if a.kind == "dance":
		other = move if move != "help" else "sit"
		var beat := 0.015 * sin(a.elapsed * TAU / (0.62 * a.pace))
		f.y += beat
		g.y += beat
		if doing:
			pup = {"bow":"play_bow","paw":"give_paw","spin":"spin"}.get(move,"idle")
			if move == "spin":
				f.x += 0.055 * sin(u*TAU)
				right = u > 0.25 and u < 0.75
	elif move in ["route","tag"]:
		var theta := t * (2.1 / a.pace)
		var d := 0.86 if a.lead else -0.86
		var mid := 0.68 if move == "tag" else 0.52
		var amplitude := 0.12 if move == "tag" else 0.07
		g = Vector2(0.5+0.32*sin(theta),mid + amplitude * cos(theta))
		f = Vector2(0.5+0.32*sin(theta-d),mid + amplitude * cos(theta-d))
		left = cos(theta) < 0
		right = cos(theta-d) > 0
		if doing and move == "route":
			g = g.lerp(a.mark(a.target),arc)
			g.y -= 0.1 * arc
		size = 0.65
		pup = "run"
		other = "run"
	elif move in ["pass","jump","under"]:
		size = 0.75
		if move == "pass":
			g.x += 0.15*u
			f.x -= 0.15*u
			pup = "walk"
			other = "run"
		else:
			var progress := 0.14 + (0.70*u if doing else 0.21*u)
			if a.lead or a.kind == "story" or (a.kind == "outing" and a.branch == 1):
				g.x = progress
				g.y = 0.8 - (arc*0.26 if move == "jump" and doing else 0.0)
				pup = "play_bow" if move == "under" and doing else "run"
			else: pup = "sit_down"
			if not a.lead or a.kind == "story" or (a.kind == "outing" and a.branch == 1):
				f.x = 1.0 - progress
				f.y = 0.62 - (arc*0.23 if move == "jump" and doing else 0.0)
				other = "bow" if move == "under" and doing else "run"
			else: other = "sit"
	elif move in ["track","dig","parcel","door"]:
		size = 0.65
		g.y = 0.54
		f.y = 0.54
		pup = "sniff" if move in ["track","dig"] else "walk"
		other = "sniff" if move in ["track","dig"] else "sit"
		if move == "track":
			f.x = lerpf(0.77, a.mark(a.target).x, minf(1, t*1.3))
		if move == "dig":
			g.x = clampf(a.mark(a.target).x-0.09,0.12,0.82)
			g.y = 0.72
			pup = "dig"
		elif doing:
			g = g.lerp(a.mark(a.target)-Vector2(0,0.08),arc)
			pup = "run"
	elif move in ["throw","catch"]:
		pup = "run" if move == "catch" else "play_bow"
		other = "run" if move == "throw" else "bow"
		if doing and move == "throw": f.y -= 0.26*arc
		if doing and move == "catch": g.y -= 0.22*arc
	elif move == "hello":
		g.x = 0.24 + minf(1,t)*0.13
		f.x = 1-g.x
		pup = "sniff"
		other = "sniff"
	elif move in ["ball","star"]:
		var dir := sin(t*2.7)
		var step := sin(t*5.4)
		g.x = 0.23 + 0.08 * dir
		f.x = 0.77 + 0.08 * dir
		g.y -= 0.10 * maxf(0, -step)
		f.y -= 0.10 * maxf(0, step)
		pup = "run"
		other = "run"
	elif move == "tug":
		g.x += 0.04*sin(t*7)
		f.x += 0.04*sin(t*7)
		pup = "play_bow"
		other = "bow"
	elif move in ["nap","lie"]:
		g.x = 0.35
		f.x = 0.65
		pup = "lie_down"
		other = "lie"
	elif move in ["hold","sit","watch"]:
		pup = "sit_down"
		other = "sit"
		if a.guest == "cat": f.x -= 0.14*minf(1,t*0.75)
	elif move == "pet":
		pup = "tail_wag_sit"
		other = "joy"
	elif move == "paw":
		pup = "give_paw"
		other = "paw"
	elif move in ["bow","invite"]:
		other = "bow"
		if t > 0.7 or doing: pup = "play_bow"
	elif move in ["help","fork"]:
		pup = "head_tilt_stand"
		other = "sit"
	elif move in ["return","open"]:
		pup = "sniff"
		other = "bow"
	return {"g":g,"f":f,"clip":pup,"pose":other,"scale":size,"left":left,"right":right}

static func _star(c: Node2D, at: Vector2, radius: float) -> void:
	var shape := PackedVector2Array()
	for i in 10: shape.append(at+Vector2.from_angle(-PI/2+i*PI/5)*radius*(0.5 if i%2 else 1.0))
	c.draw_colored_polygon(shape,GOLD)
	shape.append(shape[0])
	c.draw_polyline(shape,WOOD,2,true)

static func _box(c: Node2D, at: Vector2, radius: float) -> void:
	var r := Vector2(radius,radius*0.8)
	c.draw_rect(Rect2(at-r,r*2),WOOD)
	c.draw_rect(Rect2(at-r+Vector2(2,2),r*2-Vector2(4,4)),Color("eca767"))
	c.draw_rect(Rect2(at-Vector2(3,r.y),Vector2(6,r.y*2)),CREAM)

static func _disc(c: Node2D, at: Vector2) -> void:
	c.draw_set_transform(at,0,Vector2(1,0.43))
	c.draw_circle(Vector2.ZERO,18,GREEN)
	c.draw_circle(Vector2(0,-4),17,Color("3aadaf"))
	c.draw_arc(Vector2(0,-4),12,0,TAU,24,CREAM,2,true)
	c.draw_set_transform(Vector2.ZERO)

static func _heart(c: Node2D, at: Vector2) -> void:
	for d in [-5,5]: c.draw_circle(at+Vector2(d,0),6,Color("da6455"))
	c.draw_colored_polygon(PackedVector2Array([at+Vector2(-11,1),at+Vector2(11,1),at+Vector2(0,13)]),Color("da6455"))

static func props(field: Control, a: Pair) -> void:
	var c: Node2D = field.front
	var s := field.size
	var active := a.effect > 0
	var u := a.fraction()
	var arc := sin(PI*u)
	var t := a.age
	var op := a.action
	if a.kind == "dance":
		for i in 4:
			var at := Vector2(s.x*0.5+(i-1.5)*32, s.y*0.19)
			var on := i == posmod(a.beat,4)
			c.draw_circle(at,10 if on else 6,GREEN)
			c.draw_circle(at,8 if on else 4,GOLD if on else CREAM)
			if on: field._ring(at,13.0+2.0*sin(t*10))
	if op in ["jump","under","pass","catch","hold"] and not active:
		var at := Vector2(s.x*0.2,s.y*0.19)
		c.draw_line(at,at+Vector2(s.x*0.6,0),CREAM,11,true)
		c.draw_line(at+Vector2(s.x*0.6*(0.97 if op=="hold" else 0.56),0),at+Vector2(s.x*0.6,0),GREEN,11,true)
		c.draw_circle(at+Vector2(s.x*0.6*u,0),9,WOOD)
		c.draw_circle(at+Vector2(s.x*0.6*u,0),7,GOLD if a.ready() else CREAM)
	if op in ["jump","under"]:
		var at := Vector2(s.x*0.5,s.y*0.78)
		var h := 28 if op=="jump" else 43
		for d in [-12,12]:
			c.draw_line(at+Vector2(d,6),at+Vector2(d,-h-5),WOOD,5)
		c.draw_line(at+Vector2(-18,-h),at+Vector2(18,-h),ORANGE,6)
		for d in [-10,2,14]: c.draw_rect(Rect2(at+Vector2(d,-h-3),Vector2(5,6)),CREAM)
	if op == "pass":
		var pos: Vector2 = field.pup.position.lerp(field.guest.position, u if active else 0.12)
		c.draw_line(pos-Vector2(9,15),pos+Vector2(10,-21),WOOD,9,true)
		c.draw_line(pos-Vector2(9,15),pos+Vector2(10,-21),GOLD,5,true)
	if op == "throw":
		var start := a.throw_from*s
		var end := a.goal()*s
		field._ring(end,23)
		c.draw_dashed_line(start,end,CREAM,3,7)
		var pos := start.lerp(end,u)-Vector2(0,arc*0.18*s.y) if active else (a.current*s if a.down else start)
		_disc(c,pos)
	if op == "catch":
		var pos := Vector2(0.78,0.53).lerp(Vector2(0.24,0.66),u)*s-Vector2(0,arc*0.23*s.y)
		field._ring(s*Vector2(0.32,0.57),23)
		if a.kind == "disc": _disc(c,pos)
		else: field._ball(pos)
	if op == "track":
		for i in 3:
			var at := a.mark(i)*s
			c.draw_circle(at,18,Color("85964b"))
			if i==a.target and (a.calm or a.friendly or a.guest=="bruno" or fmod(t,1.9)<1.0):
				field._paw(at+Vector2(0,3),CREAM)
				for k in 3: c.draw_circle(at-Vector2(3*sin(t*4+k*3),24+6*k),2,GOLD)
			else:
				c.draw_line(at-Vector2(7,6),at+Vector2(8,4),WOOD,4)
				c.draw_line(at-Vector2(3,3),at+Vector2(3,-7),WOOD,3)
	if op == "dig":
		var at := a.mark(a.target)*s
		c.draw_set_transform(at,0,Vector2(1.0,0.47))
		c.draw_circle(Vector2.ZERO,29,WOOD)
		c.draw_circle(Vector2(0,-5),25,Color("b98249"))
		c.draw_set_transform(Vector2.ZERO)
		for i in 3:
			c.draw_circle(at+Vector2((i-1)*11,19),4,GOLD if a.taps>i else CREAM)
		if active:
			if a.guest == "figa" and a.kind == "story": field._ball(at-Vector2(0,25*arc))
			elif a.guest == "post": _key(c,at-Vector2(0,30*arc))
			else: _star(c,at-Vector2(0,30*arc),15)
	if op in ["parcel","door"]:
		if op=="parcel" or a.calm or a.friendly or t<1.6 or a.mistakes>0:
			field._stamp(s*Vector2(0.5,0.22),a.stamp)
		for i in 3:
			var at := a.mark(i)*s
			if op=="door":
				c.draw_rect(Rect2(at-Vector2(25,27),Vector2(50,52)),WOOD)
				c.draw_rect(Rect2(at-Vector2(21,24),Vector2(42,47)),Color("e99764"))
				c.draw_colored_polygon(PackedVector2Array([at+Vector2(-32,-22),at+Vector2(0,-43),at+Vector2(32,-22)]),GREEN)
			else: _box(c,at,27)
			field._stamp(at,a.signs[i])
			if active and i==a.target: field._ring(at,25)
	if op == "route":
		for i in 3:
			var at := a.mark(i)*s
			if i==a.target:
				field._ring(at,19)
				field._paw(at,GREEN)
			else:
				for x in [-12,12,0]:
					c.draw_circle(at+Vector2(x, -10 if x==0 else 0),13,GREEN)
					c.draw_circle(at+Vector2(x, -14 if x==0 else -4),10,Color("789f48"))
	if a.kind == "outing" and a.guest == "cat" and a.slot == 0:
		_yarn(c,s*Vector2(lerpf(0.7,0.44,minf(1,t/1.4)),0.78))
	if op == "return":
		var at := Vector2(0.34+(0.32*u if active else 0.0),0.77)*s
		if a.guest == "cat": _yarn(c,at)
		else: field._ball(at)
	if op == "open":
		_box(c,s*Vector2(0.5,0.76),22)
		if active: _star(c,s*Vector2(0.5,0.6-arc*0.15),19)
	if op == "watch":
		var at := s*Vector2(0.5+0.20*sin(t*2),0.37+0.06*cos(t*5))
		for d in [-1,1]:
			c.draw_circle(at+Vector2(d*(4+2*sin(t*10)),-3),6,ORANGE)
			c.draw_circle(at+Vector2(d*4,4),4,GOLD)
		c.draw_line(at+Vector2(0,5),at-Vector2(0,8),WOOD,3)
	if op == "pet": _heart(c,field.pup.position-Vector2(0,field.height_unit))
	if op in ["ball","star"]:
		var pos := s*Vector2(0.5+0.19*sin(t*2.7),0.66-0.27*absf(cos(t*2.7)))
		if t < 0.8: pos = (s*Vector2(a.toy_x,0.15)).lerp(pos, t/0.8)
		if op == "ball": field._ball(pos)
		else: _star(c,pos,17)
	if op == "tug":
		var p: Vector2 = field.pup.transform * field.pup.ball_grip_point()
		var q: Vector2 = field.guest.position - Vector2(0.57,0.18)*field.height_unit
		c.draw_line(p,q,WOOD,8,true)
		c.draw_line(p,q,CREAM,4,true)
		c.draw_circle(p.lerp(q,0.5),6,ORANGE)

static func _key(c: Node2D, at: Vector2) -> void:
	for color in [WOOD,GOLD]:
		var w := 7 if color == WOOD else 4
		c.draw_arc(at-Vector2(9,0),7,0,TAU,24,color,w,true)
		c.draw_line(at-Vector2(2,0),at+Vector2(14,0),color,w)
		for x in [5,11]: c.draw_line(at+Vector2(x,0),at+Vector2(x,7),color,w)

static func _yarn(c: Node2D, at: Vector2) -> void:
	c.draw_polyline(PackedVector2Array([at,at+Vector2(17,11),at+Vector2(25,6),at+Vector2(30,10)]),ORANGE,3,true)
	c.draw_circle(at,13,WOOD)
	c.draw_circle(at,11,Color("d77777"))
	for y in [-5,0,5]: c.draw_line(at+Vector2(-7,4+y),at+Vector2(7,-4+y),CREAM,2,true)

static func souvenir(field: Control, a: Pair) -> void:
	var c: Node2D = field.front
	var at := field.size * Vector2(0.5,0.70)
	match a.kind:
		"roam": props(field,a)
		"disc": _disc(c,at)
		"dig": _star(c,at,18)
		"mail": _box(c,at,21)
		"baton":
			c.draw_line(at-Vector2(10,-10),at+Vector2(10,-10),WOOD,10,true)
			c.draw_line(at-Vector2(10,-10),at+Vector2(10,-10),GOLD,6,true)
		"chase": field._paw(at,GREEN)
		"dance":
			for i in [-1,1]:
				var p := at + Vector2(8*i,5*i)
				c.draw_circle(p,5,GREEN)
				c.draw_line(p+Vector2(4,0),p+Vector2(4,-16),GREEN,3)
		"outing":
			if a.guest == "cat" and a.branch == 0: _yarn(c,at)
			elif a.guest == "bruno" or a.guest == "post": _star(c,at,17)
			elif a.guest == "figa": field._ball(at)
			else: _heart(c,at)
		"story":
			match a.guest:
				"figa":
					if a.chapter==0: field._paw(at,GREEN)
					else: field._ball(at)
				"bruno":
					if a.chapter==2: _star(c,at,18)
					else: field._paw(at,GREEN)
				"post":
					if a.chapter==2: _star(c,at,21)
					elif a.chapter==1: _key(c,at)
					else: _box(c,at,21)
				"cat":
					if a.chapter==1: _yarn(c,at)
				"luna":
					if a.chapter==1: field._ball(at)
