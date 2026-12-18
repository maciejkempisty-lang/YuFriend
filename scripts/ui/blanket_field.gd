extends Control

signal direction(value: int)
const Game := preload("res://scripts/systems/blanket_game.gd")
const Art := preload("res://scripts/ui/blanket_art.gd")
const Rabbit := preload("res://scripts/ui/bobik.gd")
const HEART := preload("res://assets/art/home/serduszko.png")
const DOG_SCALE := 0.47
const STEP := 0.28
var app: GameUI
var game: Game
var floor_layer:=Node2D.new()
var fixtures:=Node2D.new()
var actors:=Node2D.new()
var origin:=Vector4i()
var clock:=0.0
var age:=0.0
var finger:=-1
var down:=Vector2.ZERO
var facing_right:=true
var rabbit_left:=true
var last_dir:=-1

func setup(ui: GameUI, puzzle: Game) -> void:
	app=ui
	game=puzzle
	mouse_filter=MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(floor_layer)
	add_child(fixtures)
	add_child(actors)
	floor_layer.draw.connect(func(): Art.floorboard(floor_layer,game))
	fixtures.draw.connect(func(): Art.latch(fixtures,game))
	actors.draw.connect(_characters)
	resized.connect(_resize)
	visibility_changed.connect(_cancel)

func _cancel() -> void:
	finger=-1

func _resize() -> void:
	_cancel()
	var side:=minf(size.x,size.y)
	for layer in [floor_layer,fixtures,actors]:
		layer.position=(size-Vector2.ONE*side)*0.5
		layer.scale=Vector2.ONE*side/528

func start() -> void:
	facing_right=true
	rabbit_left=true
	clock=0
	floor_layer.queue_redraw()
	show_move(game.state,-1)

func show_move(previous: Vector4i, dir: int) -> void:
	_cancel()
	origin=previous
	last_dir=dir
	age=0.0 if dir>=0 else 2.0
	if dir in [1,3]:
		if origin.x!=game.state.x: facing_right=dir==1
		if origin.y!=game.state.y: rabbit_left=dir==3
	fixtures.queue_redraw()
	actors.queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if game.won() or finger!=-1 or e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.pressed and not e.canceled: finger=e.index
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: finger=-2
	else: return
	down=e.position
	accept_event()

# Finish the same swipe even when the finger has left the board.
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventKey and e.pressed and not e.echo:
		var dir:=[KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT].find(e.keycode)
		if dir>=0:
			get_viewport().set_input_as_handled()
			direction.emit(dir)
		return
	if finger==-1: return
	if e is InputEventScreenTouch and e.index==finger:
		if e.pressed and not e.canceled: return
	elif e is InputEventMouseButton and finger==-2 and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed: return
	else: return
	_cancel()
	get_viewport().set_input_as_handled()
	if e.canceled: return
	var offset: Vector2=get_global_transform_with_canvas().affine_inverse()*e.position-down
	if offset.abs().max_axis_index()==Vector2.AXIS_X:
		if absf(offset.x)>=16: direction.emit(1 if offset.x>0 else 3)
	elif absf(offset.y)>=16: direction.emit(2 if offset.y>0 else 0)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	clock+=delta
	age+=delta
	if age<1.6 or floori(clock*12)!=floori((clock-delta)*12): actors.queue_redraw()

func _dog(at: Vector2, clip: String, right: bool, t: float, fps: float) -> void:
	var pet:=app.room.animator
	var frames:=pet.skin.frames
	var frame:=floori(t*fps)%frames.get_frame_count(clip)
	var tex:=frames.get_frame_texture(clip,frame)
	var rect:=pet._frame_rect(tex,clip,frame)
	Art.oval(actors,at,39,7,Color("713a2a3e"))
	actors.draw_set_transform(at.round(),0,Vector2(1 if right else -1,1)*DOG_SCALE)
	actors.draw_texture_rect(tex,rect,false)
	actors.draw_set_transform(Vector2.ZERO)

func _rabbit(at: Vector2, frame: int, left: bool, shrink: float, height: float) -> void:
	if shrink<0.03: return
	var px:=Rabbit.SCALE*(DOG_SCALE/RoomLayout.PUPPY_DISPLAY_SCALE)*1.12*shrink
	Art.oval(actors,at,17*shrink,4,Color("662c2c50"))
	at.y-=height
	var dest:=Rect2((at-Vector2(12.5,24)*px).round(),Vector2.ONE*25*px)
	if not left: dest.size.x*=-1
	actors.draw_texture_rect_region(Rabbit.STRIP,dest,Rect2(frame*25,0,25,25))

func _characters() -> void:
	var s:=game.state
	var t:=clampf(age/STEP,0.0,1.0)
	var u:=smoothstep(0.0,1.0,t)
	var win:=game.won() and t>=1
	var nap:=win and age>STEP+0.52
	var confused:=last_dir>=0 and age<0.72 and origin.x==s.x
	var blocked:=last_dir>=0 and age<0.58 and origin.y==s.y
	var dog:=Art.point(origin.x).lerp(Art.point(s.x),u)
	var bun:=Art.point(origin.y).lerp(Art.point(s.y),u)
	var shrink:=1.0
	var jumping:=origin.y!=s.y and t<1
	var height:=0.0
	if jumping:
		var entry:=game.tunnel[1-game.tunnel.find(s.y)] if s.y in game.tunnel else s.y
		var distance:=Art.point(origin.y).distance_to(Art.point(entry))
		if entry!=s.y:
			shrink=absf(2*t-1)
			bun=Art.point(origin.y).lerp(Art.point(entry),minf(1,2*u)) if t<0.5 else Art.point(s.y)
		height=sin(PI*t)*(23 if distance>150 else 11)
	var snug:=smoothstep(STEP+0.12,STEP+0.63,age) if win else 0.0
	dog+=Vector2(13*snug,39-5*snug)
	bun+=Vector2(-30*snug,18+15*snug)
	if not win:
		Art.oval(actors,bun-Vector2(0,14+height),32*shrink,26*shrink,Color("6fd9bf62"))
		Art.oval(actors,bun-Vector2(0,14+height),26*shrink,21*shrink,Color("fff9dc8c"))
	if s.z>=0: Art.cushion(actors,Art.point(origin.z).lerp(Art.point(s.z),u),true)
	var clip:="tail_wag_stand"
	var fps:=7.0
	if nap:
		clip="sleep"
		fps=2.0
	elif win: clip="play_bow"
	elif confused: clip="head_tilt_stand"
	elif origin.x!=s.x and t<1:
		clip="run"
		fps=12.0
	_dog(dog,clip,true if win else facing_right,age if win or t<1 else clock,fps)
	var frame:=25 if fmod(clock,3.8)>3.54 else 0
	if nap:
		frame=[31,32,33,32,31,31][floori(age*1.9)%6]
		if fmod(age,9.0)>8.77: frame=34
	elif jumping: frame=16 if t<0.55 else 17
	elif win or blocked: frame=14 if age<0.43 else 15
	_rabbit(bun,frame,true if win else rabbit_left,shrink,height)
	if confused or blocked:
		var pos:=dog-Vector2(40,56) if confused else bun+Vector2(19,-22)
		pos.y-=6*sin(age*PI*1.4)
		actors.draw_circle(pos,14,Art.LIGHT,true,-1,true)
		actors.draw_string(app.bold_font,pos+Vector2(-12,8),"?",HORIZONTAL_ALIGNMENT_CENTER,24,23,Color("633b78"))
	if win:
		var mid:=(Art.point(s.x)+Art.point(s.y))*0.5
		var heart:=mid-Vector2(0,39+4*sin(4*age))
		actors.draw_texture_rect(HEART,Rect2(heart-Vector2(17,16),Vector2(34,32)),false)
		for i in 6:
			var spot:=mid+Vector2.from_angle(i*TAU/6+0.35)*Vector2(102,54)
			spot.y=clampf(spot.y,12,516)
			Art.Marks._spark(actors,spot,7+4*sin(i*3+age*5))
	elif game.switches.size() and origin.w==0 and s.w==1 and age<1:
		for i in 7:
			var pos:=Art.point(game.goal.x)+Vector2(32*i-45,-34*sin(PI*age+i))
			Art.Marks._spark(actors,pos,11*(1-age))
