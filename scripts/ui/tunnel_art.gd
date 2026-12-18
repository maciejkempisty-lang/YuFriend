extends RefCounted

# A square play area, scaled with the card. The fabric is behind both
# animals. The ball passes under its rim for the middle part of a roll.
const RUG := preload("res://assets/art/home/dywan.png")
const SIDE := 400.0
const DARK := Color("3c3048")
const SEA := Color("146e64")
const CREAM := Color("fff5d5")
static var fabric: Texture2D
static var ball: Texture2D

static func _tube() -> Texture2D:
	if fabric: return fabric
	var img := Image.create_empty(79,60,false,Image.FORMAT_RGBA8)
	# Ribbed canvas, with folded binding and a shaded entrance.
	for y in 60:
		for x in 79:
			var u := x-24
			var v := y-31
			var d := Vector2(u,(v+1)*0.92).length()
			var back := Vector2(u-29,(v+5)*0.92).length()
			if mini(d,back)>23 and not (u>=0 and u<30 and v>=-25 and v<=19): continue
			var col := Color("493345")
			if d <= 21:
				col = Color("174c52")
				if d <= 19: col = Color("ffac56")
				if d <= 18: col = Color("ffdd87" if v < -4 else "f19749")
				if d <= 16: col = Color("9b4742")
				if d <= 15: col = Color("432e43")
				if d <= 13: col = Color("34283e")
				if d <= 14 and v>6: col = Color("634050" if v<10 else "93504a")
				if d >= 20 and v < -9: col = Color("46cac2")
			elif d > 23:
				var sy := v+1+int(clampf(u/29.0,0.0,1.0)*4)
				var curve := sqrt(maxf(0,23*23-(sy*0.92)*(sy*0.92)))
				var offset := roundi(u-curve)
				if (offset>=0 and offset<29 and abs(sy)<24 and back<22.5) or (u>=1 and u<30 and abs(sy)<23):
					col = Color("238f8b" if sy<7 else "19636b")
					if sy < -5: col = Color("43bfae")
					if sy < -16: col = Color("80dfbf")
					if sy >= 17: col = Color("214650")
					if offset%9 == 0: col = Color("194151")
					if offset%9 == 1: col = Color("f37a5a")
					if offset%9 == 2: col = Color("ffbc6e")
					if offset%9 == 3: col = Color("a54749")
					if offset%9 in [6,7] and sy in [-10,10]: col = Color("ffe4a3")
			img.set_pixel(x,y,col)
	fabric = ImageTexture.create_from_image(img)
	return fabric

static func _ball() -> Texture2D:
	if ball: return ball
	var img := Image.create_empty(24,24,false,Image.FORMAT_RGBA8)
	for y in 24:
		for x in 24:
			var p := Vector2(x-11.5,y-11.5)
			if p.length()>11.8: continue
			var col := Color("442d45")
			if p.length()<10.5:
				col = Color("d73950" if p.y>5 else "f75b4b")
				if p.y < -3: col = Color("ff8e61")
				if absf(p.x-0.18*p.y*p.y+5)<2.8: col = CREAM if p.y<4 else Color("f3bb72")
				if p.x>=4 and p.y<0: col = Color("ffba4f")
				if p.x in [-4.5,-3.5,-2.5,-1.5] and p.y in [-7.5,-6.5]: col = Color.WHITE
			img.set_pixel(x,y,col)
	ball = ImageTexture.create_from_image(img)
	return ball

static func _shadow(c: CanvasItem, at: Vector2, width: float) -> void:
	c.draw_set_transform(at,0,Vector2(1,0.21))
	c.draw_circle(Vector2.ZERO,width,Color("71373442"))
	c.draw_set_transform(Vector2.ZERO)

static func _paw(c: CanvasItem, at: Vector2, col: Color) -> void:
	c.draw_circle(at+Vector2(0,4),7,col)
	for i in 3:
		c.draw_circle(at+Vector2(8*(i-1),-5 if i!=1 else -9),3.7,col)

static func _glint(c: CanvasItem, at: Vector2, r: float) -> void:
	for dir in [Vector2(1,0.28),Vector2(0.28,1)]:
		c.draw_rect(Rect2(at-dir*r,dir*2*r),CREAM)

static func _star(c: CanvasItem, at: Vector2, r: float) -> void:
	var shape := PackedVector2Array()
	for i in 10: shape.append(at+Vector2.UP.rotated(i*TAU/10)*r*(0.49 if i%2 else 1.0))
	c.draw_colored_polygon(shape,Color("ffce59"))

static func _heart(c: CanvasItem, at: Vector2) -> void:
	var col := Color("ff8380")
	c.draw_circle(at+Vector2(-4,-3),5,col)
	c.draw_circle(at+Vector2(4,-3),5,col)
	c.draw_colored_polygon(PackedVector2Array([at+Vector2(-9,-2),at+Vector2(9,-2),at+Vector2(0,9)]),col)
	c.draw_rect(Rect2(at+Vector2(-5,-6),Vector2(3,3)),Color("fff8ce"))

static func room(f) -> void:
	var s: Vector2 = f.size
	f.draw_texture_rect_region(RoomArtwork.ROOM_DAY,Rect2(0,0,s.x,s.y*0.38),Rect2(272,91,1176,540))
	f.draw_texture_rect_region(RoomArtwork.ROOM_DAY,Rect2(0,s.y*0.38,s.x,s.y*0.62),Rect2(275,620,1175,266))
	f.draw_texture_rect(RUG,Rect2(0,s.y*0.35,s.x,s.y*0.65),false)
	for actor in [f.pup,f.rabbit]:
		var radius: float = s.x*(0.1 if actor==f.pup else 0.043)
		_shadow(f,actor.position+Vector2(0,f.lift if actor==f.rabbit else 0),radius)
	var g = f.run
	if g.phase=="result": return
	var at: Vector2 = g.gate()*s
	_shadow(f,at+Vector2(0.056,0.102)*s,0.159*s.x)
	f.draw_set_transform(at.round(),0,s/SIDE)
	if g.variant:
		for x in [-22,62]:
			f.draw_circle(Vector2(x,40),11,DARK)
			f.draw_circle(Vector2(x,40),8,Color("e56b56"))
			f.draw_circle(Vector2(x,40),4,CREAM)
	f.draw_texture_rect(_tube(),Rect2(-48,-62,158,120),false)
	if g.phase=="aim":
		var ok: bool = g.held and g.aligned()
		f.draw_arc(Vector2.ZERO,36+sin(f.clock*5)*1.25,0,TAU,48,Color("64ffe1" if ok else "fff3ac"),3)
		if ok:
			f.draw_polyline(PackedVector2Array([Vector2(-12,0),Vector2(-3,9),Vector2(14,-10)]),CREAM,5,true)
		else:
			f.draw_circle(Vector2.ZERO,16,Color("ab5a48"))
			_star(f,Vector2.ZERO,13)
	if g.phase=="through" and g.time>0.58 and g.time<1.12:
		var dot := Vector2(4+65*(g.time-0.58)/0.54,-59)
		_glint(f,dot,9)
	f.draw_set_transform(Vector2.ZERO)

static func _control(c: CanvasItem, g, clock: float, y: float) -> void:
	var selected := -1 if y < 0 else (0 if y < 0.68 else 1)
	for i in 2:
		var at: Vector2 = g.spot(i)*SIDE
		var active: bool = i == g.lane and (not g.variant or g.coached or g.phase=="caught")
		var bright: bool = selected == i or g.chosen_lane == i or active
		c.draw_circle(at,28,DARK if not bright else SEA)
		c.draw_circle(at,25,Color("fff3db") if not bright else Color("8af3d9"))
		c.draw_circle(at,21,CREAM if not bright else SEA)
		_paw(c,at,CREAM if bright else DARK)
		if g.phase=="catch" and i==g.lane:
			if active: c.draw_arc(at,30+2*sin(5*clock),0,TAU,32,Color("fffbca"),3)
			if g.centered and not g.assisted and g.time <= g.catch_time()+0.36:
				# This ring meets the paw as the ball arrives.
				var r: float = lerpf(44,30,g.progress())
				c.draw_arc(at,r,0,TAU,40,Color("814d34"),5)
				c.draw_arc(at,r,0,TAU,40,Color("ffe572"),3)
				if g.sweet_spot():
					for j in 4: _glint(c,at+Vector2.from_angle(PI*j/2+0.78)*32,7)

	if g.phase != "catch": return
	for i in 15:
		var u := (i+fmod(clock*4,1.0))/15.0
		if u < g.progress() or u>0.88: continue
		var p: Vector2 = g.return_point(u)*SIDE
		c.draw_circle(p,4,Color("703a41b3"))
		c.draw_circle(p,2.4,CREAM)

static func props(f) -> void:
	var c: CanvasItem = f.front
	var g = f.run
	var zoom: Vector2 = f.size/SIDE
	var clock: float = f.clock
	var phase: String = g.phase
	c.draw_set_transform(Vector2.ZERO,0,zoom)
	if phase=="result":
		for i in 8:
			var a := clock*1.9+i*TAU/8
			_glint(c,Vector2(200+124*cos(a),219+89*sin(a)),5+2*sin(clock*4+i))
		_heart(c,Vector2(223,206+6*sin(3*clock)))
		if g.perfect==3:
			for i in 12:
				var age:=fmod(g.time+0.21*i,2.4)/2.4
				if age>0.01 and age<0.99: _star(c,Vector2(24+i*32+7*sin(6*age+i),24+131*age),9*sin(age*PI))
		for i in g.passes.size():
			var center := Vector2(128+72*i,342)
			c.draw_circle(center,27,DARK)
			if g.passes[i]: _star(c,center,21)
			else: _heart(c,center)
		c.draw_set_transform(Vector2.ZERO)
		return
	var ready: bool = g.held and g.aligned()
	var p: Vector2 = g.ball()*SIDE
	var cue := ""
	for i in 3:
		var center := Vector2(29+34*i,28)
		c.draw_circle(center,15,DARK)
		if i >= g.passes.size(): c.draw_circle(center,7,CREAM if i==g.step else Color("96829c"),false,2,true)
		elif g.passes[i]: _star(c,center,12)
		else: _heart(c,center)
	if phase=="aim":
		var dest: Vector2 = (g.aim if g.held else g.gate())*SIDE
		var col := Color("58f7c7" if ready else "fff5c3")
		var d := p.distance_to(dest)
		for i in range(1,11):
			var t := (i+fmod(3*clock,1.0))/12
			if t*d<=25 or (1-t)*d <= (18 if g.held else 37): continue
			var dot := p.lerp(dest,t)
			c.draw_circle(dot,4,SEA if ready else Color("85533b"))
			c.draw_circle(dot,2.6,col)
		c.draw_circle(p,24+2*sin(clock*5),Color("fff7c3"),false,3,true)
		if g.held:
			c.draw_circle(dest,18,col,false,3,true)
			if g.aim_distance()<=0.49:
				for j in 4: _glint(c,dest+Vector2.from_angle(PI*j/2+0.78)*23,6)
		cue = "Puść!" if ready else ("Celuj w gwiazdę" if g.held else "Twoje podanie")
	elif phase in ["catch","caught","miss"]:
		_control(c,g,clock,f.paw_y)
		if phase=="catch":
			cue = "Łap górą!" if g.lane==0 else "Łap dołem!"
			if g.sweet_spot(): cue = "Teraz!"
		elif phase=="caught":
			cue = "W punkt!" if g.on_beat else "Złapana!"
			for i in 6:
				_glint(c,g.spot(g.lane)*SIDE+Vector2.from_angle(i*TAU/6)*(23+24*minf(g.time,1.0)),6*minf(1.0,g.time*3))
		else: cue = "Jeszcze raz"
	elif phase=="through":
		cue = "Do Bobika!"
		if g.time>1.15: _heart(c,Vector2(354,g.gate().y*SIDE-62-26*(g.time-1.15)))
	else: cue = "Przyniosę!"
	c.draw_set_transform(Vector2.ZERO)
	f._tag(cue,Vector2(f.size.x*0.68,0.07*f.size.y))
	if phase=="through" and g.time>0.57 and p.x<g.gate().x*SIDE+88: return
	var roll: float = g.time*7.0 if phase in ["through","retrieve"] else -5.0*g.progress()
	var bounce := 0.0
	if phase in ["catch","caught","miss"]: bounce = 11*absf(sin(g.progress()*PI*2))
	_shadow(c,(p+Vector2(0,14))*zoom,17*zoom.x)
	c.draw_set_transform((p-Vector2(0,bounce))*zoom,roll,Vector2.ONE*zoom.x*1.49)
	c.draw_texture(_ball(),Vector2(-12,-12))
	c.draw_set_transform(Vector2.ZERO)
