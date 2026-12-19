extends AcceptDialog

# The choices and short nose greeting share one illustration. Partial gestures
# live only in this window. A single validated action saves the final relief.
const Field := preload("res://scripts/ui/trick_field.gd")
const DAILY := preload("res://assets/sprites/bobik/daily.png")
var app: GameUI
var picture := Control.new()
var canvas := Node2D.new()
var hint: Label
var cuddle: Button
var sit: Button
var noses: Button
var step := 0
var elapsed := 0.0
var pet_id := ""

func setup(owner_ui: GameUI) -> void:
	app = owner_ui
	title = "Chwila bliskości"
	ok_button_text = "Wróć"
	var box := VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 7)
	add_child(box)
	box.add_child(picture)
	picture.custom_minimum_size.y = 127
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.clip_contents = true
	picture.add_child(canvas)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canvas.draw.connect(_paint)
	picture.resized.connect(_fit)
	picture.gui_input.connect(_touch)
	hint = app._label("", 15, app.INK)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(231, 42)
	box.add_child(hint)
	noses = app._button("Noski z Bobikiem", advance, true)
	cuddle = app._button("Przytul i pogłaszcz", _choose.bind(true))
	sit = app._button("Posiedź ze mną", _choose.bind(false))
	for control in [noses, cuddle, sit]: box.add_child(control)
	app._prepare_card_dialog(self)
	visibility_changed.connect(func(): set_process(visible))
	set_process(false)

func open() -> void:
	if not CareEpisode.can_soothe(app.session): return
	pet_id = app.session.pet.pet_id
	step = 0
	elapsed = 0.0
	hint.text = "Zostań chwilę ze mną.\nCo zrobimy razem?"
	noses.text = "Noski z Bobikiem"
	noses.show()
	noses.disabled = false
	cuddle.show()
	sit.visible = CareEpisode.next_action(app.session) == "sit"
	ok_button_text = "Wróć"
	popup()
	app._position_dialog(self, Vector2i(354, 500))
	_fit()

func _fit() -> void:
	var factor := maxf(picture.size.x / 400.0, picture.size.y / 324.0)
	canvas.scale = Vector2.ONE * factor
	canvas.position = Vector2((picture.size.x - factor*400)/2, clampf(picture.size.y*0.79 - factor*249, picture.size.y - factor*324, 0))

func _valid() -> bool:
	return visible and app.app_foreground and app.session.pet.pet_id == pet_id and CareEpisode.can_soothe(app.session)

func _choose(hug: bool) -> void:
	var allowed := _valid() and step == 0
	hide()
	if not allowed: return
	if hug: app.session.start_cuddle()
	else: app.session.episode.care(app.session, "sit")

func _touch(event: InputEvent) -> void:
	if step not in [1,2]: return
	if event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.pressed:
		picture.accept_event()
		advance()

func advance() -> void:
	if step == 3 or noses.disabled: return
	if not _valid():
		hide()
		return
	step += 1
	elapsed = 0
	noses.disabled = true
	match step:
		1:
			cuddle.hide()
			sit.hide()
			hint.text = "Bobik przyniósł koniczynkę.\nPrzywitamy się noskami?"
			noses.text = "Noski!"
		2:
			hint.text = "Ale łaskocze!\nPogłaszcz nas na obrazku."
			noses.text = "Pogłaszcz oboje"
		3:
			if not app.session.episode.noses(app.session):
				hide()
				return
			hint.text = "Dobrze mi z wami.\nJuż mi lepiej!"
			ok_button_text = "Wróć do pokoju"
			noses.hide()
	canvas.queue_redraw()

func _process(delta: float) -> void:
	if not visible: return
	if step < 3 and not _valid():
		hide()
		return
	if step == 2 and elapsed < 0.4 and elapsed + delta >= 0.4:
		app.session.sound_requested.emit("pet")
	elapsed += delta
	if step in [1,2] and elapsed >= (0.84 if step == 1 else 0.48): noses.disabled = false
	canvas.queue_redraw()

func _paint() -> void:
	var night := app.room.backdrop.night
	canvas.draw_texture_rect_region(RoomArtwork.ROOM_NIGHT if night else RoomArtwork.ROOM_DAY, Rect2(0,0,400,324), Rect2(490,141,890,721))
	canvas.draw_texture_rect(RoomArtwork.RUG, Rect2(1,201,398,96), false, Color("ddd6ed") if night else Color.WHITE)
	var t := minf(1, elapsed / 0.84)
	var frame := int(elapsed * 7)
	var dog := Vector2(137,249)
	var bunny := Vector2(312,253)
	var lift := 0.0
	if step == 1:
		bunny.x = lerpf(312,264,smoothstep(0,1,t))
		lift = 22 * absf(sin(t * TAU))
	elif step == 2:
		# Sniff frames 2, 1, 0 dip the actual muzzle to Bobik’s nose.
		frame = 2 if elapsed<0.12 else (1 if elapsed<0.32 else 0)
		bunny.x = lerpf(264,240,smoothstep(0,0.42,elapsed))
		lift = 10 * sin(PI * minf(1,elapsed/0.42))
	elif step == 3:
		bunny.x = lerpf(240,273,smoothstep(0,0.52,elapsed))
		lift = 37 * sin(PI * minf(1,elapsed/0.52))
	Field.oval(canvas, dog, 76, 11)
	Field.oval(canvas, bunny, 26-lift*0.22, 5)
	Field.dog(canvas,app.room.animator,["idle_lie","head_tilt_stand","sniff","tail_wag_stand"][step],frame,dog,0.77)
	if step <= 1:
		canvas.draw_texture_rect_region(DAILY,Rect2(bunny-Vector2(28,53+lift),Vector2(56,56)),Rect2(325,0,25,25))
	else: Field.rabbit(canvas,bunny-Vector2(0,lift),13 if lift>0 else 2,2.24)
	if step == 2 and elapsed > 0.35 or step == 3:
		for i in (3 if step == 3 else 1):
			var phase := fmod((elapsed+0.41*i)*0.63,1.0)
			var pos := Vector2(193+i*30,153 - 35*phase + 4*sin(i*4))
			canvas.draw_texture_rect(Field.HEART,Rect2(pos,Vector2(23,23)),false,Color(1,1,1,sin(phase*PI)))
