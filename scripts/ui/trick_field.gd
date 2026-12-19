extends Control

# The rug has one coordinate space for illustration, rehearsal and hit testing.
signal performed
signal hint(text: String)
signal stroked
const Challenge := preload("res://scripts/systems/trick_challenge.gd")
const Props := preload("res://scripts/ui/trick_props.gd")
const Rabbit := preload("res://scripts/ui/bobik.gd")
const HEART := preload("res://assets/art/home/serduszko.png")
const COOKIE := preload("res://assets/art/home/ciasteczko.png")
const BASE := Vector2(400,324)
const PALM := Vector2(227,218)
const STOP := Vector2(305,157)
const CENTER := Vector2(200,177)
const ORBIT := 99.0
const ARC := TAU * 0.69
const CLIPS := {"come":"run","sit":"sit_down","lie":"lie_down","roll":"roll","bow":"play_bow","bark":"bark_stand"}
const MINT := Color("15886e")
const VIOLET := Color("7041bc")
var challenge := Challenge.new()
var score := -1
var flight := 0.0
var in_target := false
var visits := 0
var app: GameUI
var canvas := Node2D.new()
var mode := ""
var key := ""
var scene := ""
var answer := ""
var crossed := false
var clock := 0.0
var age := 0.0
var p := 0.0
var finger := -1
var turn := 0.0
var angle := 0.0
var start := -PI/2
var trail := 1.0
var crossing := 0
var night := false
var double_spin := false
var clean_photo := false
var rounded := StyleBoxFlat.new()
var pet_at := -5.0

func setup(ui: GameUI) -> void:
	app = ui
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rounded.bg_color = Color.TRANSPARENT
	rounded.draw_center = false
	rounded.border_color = Color("fff9ef")
	rounded.set_border_width_all(24)
	rounded.set_corner_radius_all(46)
	rounded.corner_detail = 10
	add_child(canvas)
	canvas.draw.connect(_paint)
	resized.connect(fit)

func fit() -> void:
	var ratio := minf(size.x / BASE.x, size.y / BASE.y)
	canvas.scale = Vector2.ONE * ratio
	canvas.position = ((size - BASE * ratio)/2).round()

func place(pt: Vector2) -> Vector2:
	return canvas.get_global_transform_with_canvas() * pt

func show_mode(state: String) -> void:
	mode = state
	age = 0
	finger = -1
	if state in ["gesture","auto","demo","assist"]:
		challenge.reset()
		if key=="roll" and state!="gesture": challenge.grab(challenge.track(0))
		flight = 0.0
		in_target = false
		visits = 0
		score = -1
	p = 1.0 if state in ["bridge","reward","after","salute"] else 0.0
	turn = 0
	start = -PI/2
	clean_photo = false
	canvas.queue_redraw()

func length() -> float:
	if key == "stay": return [1.65,2.1,2.42][crossing]
	if key == "paw": return 0.65
	return 1.24

func _process(delta: float) -> void:
	if not is_visible_in_tree() or mode.is_empty(): return
	clock += delta
	age += delta
	canvas.queue_redraw()
	if mode=="home" and clock-delta<pet_at+1.6 and clock>=pet_at+1.6: hint.emit("Co dziś pokażemy?")
	if key in Challenge.NAMES and mode in ["gesture","demo","assist","auto","landing"]:
		_play_challenge(delta)
		return
	if mode in ["demo","assist","auto"]:
		var duration := length() * (1.32 if mode == "demo" else 1.0)
		p = clampf((age - 0.24) / duration, 0, 1)
		if age > duration + 0.58:
			if mode == "demo":
				show_mode("gesture")
				hint.emit("Teraz Ty!")
			else: _finish()
	elif mode == "gesture" and finger != -1 and key != "spin" and p < 1:
		p = minf(1, p + delta / length())
		if p >= 1:
			if key == "paw": _finish()
			else:
				app.session.sound_requested.emit("duo_b")
				app.haptics.play_event("pet")
				hint.emit("Puść, kiedy chcesz!")

# Preserve the roll animation even on a quick flick. A butterfly landing
# includes the dip, a short nose touch, and the original rising frames.
func _play_challenge(delta: float) -> void:
	var manual := mode=="gesture"
	var demo := mode=="demo"
	if key=="roll":
		if manual or mode=="landing":
			p = move_toward(p,challenge.progress if manual else 1.0,delta*1.6)
			if not manual and p>=1.0: _finish()
			return
		var duration := 2.45 if demo else 1.45
		p = smoothstep(0.27,duration,age)
		challenge.drag(challenge.track(p))
		if age<duration+0.29: return
	elif manual:
		if finger!=-1: return
		flight += delta
		var inside := challenge.score_bow(Challenge.FLOWER,flight)>0
		if inside!=in_target:
			in_target = inside
			if in_target and visits<2:
				visits += 1
				app.session.sound_requested.emit("duo_b")
				app.haptics.play_event("pet")
			hint.emit("Teraz! Dotknij kwiatka" if in_target else "Zaraz wróci!")
		return
	else:
		var wait := 0.0 if mode=="landing" else (challenge.flight_time() if demo else 0.95)
		if wait>0: flight = challenge.flight_time()*minf(1,age/wait)
		p = clampf((age-wait)/1.08,0,1)
		if p<1: return
	if demo:
		show_mode("gesture")
		hint.emit("Teraz Ty!")
	else: _finish()

func _challenge_press(pt: Vector2, id: int) -> void:
	if key=="roll":
		if not challenge.grab(pt):
			hint.emit("Zacznij na dużej gwiazdce.")
			return
		hint.emit("Prowadź ją do strzałki!")
	else:
		challenge.stars = challenge.score_bow(pt,flight)
		if challenge.stars==0:
			hint.emit("Dotknij kwiatka." if in_target else "Poczekaj na motylka…")
			return
		hint.emit("Mam go!")
	finger = id

func _challenge_move(pt: Vector2, release: bool) -> void:
	if key=="roll":
		var previous := challenge.stars
		challenge.drag(pt)
		if challenge.stars>previous:
			app.session.sound_requested.emit(["duo_p","duo_b","duo_chord_p"][challenge.stars-1])
			app.haptics.play_event("pet")
		var at_end := challenge.progress>=Challenge.FINISH
		if in_target!=at_end:
			in_target = at_end
			hint.emit("Puść!" if in_target else "Jeszcze do strzałki!")
		if release and not in_target:
			show_mode("gesture")
			hint.emit("Trochę dalej, do strzałki.")
			return
	if not release: return
	finger = -1
	score = challenge.stars
	mode = "landing"
	age = 0
	if key=="bow": app.session.sound_requested.emit("duo_chord_b")
	hint.emit("Na nosku!" if key=="bow" else "Hop!")

func _finish() -> void:
	finger = -1
	mode = "bridge"
	age = 0
	p = 1.0
	performed.emit()

func _gui_input(e: InputEvent) -> void:
	if finger != -1 or e.device == InputEvent.DEVICE_ID_EMULATION or mode not in ["gesture","reward","home"]: return
	var id := -1
	if e is InputEventScreenTouch and e.pressed and not e.canceled: id = e.index
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: id = -2
	if id == -1: return
	var pt: Vector2 = canvas.transform.affine_inverse() * e.position
	accept_event()
	if mode=="home":
		if pt.distance_to(_head())<=84 and clock-pet_at>0.5:
			pet_at=clock
			app.session.sound_requested.emit("pet")
			hint.emit("Jeszcze za uszkiem…")
		return
	if mode == "reward":
		if pt.distance_to(_head()) <= 60: stroked.emit()
		else: hint.emit("Pogłaszcz mnie po głowie.")
		return
	if key in Challenge.NAMES:
		_challenge_press(pt,id)
		return
	if key == "spin":
		if pt.distance_to(CENTER) < 33:
			hint.emit("Zacznij obok pieska.")
			return
		angle = (pt - CENTER).angle()
		start = angle
	elif pt.distance_to(PALM if key == "paw" else STOP) > 49:
		hint.emit("Przytrzymaj dłoń na dywanie." if key == "paw" else "Dotknij otwartej dłoni.")
		return
	finger = id
	age = 0.0
	hint.emit({"stay":"Poczekaj na Bobika…","paw":"Już podaję!","spin":"Kręcimy!"}[key])

# Keep the owner of the gesture even outside the rug. Emulated mouse events
# and a second finger must not finish the same request twice.
func _input(e: InputEvent) -> void:
	if finger == -1 or not is_visible_in_tree() or e.device == InputEvent.DEVICE_ID_EMULATION: return
	var release := false
	if e is InputEventScreenTouch and e.index == finger: release = not e.pressed or e.canceled
	elif e is InputEventMouseButton and finger == -2 and e.button_index == MOUSE_BUTTON_LEFT: release = not e.pressed
	elif not ((e is InputEventMouseMotion and finger == -2) or (e is InputEventScreenDrag and e.index == finger)): return
	get_viewport().set_input_as_handled()
	var pt: Vector2 = canvas.get_global_transform_with_canvas().affine_inverse() * e.position
	if release and e.canceled:
		show_mode("gesture")
		hint.emit("Spróbujmy jeszcze raz.")
		return
	if key in Challenge.NAMES:
		_challenge_move(pt,release)
		return
	if key == "spin":
		var offset := pt - CENTER
		if offset.length() >= 28:
			var change := angle_difference(angle, offset.angle())
			angle = offset.angle()
			if absf(change) < PI * 0.54:
				turn += change
				p = absf(turn) / TAU
				if absf(turn) >= ARC and absf(turn - change) < ARC:
					app.session.sound_requested.emit("duo_p")
					hint.emit("Puść albo zrób obrót bis!")
	elif not release and p < 1 and pt.distance_to(PALM if key == "paw" else STOP) > 78:
		show_mode("gesture")
		hint.emit("Zatrzymaj palec na dłoni.")
		return
	if not release: return
	if (key == "spin" and absf(turn) >= ARC) or (key == "stay" and p >= 1):
		double_spin = key == "spin" and p >= 1.72
		_finish()
	else:
		show_mode("gesture")
		hint.emit({"paw":"Przytrzymaj odrobinę dłużej.","stay":"Poczekaj na zielony znak.","spin":"Spróbuj dłuższego łuku."}[key])

static func dog(c: CanvasItem, pet: PetAnimator, clip: String, frame: int, at: Vector2, factor: float) -> void:
	if not pet.skin or not pet.skin.frames: return
	var frames := pet.skin.frames
	if not frames.has_animation(clip): clip = "idle"
	frame = posmod(frame, frames.get_frame_count(clip))
	var tex := frames.get_frame_texture(clip,frame)
	c.draw_set_transform(at.round(),0,Vector2.ONE * factor)
	c.draw_texture_rect(tex,pet._frame_rect(tex,clip,frame),false)
	c.draw_set_transform(Vector2.ZERO)

static func rabbit(c: CanvasItem, at: Vector2, frame: int, px: float, right := false) -> void:
	c.draw_set_transform(at.round(),0,Vector2(-1 if right else 1,1)*px)
	c.draw_texture_rect_region(Rabbit.STRIP,Rect2(-12.5,-24,25,25),Rect2(25*frame,0,25,25))
	c.draw_set_transform(Vector2.ZERO)

static func star(c: CanvasItem, at: Vector2, r: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in 8: points.append(at + Vector2.from_angle(i*TAU/8) * r * (0.32 if i%2 else 1.0))
	c.draw_colored_polygon(points,tint)

static func oval(c: CanvasItem, at: Vector2, w: float, h: float) -> void:
	c.draw_set_transform(at,0,Vector2(w,h))
	c.draw_circle(Vector2.ZERO,1.0,Color("55203338"))
	c.draw_set_transform(Vector2.ZERO)

static func thumbnail(c: CanvasItem, pet: PetAnimator, command: String, pos: Vector2, scale_px: float) -> void:
	oval(c,pos,26*scale_px,4*scale_px)
	var clip: String = {"paw":"give_paw","spin":"spin","stay":"tail_wag_sit"}.get(command,CLIPS.get(command,"idle"))
	var f: int = {"paw":5,"spin":1,"roll":1,"bow":4}.get(command,2)
	if command == "spin":
		var center := pos - Vector2(0,23)*scale_px
		c.draw_arc(center,27*scale_px,0.12,4.87,48,VIOLET,3,true)
		var a := center + Vector2(5,-27)*scale_px
		c.draw_colored_polygon([a+Vector2(7,1),a+Vector2(-3,-6),a+Vector2(-4,5)],VIOLET)
	dog(c,pet,clip,f,pos,(0.267 if command=="spin" else 0.30)*scale_px)
	if command=="roll": Props.prop(c,pos+Vector2(24,-32)*scale_px,3,23*scale_px)
	if command=="bow": Props.prop(c,pos+Vector2(24,-19)*scale_px,0,22*scale_px)
	if command == "paw": star(c,pos+Vector2(32,-23)*scale_px,6,Color("f38e22"))
	if command == "stay": rabbit(c,pos+Vector2(32,0)*scale_px,0,0.96*scale_px)

func _hand() -> void:
	var big := key == "stay"
	var at := STOP if big else PALM
	var radius := 34.0 if big else 27.0
	var tint := MINT if p >= 1 else VIOLET
	var opacity := 1.0 if mode != "gesture" or finger != -1 else 0.68 + 0.32*trail
	canvas.draw_circle(at,radius+4,Color(Color.WHITE,opacity))
	canvas.draw_circle(at,radius,Color("b8f3d9") if p>=1 else Color("fff7db"))
	canvas.draw_arc(at,radius,0,TAU,56,tint,2,true)
	if p > 0: canvas.draw_arc(at,radius+1,-PI/2,-PI/2+TAU*p,56,MINT if p>=1 else Color("ffbe3c"),5,true)
	canvas.draw_set_transform(at,0.0 if big else -1.04, Vector2.ONE*(1.0 if big else 0.9))
	var shape := PackedVector2Array([Vector2(-8,18),Vector2(-14,9),Vector2(-20,-4),Vector2(-18,-7),Vector2(-15,-7),Vector2(-9,-1),Vector2(-10,-14),Vector2(-8,-16),Vector2(-5,-16),Vector2(-3,-5),Vector2(-3,-19),Vector2(0,-22),Vector2(3,-20),Vector2(4,-6),Vector2(5,-15),Vector2(8,-17),Vector2(11,-14),Vector2(10,-4),Vector2(13,-11),Vector2(16,-11),Vector2(18,-8),Vector2(15,7),Vector2(9,18),Vector2(-8,18)])
	canvas.draw_colored_polygon(shape,Color("ffc994"))
	canvas.draw_polyline(shape,Color("77391f"),1.8,true)
	canvas.draw_rect(Rect2(-9,14,19,6),VIOLET)
	canvas.draw_set_transform(Vector2.ZERO)

func _ring() -> void:
	var guide := (maxf(trail,0.22) if finger==-1 else trail) if mode=="gesture" else 1.0
	if guide > 0.05:
		canvas.draw_arc(CENTER,ORBIT,0,TAU,96,Color(1,1,1,0.64*guide),8,true)
		for i in 48:
			canvas.draw_arc(CENTER,ORBIT,i*TAU/48,(i+0.5)*TAU/48,3,Color(VIOLET,guide),2.6,true)
	var sweep := turn if mode=="gesture" else TAU*p
	if absf(sweep) > 0.01:
		canvas.draw_arc(CENTER,ORBIT,start,start+clampf(sweep,-TAU,TAU),96,MINT if p>=0.69 else VIOLET,6,true)
	var at := CENTER + Vector2.from_angle(start+sweep)*ORBIT
	canvas.draw_circle(at,17,Color("fffbee"))
	canvas.draw_texture_rect(COOKIE,Rect2(at-Vector2(16,16),Vector2(32,32)),false)

func _roll_x(t: float) -> float:
	return lerpf(116,242,1-t if challenge.from_right else t)

func _head() -> Vector2:
	if key=="roll": return Vector2(_roll_x(1)+37,161)
	return Vector2(234 if key=="spin" else 199,165 if scene!="night" else 205)

func _path() -> float:
	if crossing==1:
		return 0.5*smoothstep(0,0.4,p)+0.5*smoothstep(0.61,1,p)
	if crossing==2:
		return 0.45*smoothstep(0,0.31,p)-0.25*smoothstep(0.31,0.52,p)+0.8*smoothstep(0.52,1,p)
	return smoothstep(0,1,p)

func _paint() -> void:
	if not is_visible_in_tree() or mode.is_empty(): return
	canvas.draw_texture_rect_region(RoomArtwork.ROOM_NIGHT if night else RoomArtwork.ROOM_DAY, Rect2(0,0,400,324),Rect2(490,141,890,721))
	canvas.draw_texture_rect(RoomArtwork.RUG,Rect2(1,201,398,96),false,Color("ddd6ed") if night else Color.WHITE)
	var active := mode in ["demo","assist","auto","gesture","landing"]
	var guide := mode in ["demo","assist","gesture"]
	var final := mode in ["bridge","reward","salute","after"]
	var party := final and mode!="bridge" and not scene.is_empty()
	var x := 200.0 if key=="spin" else 162.0
	if key=="roll": x = _roll_x(p)
	var clip := "tail_wag_stand"
	var frame := int(clock*7)
	var lift := 0.0
	if active:
		if key=="paw":
			clip="give_paw"
			frame=mini(6,int(p*7)) if p>0 else (1 if sin(clock*4)>0 else 0)
			if guide: _hand()
		elif key=="spin" and p>0:
			clip="spin"
			frame=roundi(p*4) * (-1 if turn<0 else 1)
		elif key=="stay":
			clip="idle_lie" if scene=="night" else "tail_wag_sit"
			frame=int(clock*4)
		elif key=="roll":
			clip="roll"
			frame=3 if p>0.86 else (2 if p>0.60 else (1 if p>0.27 else 0))
			if challenge.from_right and frame in [0,2]: frame = 2-frame
			if frame==1: lift = 7*sin(PI*(p-0.27)/0.33)
		elif key=="bow":
			clip="play_bow"
			frame=0
			if p>0: frame=roundi(4*smoothstep(0,0.26,p)+3*smoothstep(0.66,1,p))
		elif CLIPS.has(key):
			clip=CLIPS[key]
			frame=mini(int(p*app.room.animator.skin.frames.get_frame_count(clip)),app.room.animator.skin.frames.get_frame_count(clip)-1)
			if key=="come":
				x=lerpf(48,162,smoothstep(0,0.85,p))
				frame=int(age*14)
	elif final:
		if key=="paw": clip="give_paw"; frame=6
		if key=="stay" or key=="sit": clip="tail_wag_sit"
		if key=="lie" or (scene=="night" and party): clip="idle_lie"
		if party and scene=="show" and age<1.12: clip="play_bow"; frame=int(age*7)
		if key=="stay" and age<0.44 and scene!="night": lift=sin(PI*age/0.44)*16
		if mode=="after" and age<1.32:
			clip={"pet":"petted_stand","treat":"treat_take_stand","play":"play_bow","praise":"tail_wag_stand"}[answer]
			frame=mini(int(age*6),app.room.animator.skin.frames.get_frame_count(clip)-1)
	elif mode=="rest":
		clip="sleep" if app.session.is_sleeping() else "idle_lie"
		frame=int(clock*2)
	elif mode=="home" and clock-pet_at<1.2:
		clip="petted_stand"
		frame=mini(5,int((clock-pet_at)*5))
	elif mode=="scenes":
		clip="play_bow"
		frame=roundi(3.5+sin(clock*1.55)*3.5)
	oval(canvas,Vector2(x,251),65,10)
	dog(canvas,app.room.animator,clip,frame,Vector2(x,249-lift),0.75)
	if active and key=="bow": Props.bloom(canvas,challenge,flight,clock,guide,p)
	if guide and key=="stay": _hand()
	if guide and key=="spin": _ring()
	var bx := 69.0 if crossed else 312.0
	var by := 262.0 if crossed else 253.0
	var hop := 0.0
	var face_right := crossed
	var asleep := (scene=="night" and party) or (mode=="rest" and app.session.is_sleeping())
	if key=="roll":
		bx=351
		by=227
		if active: hop = 19*absf(sin(p*PI*2))
	if key in Challenge.NAMES and final and age<0.81:
		hop=absf(sin(age*PI/0.405))*(28 if score==3 else 14)
	elif key=="stay" and active:
		var u := _path()
		bx=322-249*u
		by=278-16*cos(u*TAU)
		hop=absf(sin(u*3*PI))*24
		face_right=(crossing==2 and p>0.31 and p<0.52) or p>=1
	elif party and age<1.1 and not asleep and not clean_photo:
		hop=absf(sin(age*PI/0.55))*26
	oval(canvas,Vector2(bx,by),24-hop*0.21,5)
	var bunny := (16 if p<0.55 else 17) if hop>3 else (25 if fmod(clock,4.2)<0.21 else 0)
	if asleep: bunny=31 if fmod(clock,3.2)<0.3 else 30
	rabbit(canvas,Vector2(bx,by-hop),bunny,2.22,face_right)
	if guide and key=="roll": Props.trail(canvas,challenge,challenge.progress,clock,mode=="gesture" and finger!=-1)
	if mode=="demo" and (key!="bow" or flight>=challenge.flight_time()-0.15 and p<0.2):
		var pt := CENTER+Vector2.from_angle(start+TAU*p)*ORBIT if key=="spin" else (STOP if key=="stay" else PALM)
		if key=="roll": pt=challenge.track(p)
		if key=="bow": pt=Challenge.FLOWER
		canvas.draw_circle(pt,10,Color("40285688"))
		canvas.draw_circle(pt,7,Color.WHITE)
	if clean_photo: return
	canvas.draw_style_box(rounded,Rect2(Vector2.ZERO,BASE).grow(24))
	if mode in ["reward","salute","bridge"] and key in Challenge.NAMES:
		Props.finale(canvas,key,clock,age,Vector2(x,183),score==3)
	if mode in ["reward","salute","bridge"] and not asleep:
		for i in 7:
			var a := i*TAU/7
			star(canvas,Vector2(x+cos(a)*92,184+sin(a)*74),7+sin(clock*6+i*2.7)*3,Color("fffbd9") if i%2 else Color("ffdb42"))
	if mode=="home" and clock-pet_at<1.1:
		canvas.draw_texture_rect(HEART,Rect2(184,103-38*(clock-pet_at),26,26),false)
	if mode=="after":
		if answer=="treat" and age<0.8:
			var q := smoothstep(0,0.8,age)
			var radius := 17*(1-q*0.59)
			var center := Vector2(x+59+88*(1-q),169+106*(1-q)-42*sin(q*PI))
			canvas.draw_texture_rect(COOKIE,Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2),false)
		for i in 3:
			var t := age-i*0.19-(0.5 if answer=="treat" else 0.0)
			if t>=0 and t<1.35:
				var at := Vector2(x+27+(i-1)*25,124-58*t)
				canvas.draw_texture_rect(HEART,Rect2(at-Vector2(12,12),Vector2(24,24)),false,Color(1,1,1,minf(1,3*(1.35-t))))
