extends RefCounted

const A := preload("res://scripts/systems/yard_adventure.gd")
const Course := preload("res://scripts/systems/course_design.gd")
const Pack := preload("res://scripts/ui/pack_art.gd")
const INK := Color("24493d")
const PAPER := Color("fff0ca")
const SUN := Color("ffc44c")
const RUST := Color("bd5939")
const BLUE := Color("4389aa")
const TOKENS := [Color("c6442a"),Color("12766d"),Color("664b96")]

static func layout(a: A,t: float,result: bool) -> Dictionary:
	var pts := a.FRIENDS.duplicate() if a.dogs.size()==4 else a.LINE.duplicate()
	var poses := ["joy","stand","stand","stand"]
	var faces := [true,true,false,false]
	var u := clampf(1.0-a.effect/0.85,0,1)
	var arc := sin(u*PI)
	if a.free_mode:
		for i in a.dogs.size():
			poses[i] = "sit" if a.watch_only and i==0 else "joy"
			if a.watch_only and i==0: continue
			match a.action:
				"pace":
					poses[i] = "run"
					pts[i].x += 0.07*sin(t*3-i)
					pts[i].y -= 0.045*absf(sin(t*6-i))
					faces[i] = cos(t*3-i)>0
				"copy":
					if a.age>0.22*posmod(i-a.leader,a.dogs.size()): poses[i] = ["bow","paw","sit","spin"][a.leader]
				"sniff": poses[i] = "sniff"
				"rest": poses[i] = "lie"
				"rope":
					poses[i] = "bow"
					pts[i].x += 0.022*sin(t*5)
				"ball": poses[i] = "paw" if a.leader==i else "bow"
	elif result:
		for i in 3: poses[i] = "joy"
	elif a.kind=="custom":
		var pos := Course.center(a.target)
		var prev := Course.center(a.track[a.index-1].cell) if a.index>0 else Vector2(0.06,0.93)
		pts[1-a.actor] = Vector2(0.86,0.20)
		pts[a.actor] = prev.lerp(pos,0.25+u*0.75 if a.effect>0 else 0.25)
		faces[a.actor] = pos.x>=prev.x
		poses[a.actor] = "run" if a.effect>0 else "bow"
		match a.action:
			"hurdle","ring","stand": pts[a.actor].y -= 0.16*arc
			"cone","slalom": pts[a.actor].x += sin(u*TAU)*0.07
			"mat": poses[a.actor] = "sit"
			"tube": poses[a.actor] = "lie"
		if a.mode=="race":
			var place := clampf(a.elapsed/a.rival_time*a.track.size(),0,a.track.size()-1)
			var n := int(place)
			pts[1] = Course.center(a.track[n].cell).lerp(Course.center(a.track[mini(n+1,a.track.size()-1)].cell),place-n)-Vector2(0.06,0.05)
			poses[1] = "run" if a.elapsed<a.rival_time else "sit"
	elif a.kind=="sneak":
		pts[0] = Vector2(0.13+0.72*a.progress,0.85)
		poses[0] = "run" if a.held else "bow"
		pts[a.actor] = Vector2(0.80,0.49)
		pts[3-a.actor] = Vector2(0.21,0.48)
		poses[a.actor] = "sit" if a.watching() else "sniff"
		faces[a.actor] = not a.watching()
	elif a.kind=="coach":
		poses[0] = a.action if a.training!="show" else "joy"
		poses[a.tutor] = a.mimic if a.mimic!="" and (a.training=="judge" or a.age>0.42) else "sit"
		poses[3-a.tutor] = "joy" if a.effect>0 else "sit"
		for i in 3:
			if poses[i]=="spin": faces[i] = sin(7*t)>0
	elif a.kind == "balloon":
		var progress := a.height_progress()
		var landing := a.landing_x()
		pts[a.from].x = lerpf(pts[a.from].x,landing,minf(1,progress*1.5))
		poses[a.from] = "paw" if a.ready() else "run"
		poses[a.target] = "run" if a.effect>0 else "paw"
		pts[a.target].y -= arc*0.085
		var distance := 0.09 if a.dogs[a.target]=="figa" else (0.02 if a.dogs[a.target]=="mika" and a.close_passes<2 else 0.05)
		pts[a.target].x += signf(a.from-a.target)*distance*(1-u if a.effect>0 else progress)
		for i in 3: faces[i] = i < a.target if i != a.target else i < a.from
	elif a.kind in ["detect","fort"]:
		for i in 3:
			pts[i].y = 0.42 if a.kind=="detect" else (0.32 if i==1 else 0.55)
			poses[i] = "sniff" if a.kind=="detect" else "sit"
			if a.kind=="detect" and i==a.guide: poses[i] = "paw"
			if a.kind=="detect" and i==0 and a.wrong_turn: poses[i] = "sniff"
			if a.action=="inside" and a.effect>0: pts[i] = pts[i].lerp(Vector2(0.37+i*0.13,0.66),u)
	else:
		poses[a.target] = "run" if a.effect>0 else "paw"
		pts[a.target].y -= arc*0.18
		for i in 3: faces[i] = i<2
	if not a.event.is_empty(): poses[0] = "wait"
	return {"points":pts,"poses":poses,"faces":faces,"clip":Pack.PUP.get(poses[0],"tail_wag_stand")}

static func _flag(c: Node2D, at: Vector2, text: String, color: Color) -> void:
	c.draw_circle(at,10,INK)
	c.draw_circle(at,8.5,color)
	c.draw_string(ThemeDB.fallback_font,at+Vector2(-9,4.5),text,HORIZONTAL_ALIGNMENT_CENTER,18,12,INK)

static func course(f: Control, items: Array, selected: int, editing: bool) -> void:
	var c: Node2D = f.front
	if editing:
		for i in 9:
			var center := Course.center(i)*f.size
			var dims := f.size*Vector2(0.30,0.26)
			c.draw_rect(Rect2(center-dims*0.5,dims),Color("fff3cb5c"))
			c.draw_rect(Rect2(center-dims*0.5,dims),Color("264e3978"),false,1)
			for axis in [Vector2.RIGHT,Vector2.DOWN]: c.draw_line(center-5*axis,center+5*axis,INK,2)
	for i in range(1,items.size()):
		c.draw_dashed_line(Course.center(items[i-1].cell)*f.size,Course.center(items[i].cell)*f.size,PAPER,2.4,6)
	for i in items.size():
		var at := Course.center(items[i].cell)*f.size
		var active := selected==i
		if active: f._ring(at,19+sin(f.pulse*5))
		c.draw_set_transform(at,0,Vector2.ONE*minf(1,f.size.y/181))
		match items[i].type:
			"hurdle":
				for x in [-15,12]:
					c.draw_rect(Rect2(x,-13,4,26),INK)
					c.draw_rect(Rect2(x+1,-12,2,24),PAPER)
				c.draw_rect(Rect2(-16,-4,32,7),RUST)
				for k in 3: c.draw_rect(Rect2(-14+10*k,-4,5,7),PAPER)
			"tube":
				c.draw_rect(Rect2(-12,-12,24,24),BLUE)
				for x in [-10,0,10]: c.draw_circle(Vector2(x,0),12,BLUE)
				c.draw_circle(Vector2(10,0),12,INK)
				c.draw_arc(Vector2(10,0),11,0,TAU,24,SUN,3)
			"ring":
				c.draw_arc(Vector2.ZERO,14,0,TAU,28,INK,7)
				c.draw_arc(Vector2.ZERO,14,0,TAU,28,SUN,4)
			"cone":
				c.draw_colored_polygon(PackedVector2Array([Vector2(-12,10),Vector2(0,-16),Vector2(12,10)]),RUST)
				c.draw_rect(Rect2(-6,-2,12,4),PAPER)
				c.draw_rect(Rect2(-14,9,28,4),INK)
			"slalom":
				for x in [-12,0,12]:
					var y: int = -14 if x==0 else -8
					c.draw_rect(Rect2(x-2,y,5,22),BLUE)
					c.draw_rect(Rect2(x-2,y,5,7),PAPER)
			"mat":
				c.draw_rect(Rect2(-17,-10,34,21),RUST)
				f._paw(Vector2(0,3),PAPER,0.85)
			"stand":
				c.draw_rect(Rect2(-16,-5,32,17),Color("8b5134"))
				c.draw_rect(Rect2(-19,-8,38,7),SUN)
		c.draw_set_transform(Vector2.ZERO)
		_flag(c,at+Vector2(21,-10),str(i+1),SUN if active else PAPER)

static func _pillow(c: Node2D, p: Vector2, shade: Color) -> void:
	c.draw_rect(Rect2(p-Vector2(15,9),Vector2(30,18)),INK)
	c.draw_rect(Rect2(p-Vector2(14,8),Vector2(28,15)),shade)
	c.draw_line(p-Vector2(10,6),p+Vector2(9,-6),PAPER,2)
	c.draw_circle(p,2,PAPER)

static func _fort(f: Control,a: A,result: bool) -> void:
	var c: Node2D = f.front
	var count := 4 if result else mini(4,a.index+int(a.effect>0))
	for i in count:
		var at: Vector2 = f.size*(A.BASE[i]+Vector2(a.shift,0))
		match i:
			0,1: _pillow(c,at,BLUE if i==0 else RUST)
			2:
				var base := at+Vector2(0,0.22*f.size.y)
				var offset := Vector2(f.size.x*0.19,0)
				c.draw_polyline(PackedVector2Array([base-offset,at,base+offset]),INK,14)
				c.draw_polyline(PackedVector2Array([base-offset,at,base+offset]),SUN,10)
				for k in [-1,1]:
					for n in range(1,4): c.draw_circle(at.lerp(base+offset*k,n*0.22),3,RUST)
			3: f._ball(at)
	if not result and a.action=="place" and a.effect<=0:
		f._ring(a.goal_pos()*f.size,18+sin(a.age*5))
		var at := (a.pointer if a.held else a.source())*f.size
		if a.index==3: f._ball(at)
		else: _pillow(c,at,[BLUE,RUST,SUN][a.index])

static func props(f: Control, a: A, result: bool) -> void:
	var c: Node2D = f.front
	var s := f.size
	var u := clampf(1.0-a.effect/0.85,0,1)
	var wave := sin(f.pulse*5.0)
	if a.kind=="fort":
		_fort(f,a,result)
		if a.event.is_empty(): return
	if result:
		for i in a.dogs.size():
			var points: Array = layout(a,f.pulse,true).points
			f._paw(s*points[i]+Vector2(0,12),PAPER,0.65)
		return
	if a.event!="":
		var pt := s*Vector2(0.50,0.22)
		if a.event in ["bush","cat"]:
			if a.event=="bush":
				for x in [-12,0,13]: c.draw_circle(pt+Vector2(x,0),14,INK)
			f._ball(pt+Vector2(8,5))
		elif a.event in a.dogs: f._paw(a.LINE[a.dogs.find(a.event)]*s-Vector2(0,60),SUN)
		return
	if a.free_mode:
		var pts := a.FRIENDS if a.dogs.size()==4 else a.LINE
		if not a.watch_only: f._paw(pts[a.leader]*s-Vector2(0,0.30*s.y),PAPER)
		if a.action=="ball":
			var i := 1 if a.watch_only else a.leader
			var next := 2 if a.watch_only else (i+1)%a.dogs.size()
			var at: Vector2 = pts[i].lerp(pts[next],0.5+0.45*sin(a.age*3))*s
			f._ball(a.pointer*s if a.held else at+Vector2(0,16))
		elif a.action=="rope":
			var l := s*Vector2(0.22,0.73)
			var r := s*Vector2(0.78,0.73)
			c.draw_polyline(PackedVector2Array([l,s*Vector2(0.5,0.79+0.03*wave),r]),RUST,6)
			for end in [l,r]: c.draw_circle(end,6,PAPER)
		elif a.action=="sniff":
			for i in 3: f._paw(s*Vector2(0.36+i*0.14,0.83),INK)
		elif a.action=="pace":
			for k in range(6): c.draw_rect(Rect2(s.x*0.88,s.y*0.61+k*9,8,9),PAPER if k%2==0 else INK)
		return
	if a.kind=="custom":
		course(f,a.track,a.index,false)
		return
	match a.action:
		"waterjet","balloon":
			var target: Vector2 = a.LINE[a.target]*s
			f._paw(target-Vector2(0,0.30*s.y),PAPER if a.ready() else SUN)
			if a.action=="waterjet":
				var start := s*Vector2(0.5,0.92)
				var end := a.water*s if a.held else (target-Vector2(0,0.25*s.y) if a.effect>0 else start-Vector2(0,24))
				for i in 14:
					var v := i/14.0
					var pt := start.lerp(end,v)-Vector2(0,sin(v*PI)*0.25*s.y)
					c.draw_circle(pt,4,BLUE)
					c.draw_circle(pt-Vector2(0,2),2,Color("98efff"))
				var drop := Vector2(target.x,s.y*0.18+wave*4)
				c.draw_circle(drop,10,BLUE)
				c.draw_circle(drop-Vector2(3,3),4,PAPER)
			else:
				var progress := a.height_progress()
				var pt := Vector2(lerpf(a.LINE[a.from].x,a.landing_x(),progress)*s.x, s.y*(0.105+0.34*progress*progress))
				if a.effect>0:
					pt = pt.lerp(Vector2(target.x,s.y*0.105),u) - Vector2(0,0.1*s.y*sin(u*PI))
				var foot := Vector2(pt.x,s.y*0.73)
				c.draw_line(foot-Vector2(7+progress*13,0),foot+Vector2(7+progress*13,0),Color("2a443e99"),5)
				if a.ready() and a.effect<=0:
					f._ring(pt,20+wave)
					c.draw_line(foot-Vector2(9,8),foot+Vector2(9,-8),PAPER,3)
				if "bruno" in a.dogs and a.effect<=0:
					var src: Vector2 = a.LINE[a.dogs.find("bruno")]*s
					c.draw_dashed_line(src+Vector2(0,18),target-Vector2(0,27),PAPER,2,6)
				c.draw_line(pt,pt+Vector2(3,25),PAPER,2)
				c.draw_circle(pt,16,RUST)
				c.draw_circle(pt,14,Color("fb8165"))
				c.draw_circle(pt-Vector2(5,6),4,PAPER)
		"sneak":
			f._ball(s*Vector2(0.85,0.84))
			c.draw_dashed_line(s*Vector2(0.14,0.9),s*Vector2(0.85,0.9),PAPER,2,5)
			_flag(c,s*Vector2(0.80,0.16),"!" if a.watching() else "›",SUN if a.watching() else Color("8bebaf"))
		"trace","identify":
			if a.action=="identify":
				for i in 3:
					var token := Vector2(a.LINE[i].x*s.x,s.y*0.48)
					_track_mark(f,c,token,a.mark_at(i))
			for i in range(mini(4,a.index)+1):
				var pt: Vector2 = a.track[i]*s
				if i>0: c.draw_line(a.track[i-1]*s,pt,PAPER,3)
				if i==a.index: f._ring(pt,17+2*wave)
				_track_mark(f,c,pt,a.mark_at(a.clue_color))
			if a.index<4:
				var fork := a.forks[a.index]*s
				var next: Vector2 = a.track[a.index+1]*s
				if a.index == 2 and a.rabbit_listens:
					var here := Vector2(s.x*0.50,s.y*0.44)
					var cel := 2 if next.y < fork.y else 4
					var strip := preload("res://assets/sprites/bobik/bobik.png")
					var side := strip.get_height()
					c.draw_texture_rect_region(strip, Rect2(here-Vector2(16,16),Vector2(32,32)),Rect2(cel*side,0,side,side))
				for option in [fork,next]:
					c.draw_dashed_line(s*a.track[a.index],option,Color("fff0caab"),2,3)
				_track_mark(f,c,next,a.mark_at(a.clue_color))
				_track_mark(f,c,fork,a.mark_at((a.clue_color+1+a.index%2)%3))
				if a.wrong_turn: f._ring(a.track[a.index]*s,21+wave)
				if a.held: c.draw_line(s*a.track[a.index],a.pointer*s,PAPER,3)
		_:
			if a.kind=="coach":
				var who := 0 if a.training=="show" else a.tutor
				f._paw(a.LINE[who]*s-Vector2(0,0.33*s.y),PAPER)

# Lower the horizon on fields with a touch grid. All nine cells and paws
# need real ground even on phones where the backdrop is cropped vertically.
static func lawn(f: Control, texture: Texture2D, original: Vector2, crop: Vector2, grid: bool) -> void:
	var size := f.size
	var y := floorf(size.y*(0.12 if grid else 0.255))
	var src := Rect2((original-crop)/2,crop)
	src.position.y += crop.y*0.53 - y*crop.x/size.x
	src.size.y = y*crop.x/size.x
	f.draw_texture_rect_region(texture,Rect2(0,0,size.x,y),src)
	var top := Color("aec372")
	var bottom := Color("c4d987")
	for i in 16:
		var h := (size.y-y)/16
		f.draw_rect(Rect2(0,y+h*i,size.x,h+1),top.lerp(bottom,i/15.0))
	for i in 55:
		var p := Vector2(fposmod(59*i+17,size.x),y+fposmod(29*i+7,size.y-y)).floor()
		var tint := Color("91b36587") if i%2==0 else Color("e1eaa878")
		f.draw_rect(Rect2(p,Vector2(4,2)),tint)
		f.draw_rect(Rect2(p+Vector2(4,-2),Vector2(2,2)),tint)
	for i in 3:
		f.draw_rect(Rect2(0,y+i*2,size.x,2),Color("66824275").lerp(Color.TRANSPARENT,i/3.0))
	for i in 8:
		var pos := Vector2(6+fposmod(i*43,size.x-10),size.y-5-i%3)
		f.draw_rect(Rect2(pos,Vector2(6,5)),Color("77974b"))
		f.draw_rect(Rect2(pos+Vector2(2,-3),Vector2(2,3)),PAPER if i%3==0 else Color("87a74d"))

static func _track_mark(f, c: Node2D, pt: Vector2, symbol: int) -> void:
	c.draw_circle(pt,13,PAPER)
	f._paw(pt+Vector2(-1,2),TOKENS[symbol],0.84)
	var at := pt + Vector2(10,-10)
	c.draw_circle(at,10,INK)
	match symbol:
		0: c.draw_arc(at,5,0,TAU,18,Color.WHITE,2)
		1: c.draw_colored_polygon(PackedVector2Array([at+Vector2(-6,4),at+Vector2(6,4),at-Vector2(0,6)]),Color.WHITE)
		2: c.draw_line(at-Vector2(6,0),at+Vector2(6,0),Color.WHITE,3)
