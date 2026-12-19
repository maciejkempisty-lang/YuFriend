class_name RoomArtwork
extends Node2D

const ROOM_DAY = preload("res://assets/art/environments/japandi/pokoj-dzien.png")
const ROOM_NIGHT = preload("res://assets/art/environments/japandi/pokoj-noc.png")
const YARD_DAY = preload("res://assets/art/environments/japandi/podworko-dzien.png")
const YARD_NIGHT = preload("res://assets/art/environments/japandi/podworko-noc.png")
const BED = preload("res://assets/art/environments/japandi/bed.png")
const BOWLS = preload("res://assets/art/environments/japandi/bowls.png")
const TOYS = preload("res://assets/art/environments/japandi/toys.png")
const GUITAR = preload("res://assets/art/environments/japandi/guitar.png")
const RUG = preload("res://assets/art/environments/japandi/rug.png")
const HAY := preload("res://assets/sprites/bobik/hay.png")
const HAY_RECT := Rect2(300,222,108,72)
const PIXEL := RoomLayout.PIXEL_SIZE
const ROPE_HANDLE := Vector2(27, 33)
var night := false
var portal_open := false
var yard_overlay_only := false
var kind := "room"
var garden_state: Dictionary = {}
var garden_key := ""
var decor: Array = []
const DECOR_ATLAS = preload("res://assets/art/environments/decor-v1.png")
const DECOR_REGIONS := {"rug": Rect2(39, 474, 449, 232), "flower": Rect2(617, 293, 275, 469), "shelf": Rect2(1040, 382, 447, 329)}
var area := Vector2.ZERO
var roll_phase := 0.0
var ball_held := false
var draw_count := 0

func configure(bounds: Vector2) -> void:
	if area == bounds: return
	area = bounds
	queue_redraw()

func _draw() -> void:
	draw_count += 1
	match kind:
		"room": _draw_room()
		"decor": _draw_decor()
		"yard": _draw_yard()
		"yard_gate": _draw_yard_gate()
		"yard_garden": _draw_yard_garden()
		"yard_dig": _draw_yard_dig()
		"yard_fetch": _draw_yard_fetch()
		"yard_outing": _draw_yard_outing()
		"yard_bush_0": _draw_yard_bush(350)
		"yard_bush_1": _draw_yard_bush(750)
		"yard_bush_2": _draw_yard_bush(1150)
		"hide_tail": _draw_hide_tail()
		"shadow":
			_pixel_ellipse(Vector2(3, 3), Vector2(60, 12), Color("39253830"))
			_pixel_ellipse(Vector2(0, 3), Vector2(39, 6), Color("28172f33"))
		"ball": _draw_ball()
		"rope": _draw_rope()
		"bed": _draw_bed()
		"food": _draw_bowl()
		"toys": _draw_toys()
		"door": _draw_door()
		"guitar_notes": _draw_guitar_notes()

# Both panoramas are calibrated to the same walk strip and camera as the original
# game. The sill, baseboard, fence and foreground have independent hit regions.
const ROOM_RECT := Rect2(0, -201, 1440, 678)
const GUITAR_RECT := Rect2(1203, 84, 75, 192)
const YARD_RECT := Rect2(-27, -156, 1584, 792)
const CLOCK_CENTER := Vector2(552, 15)
const CLOCK_RADIUS := 39.0

func _panorama(texture: Texture2D, frame: Rect2, repeat_height: float) -> void:
	# Continue the quiet top edge up to the safe area of tall displays. Only
	# repeat the bare floor below the painting, never the objects at the horizon.
	var source_size := texture.get_size()
	# Also cover the part behind the home indicator on very tall displays.
	var bottom := maxf(area.y, 1600.0)
	draw_texture_rect_region(texture, Rect2(0, -2400, area.x, 2400 + frame.position.y),
		Rect2(source_size.x * 0.5, 0, 1, 1))
	draw_texture_rect(texture, frame, false)
	if repeat_height == 0:
		draw_texture_rect_region(texture, Rect2(0, frame.end.y, area.x, bottom - frame.end.y),
			Rect2(source_size.x * 0.5, source_size.y - 1, 1, 1))
		return
	var strip := Rect2(0, source_size.y - repeat_height, source_size.x, repeat_height)
	var height := roundf(repeat_height * frame.size.y / source_size.y / PIXEL) * PIXEL
	var y := frame.end.y
	while y < bottom:
		draw_texture_rect_region(texture, Rect2(0, y, area.x, height), strip)
		y += height

func _draw_room() -> void:
	if area.x <= 0: return
	_panorama(ROOM_NIGHT if night else ROOM_DAY, ROOM_RECT, 88)
	# Cool woven fabric separates golden fur from the honey-coloured boards.
	# The collectible rug takes this same spot when selected in the Album.
	if not decor.has("rug"):
		draw_texture_rect(RUG, Rect2(510, 267, 462, 105), false, Color("c2b9d1") if night else Color.WHITE)
	draw_texture_rect(HAY,HAY_RECT,false,Color("c2b9d1") if night else Color.WHITE)
	draw_texture_rect(GUITAR, GUITAR_RECT, false, Color("a393b6") if night else Color.WHITE)
	if not night:
		# Broken light from the two shoji panels reaches the floor and the rug.
		for row in range(0, 93, 3):
			if row in [21, 24, 57, 60]: continue
			for pane in [642, 693, 744, 795]:
				_pixel_rect(Rect2(pane - row * 0.65, 264 + row, 42, 3), Color(1.0, 0.96, 0.74, 0.15))

func _draw_guitar_notes() -> void:
	for offset in [Vector2(-39, 0), Vector2(33, -24)]:
		for shadow in [true, false]:
			var pos: Vector2 = offset + (Vector2(3, 3) if shadow else Vector2.ZERO)
			var ink := Color("583431") if shadow else Color("fff3ae")
			_pixel_ellipse(pos, Vector2(9, 6), ink)
			_pixel_rect(Rect2(pos + Vector2(3, -24), Vector2(6, 24)), ink)
			_pixel_rect(Rect2(pos + Vector2(9, -21), Vector2(9, 6)), ink)

func _draw_bed() -> void:
	draw_texture_rect(BED, Rect2(-96, -78, 192, 96), false)

func _draw_bowl() -> void:
	# Food and water keep separate actions, at x=485 and x=536.
	draw_texture_rect(BOWLS, Rect2(-27, -39, 105, 45), false)

func _draw_toys() -> void:
	draw_texture_rect(TOYS, Rect2(-54, -90, 108, 99), false)

func _draw_door() -> void:
	# The closed door is painted into the wall. Open only its inner panel.
	if not portal_open: return
	_pixel_rect(Rect2(-6, -234, 114, 234), Color("52392f"))
	_pixel_rect(Rect2(0, -228, 102, 222), Color("233555") if night else Color("b4dcee"))
	_pixel_rect(Rect2(0, -105, 102, 99), Color("345665") if night else Color("abbe6b"))
	_pixel_rect(Rect2(0, -117, 102, 36), Color("595578") if night else Color("d5ac71"))
	for x in [9, 33, 57, 81]:
		_pixel_rect(Rect2(x, -123, 6, 48), Color("81708a") if night else Color("9b714a"))
	_pixel_rect(Rect2(-6, -234, 24, 228), Color("74462e"))
	_pixel_rect(Rect2(0, -228, 12, 216), Color("ce8949"))
	_pixel_rect(Rect2(12, -117, 9, 15), Color("ffd989"))

func _draw_rope() -> void:
	# A short braid hangs from the muzzle, with a loop for the player's finger.
	var outline := Color("75452d")
	var cord := Color("eab669")
	for i in 7:
		var anchor := Vector2(i * 3, 3 * i + minf(6, i * 3))
		_pixel_rect(Rect2(anchor - Vector2(6, 6), Vector2(12, 12)), outline)
	for i in 7:
		var anchor := Vector2(i * 3, 3 * i + minf(6, i * 3))
		_pixel_rect(Rect2(anchor - Vector2(3, 3), Vector2(6, 6)), cord if i % 2 == 0 else Color("b97645"))
	_pixel_ellipse(ROPE_HANDLE, Vector2(15, 15), outline)
	_pixel_ellipse(ROPE_HANDLE, Vector2(12, 12), cord)
	_pixel_ellipse(ROPE_HANDLE, Vector2(7, 7), outline)
	_pixel_rect(Rect2(12, 18, 12, 9), Color("a44e38"))
	_pixel_rect(Rect2(15, 18, 6, 6), Color("ed8b5a"))

func _draw_ball() -> void:
	var ball := Vector2.ZERO
	if not ball_held: _pixel_ellipse(ball + Vector2(0, 13), Vector2(15, 5), Color("b79364"))
	_pixel_ellipse(ball, Vector2(14, 14), Color("4d666d"))
	_pixel_ellipse(ball - Vector2(0, 1), Vector2(11, 11), Color("709ca3"))
	_pixel_rect(Rect2(ball + Vector2(roundf(sin(roll_phase) * 2) * 3 - 3, -9), Vector2(6, 3)), Color("dce8c4"))
	_pixel_rect(Rect2(ball + Vector2(roundf(sin(roll_phase) * 2) * 3 - 6, -6), Vector2(3, 12)), Color("b7d2c2"))

func _pixel_rect(rect: Rect2, color: Color) -> void:
	var origin := (rect.position / PIXEL).round() * PIXEL
	var end := (rect.end / PIXEL).round() * PIXEL
	draw_rect(Rect2(origin, end - origin), color)

func _pixel_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	if radii.x <= 0 or radii.y <= 0: return
	for row in range(floori((center.y - radii.y) / PIXEL), ceili((center.y + radii.y) / PIXEL)):
		var y := row * PIXEL
		var t := (y + PIXEL * 0.5 - center.y) / radii.y
		if absf(t) >= 1: continue
		var half_width := radii.x * sqrt(1.0 - t * t)
		var left := roundf((center.x - half_width) / PIXEL) * PIXEL
		var right := roundf((center.x + half_width) / PIXEL) * PIXEL
		draw_rect(Rect2(left, y, maxf(PIXEL, right - left), PIXEL), color)

func _draw_yard() -> void:
	if area.x <= 0: return
	var yard := YARD_NIGHT if night else YARD_DAY
	_panorama(yard, YARD_RECT, 0)
	_distant_garden()
	# Restore the fence rail in front of the distant shrubs.
	var rail := Rect2(300, 171, 801, 57)
	var scale_to_texture := yard.get_size() / YARD_RECT.size
	draw_texture_rect_region(yard, rail, Rect2((rail.position - YARD_RECT.position) * scale_to_texture, rail.size * scale_to_texture))
	var shade := Color("102b464d") if night else Color("39583830")
	_pixel_rect(Rect2(0, 267, area.x, 9), shade)
	for foot: Vector3 in [Vector3(48, 279, 147), Vector3(147, 288, 102), Vector3(1344, 288, 168),
			Vector3(1257, 294, 72), Vector3(549, 324, 84), Vector3(1008, 297, 39)]:
		_pixel_ellipse(Vector2(foot.x, foot.y), Vector2(foot.z, 12), shade)
	# A curved path starts at the gate and stays clear of the ball lane.
	for step: Vector3 in [Vector3(144, 303, 30), Vector3(123, 333, 36), Vector3(81, 369, 45),
			Vector3(93, 411, 48), Vector3(153, 462, 57), Vector3(192, 522, 63)]:
		var at := Vector2(step.x, step.y)
		var radii := Vector2(step.z, roundf(step.z / 9) * 3)
		_pixel_ellipse(at + Vector2(0, 6), radii, Color("314c60") if night else Color("8d9962"))
		_pixel_ellipse(at, radii, Color("547185") if night else Color("d5c695"))
		_pixel_rect(Rect2(at - radii * 0.5, Vector2(step.z * 0.85, 3)), Color("ffffff3d"))
	# Fixed pattern, independent of the random choices made by Gloria.
	var seedling := RandomNumberGenerator.new()
	seedling.seed = 13065
	for i in 108:
		var x := seedling.randi_range(0, 479) * 3
		var y := seedling.randi_range(117, 177) * 3
		if x < 264 or (x > 465 and x < 966 and y < 396): continue
		var at := Vector2(x, y)
		_grass(at, i % 4 == 0)
	for x in [39, 246, 432, 471, 798, 825, 885, 942, 1053, 1197, 1383]:
		_grass(Vector2(x, 270 + x % 9), x % 2 == 0)

func _distant_garden() -> void:
	# Quiet silhouettes between the mountain ridge and the top of the fence.
	# Pale timber and shoji echo the view from the house without adding a station.
	var roof := Color("293852") if night else Color("678578")
	var eave := Color("192847") if night else Color("496a61")
	var timber := Color("424368") if night else Color("af9164")
	var paper := Color("e7b075") if night else Color("f0dfb2")
	_pixel_rect(Rect2(807, 129, 111, 42), timber)
	for x in range(816, 911, 18):
		_pixel_rect(Rect2(x, 135, 12, 27), paper)
		_pixel_rect(Rect2(x, 144, 12, 3), timber)
	for i in 9:
		var width := 36 + i * 12
		_pixel_rect(Rect2(864 - width / 2, 99 + i * 3, width, 3), roof)
	_pixel_rect(Rect2(789, 126, 150, 6), eave)
	_pixel_rect(Rect2(840, 96, 48, 6), eave)
	for x in [786, 936]:
		_pixel_rect(Rect2(x, 120, 6, 9), eave)
	var leaf := Color("273e62") if night else Color("789a67")
	var tip := Color("354e74") if night else Color("98af6c")
	for mass: Vector3 in [Vector3(420, 42, 69), Vector3(504, 24, 54), Vector3(558, 15, 45),
			Vector3(756, 21, 54), Vector3(792, 33, 39), Vector3(933, 21, 57), Vector3(1011, 39, 78)]:
		var center := Vector2(mass.x, 171)
		_pixel_ellipse(center, Vector2(mass.z, mass.y), leaf)
		_pixel_ellipse(center - Vector2(6, mass.y * 0.63), Vector2(mass.z * 0.66, mass.y * 0.48), tip)

func _grass(at: Vector2, bloom: bool) -> void:
	var leaf := Color("29556a") if night else Color("859f53")
	_pixel_rect(Rect2(at, Vector2(3, 6)), leaf)
	_pixel_rect(Rect2(at - Vector2(3, 3), Vector2(3, 6)), leaf)
	_pixel_rect(Rect2(at + Vector2(6, -3), Vector2(3, 6)), leaf)
	_pixel_rect(Rect2(at + Vector2(3, 0), Vector2(3, 6)), Color("548497") if night else Color("d9df89"))
	if not bloom: return
	var petals := Color("99a6cf") if night else Color("fff3cf")
	_pixel_rect(Rect2(at - Vector2(3, 9), Vector2(9, 3)), petals)
	_pixel_rect(Rect2(at - Vector2(0, 12), Vector2(3, 9)), petals)
	_pixel_rect(Rect2(at - Vector2(0, 9), Vector2(3, 3)), Color("ebb469"))

func _draw_yard_garden() -> void:
	# Raised wooden bed. Growth remains live and comes from the saved garden state.
	if not yard_overlay_only:
		_pixel_rect(Rect2(480, 278, 144, 48), Color("715238"))
		_pixel_rect(Rect2(486, 272, 132, 42), Color("bd9160"))
		_pixel_rect(Rect2(492, 269, 120, 30), Color("6e533a"))
		_pixel_rect(Rect2(498, 275, 108, 21), Color("806444"))
		for x in [489, 612]:
			_pixel_rect(Rect2(x, 278, 6, 45), Color("e2b779"))
			_pixel_rect(Rect2(x + 6, 305, 6, 9), Color("9c7047"))
		for x in range(498, 609, 18):
			_pixel_rect(Rect2(x, 302, 12, 3), Color("d9ab72"))
	if not garden_state.is_empty() and garden_state.plant != "":
		var view := garden_state.duplicate(true)
		YardRoutines.update(view, Time.get_unix_time_from_system())
		var height := 9 + 36 * float(view.growth) / YardRoutines.GROW_TIME
		for x in [510, 550, 590]:
			_pixel_rect(Rect2(x, 294 - height, 6, height), Color("567d4b"))
			_pixel_rect(Rect2(x - 9, 280, 12, 6), Color("91ac67"))
			if view.growth >= YardRoutines.GROW_TIME:
				_pixel_ellipse(Vector2(x + 3, 294 - height), Vector2(12, 9), {"daisy": Color("fff3d5"), "poppy": Color("d97c68"), "lavender": Color("aa8cbd")}[view.plant])
				_pixel_rect(Rect2(x, 291 - height, 6, 6), Color("dfb750"))

func _draw_yard_dig() -> void:
	_pixel_ellipse(Vector2(669, 317), Vector2(65, 15), Color("6d7650"))
	_pixel_ellipse(Vector2(669, 310), Vector2(59, 18), Color("c5a676"))
	_pixel_ellipse(Vector2(669, 305), Vector2(48, 12), Color("dec492"))
	for point in [Vector2(629, 299), Vector2(692, 308), Vector2(707, 296)]:
		_pixel_rect(Rect2(point, Vector2(6, 3)), Color("f0d8a6"))

func _draw_yard_gate() -> void:
	# A separate gate opens without changing the baked fence.
	_pixel_rect(Rect2(99, 185, 99, 93), Color("765b42"))
	_pixel_rect(Rect2(105, 188, 87, 84), Color("b68a5b"))
	if portal_open:
		_pixel_rect(Rect2(120, 191, 69, 75), Color("6e8867"))
		_pixel_rect(Rect2(108, 188, 15, 84), Color("d5aa73"))
	else:
		for x in range(108, 190, 15):
			_pixel_rect(Rect2(x, 188, 12, 81), Color("dfb77d"))
			_pixel_rect(Rect2(x, 188, 3, 81), Color("f4d8a6"))
		_pixel_rect(Rect2(108, 215, 81, 6), Color("a4774e"))
		_pixel_rect(Rect2(108, 248, 81, 6), Color("a4774e"))
		_pixel_rect(Rect2(177, 233, 9, 6), Color("65533c"))
	_pixel_rect(Rect2(96, 269, 105, 6), Color("654f3e"))

func _draw_yard_fetch() -> void:
	_pixel_ellipse(Vector2(940, 310), Vector2(120, 24), Color("9ab76e"))
	_pixel_ellipse(Vector2(940, 308), Vector2(111, 18), Color("b8ca7f"))
	for x in [838, 1042]:
		_pixel_rect(Rect2(x, 263, 6, 48), Color("eed7a1"))
		_pixel_rect(Rect2(x + 6, 263, 24, 15), Color("d88363"))
		_pixel_rect(Rect2(x + 12, 278, 12, 6), Color("ae684e"))
		_pixel_rect(Rect2(x - 3, 308, 12, 6), Color("a88655"))

func _draw_yard_bush(x: int) -> void:
	_pixel_ellipse(Vector2(x, 280), Vector2(78, 18), Color("577e4e"))
	_pixel_ellipse(Vector2(x - 27, 254), Vector2(42, 32), Color("769a5d"))
	_pixel_ellipse(Vector2(x + 20, 248), Vector2(48, 39), Color("85a965"))
	_pixel_ellipse(Vector2(x - 6, 238), Vector2(41, 29), Color("99b574"))
	for offset in [-36, -12, 18, 42]:
		_pixel_rect(Rect2(x + offset, 251 + (offset % 3) * 6, 9, 6), Color("a9be7c"))
	_pixel_rect(Rect2(x - 6, 288, 12, 6), Color("caaf75"))

func _draw_yard_outing() -> void:
	_pixel_rect(Rect2(1290, 255, 9, 45), Color("8e6848"))
	_pixel_rect(Rect2(1272, 249, 48, 24), Color("9b714c"))
	_pixel_rect(Rect2(1275, 252, 42, 18), Color("e7d09d"))
	_pixel_rect(Rect2(1281, 258, 24, 3), Color("6b805c"))
	_pixel_rect(Rect2(1299, 255, 12, 3), Color("6b805c"))
	_pixel_rect(Rect2(1287, 294, 15, 6), Color("6a7650"))

func _draw_decor() -> void:
	if decor.has("heart"):
		_pixel_rect(Rect2(99, 153, 72, 72), Color("795646"))
		_pixel_rect(Rect2(105, 159, 60, 60), Color("f6e6c8"))
		var rows := ["0110110", "1111111", "1111111", "0111110", "0011100", "0001000"]
		for y in rows.size():
			for x in rows[y].length():
				if rows[y][x] == "1": _pixel_rect(Rect2(114 + x * 6, 171 + y * 6, 6, 6), Color("c87879"))
	# Collected flowers sit on the sill to either side of the puppy's head.
	for flower: String in YardRoutines.PLANTS:
		if not decor.has(flower): continue
		var x: int = {"daisy": 606, "poppy": 843, "lavender": 882}[flower]
		var color: Color = {"daisy": Color("fff3d5"), "poppy": Color("d97c68"), "lavender": Color("aa8cbd")}[flower]
		_pixel_rect(Rect2(x - 12, 186, 24, 21), Color("a45438"))
		_pixel_rect(Rect2(x - 9, 189, 12, 15), Color("db9366"))
		_pixel_rect(Rect2(x - 15, 183, 30, 6), Color("8c563c"))
		_pixel_rect(Rect2(x - 15, 183, 24, 3), Color("eda876"))
		for offset in [-9, 0, 9]:
			var top := 150 if offset == 0 else 159
			_pixel_rect(Rect2(x + offset, top, 3, 183 - top), Color("578449"))
			_pixel_rect(Rect2(x + offset - 6, top + 12, 6, 6), Color("799e50"))
			if flower == "lavender": _pixel_rect(Rect2(x + offset - 3, top - 12, 9, 18), color)
			else:
				_pixel_ellipse(Vector2(x + offset, top), Vector2(6, 6), color)
				_pixel_rect(Rect2(x + offset - 3, top - 3, 6, 6), Color("eab743"))
	if decor.has("cushion"):
		_pixel_ellipse(Vector2(342, 321), Vector2(42, 15), Color("944f42"))
		_pixel_ellipse(Vector2(342, 315), Vector2(42, 18), Color("cf7761"))
		_pixel_ellipse(Vector2(342, 312), Vector2(36, 12), Color("efab85"))
		_pixel_rect(Rect2(336, 312, 12, 3), Color("cb7558"))
	if decor.has("flags"):
		_pixel_rect(Rect2(600, -36, 330, 3), Color("71513f"))
		for x in range(606, 918, 48):
			_pixel_rect(Rect2(x, -33, 24, 24), Color("aec08c"))
			_pixel_rect(Rect2(x + 6, -9, 12, 6), Color("7d9965"))
	var placements := {"rug": Rect2(525, 255, 438, 129), "flower": Rect2(966, 174, 66, 111), "shelf": Rect2(987, -54, 117, 87)}
	for key in decor:
		if placements.has(key): draw_texture_rect_region(DECOR_ATLAS, placements[key], DECOR_REGIONS[key])

var rustle := false

func _draw_hide_tail() -> void:
	if rustle:
		for i in 5:
			var drift := fposmod(roll_phase * 0.8 + i * 0.2, 1)
			var leaf := Vector2(-60 + 12 * i + 8 * sin(drift * TAU), -12 - 45 * drift)
			leaf = (leaf / PIXEL).round() * PIXEL
			_pixel_rect(Rect2(leaf, Vector2(9, 6)), Color("52754b"))
			_pixel_rect(Rect2(leaf + Vector2(3, -3), Vector2(6, 6)), Color("bacc64"))
	# Overlapping outline segments first, then solid fur: no stripes between pixels.
	var wag := roundf(sin(roll_phase * 7) * 3) * PIXEL
	var curve := [0, 0, 3, 6, 9, 9, 6, 0]
	for layer in 2:
		for i in curve.size():
			var x := roundf((float(curve[i]) + wag * i / 7) / PIXEL) * PIXEL
			_pixel_rect(Rect2(x - (9 if layer == 0 else 6), -i * 6, 21 if layer == 0 else 15, 12 if layer == 0 else 9), Color("674831") if layer == 0 else Color("e7a75f"))
	for i in 6:
		var x := roundf((float(curve[i]) + wag * i / 7) / PIXEL) * PIXEL
		_pixel_rect(Rect2(x - 3, -i * 6, 6, 6), Color("f6ce87"))
