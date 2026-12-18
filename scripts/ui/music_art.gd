extends RefCounted

# Toy drums are painted on a small pixel grid once. The same geometry
# positions their touch controls, skin markings and moving highlights.
const RUG := preload("res://assets/art/home/dywan.png")
const INK := Color("382a47")
const HONEY := Color("ffc85d")
const CREAM := Color("fff7db")
const PAW := Color("fa8761")
const BUN := Color("54d0b3")
const RED := Color("913b40")
const SEA := Color("165560")
static var skins := {}

static func pad(s: Vector2, key: String) -> Rect2:
	var h:=minf(s.y*0.302,s.x*0.315)
	return Rect2(s.x*(0.047 if key=="p" else 0.523),s.y*0.818-h*0.5,s.x*0.43,h)

static func _drum(key: String) -> Texture2D:
	if skins.has(key): return skins[key]
	var img:=Image.create_empty(76,52,false,Image.FORMAT_RGBA8)
	var paw:=key=="p"
	var accent:=RED if paw else SEA
	var glaze:=PAW if paw else BUN
	var body:=Color("d95646" if paw else "208b86")
	var light:=Color("ffb977" if paw else "9de7ba")
	var skin:=Color("ffe2aa" if paw else "d6f5da")
	for y in 52:
		for x in 76:
			var u:=absf(x-37.5)
			if u>36: continue
			var arc:=sqrt(maxf(0,1.0-pow(u/36.0,2)))*15.0
			var top:=16.0-arc
			var face:=16.0+arc
			var bottom:=face+18.0
			if y<top or y>bottom: continue
			var d:=y-face
			var rim:=minf(y-top,-d)
			var col:=INK
			if u<34.5 and y>=top+1.6 and d<16.5:
				if d<0:
					col=body if y>16 else glaze
					if rim>2.8 and u<32.5: col=accent
					if rim>4 and u<31: col=light
					if rim>5 and u<30: col=skin
					if rim>6 and u<28 and y<15: col=skin.lightened(0.21)
					if (rim<2.8 and y<10 and x%10<6) or (rim>4 and rim<5.2 and y>16 and u<28):
						col=CREAM
				elif d<1.6: col=INK
				elif d<4.2: col=HONEY if u<31 else Color("be7040")
				elif d<5.5 or d>15: col=accent
				elif d>13: col=glaze
				else:
					col=body if u<26 else accent
					var zig:=absf(fmod(u,12.0)-6.0)
					if absf(zig-(d-6))<1.5: col=light if u<29 else glaze
					if zig<1.2 and d>9 and u<29: col=accent
				if u>33: col=accent
				if u>31 and d>3 and d<12: col=Color("894636")
			img.set_pixel(x,y,col)
	for x in [6,17,37,58,69]:
		var y:=roundi(19+sqrt(maxf(0,1-pow((x-37.5)/36,2)))*15)
		img.fill_rect(Rect2i(x-2,y-2,5,7),INK)
		img.fill_rect(Rect2i(x-1,y-1,3,5),Color("e5903c"))
		img.fill_rect(Rect2i(x-1,y-1,3,2),CREAM)
	skins[key]=ImageTexture.create_from_image(img)
	return skins[key]

static func _oval(c: CanvasItem, at: Vector2, rx: float, ry: float, color: Color) -> void:
	c.draw_set_transform(at,0,Vector2(1,ry/rx))
	c.draw_circle(Vector2.ZERO,rx,color,true,-1,true)
	c.draw_set_transform(Vector2.ZERO)

static func _mark(c: CanvasItem, key: String, at: Vector2, radius: float) -> void:
	var r:=radius
	if key=="p":
		for sign_x in [-1,1]:
			_oval(c,at+Vector2(sign_x*0.29,-0.62)*r,r*0.21,r*0.287,RED)
			_oval(c,at+Vector2(sign_x*0.76,-0.245)*r,r*0.19,r*0.255,RED)
			_oval(c,at+Vector2(sign_x*0.26,0.44)*r,r*0.385,r*0.34,RED)
		_oval(c,at+Vector2(0,0.259)*r,r*0.45,r*0.40,RED)
	else:
		for side in [-1,1]:
			var ear:=at+Vector2(side*0.485,-0.76)*r
			var root:=at+Vector2(side*0.31,-0.12)*r
			c.draw_line(root,ear,SEA,r*0.43,true)
			c.draw_circle(ear,r*0.215,SEA,true,-1,true)
			c.draw_line(root,ear,CREAM,r*0.14,true)
		_oval(c,at+Vector2(0,0.295)*r,r*0.78,r*0.58,SEA)
		for side in [-1,1]: c.draw_circle(at+Vector2(side*0.36,0.24)*r,r*0.101,CREAM,true,-1,true)
		c.draw_circle(at+Vector2(0,0.48)*r,r*0.092,CREAM,true,-1,true)

static func _spark(c: CanvasItem, at: Vector2, r: float) -> void:
	var points:=PackedVector2Array()
	for i in 8:
		points.append(at+Vector2.UP.rotated(i*PI/4)*r*(0.35 if i%2 else 1.0))
	c.draw_colored_polygon(points,HONEY)
	c.draw_circle(at,r*0.265,CREAM)

static func _note(c: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	for offset in [1,0]:
		var tone:=INK if offset else color
		var thick:float=r*0.28+offset*2.9
		var edge:=at+Vector2(0.36,-1.17)*r
		c.draw_polyline(PackedVector2Array([at+Vector2(0.37,0.39)*r,edge,edge+Vector2(0.61,0.25)*r]),tone,thick,true)
		_oval(c,at+Vector2(0,0.42)*r,r*0.5+offset*1.6,r*0.37+offset*1.6,tone)

static func room(f) -> void:
	var s:Vector2=f.size
	var horizon:=roundf(s.y*0.45)
	f.draw_texture_rect_region(RoomArtwork.ROOM_DAY,Rect2(0,0,s.x,horizon),Rect2(275,109,1176,512))
	f.draw_texture_rect_region(RoomArtwork.ROOM_DAY,Rect2(0,horizon,s.x,s.y-horizon),Rect2(275,621,1176,265))
	f.draw_texture_rect(RUG,Rect2(-s.x*0.045,s.y*0.395,s.x*1.09,s.y*0.555),false)
	# Stage lights behind the score.
	var last:=Vector2(-1,4)
	for i in 15:
		var ratio:=float(i)/14
		var pt:=Vector2(s.x*ratio,(0.024+sin(PI*ratio)*0.103)*s.y)
		f.draw_line(last,pt,Color("703a36"),2)
		if i not in [0,14]:
			var bulb:=pt+Vector2(0,8)
			f.draw_line(pt,bulb,INK,2)
			f.draw_circle(bulb,9+sin(f.clock*3+i)*1.5,Color("fff3a458"))
			f.draw_circle(bulb,5.6,Color("703a36"))
			f.draw_circle(bulb,4,[PAW,HONEY,BUN][i%3])
			f.draw_circle(bulb-Vector2(1,1),2,CREAM)
		last=pt
	# Keep celebratory particles behind the animals, even at the top of a hop.
	if f.run.phase in ["matched","result","echo"]:
		for i in 7:
			var t:=fmod(f.run.time*0.93+float(i)*0.39,1)
			var pos:=Vector2(0.09+i*0.136,0.48-0.27*t)*s
			if i%2==0: _spark(f,pos,4+sin(t*PI)*7)
			else: _note(f,pos,s.x*0.028,PAW if i==1 else (BUN if i==5 else HONEY))
	for actor in [f.pup,f.rabbit]:
		var radius:=s.x*(0.11 if actor==f.pup else 0.054)
		var spot:Vector2=actor.position+Vector2(0,f.lift if actor==f.rabbit else 0)
		_oval(f,spot,radius,radius*0.19,Color("43264349"))

static func _chip(c: CanvasItem, at: Vector2, radius: float, key: String, playing: bool) -> void:
	var r:=radius
	if playing:
		c.draw_circle(at,r+4,HONEY,true,-1,true)
		c.draw_circle(at,r+2,CREAM,true,-1,true)
	c.draw_circle(at,r,PAW if key=="p" else BUN,true,-1,true)
	c.draw_circle(at,r*0.81,Color("ffe5b9" if key=="p" else "d3ffed"),true,-1,true)
	_mark(c,key,at,r*0.685)

static func _score(f) -> void:
	var g=f.run
	var c:CanvasItem=f.front
	var s:Vector2=f.size
	var song:String=g.phrase()
	var count:=4 if g.phase=="compose" else song.length()
	var r:=clampf(minf(s.y*0.051,s.x*0.056),12.5,20.0)
	var pitch:=r*2.83
	var center:=Vector2(s.x*0.5,s.y*0.105)
	var w:float=count*pitch+r*0.93
	var rect:=Rect2(center-Vector2(w*0.5,1.56*r),Vector2(w,3.12*r))
	var track:=StyleBoxFlat.new()
	track.bg_color=INK
	track.set_corner_radius_all(roundi(1.35*r))
	track.set_border_width_all(2)
	track.border_color=Color("f6c984")
	track.shadow_color=Color("4a242975")
	track.shadow_offset=Vector2(0,3)
	track.shadow_size=1
	c.draw_style_box(track,rect)
	for i in count:
		var at:=center+Vector2((i-(count-1)*0.5)*pitch,0)
		var key:=""
		var current:=false
		match g.phase:
			"listen","echo":
				if i<=g.beat_index: key=song[i]
				current=i==g.beat_index and g.pulse_left>0
			"repeat","retry","solo","partner","interval":
				if i<g.entered.length(): key=g.entered[i]
				current=i==g.entered.length()
				if (g.phase=="repeat" and g.step==0) or (g.coached and current): key=song[i]
			_:
				if i<song.length(): key=song[i]
				current=g.phase=="compose" and i==song.length()
		if not key.is_empty():
			_chip(c,at,r,key,current)
		else:
			c.draw_circle(at,r,Color("645576"),true,-1,true)
			c.draw_circle(at,r*0.84,Color("4b3b5f"),true,-1,true)
			c.draw_circle(at,r*0.195,CREAM if current else Color("9587a1"))
			if current: c.draw_arc(at,r,0,TAU,32,HONEY,2,true)
	if g.phase in ["listen","repeat","echo"]:
		var to:=0
		var fraction:=1.0
		if g.phase=="repeat":
			to=g.entered.length()
			if to>0: fraction=clampf(g.beat_progress(),0,1)
		elif g.beat_index>=0:
			to=mini(g.beat_index+1,count-1)
			if g.beat_index<count-1: fraction=1.0-clampf((g.next_note_at-g.time)/g.gap(g.beat_index),0,1)
		var dest:=center+Vector2((to-(count-1)*0.5)*pitch,r*1.52)
		var at:=dest-Vector2(pitch*(1.0-fraction),-sin(PI*fraction)*r*1.13)
		if fraction==1.0: at.y+=absf(sin(f.clock*5))*2
		_star(c,at,r*0.72)

static func _star(c: CanvasItem, at: Vector2, r: float) -> void:
	for size in [r+3,r]:
		var points:=PackedVector2Array()
		for i in 10:
			points.append(at+Vector2.UP.rotated(i*PI/5)*size*(0.54 if i%2 else 1.0))
		c.draw_colored_polygon(points,INK if size>r else HONEY)
	c.draw_circle(at-Vector2(0.13,0.2)*r,0.22*r,CREAM,true,-1,true)

static func _instruments(f) -> void:
	var g=f.run
	var s:Vector2=f.size
	var c:CanvasItem=f.front
	for key in ["p","b"]:
		var pad_rect:=pad(s,key)
		var mid:=pad_rect.get_center()
		var height:=pad_rect.size.y
		var active:bool=g.pulse==key and g.pulse_left>0
		var guide:bool=g.phase in ["solo","repeat"] and (g.coached or g.error or (g.step==0 and not g.variant)) and g.phrase()[g.entered.length()]==key
		var stroke:=PAW if key=="p" else BUN
		_oval(c,mid+Vector2(0,0.324*height),pad_rect.size.x*0.51,height*0.17,Color("55263e51"))
		if active or guide:
			var scale:=1.0+0.035*sin(f.clock*7)
			_oval(c,mid,pad_rect.size.x*0.526*scale,height*0.538*scale,HONEY if guide else CREAM)
			_oval(c,mid,pad_rect.size.x*0.505*scale,height*0.51*scale,CREAM if guide else stroke)
		if active:
			var t:float=1-g.pulse_left/g.NOTE_GLOW
			var offset:=height*0.11*sin(t*TAU)*pow(1-t,2)
			pad_rect.position.y+=offset
			pad_rect.size.y-=offset
			var sign_x:=1 if key=="p" else -1
			var note:=Vector2(mid.x+sign_x*s.x*(0.18+sin(t*PI)*0.027),s.y*(0.48-t*0.17))
			_note(c,note,s.x*(0.039+sin(t*PI)*0.009),stroke)
			for side in [-1,1]:
				_spark(c,note+Vector2(side*17,side*12),sin(PI*t)*9+2)
		c.draw_texture_rect(_drum(key),pad_rect,false)
		var spot:=pad_rect.position+pad_rect.size*Vector2(0.5,0.31)
		_mark(c,key,spot,minf(pad_rect.size.y*0.183,pad_rect.size.x*0.14))
		if guide:
			var y:=pad_rect.position.y-5-absf(sin(f.clock*4))*4
			var v:=Vector2(mid.x+pad_rect.size.x*(0.276 if key=="p" else -0.276),y+9)
			for width in [7,3]:
				c.draw_polyline(PackedVector2Array([v-Vector2(9,7),v,v+Vector2(9,-7)]),INK if width==7 else HONEY,width,true)

static func props(f) -> void:
	var g=f.run
	var s:Vector2=f.size
	var c:CanvasItem=f.front
	_score(f)
	if g.phase!="result": _instruments(f)
	if g.phase=="result":
		for i in g.composition.length():
			var pt:=Vector2(s.x*0.5+(i-(g.composition.length()-1)*0.5)*s.x*0.119,s.y*0.817+sin(f.clock*4+i)*4)
			_note(c,pt,s.x*0.047,PAW if g.composition[i]=="p" else BUN)
