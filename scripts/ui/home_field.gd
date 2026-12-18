extends Control

const ROOM := preload("res://assets/art/environments/japandi/pokoj-dzien.png")
const RUG := preload("res://assets/art/home/dywan.png")
const PAW := preload("res://assets/art/home/ciasteczko.png")
const HEART := preload("res://assets/art/home/serduszko.png")
const CUP := preload("res://assets/art/home/kubek.png")
const LOOP := preload("res://assets/art/home/uchwyt.png")
const FIELD := Vector2(400, 428)
const MOUSE := -2
const KEY := -3
const BOW := [Vector2(91,-105),Vector2(93,-93),Vector2(91,-79),Vector2(81,-44),Vector2(85,-27),Vector2(92,-65),Vector2(91,-86),Vector2(90,-99)]
var app: GameUI
var s: GameSession
var g: SkillPlaySystem
var font: Font
var finger := -1
var clock := 0.0
var badge := StyleBoxFlat.new()

func setup(ui: GameUI) -> void:
	app = ui
	s = app.session
	g = s.play
	font = app.bold_font
	size = FIELD
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	badge.set_corner_radius_all(20)

func _gui_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION or finger != -1: return
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT: return
	elif not event is InputEventScreenTouch: return
	if not event.pressed or event.canceled: return
	if g.kind == "socks" and g.phase == "result" and g.socks.hat:
		if event.position.distance_to(preload("res://scripts/ui/sock_art.gd").HAT) <= 64:
			g.socks.hat = false
			g.elapsed = 0
			s.sound_requested.emit("bark")
		accept_event()
		return
	s.play_press(event.position / size)
	if g.held: finger = MOUSE if event is InputEventMouseButton else event.index
	accept_event()

# The first finger owns this gesture all the way to release, even off the card.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not g.is_home_match(): return
	if event is InputEventKey and finger in [-1, KEY]:
		if event.echo: return
		if g.kind == "cups2" and event.pressed and event.keycode in [KEY_1, KEY_2, KEY_3]:
			var p := (g.biscuits.place(event.keycode-KEY_1) - Vector2(0,35)) / FIELD
			s.play_press(p)
			s.play_release(p)
		elif event.keycode == KEY_SPACE and g.kind == "tug":
			if event.pressed:
				s.play_press(g.tug_handle)
				if g.held:
					finger = KEY
					if not g.rope.tap: s.play_move(g.rope.END / FIELD)
			elif finger == KEY:
				finger = -1
				s.play_release(g.tug_handle)
		else: return
		get_viewport().set_input_as_handled()
		return
	if finger == -1 or event.device == InputEvent.DEVICE_ID_EMULATION: return
	var up := false
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if event.index != finger: return
		up = event is InputEventScreenTouch
		if up and event.pressed and not event.canceled: return
	elif finger == MOUSE and (event is InputEventMouseMotion or event is InputEventMouseButton):
		up = event is InputEventMouseButton
		if up and (event.button_index != MOUSE_BUTTON_LEFT or event.pressed): return
	else: return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position / FIELD
	if up:
		finger = -1
		s.play_release(p, event.canceled)
	else: s.play_move(p)
	get_viewport().set_input_as_handled()

func _draw() -> void:
	if not g or not g.is_home_match(): return
	draw_texture_rect_region(ROOM, Rect2(0,0,400,159), Rect2(272,91,1176,540))
	draw_texture_rect_region(ROOM, Rect2(0,159,400,269), Rect2(275,620,1175,266))
	draw_rect(Rect2(Vector2.ZERO,FIELD), Color("ffe4ac26"))
	draw_texture_rect(RUG,Rect2(0,168,400,260),false)
	if g.kind == "socks":
		preload("res://scripts/ui/sock_art.gd").draw(self, g)
		return
	if g.kind == "cups2": _cups()
	else: _tug()
	var cups := g.kind == "cups2"
	var count := 3 if cups else 5
	var results: Array = g.biscuits.history if cups else g.tug_outcomes
	var current := mini(results.size()+1, count)
	if cups and g.phase in ["between","result","reveal"]: current = results.size()
	if not cups and g.phase in ["reaction","result"]: current = maxi(1,results.size())
	_label(Vector2(70,32), ("Runda " if cups else "Wymiana ") + "%d/%d" % [current,count], "392e48ed", 17)
	var x := 371 - (count-1)*23
	badge.bg_color = Color("392e48ed")
	draw_style_box(badge, Rect2(x-18,13,23*(count-1)+36,38))
	for i in count:
		var at := Vector2(x+i*23,32)
		if i >= results.size():
			draw_arc(at,6,0,TAU,20,Color("fff9ee" if i == results.size() else "baacc9"),2.2,true)
		elif cups and results[i] == "help": _heart(at)
		elif (cups and results[i] == "solo") or (not cups and results[i]): _star(at,11)
		else: draw_circle(at,5,Color("a69bab"))

func _label(at: Vector2, text: String, color := "392e48ed", px := 17) -> void:
	var w := ceilf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)+24
	badge.bg_color = Color(color)
	draw_style_box(badge,Rect2(at - Vector2(w,px+19)*0.5,Vector2(w,px+19)))
	draw_string(font,at+Vector2(-w/2,px*0.35),text,HORIZONTAL_ALIGNMENT_CENTER,w,px,Color.WHITE)

func _shadow(at: Vector2, w: float, col := "78382036") -> void:
	draw_set_transform(at,0,Vector2(1,0.17))
	draw_circle(Vector2.ZERO,w,Color(col))
	draw_set_transform(Vector2.ZERO)

func _star(at: Vector2, r: float) -> void:
	var shape := PackedVector2Array()
	for i in 10: shape.append(at+Vector2.UP.rotated(i*TAU/10)*r*(0.47 if i%2 else 1.0))
	draw_colored_polygon(shape,Color("ffdc6b"))

func _heart(at: Vector2) -> void:
	var col := Color("ff7782")
	draw_circle(at+Vector2(-4,-3),5,col)
	draw_circle(at+Vector2(4,-3),5,col)
	draw_colored_polygon(PackedVector2Array([at+Vector2(-9,-2),at+Vector2(9,-2),at+Vector2(0,9)]),col)
	draw_rect(Rect2(at+Vector2(-5,-6),Vector2(3,3)),Color("fff8ce"))

func _twinkle(at: Vector2, r: float) -> void:
	for dir in [Vector2(2,0.48),Vector2(0.48,2)]:
		draw_rect(Rect2(at-dir*r/2,dir*r), Color("fffddb"))

func _joy(at: Vector2, t: float) -> void:
	if t < 0 or t > 1.1: return
	for i in 3:
		var v := (t-0.09*i)/0.88
		if v > 0 and v < 1: _heart(at+Vector2((i-1)*26+sin(5*v+i)*6,-43*v))
	for i in 8: _twinkle(at+Vector2.from_angle(i*TAU/8)*(12+48*t),5*sin(PI*t/1.1))

func _dog(at: Vector2, clip: String, t: float, right: bool, scale_factor: float, locked := -1) -> void:
	var pet := app.room.animator
	var frames := pet.skin.frames
	var fps: float = {"spin":8,"play_bow":10,"run":12,"tail_wag_stand":9,"idle":3}.get(clip,6)
	var frame := (floori(t*fps) if locked < 0 else locked) % frames.get_frame_count(clip)
	var tex := frames.get_frame_texture(clip, frame)
	var rect := pet._frame_rect(tex,clip,frame)
	_shadow(at,48*scale_factor/0.53)
	draw_set_transform(at.round(),0,Vector2(1 if right else -1,1)*1.12*scale_factor)
	draw_texture_rect(tex,rect,false)
	draw_set_transform(Vector2.ZERO)

func _snack(at: Vector2, kind: int, factor := 1.0, angle := 0.0) -> void:
	draw_set_transform(at,angle+(0.10 if kind else -0.13),Vector2.ONE*factor)
	draw_texture_rect(HEART if kind else PAW,Rect2(-31,-29,62,58),false)
	draw_set_transform(Vector2.ZERO)

func _crumbs(at: Vector2, size_factor: float) -> void:
	for i in 7:
		var center := at + Vector2.from_angle(i*TAU/7) * Vector2(36,20) * size_factor
		draw_rect(Rect2(center,Vector2(3,4)),Color("9d531c"))
		draw_rect(Rect2(center,Vector2(3,2)),Color("ffd676"))

func _wish(request: int) -> void:
	var at := Vector2(299,103+sin(clock*3)*2)
	badge.bg_color = Color("844827")
	draw_style_box(badge,Rect2(at-Vector2(39,30),Vector2(78,68)))
	badge.bg_color = Color("fffdf0")
	draw_colored_polygon(PackedVector2Array([at-Vector2(30,0),at+Vector2(-54,20),at+Vector2(-20,21)]),badge.bg_color)
	draw_style_box(badge,Rect2(at-Vector2(39,34),Vector2(78,68)))
	if request >= 0: _snack(at,request,0.85)
	else: draw_string(font,at+Vector2(-25,15),"?",HORIZONTAL_ALIGNMENT_CENTER,50,43,Color("7042b4"))

func _cups() -> void:
	var c := g.biscuits
	var p := g.phase
	var t := g.elapsed
	var revealed := p in ["reveal","between","result"] and not c.reviewing
	var hint := p in ["sniff","guess"] and g.eliminated != -1
	var waiting := p == "ready"
	var paw := Vector2(200,166)
	var right := true
	var pose := "idle"
	var anim_time := clock
	var dog_scale := 0.53
	if waiting: pose = "head_tilt_stand" if fmod(clock,4)>3 else "tail_wag_stand"
	if c.reviewing: paw.y -= 28
	if p == "shuffle" and absi(c.pairs[c.step].x - c.pairs[c.step].y) == 2:
		var hop := sin(PI*clampf(g.elapsed/c.durations[c.step],0,1))
		paw.y -= 27*hop
		dog_scale -= 0.081*hop
	var sniff_at := Vector2(200,166)
	if g.eliminated != -1:
		var empty := g.slots[g.eliminated]
		sniff_at = Vector2([166,289,234][empty],216)
		if hint:
			right = empty == 2
			var nose := 1.0 if p == "guess" else smoothstep(0,0.48,t)
			paw = paw.lerp(sniff_at,nose)
			pose = "run" if nose < 1 else "sniff"
	var eat := 0.0
	if revealed:
		var dest := g.slots[g.treat_cup]
		right = dest != 0
		paw = sniff_at.lerp(Vector2([166,111,234][dest],216),smoothstep(0.08,0.58,t) if p == "reveal" else 1.0)
		pose = "tail_wag_stand" if c.last_hit else "head_tilt_stand"
		if p == "reveal":
			if t < 0.58: pose = "run"
			elif c.last_hit: pose = "sniff"
		if c.last_hit: eat = smoothstep(0.52,0.90,t) if p == "reveal" else 1.0
		# Return above both cups so the celebration leaves both prizes clear.
		if c.cookies.y != -1:
			var retreat := smoothstep(0.9,1.22,t) if p == "reveal" else 1.0
			paw = paw.lerp(Vector2(200,158),retreat)
		if p == "result" and g.score == 3 and t < 0.5:
			pose = "spin"
			anim_time = t
	var places: Array[Vector2] = []
	var order := [0,1,2]
	for id in 3:
		var spot := c.point(g,id)
		_shadow(spot+Vector2(0,3),45)
		_shadow(spot+Vector2(0,1),36,"8e411e29")
		places.append(spot)
	order.sort_custom(func(a,b): return places[a].y < places[b].y)
	if c.reviewing:
		var line := PackedVector2Array()
		for i in 60:
			var at := maxf(0,c.review_time-(59-i)*0.024)
			var pos := c.replay_point(g.treat_cup,at)-Vector2(0,9)
			if line.is_empty() or line[-1].distance_to(pos) > 0.4: line.append(pos)
		if line.size() >= 2:
			draw_polyline(line,Color("ad6123aa"),10,true)
			draw_polyline(line,Color("fff581"),5,true)
	if waiting or (p == "cover" and t < 0.31) or (revealed and (p != "reveal" or t > 0.3)):
		for kind in 2:
			var id := c.cookies[kind]
			if id == -1: continue
			var e := eat if id == g.treat_cup else 0.0
			if e >= 1: continue
			var origin := places[id]-Vector2(0,13)
			var food := origin.lerp(paw+Vector2(48 if right else -48,-15),e)-Vector2(0,200*e*(1-e))
			if e < 0.1: _shadow(places[id]+Vector2(0,4),32,"853b1844")
			if id == g.treat_cup and waiting: _crumbs(places[id],1.0)
			_snack(food,kind,1-0.6*e,0.65*e)
			if id == g.treat_cup and (waiting or (revealed and e < 0.05)):
				_twinkle(food-Vector2(35,13),6+sin(clock*4)*2)
				_twinkle(food+Vector2(34,-17),7+sin(clock*4+2)*2)
	if p == "reveal" and c.last_hit and t > 0.88: _crumbs(paw+Vector2(50 if right else -50,-15),0.52)
	if not revealed and not hint: _dog(paw,pose,anim_time,right,dog_scale)
	for id: int in order:
		var pos := places[id]
		var lift := 0.0
		if id in [c.cookies.x,c.cookies.y]:
			if waiting: lift = 60+sin(clock*3)*2
			if p == "cover": lift = 60*(1-smoothstep(0,0.43,t))
			if revealed: lift = 63*smoothstep(0.12,0.38,t) if p == "reveal" else 63.0
		var wrong := revealed and not c.last_hit and id == g.selected_cup
		if wrong and lift == 0: lift = 45*smoothstep(0,0.22,t) if p == "reveal" else 45.0
		var empty := hint and id == g.eliminated
		if empty: lift = 42*(1.0 if p == "guess" else smoothstep(0.57,0.87,t))
		if p == "guess" and c.pressed == id: lift = 6
		var center := pos - Vector2(0,lift+40)
		draw_set_transform(center,0.12 if wrong else 0.0)
		draw_texture_rect(CUP,Rect2(-42,-40,84,80),false,Color(1,1,1,0.52 if empty else 1.0))
		draw_set_transform(Vector2.ZERO)
		if c.reviewing and id == g.treat_cup:
			draw_arc(center,45,0,TAU,48,Color("fff79f"),4,true)
			_twinkle(center+Vector2(33,-30),9)
		var below := Vector2(pos.x,358)
		if revealed:
			if id == g.treat_cup: _label(below,"Brawo!" if c.last_hit else "Tutaj!","13644f",16)
			elif wrong: _label(below,"Twój wybór","7041ad",16)
		elif p == "guess":
			_label(below,"Pusto" if empty else str(g.slots[id]+1),"906438" if empty else "8a4c26",16)
	if hint or revealed: _dog(paw,pose,anim_time,right,dog_scale)
	if (waiting or p == "guess") and c.cookies.y != -1: _wish(c.request)
	if p == "reveal" and c.last_hit: _joy(paw-Vector2(0,110),t-0.78)
	if p == "result" and g.score == 3 and not c.reviewing: _joy(paw-Vector2(0,112),t)

func _braid(a: Vector2, b: Vector2, sag: float, wave: float) -> void:
	var points := PackedVector2Array()
	var n := maxi(2,roundi(a.distance_to(b)/9))
	for i in n+1:
		var v := float(i)/n
		var sway := (sag+wave*sin(v*TAU-clock*20))*sin(PI*v)
		points.append(a.lerp(b,v) + Vector2(0,sway))
	draw_polyline(points,Color("683637"),18,true)
	const COLORS := ["fb6750","ffda86","3d9b8b"]
	const EDGE := ["bc443c","cb8f42","235d64"]
	const LIGHT := ["ffae76","fff5c3","88d3bc"]
	for i in n:
		var width := points[i].distance_to(points[i+1])
		draw_set_transform(points[i],points[i].angle_to_point(points[i+1]))
		draw_colored_polygon(PackedVector2Array([Vector2(-3,7),Vector2(width-2,7),Vector2(width+4,-7),Vector2(3,-7)]),Color(COLORS[i%3]))
		draw_line(Vector2(-2,6),Vector2(width-2,6),Color(EDGE[i%3]),2)
		draw_line(Vector2(-2,6),Vector2(3,-7),Color("723c32"),1.8,true)
		draw_line(Vector2(5,-5),Vector2(width+2,-5),Color(LIGHT[i%3]),2)
	draw_set_transform(Vector2.ZERO)

func _tug() -> void:
	var r := g.rope
	var phase := g.phase
	var t := g.elapsed
	var back := phase == "reaction"
	var go := phase == "warning"
	var hit := r.outcome == "hit"
	var done := phase == "result"
	var twitch := r.twitch(g)
	var pull := clampf((g.tug_handle.x*400-r.START.x)/(r.END.x-r.START.x),0,1)
	var u := smoothstep(0,0.58,t) if back else 0.0
	var at := (g.tug_handle*FIELD).lerp(r.START,u) - Vector2(8,5)*twitch
	var paw := Vector2(87+pull*(1-u)*19,299)
	var pose := "tail_wag_stand"
	var offset := Vector2(88,-105)
	var bow := -1
	if phase == "hold":
		paw.x -= 12*clampf(t/r.beat(g).x,0,1)+18*twitch
		pose = "idle"
		offset.x = 94
	elif go:
		bow = clampi(floori(t*15)+2,2,4)
		paw.x = 94
	elif back:
		if hit:
			if t < 0.42: bow = mini(7,4+floori(t*9))
			paw += Vector2(-10*_bounce(t/0.68),-19*_bounce((t-0.35)/0.48))
			at.y -= 31*_bounce((t-0.09)/0.64)
		elif t < 0.82: pose = "head_tilt_stand"
	if bow >= 0:
		pose = "play_bow"
		offset = BOW[bow]
	if done:
		paw = Vector2(114,299)
		at = Vector2(296,285)
		if g.tug_good == 5 and t < 0.5: pose = "spin"
	var mouth := Vector2(190,283) if done else paw+offset*0.70
	if phase in ["pull","drag"] and not r.tap:
		draw_circle(r.END,43,Color("fff8cebb"))
		for i in 20:
			draw_arc(r.END,38,i*PI/10,i*PI/10+0.19,4,Color("88562c"),3,true)
		for j in 2:
			var pos := r.END+Vector2(-8+j*14+sin(clock*5)*3,0)
			draw_polyline(PackedVector2Array([pos+Vector2(-5,-10),pos+Vector2(5,0),pos+Vector2(-5,10)]),Color("975325"),5,true)
	if phase == "pull":
		draw_arc(at,43+sin(clock*5)*2,0,TAU,50,Color("fffcdd"),4,true)
		_twinkle(at+Vector2(27,-31),7+sin(clock*4)*2)
		var arrow := at+Vector2(0,55+sin(clock*4)*3)
		draw_line(arrow,arrow+Vector2(0,15),Color.WHITE,4)
		for j in [-1,1]: draw_line(arrow,arrow+Vector2(j*7,7),Color.WHITE,4,true)
		_label(arrow+Vector2(0,37),"Stuknij" if r.tap else "Chwyć","613e3c")
	if go or phase == "hold":
		draw_arc(at,46,0,TAU,64,Color("fff5cd"),10,true)
		draw_arc(at,46,-PI/2,-PI/2+TAU*(1-t/r.beat(g).y if go else 1.0),64,Color("19826b" if go else "ac603b"),6,true)
		if twitch > 0.05:
			for i in [-1,0,1]:
				var pos := paw+Vector2(18*i,-142+absi(i)*6)
				draw_line(pos,pos+Vector2(5*i,-9*twitch-6),Color("a24a29"),4,true)
		if go:
			for i in 8: _twinkle(paw+Vector2.from_angle(i*TAU/8)*Vector2(72,58)-Vector2(0,46),5+sin(t*7)*2)
	_shadow(Vector2(at.x,320),46)
	var sag := 4.0 if go or phase == "hold" else (18.0 - 14*pull*(1-u))
	var wave := 9*twitch if not back else (16*maxf(0,1-t/0.67) if hit else 0.0)
	_braid(mouth,at-Vector2(25,0),sag,wave)
	draw_texture_rect(LOOP,Rect2(at-Vector2(41,41),Vector2(82,82)),false)
	_dog(paw,pose,t if pose == "spin" else clock,true,0.70,bow)
	if back and hit or done and g.tug_good == 5: _joy(paw-Vector2(0,139),t)
	if phase == "hold": _label(Vector2(200,100),"Czekaj…" if r.tap else "Trzymaj…","49365c",23)
	elif go: _label(Vector2(200,100),"STUKNIJ!" if r.tap else "PUŚĆ!","08775e",26)
	elif back:
		var title := ("W punkt!" if r.sharp else "Brawo!") if hit else ("Jeszcze raz" if g.tug_round == 0 else "Prawie!")
		_label(Vector2(200,100),title,"08775e" if hit else "49365c",23)
		if r.sharp:
			for i in 8: _twinkle(at+Vector2.from_angle(i*TAU/8)*(47+minf(t,0.55)*110),8*_bounce(t/0.68))

func _bounce(v: float) -> float:
	return 4*v*(1-v) if v >= 0 and v < 1 else 0.0
