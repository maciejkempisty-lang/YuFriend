extends Control

signal note_pressed(key: String)

const Music := preload("res://scripts/ui/music_art.gd")

# Native pixel art and the same PetAnimator used in the room. Hit geometry
# shares its coordinates with the artwork at every screen size.
const Games := preload("res://scripts/systems/bobik_games.gd")
const Tunnel := preload("res://scripts/ui/tunnel_art.gd")
const Leaf := preload("res://scripts/ui/bobik_leaf.gd")
const Bobik := preload("res://scripts/ui/bobik.gd")
const INK := Color("382d49")
var run: Games
var pup := PetAnimator.new()
var rabbit := Sprite2D.new()
var front := Node2D.new()
var finger := -1
var chosen := -1
var paw_y:=-1.0
var clock := 0.0
var clip := ""
var outside := false
var caption_font: Font
var lift := 0.0
var drums := {}

func _ready() -> void:
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(pup)
	pup.set_skin(load("res://data/skins/puppy_pixel.tres"))
	add_child(rabbit)
	rabbit.texture=Bobik.STRIP
	rabbit.hframes=Bobik.STRIP.get_width() / Bobik.STRIP.get_height()
	rabbit.offset=Bobik.OFFSET
	add_child(front)
	front.draw.connect(_props)
	visibility_changed.connect(reset_input)
	resized.connect(reset_input)
	resized.connect(_place_drums)
	for key in ["p","b"]:
		var drum := Button.new()
		drum.name="Drum_"+key
		drum.accessibility_name="Łapka Glorii" if key=="p" else "Tupnięcie Bobika"
		drum.action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS
		drum.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		for style in ["normal","hover","pressed","disabled","hover_pressed"]:
			drum.add_theme_stylebox_override(style,StyleBoxEmpty.new())
		drum.gui_input.connect(_drum_touch.bind(key))
		drum.pressed.connect(note_pressed.emit.bind(key))
		drums[key]=drum
		add_child(drum)
		drum.hide()
	_place_drums()

# A note can change phase and disable its own button on touch down.
# Consume both edges so the native button never waits for a lost release.
func _drum_touch(e: InputEvent, key: String) -> void:
	if not (e is InputEventScreenTouch or e is InputEventMouseButton): return
	drums[key].accept_event()
	if e.device==InputEvent.DEVICE_ID_EMULATION or not e.pressed or e.canceled: return
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
	if not drums[key].disabled: note_pressed.emit(key)

func _place_drums() -> void:
	for key in drums:
		var pad := Music.pad(size,key)
		drums[key].position=pad.position
		drums[key].size=pad.size

func sync_drums() -> void:
	for key in drums:
		drums[key].visible=run.game=="music" and run.phase!="result"
		drums[key].disabled=run.phase not in ["repeat","solo","compose"] or (run.phase=="compose" and run.composition.length()>=4)

func reset_input() -> void:
	finger=-1
	chosen=-1
	paw_y=-1
	if run!=null: run.held=false

# Retain the original finger through release even when it leaves the card.
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or run==null or run.game!="tunnel" or finger==-1: return
	if e.device==InputEvent.DEVICE_ID_EMULATION: return
	var released := false
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		if e.index != finger: return
		released = e is InputEventScreenTouch
		if released and e.pressed and not e.canceled: return
	elif finger == -2 and (e is InputEventMouseButton or e is InputEventMouseMotion):
		released = e is InputEventMouseButton
		if released and (e.pressed or e.button_index!=MOUSE_BUTTON_LEFT): return
	else: return
	var local: Vector2 = get_global_transform_with_canvas().affine_inverse()*e.position
	if released: _up(local,finger,e.canceled)
	else: _drag(local)
	get_viewport().set_input_as_handled()

func _gui_input(e: InputEvent) -> void:
	if run==null or e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		if e.pressed: _down(e.position,e.index)
		else: _up(e.position,e.index,e.canceled)
	elif e is InputEventScreenDrag and finger==e.index:
		_drag(e.position)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed: _down(e.position,-2)
		else: _up(e.position,-2,false)
	elif e is InputEventMouseMotion and finger==-2: _drag(e.position)
	else: return
	accept_event()

func _drag(at: Vector2) -> void:
	if run.phase=="catch" and paw_y>=0: paw_y=clampf(at.y/size.y,0.52,0.84)
	else: run.move(at/size)

func _down(at: Vector2, id: int) -> void:
	if finger!=-1: return
	finger=id
	if run.phase=="catch" and at.x<size.x*0.49 and at.y>size.y*0.38:
		paw_y=clampf(at.y/size.y,0.52,0.84)
	elif run.phase=="search": chosen=grass_at(at)
	elif run.phase=="aim":
		run.down(at/size,Vector2(32,32)/size)
		if not run.held: finger=-1
	else: finger=-1

func _up(at: Vector2, id: int, cancel: bool) -> void:
	if id!=finger: return
	finger=-1
	if run.phase=="catch" and paw_y>=0:
		paw_y=-1
		if not cancel and Rect2(Vector2.ZERO,size).has_point(at) and at.x<size.x*0.56 and at.y>size.y*0.37:
			run.catch_lane(0 if at.y<size.y*0.68 else 1)
	elif run.phase=="search" and chosen>=0 and not cancel and grass_at(at)==chosen: run.choose(chosen)
	elif run.phase=="aim": run.up(at/size,cancel or not Rect2(Vector2.ZERO,size).has_point(at))
	chosen=-1

func grass(i: int) -> Vector2:
	return Vector2((0.31 if i%2==0 else 0.69)*size.x,size.y-28-(maxf(47,size.y*0.245) if i<2 else 0.0))

func grass_at(at: Vector2) -> int:
	for i in 4:
		if Rect2(grass(i)-Vector2(39,23),Vector2(78,46)).has_point(at): return i
	return -1

func _process(delta: float) -> void:
	if not is_visible_in_tree() or run==null: return
	clock+=delta
	var h:=minf(92,minf(size.y*0.43,size.x*0.25))
	var action:="tail_wag_stand"
	var dog:=size*Vector2(0.32,0.82)
	var bunny:=size*Vector2(0.72,0.81)
	var frame:=1 if fmod(clock,3.8)<0.12 else 0
	var won:=run.phase=="result"
	lift=0
	if run.game=="tunnel":
		h = minf(size.x*(0.394 if won else 0.358),size.y*0.46)
		dog = size*Vector2(0.155,run.origin().y+0.016)
		bunny = size*Vector2(0.913,run.gate().y+0.022)
		action = "tail_wag_stand" if not run.held else "play_bow"
		if run.phase in ["catch","caught","miss"]:
			action = "tail_wag_stand" if run.phase=="catch" else ("give_paw" if run.phase=="caught" else "head_tilt_stand")
			frame = (25 if run.lane==0 else 4) if run.phase=="catch" else 6
			bunny.y = size.y*lerpf(run.gate().y,run.spot(run.lane).y,smoothstep(0,0.35,run.time) if run.phase=="catch" else 1.0)
			if run.phase=="catch": lift = sin(PI*clampf(run.time/0.35,0,1))*18
			if paw_y>=0: dog.y = paw_y*size.y
			elif run.chosen_lane>=0:
				dog.y = lerpf(dog.y,run.spot(run.chosen_lane).y*size.y,smoothstep(0,0.36,run.time))
		elif run.phase=="through":
			action = "give_paw" if run.time<0.7 else "tail_wag_stand"
			frame = 7 if run.time>0.85 else 2
		elif run.phase=="retrieve":
			var chase := smoothstep(0.3,1.0,run.time)*(1.0-smoothstep(1.0,1.85,run.time))
			dog = dog.lerp(Vector2(clampf(run.endpoint.x-0.09,0.16,0.81),run.endpoint.y)*size,chase)
			action = "run" if run.time>0.25 and run.time<1.78 else "head_tilt_stand"
		elif won:
			dog = size*Vector2(0.391,0.712)
			bunny = size*Vector2(0.652,0.712)
			var cycle := fmod(run.time,3.0)
			action = "play_bow" if cycle<1.0 else "tail_wag_stand"
			if run.perfect==3 and run.time<0.92: action="spin"
			frame = 13
			if cycle<0.65:
				frame = 16 if cycle<0.25 else 17
				lift = sin(PI*cycle/0.65)*size.y*0.085
	elif run.game=="detective" and not won:
		h*=0.74
		dog=Vector2(size.x*0.26,grass(0).y-25)
		bunny=Vector2(size.x*0.75,dog.y)
		action="sniff" if run.start_patch>=2 else "head_tilt_stand"
		frame=25 if run.variant else 2
		if run.phase=="found" and run.variant: frame=29
	elif run.game=="music":
		h=minf(size.x*0.40,size.y*0.43)
		dog=size*Vector2(0.265,0.634)
		bunny=size*Vector2(0.738,0.634)
		var pulse:=sin(PI*run.pulse_left/Games.NOTE_GLOW)
		var playing:=won or (run.phase in ["matched","lead_in"] and run.pulse_left<=0)
		action="tail_wag_sit" if playing else "sit_idle"
		if playing:
			var cycle:=fmod(maxf(0,run.time-(Games.NOTE_GLOW if run.phase=="matched" else 0.0)),2.4)
			if won:
				dog.x=size.x*0.374
				bunny.x=size.x*0.663
				action="spin" if run.time<1.1 and run.perfect==3 else ("play_bow" if cycle<1 else "tail_wag_stand")
			frame=13
			if cycle<0.6 and run.phase!="lead_in":
				frame=16 if cycle<0.24 else 17
				lift=sin(PI*cycle/0.6)*size.y*0.105
		elif run.pulse_left>0:
			if run.pulse=="p":
				action="give_paw"
				dog.y-=pulse*h*0.037
			else:
				frame=14 if run.pulse_left>0.23 else 15
				lift=pulse*h*0.205
		elif run.phase in ["repeat","solo","compose"]:
			action="tail_wag_sit"
			frame=2
	elif won:
		dog.x=size.x*0.40
		bunny.x=dog.x+h*0.87
		var cycle:=fmod(run.time,3.0)
		action="play_bow" if cycle<1.0 else "tail_wag_stand"
		frame=13
		if cycle<0.65:
			frame=16 if cycle<0.25 else 17
			lift=sin(PI*cycle/0.65)*21
	else:
		action="idle_lie"
		frame=19 if fmod(clock,4.0)<0.6 else (18 if fmod(clock,4.0)<1.4 else frame)
	pup.facing_left=run.phase=="retrieve" and run.time>1.0
	pup.position=dog.round()
	pup.scale=Vector2.ONE*h/maxf(1,pup.skin.display_height)
	if action!=clip:
		pup.remaining=0
		if run.game=="music" and not won: pup.pose="sit"
		pup.request_clip(action)
		clip=action
	if run.game=="music" and action=="give_paw" and pup.sprite.animation=="give_paw":
		# Compress the full paw gesture into one strike, including repeated hits.
		var progress:=1.0-run.pulse_left/Games.NOTE_GLOW
		var frames:=pup.sprite.sprite_frames.get_frame_count("give_paw")
		pup.sprite.set_frame_and_progress(mini(frames-1,1+floori(progress*frames)),0)
	rabbit.frame=frame
	rabbit.flip_h=run.phase in ["show","wind","search"] and run.start_patch%2==1
	rabbit.position=(bunny-Vector2(0,lift)).round()
	if run.game in ["tunnel","music"]:
		rabbit.scale = Vector2.ONE*Bobik.SCALE*(pup.scale.y/RoomLayout.PUPPY_DISPLAY_SCALE)*1.12
	else: rabbit.scale=Vector2.ONE*clampf(h/93.0,0.75,1.18)*1.75
	queue_redraw()
	front.queue_redraw()

func _draw() -> void:
	if run==null or size.y<2: return
	if run.game=="music":
		Music.room(self)
		return
	if run.game=="tunnel":
		Tunnel.room(self)
		return
	var garden:=run.game=="detective" or (run.game=="" and outside)
	var art: Texture2D=RoomArtwork.YARD_DAY if garden else RoomArtwork.ROOM_DAY
	var h:=610.0 if garden else 582.0
	var w:=minf(art.get_width(),h*size.x/size.y)
	var x:=clampf(1310-w*0.5 if garden else 900-w*0.5,0,art.get_width()-w)
	draw_texture_rect_region(art,Rect2(Vector2.ZERO,size),Rect2(x,art.get_height()-h,w,h))
	if not garden:
		draw_texture_rect(RoomArtwork.RUG,Rect2(Vector2(size.x*0.07,size.y*0.61),size*Vector2(0.86,0.34)),false)
	for actor in [pup,rabbit]:
		var radius:=36 if actor==pup else 16
		var center:Vector2=actor.position+Vector2(0,lift if actor==rabbit else 0)
		draw_rect(Rect2(center-Vector2(radius,3),Vector2(radius*2,5)),Color("51323a44"))
		draw_rect(Rect2(center-Vector2(radius-6,5),Vector2(radius*2-12,9)),Color("51323a24"))

func _tag(text: String, center: Vector2, active: bool=true) -> void:
	var box:=StyleBoxFlat.new()
	box.bg_color=INK if active else Color("fff9ee")
	box.set_corner_radius_all(10)
	var width:=caption_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+20
	front.draw_style_box(box,Rect2(center-Vector2(width/2,13),Vector2(width,26)))
	front.draw_string(caption_font,center+Vector2(-width/2,5),text,HORIZONTAL_ALIGNMENT_CENTER,width,14,Color.WHITE if active else INK)

func _wind() -> void:
	var direction:=Vector2(run.wind())
	var at:=Vector2(size.x*0.5,grass(0).y+0.5*(grass(2).y-grass(0).y))
	var side:=direction.orthogonal()
	front.draw_circle(at,18,Color("fff9ea"))
	front.draw_line(at-direction*11,at+direction*11,INK,3)
	front.draw_polyline(PackedVector2Array([at+direction*3-side*7,at+direction*11,at+direction*3+side*7]),INK,3)
	if run.phase=="wind":
		var progress:=smoothstep(0.0,1.85,run.time)
		var near:=Vector2(size.x*0.5,60)
		Leaf.draw(front,near+direction*35*(2*progress-1),1.6,sin(run.time*6)*0.45)

func _grass(i: int) -> void:
	var pt:=grass(i)
	var sway:=0.0
	if run.phase=="wind": sway=sin(PI*run.time/1.85)
	var found:=run.phase=="found" and run.target==i
	var style:=StyleBoxFlat.new()
	style.set_corner_radius_all(15)
	style.bg_color=Color("f9eda1" if found or chosen==i else "f4f4cecf")
	style.set_border_width_all(2)
	style.border_color=Color("5a8046")
	front.draw_style_box(style,Rect2(pt-Vector2(39,22),Vector2(78,44)))
	for blade in 9:
		var x:=float(blade*6-24)
		var tip:=pt+Vector2(x*1.17,-5-(blade*17)%10)
		if run.phase=="wind": tip+=Vector2(run.wind())*sway*10
		front.draw_colored_polygon(PackedVector2Array([pt+Vector2(x-5,11),tip,pt+Vector2(x+5,11)]),Color("2d6c51" if blade%2 else "73a444"))
	front.draw_rect(Rect2(pt+Vector2(-25,9),Vector2(51,4)),Color("386b48"))
	if run.variant and i==run.target and (found or (run.coached and run.phase=="search")):
		Leaf.draw(front,pt-Vector2(0,5+absf(sin(run.time*5))*7),2.1,0.35*sin(run.time*4))
	elif found:
		var bug:=pt-Vector2(0,9+absf(sin(run.time*6))*10)
		front.draw_circle(bug,10,INK)
		front.draw_circle(bug,8,Color("ed9648"))
		for dx in [-1,1]:
			front.draw_line(bug+Vector2(2*dx,-8),bug+Vector2(6*dx,-14),INK,2)
			front.draw_circle(bug+Vector2(3*dx,-2),2,INK)
			front.draw_line(bug+Vector2(8*dx,2),bug+Vector2(13*dx,6),INK,2)
		front.draw_circle(bug+Vector2(0,4),3,Color("fff5be"))

func _props() -> void:
	if run==null or not visible: return
	if run.game=="tunnel":
		Tunnel.props(self)
	elif run.game=="music":
		Music.props(self)
	elif run.phase=="result":
		_tag("Razem!",Vector2(size.x*0.5,25))
	elif run.game=="detective":
		for i in range(4): _grass(i)
		if run.variant and run.phase in ["wind","search"]: _wind()
		for index in 2:
			if run.phase=="show" and run.time<0.4+index*1.1: continue
			var ear:=index==run.step%2
			var line:=("Ucho  " if ear else "Nos  ")+run.clue(index)
			_tag(line,Vector2(size.x*(0.75 if ear else 0.25),20),run.phase!="show" or run.time<1.5+index*1.1)
