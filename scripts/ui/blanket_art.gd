extends RefCounted

# Board space is 528 x 528. The quilt is redrawn only between levels.
const Game := preload("res://scripts/systems/blanket_game.gd")
const Marks := preload("res://scripts/ui/music_art.gd")
const INK := Color("754435")
const LIGHT := Color("fff7db")

static func point(i: int) -> Vector2:
	return Vector2(64+100*(i%5),64+100*(i/5))

static func _box(c: CanvasItem, at: Vector2, width: float, height: float, radius: int, color: Color) -> void:
	var box:=StyleBoxFlat.new()
	box.bg_color=color
	box.set_corner_radius_all(radius)
	var extent:=Vector2(width,height)
	c.draw_style_box(box,Rect2(at-extent/2,extent))

static func oval(c: CanvasItem, at: Vector2, rx: float, ry: float, color: Color) -> void:
	c.draw_set_transform(at,0,Vector2(1,ry/rx))
	c.draw_circle(Vector2.ZERO,rx,color,true,-1,true)
	c.draw_set_transform(Vector2.ZERO)

static func _seam(c: CanvasItem, at: Vector2, extent: float, color: Color, width: float) -> void:
	for i in 4:
		var dir:=Vector2.RIGHT.rotated(i*PI*0.5)
		var mid:=at+dir.orthogonal()*extent
		var end:=dir*(extent-3)
		c.draw_dashed_line(mid-end,mid+end,color,width,5)

static func floorboard(c: CanvasItem, game: Game) -> void:
	var mid:=Vector2(264,264)
	_box(c,mid,527,527,33,INK)
	_box(c,mid-Vector2(0,2),520,518,30,Color("d68d58"))
	_box(c,mid-Vector2(0,4),514,510,28,Color("ffe5a9"))
	_box(c,mid,510,508,24,Color("d99556"))
	for i in 25:
		var p:=point(i)
		_box(c,p,98,98,8,Color("ffe7c0" if i%2==0 else "f9d5a5"))
		_seam(c,p,42,Color("da985673"),1.45)
		for j in 3:
			var start:=p+Vector2((i*57+j*29)%50-33,(i*17+j*26)%64-32)
			c.draw_line(start,start+Vector2(10+(i*3+j*5)%11,0),Color("cd804338"),2)
	for i in game.pillows: cushion(c,point(i),false)
	for i in game.tunnel: _tunnel(c,point(i))
	for k in 2:
		var p:=point(game.goal[k])
		var edge:=Color("ad4736" if k==0 else "197970")
		var base:=Color("ff976d" if k==0 else "72dcca")
		var light:=Color("ffdcc0" if k==0 else "c3ffeb")
		_box(c,p+Vector2(0,2),100,99,10,edge)
		_box(c,p,95,93,9,base)
		for j in 5:
			var step:=Vector2(-40+20*j,0)
			c.draw_line(p+step-Vector2(0,45),p+step+Vector2(0,45),Color("fffbe632"),9)
			c.draw_line(p+step.orthogonal()-Vector2(45,0),p+step.orthogonal()+Vector2(45,0),Color("fffbe632"),9)
			c.draw_line(p+step+Vector2(0,45),p+step+Vector2(0,50),edge,5)
		_seam(c,p,39,LIGHT,2.4)
		c.draw_circle(p,30,edge,true,-1,true)
		c.draw_circle(p,28,light,true,-1,true)
		Marks._mark(c,"p" if k==0 else "b",p,24)

static func cushion(c: CanvasItem, p: Vector2, push: bool) -> void:
	var edge:=Color("9e5624" if push else "63406e")
	var dark:=Color("df872d" if push else "a16ab6")
	var fill:=Color("ffc850" if push else "d3a8e8")
	var points:=PackedVector2Array()
	for i in 4:
		for v in [Vector2(-38,-38),Vector2(-28,-35),Vector2(-14,-38),Vector2(4,-39),
				Vector2(25,-36),Vector2(33,-37),Vector2(37,-38)]:
			points.append(v.rotated(i*PI*0.5))
	points.append(points[0])
	oval(c,p+Vector2(0,34),43,9,Color("8f4e415e"))
	c.draw_set_transform(p,-0.067)
	c.draw_colored_polygon(points,dark)
	c.draw_polyline(points,edge,4,true)
	c.draw_set_transform(Vector2.ZERO)
	oval(c,p-Vector2(0,4),36,30,fill)
	oval(c,p-Vector2(5,15),20,10,Color("ffffff56"))
	for i in 24:
		var v:=Vector2.from_angle(i*PI/12)
		var at:=p+Vector2(33,30)*v
		c.draw_line(at-v.orthogonal()*2.5,at+v.orthogonal()*2.5,LIGHT,1.8,true)
	if push:
		for i in 4:
			var v:=Vector2.RIGHT.rotated(i*PI/2)
			var end:=p+v*22
			c.draw_line(p,end,edge,4,true)
			for side in [-1,1]:
				c.draw_line(end,end-v*7+v.orthogonal()*side*7,edge,4,true)
	else:
		for i in 4: c.draw_line(p,p+Vector2.from_angle(i*PI/2-0.32)*15,dark,2,true)
	c.draw_circle(p,5,edge,true,-1,true)
	c.draw_circle(p-Vector2(1,1),3,LIGHT)

static func _tunnel(c: CanvasItem, p: Vector2) -> void:
	# Two matching draped stools with a clear, rabbit-sized passage.
	oval(c,p+Vector2(0,30),43,9,Color("88412c55"))
	_box(c,p+Vector2(0,9),76,56,7,INK)
	_box(c,p+Vector2(0,10),68,47,5,Color("ce8351"))
	_box(c,p+Vector2(0,15),48,46,16,Color("402d51"))
	_box(c,p+Vector2(0,33),50,7,3,Color("6abead"))
	_box(c,p-Vector2(0,19),90,38,10,Color("1e5359"))
	_box(c,p-Vector2(0,21),84,30,8,Color("43baaa"))
	for i in 5:
		var q:=p+Vector2(16*i-32,-20)
		c.draw_line(q-Vector2(0,15),q+Vector2(0,12),Color("95e4ca"),8)
		c.draw_circle(q+Vector2(0,13),6,Color("95e4ca"),true,-1,true)
	c.draw_line(p+Vector2(-37,-28),p+Vector2(37,-28),LIGHT,2)
	for side in [-1,1]:
		var at:=p+Vector2(side*6,15)
		c.draw_line(at,at+Vector2(side*3,-9),LIGHT,5,true)
	oval(c,p+Vector2(0,20),11,7,LIGHT)

static func latch(c: CanvasItem, game: Game) -> void:
	if game.switches.is_empty(): return
	for k in 2:
		var pos:=game.switches[k]
		var on:=game.state.w or game.state[k]==pos
		var p:=point(pos)
		c.draw_circle(p+Vector2(0,4),39,INK,true,-1,true)
		c.draw_circle(p,38,Color("41885e" if on else "cf7e2a"),true,-1,true)
		c.draw_circle(p,34,Color("93e094" if on else "ffcf53"),true,-1,true)
		c.draw_circle(p,28,LIGHT,false,3,true)
		Marks._mark(c,"p" if k==0 else "b",p,21)
		if on: Marks._spark(c,p+Vector2(29,22),11)
	if game.state.w: return
	var mid:=(point(game.goal.x)+point(game.goal.y))/2
	for x in [-80,-48,-16,16,48,80]:
		var post:=mid+Vector2(x,0)
		_box(c,post,15,74,7,INK)
		_box(c,post,9,67,5,Color("edaa69"))
	_box(c,mid,196,16,5,INK)
	_box(c,mid,190,10,4,Color("eda462"))
	c.draw_arc(mid-Vector2(0,7),13,PI,TAU,20,INK,10,true)
	c.draw_arc(mid-Vector2(0,7),13,PI,TAU,20,LIGHT,4,true)
	_box(c,mid+Vector2(0,8),48,36,9,INK)
	_box(c,mid+Vector2(0,8),41,29,6,Color("ffcf53"))
	c.draw_circle(mid+Vector2(0,5),6,INK)
	c.draw_line(mid+Vector2(0,5),mid+Vector2(0,17),INK,5)
