extends Node2D
# Layered Japandi set. Keep the 400 × 200 art coordinates independent of
# screen points and of the pixel size of the puppy's animation atlas.
const SIZE := Vector2(400, 200)
const ANCHOR := Vector2(196, 146)
const TOOLS := ["sponge", "shower", "towel_fold"]
const DAY := "res://assets/art/bath/lazienka-dzien.png"
const NIGHT := "res://assets/art/bath/lazienka-noc.png"
const SHEETS := {
	"mat": preload("res://assets/art/bath/mat.png"),
	"shadow": preload("res://assets/art/bath/shadow.png"),
	"tap": preload("res://assets/art/bath/tap.png"),
	"shower": preload("res://assets/art/bath/shower.png"),
	"bottle": preload("res://assets/art/bath/bottle.png"),
	"sponge": preload("res://assets/art/bath/sponge.png"),
	"towel": preload("res://assets/art/bath/towel.png"),
	"stool": preload("res://assets/art/bath/stool.png"),
	"towel_fold": preload("res://assets/art/bath/towel_fold.png"),
	"tub_back": preload("res://assets/art/bath/tub_back.png"),
	"water": preload("res://assets/art/bath/water.png"),
	"foam": preload("res://assets/art/bath/foam.png"),
	"duck": preload("res://assets/art/bath/duck.png"),
	"tub_front": preload("res://assets/art/bath/tub_front.png"),
	"bubble": preload("res://assets/art/bath/bubble.png"),
	"spray": preload("res://assets/art/bath/spray.png"),
	"drop": preload("res://assets/art/bath/drop.png"),
	"spark": preload("res://assets/art/bath/spark.png"),
}
# Horizontal strips. All other sprites are single frames.
const STRIPS := {
	"water": Vector2i(8, 7), "foam": Vector2i(4, 4), "duck": Vector2i(4, 4),
	"bubble": Vector2i(6, 5), "spray": Vector2i(4, 12), "spark": Vector2i(5, 9)
}
const FURNITURE := {
	"mat": Vector2(118, 174), "shadow": Vector2(92, 161), "tap": Vector2(267, 81),
	"shower": Vector2(294, 64), "bottle": Vector2(42, 92), "sponge": Vector2(59, 108),
	"towel": Vector2(328, 56), "stool": Vector2(317, 138), "towel_fold": Vector2(326, 123),
	"tub_back": Vector2(91, 112), "water": Vector2(99, 122)
}
# Center, scale and corresponding part of the coat.
const FOAM := [
	Vector4(130,131,0.9,0), Vector4(158,132,0.7,0), Vector4(198,133,0.85,1),
	Vector4(227,131,0.72,2), Vector4(273,131,0.62,2), Vector4(172,100,0.62,0),
	Vector4(189,98,0.78,1), Vector4(215,51,0.87,2)
]
const TARGETS := [Vector2(173, 114), Vector2(195, 101), Vector2(217, 113)]
var bath: BathSystem
var puppy := PetAnimator.new()
var front := Node2D.new()
var night := false
var background: Texture2D
var tool := Vector2.ZERO
var fur_scale := 1.0
var clock := 0.0
var finished_at := -1.0
var _moving_tool := -1

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background = load(NIGHT if night else DAY)
	add_child(puppy)
	puppy.set_skin(preload("res://data/skins/puppy_pixel.tres"))
	puppy.position = ANCHOR
	puppy.request_clip("idle")
	front.draw.connect(_foreground)
	add_child(front)
	if night: puppy.modulate = Color("e6d9e1")

func fit(frame: Vector2) -> void:
	# A wider screen reveals the cabinet and stool. On a small phone keep
	# the tub, spray and all three touch targets in the middle of the frame.
	scale = Vector2.ONE * maxf(frame.x / SIZE.x, frame.y / SIZE.y)
	position = (frame * 0.5 - Vector2(198, 100) * scale).round()
	position.x = clampf(position.x, frame.x - SIZE.x * scale.x, 0)
	fur_scale = clampf(1.6 / scale.x, 1, 1.22)
	puppy.scale = Vector2.ONE * (128.0 * fur_scale / puppy.skin.display_height)
	front.queue_redraw()

func target(index: int) -> Vector2:
	return ANCHOR + (TARGETS[index] - ANCHOR) * fur_scale

func sync() -> void:
	var moving := bath.stage if bath.pointer != -2 and bath.stage < 3 else -1
	if moving != _moving_tool:
		_moving_tool = moving
		queue_redraw()
	front.queue_redraw()

func _process(delta: float) -> void:
	var tick := int(clock * 24)
	clock += delta
	if bath.stage == 3 and (finished_at < 0 or clock - finished_at > 1.7): return
	if tick == int(clock * 24): return
	if bath.stage < 2: queue_redraw()
	front.queue_redraw()

func celebrate() -> void:
	finished_at = clock
	puppy.request_clip("shake")
	puppy.request_clip("tail_wag_stand")
	sync()

func _piece(layer: Node2D, key: String, at: Vector2, factor := 1.0, opacity := 1.0, age := -1.0) -> void:
	if opacity <= 0.01: return
	var sheet: Texture2D = SHEETS[key]
	var strip: Vector2i = STRIPS.get(key, Vector2i(1, 0))
	var index := int(clock * strip.y) % strip.x if age < 0 else mini(strip.x - 1, int(age * strip.y))
	var extent := Vector2(sheet.get_width() / strip.x, sheet.get_height())
	var tint := Color.WHITE
	if night:
		tint = Color("8582a7").lerp(Color("c5c6e7"), clampf(at.x / 180, 0, 1))
		tint = tint.lerp(Color("ffdaa9"), clampf((at.x - 180) / 160, 0, 1))
	tint.a = opacity
	layer.draw_texture_rect_region(sheet, Rect2(at.round(), (extent * factor).round()),
		Rect2(index * extent.x, 0, extent.x, extent.y), tint, false, true)

func _draw() -> void:
	draw_texture_rect(background, Rect2(Vector2.ZERO, SIZE), false)
	for key in FURNITURE:
		if _moving_tool >= 0 and key == TOOLS[_moving_tool]: continue
		if key == "water" and bath.stage >= 2: continue
		_piece(self, key, FURNITURE[key])

func _foam_level(index: int) -> float:
	var amount := bath.fraction(index)
	return amount if bath.stage == 0 else 1.0 - amount

func _foreground() -> void:
	if bath.stage < 2:
		for patch: Vector4 in FOAM:
			var point := Vector2(patch.x, patch.y)
			if point.y < 120: point = ANCHOR + (point - ANCHOR) * fur_scale
			var level := _foam_level(int(patch.w))
			var factor := patch.z * lerpf(0.5, 1, level)
			_piece(front, "foam", point - Vector2(19, 9) * factor, factor, minf(1, level * 1.6))
		_piece(front, "duck", Vector2(244, 109))
	_piece(front, "tub_front", Vector2(91, 129))
	if bath.stage < 2:
		for j in 7:
			var f := fposmod(j * 0.383 + clock * 0.19, 1)
			var x: float = [125,137,261,274,154,249,115][j] + sin(clock * 1.8 + j) * 3
			_piece(front, "bubble", Vector2(x, 122 - f * 56), 0.5 + j % 3 * 0.2, sin(PI * f) * _foam_level(j % 3))
	if bath.stage < 3:
		for i in 3: _draw_target(i)
		if _moving_tool >= 0: _draw_tool()
	elif finished_at >= 0:
		_draw_splash(clock - finished_at)

func _draw_target(i: int) -> void:
	var center := target(i)
	var amount := bath.fraction(i)
	if amount >= 1: return
	var radius := clampf(13.0 / scale.x, 9, 12)
	front.draw_arc(center, radius, 0, TAU, 40, Color("50321ac0"), 3, true)
	front.draw_arc(center, radius, 0, TAU, 40, Color("fff9e6"), 1.6, true)
	if amount > 0:
		front.draw_arc(center, radius, -PI / 2, -PI / 2 + TAU * amount, 40, Color("18805b"), 3, true)
	if bath.stage == 2:
		_piece(front, "drop", center - Vector2(3, 5 + sin(clock * 2 + i)), 1.2, 1 - amount)

func _draw_tool() -> void:
	match _moving_tool:
		0: _piece(front, "sponge", tool - Vector2(14, 11), 1.5)
		1:
			var start := Vector2(310, 96)
			var points := PackedVector2Array()
			for i in 17:
				points.append(start.bezier_interpolate(Vector2(329, 170), tool + Vector2(60, 4),
					tool + Vector2(9, -6), i / 16.0))
			front.draw_polyline(points, Color("794923"), 3, true)
			front.draw_polyline(points, Color("ebb869"), 1.5, true)
			_piece(front, "spray", tool - Vector2(15, 20))
			_piece(front, "shower", tool - Vector2(9, 36))
		2: _piece(front, "towel_fold", tool - Vector2(18, 12), 0.92)

func _draw_splash(age: float) -> void:
	var u := minf(1, age / 0.9)
	if u < 1:
		for j in 12:
			var x := 193 + (-1 if j % 2 == 0 else 1) * (30 + u * (34 + j * 2))
			var y := 109 - sin(u * PI) * (23 + j * 3) + u * 20
			_piece(front, "drop", Vector2(x, y), 0.9, 1 - u * u)
	for j in 3:
		var elapsed := age - 0.5 - 0.25 * j
		if elapsed >= 0 and elapsed < 5.0 / 9:
			_piece(front, "spark", [Vector2(145, 80), Vector2(184, 55), Vector2(246, 83)][j], 1, 1, elapsed)
