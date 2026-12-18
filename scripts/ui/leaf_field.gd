extends Control

const Game := preload("res://scripts/systems/leaf_play.gd")
const Art := preload("res://scripts/ui/leaf_art.gd")
const MOUSE := -2
const KEYBOARD := -3
var session: GameSession
var game: Game
var font: Font
var grass := Node2D.new()
var pup := PetAnimator.new()
var front := Node2D.new()
var clip := ""
var ground: Vector2
var jump := 0.0
var extra := -1.0
var finger := -1
var cursor := Vector2.ZERO
var badge := StyleBoxFlat.new()

func setup(ui: GameUI) -> void:
	session = ui.session
	game = session.play.leaves
	game.sound.connect(session.sound_requested.emit)
	font = ui.bold_font
	size = Game.FIELD
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.bg_color = Color("342945e8")
	badge.set_corner_radius_all(20)
	draw.connect(_landscape)
	add_child(grass)
	grass.draw.connect(_ground)
	add_child(pup)
	add_child(front)
	front.draw.connect(_foreground)

func reset() -> void:
	if not pup.skin: pup.set_skin(load("res://data/skins/puppy_pixel.tres"))
	pup.process_mode = Node.PROCESS_MODE_INHERIT
	finger = -1
	extra = -1
	cursor = Vector2.ZERO
	clip = ""
	update_view(0)

func stop() -> void:
	finger = -1
	pup.process_mode = Node.PROCESS_MODE_DISABLED

func _shake() -> void:
	if extra >= 0 or game.phase != "done": return
	extra = 0
	session.sound_requested.emit("bark")

func _gui_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION or finger != -1: return
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT: return
	elif not event is InputEventScreenTouch: return
	if not event.pressed or event.canceled: return
	var at: Vector2 = event.position
	if game.phase == "done":
		if Rect2(game.pile - Vector2(59,119), Vector2(118,136)).has_point(at): _shake()
	elif game.phase == "ready" and at.y > 162:
		cursor = Vector2.ZERO
		session.play_press(at / size)
		if session.play.held: finger = MOUSE if event is InputEventMouseButton else event.index
	accept_event()

# Keep ownership until this particular pointer lifts, even over the footer.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or session.play.kind != "leaves": return
	if event is InputEventKey and finger in [-1, KEYBOARD]:
		if event.keycode == KEY_SPACE:
			if not event.echo:
				if event.pressed and game.phase == "done": _shake()
				elif event.pressed and game.phase == "ready":
					if cursor == Vector2.ZERO: cursor = game.items[0].pos
					session.play_press(cursor / size)
					if session.play.held: finger = KEYBOARD
				elif not event.pressed and finger == KEYBOARD:
					finger = -1
					session.play_release(cursor / size)
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN] and game.phase in ["ready","drag"]:
			if cursor == Vector2.ZERO: cursor = game.items[0].pos
			get_viewport().set_input_as_handled()
		return
	if finger == -1 or event.device == InputEvent.DEVICE_ID_EMULATION: return
	var up := false
	if event is InputEventScreenDrag or event is InputEventScreenTouch:
		if event.index != finger: return
		up = event is InputEventScreenTouch
	elif (event is InputEventMouseMotion or event is InputEventMouseButton) and finger == MOUSE:
		if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT: return
		up = event is InputEventMouseButton
	else: return
	var at: Vector2 = get_global_transform().affine_inverse() * event.position
	if up:
		if event.pressed and not event.canceled: return
		finger = -1
		session.play_release(at / size, event.canceled)
	else: session.play_move(at / size)
	get_viewport().set_input_as_handled()

func update_view(delta: float) -> void:
	if cursor != Vector2.ZERO and game.phase in ["ready","drag"]:
		var v := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
		cursor = (cursor + v * 192 * delta).clamp(Vector2(46,211), Vector2(354,455))
		if finger == KEYBOARD: session.play_move(cursor / size)
	if extra >= 0: extra += delta
	var t := game.age
	var action := "tail_wag_stand"
	ground = game.start_pos
	jump = 0
	pup.facing_left = ground.x > 200
	if game.phase == "ready":
		if fmod(t, 5.2) > 4.2: action = "head_tilt_stand"
	elif game.phase == "drag":
		if absf(game.pile.x - ground.x) > 20: pup.facing_left = game.pile.x < ground.x
		action = "play_bow"
	elif game.phase == "rush" and t < game.impact:
		pup.facing_left = game.pile.x < ground.x
		var u := clampf((t - 0.13) / (game.impact - 0.13), 0, 1)
		var along := u * (1.55 - 0.55 * u)
		var air := clampf((t - game.launch) / Game.FLIGHT, 0, 1)
		ground = ground.lerp(game.pile, along)
		ground.x += sin(along * PI) * (13 if pup.facing_left else -13)
		jump = 4 * air * (1 - air)
		action = "play_bow" if t < 0.13 else "run"
	else:
		ground = game.pile
		pup.facing_left = ground.x > 200
		if game.phase == "rush":
			if t - game.impact < 0.37: action = "play_bow"
			elif game.earned.back() and t - game.impact < 1.16: action = "roll"
		elif extra >= 0 and extra < 1.24:
			action = "bark_stand" if extra < 0.46 else "spin"
	pup.scale = Vector2.ONE * 0.47
	pup.position = (ground - Vector2(0, 52 * jump)).round()
	if clip != action:
		pup.remaining = 0
		pup.request_clip(action)
		clip = action
	grass.queue_redraw()
	front.queue_redraw()

func _landscape() -> void:
	var yard: Texture2D = RoomArtwork.YARD_DAY
	draw_texture_rect_region(yard, Rect2(0,0,400,167), Rect2(0,0,1228,514))
	draw_texture_rect_region(yard, Rect2(0,167,400,328), Rect2(0,514,1228,373))
	draw_rect(Rect2(0,0,400,495),Color("ffde8c28"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 39941
	for i in 145:
		var at := Vector2(rng.randi_range(0,199),rng.randi_range(83,247))*2
		draw_rect(Rect2(at,Vector2(rng.randi_range(3,6)*2,2)),Color("7b963446" if i%3 else "e6ec926e"))
		draw_rect(Rect2(at+Vector2(4,-2),Vector2(4,2)), Color("f9f8aa66"))
	for i in 75:
		var x := roundf(28 * pow(rng.randf(), 2))
		var at := Vector2(397-x if i%2 else x,rng.randi_range(164,490))
		draw_rect(Rect2(at,Vector2(2,6)),Color("709343"))
		draw_rect(Rect2(at+Vector2(-2,2),Vector2(6,2)),Color("709343"))
		if i%3 == 0:
			Art.sparkle(self,at-Vector2(0,2),5)
			draw_rect(Rect2(at-Vector2(1,3),Vector2(4,3)),Color("f4a442"))
	for i in 55:
		var at := Vector2(rng.randf()*400, rng.randf()*10 + (153 if i < 34 else 482))
		Art.leaf(self,at,rng.randf_range(5,11),rng.randf()*TAU,i%4,i%3)

func _star(canvas: CanvasItem, at: Vector2, width: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10: points.append(at + Vector2.UP.rotated(i*PI/5) * width * (0.50 if i%2 else 1.0))
	canvas.draw_colored_polygon(points, color)

func _shadow(at: Vector2, width: float) -> void:
	grass.draw_set_transform(at,0,Vector2(1,0.22))
	grass.draw_circle(Vector2.ZERO,width,Color("48361c48"))
	grass.draw_set_transform(Vector2.ZERO)

func _ground() -> void:
	if game.items.is_empty(): return
	var t := game.time
	if game.stage == 0 and game.phase == "ready":
		for i in 4:
			grass.draw_dashed_line(game.items[i].pos,game.items[i+1].pos,Color("fff9dccc"),4,6)
		var path := fmod(t * 1.65, 5.2)
		if path < 4:
			var start := game.items[int(path)].pos
			Art.sparkle(grass, start.lerp(game.items[int(path)+1].pos, fmod(path,1)), 8)
		grass.draw_arc(game.items[0].pos,24+sin(4*t)*3,0,TAU,40,Color("fffce8"),2,true)
	elif game.stage == 2 and game.phase in ["ready","drag"]:
		for i in 3:
			var p := Vector2(196 + sin(1.8*t+3.2)*45 + 8*i, 115+7*i)
			grass.draw_line(p,p+Vector2(38-7*i,0),Color("fffce1cc"),3,true)
	if game.phase == "drag" and game.trail.size() >= 2:
		grass.draw_polyline(game.trail,Color("fff3ac8c"),9,true)
		grass.draw_polyline(game.trail,Color("fffbe6"),3,true)
	for item in game.items:
		if item.caught: continue
		var at := item.pos
		_shadow(at + Vector2(0,11), 12)
		if item.color == 4:
			grass.draw_circle(at,24,Color("fff29586"))
			grass.draw_arc(at,23 + 2*sin(t*4),0,TAU,32,Color("fffce8"),2,true)
			Art.sparkle(grass,at+Vector2(16,-17),6+sin(t*6)*2)
		Art.leaf(grass,at,item.width,item.rotation,item.color,item.form)
		if item.color == 4:
			_star(grass,at,10,Color("ad591c"))
			_star(grass,at,7,Color("fffde0"))
	if game.phase == "done": _burst(grass,2)
	elif game.phase == "rush" and game.age >= game.impact + 0.87: _burst(grass,game.age-game.impact)
	_shadow(ground,38 - jump*14)
	if cursor != Vector2.ZERO and game.phase in ["ready","drag"]:
		grass.draw_arc(cursor, 28, 0, TAU, 40, Color("7543cc"), 3, true)

func _pill(box: Rect2, text: String) -> void:
	front.draw_style_box(badge,box)
	front.draw_string(font, box.position+Vector2(12,25), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)

func _foreground() -> void:
	if game.items.is_empty(): return
	if game.phase == "drag" or (game.phase == "rush" and game.age < game.impact+0.12):
		_pile()
	if game.phase == "rush" and game.age >= game.impact and game.age < game.impact+0.87:
		_burst(front, game.age - game.impact)
	if game.phase == "done": _on_head()
	_pill(Rect2(12,14,163,39),"Skok %d/3" % (game.stage+1))
	for i in 3:
		var won := game.earned[i] if i < game.earned.size() else (i == game.stage and game.score >= game.goal())
		var tint := Color("fff7da") if i == game.stage else Color("90859e")
		_star(front,Vector2(110+i*22,33),10,Color("ffcc49") if won else tint)
	_pill(Rect2(284,14,104,39),"     %d / %d" % [game.score,game.goal()])
	Art.leaf(front,Vector2(304,34),23,0.3,0,0)

func _pile() -> void:
	var p := game.pile
	var n := game.gathered.size()
	for i in n:
		var item := game.gathered[i]
		var at := p + Vector2(cos(i*2.4)*sqrt(i)*8, sin(i*2.4)*sqrt(i)*5 - i*1.6)
		Art.leaf(front,at,item.width+5,item.rotation+i*0.5,item.color,item.form)
	if game.phase != "drag": return
	front.draw_arc(p,40,0,TAU,48,Color("fffbe699"),3,true)
	front.draw_arc(p,40,-PI/2,-PI/2 + TAU*game.remaining/Game.REACH,48,Color("8351de"),4,true)
	if n == 0: return
	var tag := Rect2(p - Vector2(41,81),Vector2(82,35))
	_pill(tag,"%d / %d" % [game.score,game.goal()])
	if game.score >= game.goal():
		_star(front,p+Vector2(33,-64),10,Color("ffce46"))
		Art.heart(front,ground-Vector2(0,98))

func _burst(canvas: CanvasItem, t: float) -> void:
	# A wider fan for larger piles. Each leaf lands at its own height and
	# bounces once, then settles until the next jump.
	var n := game.gathered.size()
	for i in 5+n*3:
		var leaf := game.gathered[i % n]
		var angle := i * 2.4
		var duration := 0.51 + fmod(0.13*i,0.36)
		var u := minf(1, t / duration)
		var dx := cos(angle) * (36 + n*6 + i%5*11)
		var dy := sin(angle) * (16 + i%4*5)
		var height := 35 + n*5 + (i*37)%85
		var bounce := clampf((t-duration)/0.23,0,1)
		var at := game.pile + Vector2(dx*u, dy*u - height*4*u*(1-u) - 48*bounce*(1-bounce))
		Art.leaf(canvas,at,14+i%10,leaf.rotation+u*angle,leaf.color,leaf.form)
	if game.earned.back() and t < 0.87:
		for i in 7:
			Art.sparkle(front,game.pile + Vector2.UP.rotated((i-3)*0.43)*(55+84*t),8-7*t)

func _on_head() -> void:
	var direction := -1 if pup.facing_left else 1
	var at := game.pile+Vector2(direction*19,-86)
	var color := 4 if game.gathered.any(func(item): return item.color == 4) else 1
	if extra < 0:
		at.y -= 32 * (1-smoothstep(0,0.32,game.age))
		Art.leaf(front,at,21,2.38,color,0)
		Art.sparkle(front,at+Vector2(15,-7),4+sin(game.age*6))
	elif extra < 1.35:
		var u := extra / 1.35
		Art.leaf(front,at+Vector2(direction*103*u,63*u-212*u*(1-u)),19,extra*7,color,0)
		Art.heart(front,game.pile-Vector2(0,105+24*u))
