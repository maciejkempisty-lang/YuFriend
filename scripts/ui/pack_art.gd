extends RefCounted

const Trio := preload("res://scripts/systems/pack_round.gd")
const Duo := preload("res://scripts/ui/duo_art.gd")
const GOLD := Color("ffdb75")
const INK := Color("245346")
const CREAM := Color("fff3cf")
const WOOD := Color("81442d")
const RED := Color("c95940")
const MINT := Color("8debab")
const PUP := {"joy":"tail_wag_stand","sniff":"sniff","bow":"play_bow","paw":"give_paw","sit":"sit_down","lie":"lie_down","run":"run","spin":"spin","shake":"shake","bark":"bark_stand","wait":"head_tilt_stand"}

static func layout(a: Trio, t: float, result: bool) -> Dictionary:
	var points := Trio.LINE.duplicate()
	var poses := ["joy","stand","stand"]
	var faces := [true,false,false]
	var u := a.fraction()
	var doing := a.effect > 0
	var arc := sin(u*PI) if doing else 0.0
	var move := a.action
	if result and not a.free_mode:
		for i in 3:
			points[i] = Vector2(0.22+0.28*i,0.68+0.04*(i%2))
			poses[i] = "lie" if a.rested else "joy"
	elif a.free_mode:
		for i in 3:
			var phase := t * 1.65 + TAU * posmod(i-a.leader,3)/3.0
			points[i].y += 0.12
			match move:
				"tag":
					points[i] = Vector2(0.50+0.34*sin(phase),0.66+0.20*cos(phase))
					faces[i] = cos(phase)>0
					poses[i] = "run"
				"invite":
					poses[i] = "bow" if i == a.leader else "wait"
					points[i].y -= maxf(0,sin(a.age*5-i*0.6))*0.06
				"ball":
					poses[i] = "run"
					points[i].x += 0.05*sin(t*4)
					points[i].y -= 0.12*maxf(0,cos(t*3.4-TAU*i/3.0))
				"rest":
					poses[i] = "lie"
					points[i].x = lerpf(points[i].x,0.5,0.22)
				"sniff":
					points[i].x += 0.06*sin(phase)
					poses[i] = "sniff"
				"sneeze": poses[i] = "shake" if i == 0 else "bow"
				"pet": poses[i] = "paw" if a.actor == i else "sit"
				"stay","observe":
					if i == 0:
						poses[i] = "sit" if move == "stay" else "wait"
					else:
						faces[i] = i == 1
						var phase_ball := cos(t*3.2)*(1 if i == 1 else -1)
						poses[i] = "bow" if phase_ball > 0 else "joy"
						points[i].x += 0.025*sin(t*3.2)
				"come":
					points[i].y = lerpf(0.53,0.84,minf(1,a.age))
					poses[i] = "run" if a.age<1 else "sit"
				"fetch","drop": poses[i] = "sniff" if i == 0 else "bow"
				"together":
					poses[i] = "run"
					points[i].y -= absf(sin(a.age*PI))*0.20
	elif a.kind == "triangle":
		points = Trio.VERTICES.duplicate()
		poses[a.target] = "paw"
		poses[a.from] = "bow"
		faces[a.from] = a.target > a.from
		if doing and move == "pass": points[a.target].y -= arc*0.12
	elif a.kind == "course":
		var lane := a.actor
		for i in 3:
			points[i].y += 0.12
			poses[i] = "sit"
		if move == "together":
			for i in 3:
				poses[i] = "run" if doing else "bow"
				points[i].y -= arc * 0.26
		else:
			var d := 1 if lane < 2 else -1
			faces[lane] = d == 1
			poses[lane] = "bow" if move == "duck" else "run"
			points[lane].x += 0.19*u*d if doing else -0.035*absf(sin(t*5))
			if move == "jump": points[lane].y -= 0.27*arc
			if move == "turn": points[lane].y += 0.11*sin(u*TAU) if doing else 0.0
	elif a.kind == "band":
		var which := -1
		if a.show >= 0: which = a.rhythm[a.show]
		elif a.echo > 0: which = a.rhythm[a.echo-1]
		if which >= 0:
			poses[which] = ["paw","bark","spin"][which]
			points[which].y -= 0.06*absf(sin(t*7))
			if which == 2: faces[which] = sin(t*9)>0
	elif a.kind == "blanket":
		for i in 3:
			poses[i] = "run" if doing else "bow"
			points[i].x += sin(t*3)*0.024
			if i != 1: points[i].y += (1 if i == 2 else -1)*tilt(a)
	elif move in ["track","basket","place"]:
		poses[a.actor] = "sniff"
		var pos := a.target if move == "basket" else a.stamps.find(a.target)
		if doing: points[a.actor] = points[a.actor].lerp(Vector2((pos+0.5)/3,0.81),arc)
		else: points[a.actor].y += 0.025*sin(t*5)
	if not result and not a.free_mode:
		if move in ["stay","rest"]: poses[0] = "sit" if move == "stay" else "lie"
		if move in ["come","fetch","drop"]:
			poses[0] = "run" if move != "drop" else "sniff"
			if doing: points[0].y += arc*0.15
	return {"points":points,"poses":poses,"faces":faces,"clip":PUP.get(poses[0],"tail_wag_stand")}

static func tilt(a: Trio) -> float:
	if a.action != "balance" or a.finished: return 0
	var value := 0.08 * (1 if a.target == 1 else -1)
	if a.held and (a.origin.x < 0.5) == (a.target == 0):
		value *= clampf(1 - (a.origin.y-a.pointer.y)*5,0,1)
	return value * (1.0-a.fraction() if a.effect > 0 else 1.0)

static func _rug(c: Node2D, p: Vector2, width: float, angle: float) -> void:
	c.draw_set_transform(p,angle)
	var corner := Vector2(-width*0.5,-13)
	c.draw_rect(Rect2(corner-Vector2(2,2),Vector2(width+4,30)),WOOD)
	c.draw_rect(Rect2(corner,Vector2(width,26)),CREAM)
	for i in range(0,int(width)-4,14):
		c.draw_rect(Rect2(corner+Vector2(i,0),Vector2(6,26)),Color("e99173"))
	for j in [3,16]: c.draw_rect(Rect2(corner+Vector2(0,j),Vector2(width,6)),Color("be40378c"))
	c.draw_set_transform(Vector2.ZERO)

static func _basket(c: Node2D, at: Vector2) -> void:
	c.draw_arc(at-Vector2(0,7),10,PI,TAU,20,WOOD,4,true)
	c.draw_rect(Rect2(at-Vector2(15,9),Vector2(30,18)),WOOD)
	c.draw_rect(Rect2(at-Vector2(13,7),Vector2(26,14)),Color("eda658"))
	c.draw_line(at-Vector2(13,0),at+Vector2(13,0),WOOD,2)
	for x in [-7,6]: c.draw_line(at+Vector2(x,-7),at+Vector2(x,7),WOOD,2)

static func props(f: Control, a: Trio, result: bool) -> void:
	var c: Node2D = f.front
	var s := f.size
	var t: float = f.pulse
	var u := a.fraction()
	var moving := a.effect > 0
	var arc := sin(u*PI) if moving else 0.0
	var here: Array[Vector2] = [f.pup.position,f.guest.position,f.buddy.position]
	var op := a.action
	if result and not a.free_mode:
		var centre := s*Vector2(0.50,0.84)
		match a.kind:
			"triangle": f._ball(centre)
			"blanket","picnic":
				_rug(c,centre,s.x*0.55,0)
				if a.kind == "picnic": _basket(c,centre)
				else:
					for i in 3: f._item(centre+Vector2((i-1)*35,-4),i)
			"band":
				for i in 3: _note(c,here[i]+Vector2(0,18),i)
			_: Duo._star(c,centre,15)
		if f.run.saved:
			for i in 3: Duo._heart(c,Vector2(here[i].x,s.y*0.18+sin(t*3+i)*3))
		return
	if a.free_mode:
		match op:
			"ball":
				var seg := t*1.6
				var idx := int(seg)%3
				var progress := fposmod(seg,1)
				f._ball(here[idx].lerp(here[(idx+1)%3],progress)-Vector2(0,12+s.y*0.28*sin(PI*progress)))
			"stay","observe":
				var progress := 0.5-0.5*cos(t*3.2)
				f._ball(here[1].lerp(here[2],progress)+Vector2(0,8-0.18*s.y*sin(progress*PI)))
			"pet": Duo._heart(c,here[a.actor]-Vector2(0,f.height_unit+10))
			"fetch","drop":
				var point := here[0]+Vector2(18,0)
				f._ball(point.lerp(s*Vector2(0.5,0.82),clampf(a.age/1.6,0,1) if op=="drop" else 1-clampf(a.age/1.6,0,1)))
			"invite": f._paw(here[a.leader]-Vector2(0,f.height_unit+10),GOLD)
			"sniff":
				for i in 3: f._paw(Vector2(0.24+i*0.24,0.87)*s,INK,0.7)
			"sneeze":
				for i in 4: c.draw_circle(here[0]+Vector2(28+4*i,-11-4*i),3,CREAM)
		return
	if not a.calm and op in ["jump","duck","turn","together","balance","pass"] and not moving:
		var base := s*Vector2(0.17,0.10)
		var bar := Vector2(s.x*0.66,0)
		c.draw_line(base,base+bar,INK,10)
		c.draw_line(base+bar*0.46,base+bar,MINT,6)
		c.draw_circle(base+bar*u,6,GOLD)
	if a.kind == "triangle":
		var p := a.ball_origin()*s
		if op == "pass":
			var goal: Vector2 = here[a.target]
			if moving: p = p.lerp(goal,u)-Vector2(0,arc*s.y*0.28)
			else:
				var at := goal+Vector2(0,0.075*s.y)
				f._ring(at,15+2*sin(t*5))
				f._paw(at+Vector2(0,3),GOLD,0.9)
				if a.held and a.origin.distance_to(a.ball_origin()) < 0.18: p = a.pointer*s
		f._ball(p)
	if op in ["track","place","basket"]:
		if op == "track":
			var mark := Vector2(s.x*0.5,s.y*0.15)
			if a.calm or a.age < 2 or "bruno" in a.dogs or a.mistakes > 0: f._stamp(mark,a.target)
			f._paw(here[a.actor]+Vector2(0,6),INK,0.7)
		for i in 3:
			var at := Vector2((i+0.5)/3.0,0.82)*s
			if op == "track": f._stamp(at,a.stamps[i])
			if op == "basket":
				if i == a.target: _basket(c,at-Vector2(0,10))
				for dx in [-11,0,11]: c.draw_circle(at+Vector2(dx,0),12,Color("48774a"))
				if i == a.target and moving: _basket(c,at-Vector2(0,25*arc))
			if op == "place":
				f._ring(at,18)
				f._item(at-Vector2(0,24*arc if a.stamps[i] == a.target else 0),a.stamps[i])
	if a.kind == "course":
		for i in 3:
			if op != "together" and i != a.actor: continue
			var x: float = (Trio.LINE[i].x + (0.10 if i < 2 else -0.10))*s.x
			var y := 0.79*s.y
			for dx in [-12,12]:
				var top := y - (45 if op=="duck" else 26)
				c.draw_line(Vector2(x+dx,y),Vector2(x+dx,top),WOOD,6)
				c.draw_line(Vector2(x+dx,y-3),Vector2(x+dx,top),CREAM,3)
			if op != "turn":
				var bar := y-(40 if op=="duck" else 12)
				c.draw_line(Vector2(x-16,bar),Vector2(x+16,bar),RED,6)
			else:
				c.draw_polyline(PackedVector2Array([Vector2(x-20,y),Vector2(x,y-12),Vector2(x+20,y)]),GOLD,3,true)
			f._paw(Vector2(Trio.LINE[i].x*s.x,0.89*s.y),INK)
	if a.kind == "band":
		for i in 3:
			var at := Vector2((i+0.5)/3.0,0.82)*s
			if a.show >= 0 and a.rhythm[a.show]==i: f._ring(at,21+2*sin(t*6))
			_note(c,at,i)
		for i in a.rhythm.size():
			var p := Vector2(s.x/2+(i-(a.rhythm.size()-1)*0.5)*27,s.y*0.15)
			c.draw_circle(p,11,INK)
			if i==a.show or (a.show<0 and (a.calm or i<a.echo)):
				f._paw(p+Vector2(0,3),[GOLD,MINT,Color("ff9880")][a.rhythm[i]],0.75)
	if a.kind == "blanket":
		var pos := Vector2(0.5,0.79)*s
		var angle := atan2(tilt(a)*s.y,s.x*0.31)
		_rug(c,pos,s.x*0.64,angle)
		for i in 3:
			var p := pos + Vector2(0.1*s.x*(i-1)+s.x*tilt(a),-9).rotated(angle)
			f._item(p,i)
		if op == "balance":
			var at := pos+Vector2(s.x*(-0.3 if a.target==0 else 0.3),0).rotated(angle)
			f._ring(at,16)
			f._paw(at+Vector2(0,2),GOLD,0.8)
	if a.kind == "picnic" and op not in ["basket","place"]:
		var span := 0.4
		if op == "spread":
			span = maxf(0.07,0.40*u if moving else (clampf(a.pointer.x-0.30,0,0.40) if a.held else 0.0))
		if op != "fetch": _rug(c,s*Vector2(0.3+span*0.5,0.81),s.x*span,0)
		if op == "spread":
			f._paw(Trio.START*s,INK)
			f._ring(Trio.END*s,18)
		else: _basket(c,Vector2(0.50-0.25*arc,0.81)*s)

static func _note(c: Node2D, at: Vector2, id: int) -> void:
	c.draw_circle(at,15,INK)
	var col: Color = [GOLD,MINT,Color("ff9880")][id]
	c.draw_circle(at+Vector2(-3,4),5,col)
	c.draw_line(at+Vector2(1,4),at+Vector2(1,-8),col,3)
	c.draw_line(at+Vector2(1,-8),at+Vector2(8,-5),col,3)
