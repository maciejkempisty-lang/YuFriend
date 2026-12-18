extends Control

# The same six centres anchor the hit areas, the hiding places, Bobik's
# jumps and the endpoints of the scent trails.
const Game := preload("res://scripts/systems/bobik_seek.gd")
const Rabbit := preload("res://scripts/ui/bobik.gd")
const Props := preload("res://scripts/ui/seek_props.gd")
const GOLD := Color("ffce59")
const DARK := Color("342945")
var game := Game.new()
var pup := PetAnimator.new()
var front := Node2D.new()
var covers: Array[Texture2D] = []
var keys: Array[Button] = []
var caption_font: Font
var clip := ""
var finger := -1
var chosen := -1
var stamp := -1
var clock := 0.0
var scale_px := 1.0
var dog := Vector2.ZERO
var dog_home := Vector2.ZERO
var dog_end := Vector2.ZERO
var dog_phase := 0.0
var badge := StyleBoxFlat.new()
const HEART := ["0110110","1111111","1111111","0111110","0011100","0001000"]

func _ready() -> void:
	clip_contents = true
	badge.bg_color = DARK
	badge.set_corner_radius_all(14)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(pup)
	pup.set_skin(load("res://data/skins/puppy_pixel.tres"))
	add_child(front)
	front.draw.connect(_above)
	for i in Game.COUNT:
		# Keyboard/accessibility actions. Touch uses a single captured
		# pointer so a second finger can never choose another hideout.
		var key := Button.new()
		key.flat = true
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		key.pressed.connect(_pick.bind(i))
		keys.append(key)
		add_child(key)
	resized.connect(_layout)
	visibility_changed.connect(_release)

func start(hard := false) -> void:
	if covers.is_empty(): covers = Props.new().make()
	game.begin(hard)
	clock = 0.0
	show()
	_layout()
	update_view(0.0)

func stop() -> void:
	game.phase = ""
	hide()
	_release()

func _layout() -> void:
	_release()
	if not game.active(): return
	scale_px = minf(size.x/161.0,size.y/158.0)
	dog_home = size*Vector2(0.5,0.963)
	for i in keys.size():
		keys[i].position = area(i).position
		keys[i].size = area(i).size
		keys[i].accessibility_name = Game.SPOTS[game.layout[i]] + (", w oddali" if i<3 else ", z przodu")

func spot(i: int) -> Vector2:
	return (size*Vector2(0.18+0.32*(i%3),0.435 if i<3 else 0.725)).round()

func area(i: int) -> Rect2:
	var h := maxf(46.0,size.y*0.277)
	var w := size.x*0.31
	return Rect2(spot(i)-Vector2(w*0.5,h*0.87),Vector2(w,h))

func _release() -> void:
	finger = -1
	chosen = -1

func _hit(at: Vector2) -> int:
	for i in Game.COUNT:
		if area(i).has_point(at): return i
	return -1

func _pick(index: int) -> void:
	if is_visible_in_tree() and index >= 0: game.pick(index)

func _gui_input(e: InputEvent) -> void:
	if game.phase != "search" or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		_touch(e.index,e.position,e.pressed,e.canceled)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_touch(-2,e.position,e.pressed,e.canceled)
	elif (e is InputEventScreenDrag and e.index == finger) or (e is InputEventMouseMotion and finger == -2):
		if _hit(e.position) != chosen: _release()
	else: return
	accept_event()

func _touch(id: int, point: Vector2, down: bool, cancelled: bool) -> void:
	if cancelled:
		if id == finger: _release()
	elif down:
		if finger != -1: return
		finger = id
		stamp = game.revision
		chosen = _hit(point)
	elif id == finger:
		var choice := _hit(point)
		var valid := choice == chosen and stamp == game.revision
		_release()
		if valid: _pick(choice)

func _end_point(index: int) -> Vector2:
	return spot(index) + Vector2(26 if index%3==0 else -26,17)*scale_px

func update_view(delta: float) -> void:
	if not game.active() or size.x < 1: return
	clock += delta
	if game.phase != "search" or stamp != game.revision: _release()
	for i in keys.size():
		keys[i].disabled = game.phase != "search" or i in game.checked
	var action := "head_tilt_stand" if fmod(clock,3.8)<1.3 else "idle"
	var t := game.elapsed
	dog_phase = 0.0
	dog_end = dog_home
	match game.phase:
		"found","miss","sniff":
			var id := game.picked if game.phase == "miss" else game.target()
			dog_end = _end_point(id)
			var duration := Game.FOUND_TIME if game.phase=="found" else (Game.MISS_TIME if game.phase=="miss" else Game.HINT_TIME)
			dog_phase = smoothstep(0.0,0.39,t)*(1-smoothstep(duration-0.38,duration,t))
			action = "run" if t<0.39 or t>duration-0.38 else ("tail_wag_stand" if game.phase=="found" else "sniff")
		"watch": action = "sit_idle"
		"search":
			if game.helped: action = "give_paw"
			elif game.stage==2: action = "sniff"
		"result":
			action = "play_bow" if fmod(t,3.0)<1.0 else "tail_wag_stand"
			dog_end = size*Vector2(0.38,0.88)
			dog_phase = smoothstep(0,0.42,t)
	dog = dog_home.lerp(dog_end,dog_phase).round()
	pup.position = dog
	pup.facing_left = (dog_end.x<dog_home.x) != (t>0.42 and dog_phase<1.0 and dog_phase>0.0)
	if game.phase == "watch":
		pup.facing_left = spot(game.route[mini(game.route.size()-1,int(t/game.interval()))]).x < dog_home.x
	elif game.phase == "result": pup.facing_left = false
	elif dog_phase == 1: pup.facing_left = game.target()%3==0 if game.phase!="miss" else game.picked%3==0
	elif game.phase == "search" and game.helped: pup.facing_left = game.target()%3 == 0
	var h := (45.0 if game.phase=="result" else 38.0-8*dog_phase)*scale_px
	pup.scale = Vector2.ONE*h/maxf(1,pup.skin.display_height)
	if clip != action:
		pup.remaining = 0
		pup.request_clip(action)
		clip = action
	queue_redraw()
	front.queue_redraw()

func _shadow(at: Vector2, width: float, color := Color("52612966")) -> void:
	for y in range(-2,3):
		var r := (width-1.6*absi(y))*scale_px
		draw_rect(Rect2(at+Vector2(-r,y*scale_px),Vector2(2*r,ceilf(scale_px))),color)

func _landscape() -> void:
	var yard: Texture2D = RoomArtwork.YARD_DAY
	var left := 0.0 if game.stage==0 else (817.0 if game.stage==1 else 385.0)
	var crop := Rect2(left,32,941,620)
	var height := floorf(size.y*0.456)
	draw_texture_rect_region(yard,Rect2(0,0,size.x,height),crop)
	draw_texture_rect_region(yard,Rect2(0,height,size.x,size.y-height),Rect2(left,652,941,235))
	var p := scale_px
	for j in 59:
		var a := (size*Vector2(fmod(j*0.618,1.0),0.35+0.65*fmod(j*0.465,1.0))).round()
		draw_rect(Rect2(a,Vector2(3,1)*p),Color("8da64c88"))
		draw_rect(Rect2(a+Vector2(2,-1)*p,Vector2(2,1)*p),Color("eced8dad"))
	for edge in [0.0,1.0]:
		for i in 12:
			var a := Vector2(absf(edge-(i%3+1)*0.024)*size.x,(0.38+i*0.054)*size.y).round()
			draw_rect(Rect2(a,Vector2(1,3)*p), Color("73933b"))
			draw_rect(Rect2(a-Vector2(1,0)*p,Vector2(3,1)*p), Color("fff7dc" if i%2 else "ffe366"))
			draw_rect(Rect2(a-Vector2(0,1)*p,Vector2(1,2)*p), Color("fff7dc" if i%2 else "ffd948"))

func rabbit_pixel_size() -> float:
	# Only the clue above a hiding place is magnified. For the full rabbit
	# follow Gloria's zoom, with 12% over room scale for the smaller board.
	if game.phase in ["search","sniff","miss"]: return 1.07*scale_px
	return Rabbit.SCALE * (pup.scale.y / RoomLayout.PUPPY_DISPLAY_SCALE) * 1.12

func _rabbit(c: CanvasItem, at: Vector2, frame: int, portion := 1.0, left := true) -> void:
	if portion <= 0.0: return
	var px := rabbit_pixel_size()
	var h := ceilf(25*portion)
	var dest := Rect2((at-Vector2(12.5,h-1)*px).round(),Vector2(25,h)*px)
	if not left: dest.size.x *= -1
	c.draw_texture_rect_region(Rabbit.STRIP,dest,Rect2(frame*25,0,25,h))

func _peek(i: int) -> void:
	if i != game.target() or game.phase not in ["search","sniff","miss"]: return
	var pulse := fmod(game.elapsed,2.25)
	var help := game.helped and game.phase=="search"
	if game.stage==0 or help:
		var shown := 0.79 if help else (0.27 if game.hard else 0.43)
		shown += 0.19*smoothstep(0.3,0.6,pulse)*(1-smoothstep(0.97,1.25,pulse))
		var pos := spot(i)-Vector2(0,[25,20,24,25,26,23][game.layout[i]])*scale_px
		_rabbit(self,pos,2 if pulse<1.38 or not game.hard else 0,shown,i%3!=0)

func _trail(i: int, real: bool) -> void:
	var end := spot(i) + Vector2(0,5)*scale_px
	var lane := i%3
	var start := size*Vector2(0.245+0.255*lane,0.836)
	var bend := size*Vector2([0.048,0.34,0.952][lane],0.6)
	var points := PackedVector2Array([start])
	if i < 3:
		points.append(Vector2(bend.x,size.y*0.79))
		points.append(Vector2(bend.x,size.y*0.535))
	points.append(end)
	var path_length := 0.0
	for k in range(1,points.size()): path_length += points[k].distance_to(points[k-1])
	var steps := maxi(2,roundi(path_length/(11.0*scale_px)))
	var amount := clampf(game.elapsed/1.26,0,1) if game.phase=="search" else 1.0
	if not game.checked.is_empty() or game.helped: amount = 1.0
	for j in steps:
		var f := (j+0.55)/steps
		if f>amount: break
		var d := path_length*f
		for k in range(1,points.size()):
			var distance := points[k].distance_to(points[k-1])
			if d > distance+0.01:
				d -= distance
				continue
			var at := points[k-1].lerp(points[k],d/maxf(1.0,distance))
			var angle := (points[k]-points[k-1]).angle()+PI/2
			draw_set_transform(at,angle,Vector2.ONE*scale_px)
			if real or (game.hard and j < floori(steps*0.60)):
				# Round toe pads and two long hind feet, with a pale rim so
				# the shape also reads on grass without relying on colour.
				for side in [-1,1]:
					var x: float = 2.1*side
					draw_line(Vector2(x,-1.9),Vector2(x*0.83,0.9),Color("f8efbc"),3.65,true)
					for y in [-1.9,0.9]:
						draw_circle(Vector2(x if y<0 else x*0.83,y),1.85,Color("f8efbc"))
					draw_line(Vector2(x,-1.9),Vector2(x*0.83,0.9),Color("6b3826"),2.55,true)
					draw_circle(Vector2(x,-1.9),1.28,Color("6b3826"))
					draw_circle(Vector2(x*0.83,0.9),1.28,Color("6b3826"))
					draw_circle(Vector2(x*0.56,4),0.92,Color("6b3826"))
			else:
				var ink := Color("7e5632")
				draw_circle(Vector2(0,1),2,ink)
				for m in [-1,0,1]: draw_circle(Vector2(m*2,-1.7+abs(m)*0.65),0.88,ink)
			draw_set_transform(Vector2.ZERO)
			break

func _draw() -> void:
	if not game.active() or size.x<2 or scale_px<=0: return
	_landscape()
	if game.stage==2 and game.phase!="result":
		for i in game.trails: _trail(i,i==game.target())
	for i in Game.COUNT:
		var at := spot(i)
		if game.phase=="result": at.y = (0.40 if i<3 else 0.62)*size.y
		var missed := i in game.checked
		var focus := game.phase=="search" and game.helped and i==game.target()
		var t := game.elapsed
		var rattle := (game.phase=="miss" and i==game.picked) or (game.phase=="found" and i==game.target())
		var wiggle := 2.5*sin(t*34)*(1-smoothstep(0.15,0.6,t)) if rattle else 0.0
		if game.phase=="search" and i==chosen: wiggle = 1.5
		_shadow(at,22)
		if focus:
			draw_arc(at-Vector2(0,14)*scale_px,23*scale_px,0,TAU,44,Color("fffbe6"),3*scale_px,true)
			draw_arc(at-Vector2(0,14)*scale_px,23*scale_px,0,TAU,44,GOLD,1.8*scale_px,true)
		# The basket has an open handle. Show Bobik in front of the
		# handle, ending at the rim, instead of hiding him behind it.
		var basket := game.layout[i] == 1
		if not basket: _peek(i)
		var rect := Rect2((at+Vector2(-22+wiggle,-32)*scale_px).round(),Vector2(44,34)*scale_px)
		draw_texture_rect(covers[game.layout[i]],rect,false,Color("ffffff83") if missed and game.phase!="result" else Color.WHITE)
		if basket: _peek(i)
		if missed and game.phase!="result":
			draw_circle(at,7*scale_px,DARK)
			draw_line(at-Vector2(3,0)*scale_px,at+Vector2(3,0)*scale_px,Color.WHITE,2*scale_px)
	_shadow(dog,15)
	_badge()

func _badge() -> void:
	var text := ("Sprytny" if game.hard else "Chowany") + "  ·  " + str(game.stage+1) + "/3"
	if game.phase=="result": text="Razem  ·  3/3"
	var width := ceilf(caption_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)+24
	draw_style_box(badge,Rect2(8,8,width,29))
	draw_string(caption_font,Vector2(8,27),text,HORIZONTAL_ALIGNMENT_CENTER,width,14,Color("fff3d4"))
	var x := size.x-86
	draw_style_box(badge,Rect2(x,8,78,29))
	for i in 3:
		var at := Vector2(x+17+i*22,22)
		var clean := i<game.marks.size() and game.marks[i]
		var col := GOLD if clean else (Color("84e9bb") if i<game.marks.size() else Color("857e99"))
		if i<game.marks.size() and not clean:
			draw_polyline(PackedVector2Array([at+Vector2(-6,0),at+Vector2(-1,5),at+Vector2(6,-5)]),col,3,true)
		else:
			var shape := PackedVector2Array()
			for j in 10: shape.append(at+Vector2.UP.rotated(j*PI/5)*(9 if j%2==0 else 4.7))
			draw_colored_polygon(shape,col)

func _above() -> void:
	if not game.active() or size.x<1: return
	var t := game.elapsed
	match game.phase:
		"watch":
			var v := t/game.interval()
			var k := mini(floori(v),game.route.size()-1)
			var at := spot(game.route[k])
			var end := spot(game.route[mini(k+1,game.route.size()-1)])
			var f := smoothstep(0.08,0.88,fmod(v,1.0))
			var lift := sin(f*PI)
			var last := k==game.route.size()-1
			var pos := at.lerp(end,f)+Vector2(0,-19-20*lift)*scale_px
			if last: pos.y += f*11*scale_px
			_rabbit(front,pos,0 if last else (8 if lift>0.15 else 2),1-f if last else 1.0,end.x<=at.x)
		"found","result":
			# Start the first hop clear of Gloria's muzzle as she moves left.
			var at := spot(game.target()) if game.phase=="found" else size*Vector2(lerpf(0.69,0.60,dog_phase),0.88)
			var hop := sin(PI*clampf((t-0.05)/0.67,0,1)) if game.phase=="found" else maxf(0,sin(t*4.2))
			if game.phase=="found":
				at.y += (lerpf(-14,16,smoothstep(0.0,0.65,t))-18*hop)*scale_px
			else:
				at.y -= 16*hop*scale_px
			_rabbit(front,at,29 if hop>0.2 else 13,1.0,game.phase=="result" or game.target()%3!=0)
			if game.phase=="result" and t>=0.62:
				var pos := size*Vector2(0.53,0.655)-Vector2(0,1.8*sin(3*t))*scale_px
				for y in HEART.size():
					for x in 7:
						if HEART[y][x]=="1":
							front.draw_rect(Rect2((pos+Vector2(x-3,y)*scale_px).round(),Vector2.ONE*ceilf(scale_px)),Color("ff5667"))
			var burst := minf(1.0,t/0.75)
			for i in 9:
				var point := at + Vector2.UP.rotated(i*TAU/9.0)*(9+21*burst)*scale_px
				var color: Color = [GOLD, Color("fff7d4"),Color("fa8c73")][i%3]
				front.draw_rect(Rect2(point,Vector2(2,4)*scale_px*(1-burst)),color)
		"sniff":
			var end := spot(game.target())-Vector2(0,19)*scale_px
			for i in 7:
				var f := float(i+1)/7
				if f<=t/Game.HINT_TIME:
					front.draw_circle(dog_home.lerp(end,f),3.7*scale_px,DARK)
					front.draw_circle(dog_home.lerp(end,f),2.3*scale_px,GOLD)
