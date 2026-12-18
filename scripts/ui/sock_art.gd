extends RefCounted

const HAT := Vector2(135, 49)
const BASKET := Vector2(305, 126)
# Cuff, heel and toe share the accent. Every pair also has a unique knit motif.
const YARN := [
	["e94c65","ff9090","a03251","fff4cc"], ["148a8d","58d1c5","166169","fff1ab"],
	["7155c9","ae8ced","4c3494","fff2c9"], ["f1ad32","ffdf69","cc6028","733746"],
	["247cd4","68c4ff","2f478f","f7faff"], ["62a137","b5db69","356437","fffaad"],
	["d8662d","ffa656","ac402b","fff7ce"], ["ed91be","ffcce2","b95a93","612d64"],
	["626c99","8995c1","414972","e3e9ff"]
]
const GLYPHS := [
	[54,63,63,30,12,0], [12,45,63,30,51,0], [33,18,12,12,18,33],
	[7,14,31,6,12,8], [51,51,0,12,0,51], [12,30,63,30,12,0],
	[7,14,28,57,51,6], [12,30,45,45,30,12], [30,51,6,12,0,12]
]
static var textures := {}

static func texture(index: int) -> Texture2D:
	if textures.has(index): return textures[index]
	var image := Image.create_empty(32,36,false,Image.FORMAT_RGBA8)
	var colors: Array = YARN[index]
	var ink := Color("472b3a")
	var bounds := []
	for y in range(36):
		var l := 4
		var r := 19
		if y in [0,35]: l = 40
		elif y <= 7:
			l = 3 if y in [1,7] else 2
			r = 20 if y in [1,7] else 21
		elif y >= 20:
			r = [20,23,26,28,29,30,30,30,30,30,29,28,27,25,22][y-20]
			l = 4+maxi(0,y-30)
		bounds.append(Vector2i(l,r))
	for y in range(1,35):
		var edge: Vector2i = bounds[y]
		for x in range(edge.x,edge.y+1):
			var col := Color(colors[0])
			if x < 8: col = Color(colors[1])
			if x >= edge.y-3 or y >= 31: col = Color(colors[2])
			if y <= 6 or x >= 23 or (y >= 23 and x+y/3 < 20):
				col = Color(colors[3])
				if y > 30 or x > edge.y-3 or (y in [4,5,6] and x%3 == 0):
					col = col.lerp(Color(colors[2]),0.33)
			if y == 7 or y == 26 and x >= 13 and x <= 20: col = Color(colors[2])
			if x in [6,7] and y in [9,10,11,12]: col = Color("fff7db")
			if x >= 6 and x < 18 and y >= 10 and y < 22:
				if GLYPHS[index][(y-10)/2] & (32 >> ((x-6)/2)): col = Color(colors[3])
			if x == edge.x or x == edge.y or x < bounds[y-1].x or x > bounds[y-1].y or x < bounds[y+1].x or x > bounds[y+1].y:
				col = ink
			image.set_pixel(x,y,col)
	textures[index] = ImageTexture.create_from_image(image)
	return textures[index]

static func _sock(f, index: int, p: Vector2, angle: float, scale: float) -> void:
	f.draw_set_transform(p.round(),angle,Vector2.ONE*scale)
	f.draw_texture(texture(index),Vector2(-16,-18))
	f.draw_set_transform(Vector2.ZERO)

static func _basket(f, filled: int, t: float) -> void:
	var p := BASKET + Vector2(0, 3*sin(t*PI))
	f._shadow(p+Vector2(0,43), 58)
	for i in 3:
		f.draw_arc(p+Vector2(0,4),42-i*2.0,PI,TAU,24,Color(["7a3d25","ed9f4f","f8ce81"][i]),4.0)
	f.draw_rect(Rect2(p-Vector2(45,5),Vector2(90,18)),Color("7e3929"))
	for i in mini(filled,6):
		var center := p+Vector2(-29+(i%3)*28,-3-10*(i/3))
		f.draw_circle(center,14,Color("713a38"))
		f.draw_circle(center,12,Color(YARN[(i+2)%8][0]))
		f.draw_arc(center,8,2.4,5.3,9,Color(YARN[(i+2)%8][3]),3)
	for j in 5:
		var w := 51-3*j
		var corner := p+Vector2(-w,8*j)
		f.draw_rect(Rect2(corner,Vector2(w*2,11)),Color("713823"))
		f.draw_rect(Rect2(corner+Vector2(2,1),Vector2(w*2-4,7)),Color("c87639"))
		for i in range(-w+4+(j%2)*6,w-9,12):
			f.draw_rect(Rect2(p+Vector2(i,8*j+1),Vector2(9,6)),Color("e49a4b"))
			f.draw_rect(Rect2(p+Vector2(i,8*j+1),Vector2(8,2)),Color("ffcf7e"))
	f.draw_rect(Rect2(p+Vector2(-17,10),Vector2(34,24)),Color("ffedc5"))
	f._heart(p+Vector2(0,22))

static func draw(f, g: SkillPlaySystem) -> void:
	var s := g.socks
	var t: float = f.clock
	var final := g.phase == "result"
	var end := final or g.phase == "between"
	var roll := g.phase == "roll"
	var jump := clampf((g.elapsed-0.18)/0.48,0,1) if roll else 0.0
	var center := Vector2(110,170)
	var reacting := roll or end or g.phase == "mismatch"
	f._dog(center,"tail_wag_stand" if reacting else "idle",t,true,0.56)
	_basket(f,s.made,jump)
	if final:
		var v := 0.0 if s.hat else minf(g.elapsed/0.75,1.0)
		if v < 1:
			var p := HAT.lerp(BASKET,v)+Vector2(0,-50*sin(v*PI)+2*sin(t*4))
			_sock(f,0,p,PI+0.29+TAU*v,1.58)
			if s.hat: f._twinkle(p+Vector2(-35,0),6+sin(t*5))
		if not s.hat: f._joy(BASKET,g.elapsed-0.55)
	if end:
		f._joy(Vector2(201,114),g.elapsed)
		for i in s.stars.size():
			var p := Vector2(200+(i-(s.stars.size()-1)*0.5)*79,285+5*cos(3*t+i))
			f.draw_circle(p,31,Color("a45a38"))
			if s.stars[i]: f._star(p,25)
			else: f._heart(p)
	else:
		for i in s.types.size():
			if i in s.cleared or (s.pressed == i and s.dragged): continue
			var p := s.place(i)
			var lifted := i == s.carried
			var chosen := i in [s.selected,s.mate]
			var visible := not s.memory or chosen or lifted or g.phase in ["ready","peek"]
			var angle := sin(i*8.46+0.6)*0.25
			if lifted:
				angle = sin(t*3)*0.16-0.12
				p.y += 1.5*sin(t*4)
			else: f._shadow(p+Vector2(0,27),26)
			if chosen and roll:
				if jump > 0: continue
				p = p.lerp(s.pair_center,g.elapsed/0.18)
			elif chosen or s.pressed == i:
				if g.phase == "mismatch": p.x += sin(g.elapsed*37)*4
				f.draw_circle(p,33,Color("fffae6"))
				f.draw_circle(p,33,Color("bf4754" if g.phase=="mismatch" else "20897a"),false,3,true)
				angle = 0.0
			_sock(f,s.types[i] if visible else 8,p,angle,1.58 if lifted else 1.8)
		if s.dragged:
			f._shadow(s.pointer+Vector2(0,32),28)
			var open := not s.memory or s.pressed in [s.selected, s.carried]
			var target := s.at(s.pointer/s.FIELD)
			if target >= 0 and target != s.pressed:
				f.draw_circle(s.place(target),32,Color("fff9db"),false,4,true)
			_sock(f,s.types[s.pressed] if open else 8,s.pointer-Vector2(0,23),0.17,2.0)
		if jump > 0:
			var p := s.pair_center.lerp(BASKET-Vector2(0,6),jump)-Vector2(0,65*sin(jump*PI))
			# The pair rolls up and arcs into the laundry basket.
			var colors: Array = YARN[s.types[s.selected]]
			var radius := 22.0 - 9*jump
			f.draw_circle(p,radius+2,Color("472b3a"))
			f.draw_circle(p,radius,Color(colors[0]))
			f.draw_arc(p,radius-3,0.2,2.5,16,Color(colors[2]),5)
			f.draw_arc(p,radius-5,TAU*jump,TAU*jump+PI*1.6,22,Color(colors[3]),4)
			f.draw_circle(p-Vector2(4,4),radius*0.3,Color(colors[1]))
			f._twinkle(p+Vector2(-25,0),6)
			f._twinkle(p+Vector2(24,12),4)
	var round_no := g.rounds if end else g.rounds+1
	f._label(Vector2(66,32),"Kosz %d/3" % round_no)
	f._label(Vector2(332,32),"Pary %d/12" % s.made)
