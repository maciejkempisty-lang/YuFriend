extends RefCounted

const PALETTES := [
	["#853922", "#c75823", "#f17e27", "#ffb749", "#ffe198"],
	["#872830", "#bc3428", "#e74c2c", "#ff7943", "#ffc071"],
	["#885126", "#b77526", "#e59929", "#ffc752", "#ffe797"],
	["#792f31", "#a13330", "#d43f36", "#e76039", "#fc9962"],
	["#9c5522", "#dd8817", "#ffc62c", "#ffe856", "#fffaae"],
]
const SHAPES := [
	[
		"       #       ",
		"      #4#      ",
		"      #43#     ",
		"   #  #43#  #  ",
		"   #4#343#4#   ",
		"#  #4443322#  #",
		"#4##3433322##3#",
		" #43233332222# ",
		"  #433332221#  ",
		" #3323232212#  ",
		"  ###22311###  ",
		"     ##1##     ",
		"      #1#      ",
		"     #1#       ",
		"     ##        ",
	],
	[
		"       #       ",
		"      #4#      ",
		"     #443#     ",
		"   #33433#     ",
		"   #44332###   ",
		"  #334332223#  ",
		" #443333221#   ",
		"  #3443321#    ",
		"  #32332221#   ",
		" #3222321##    ",
		"  ##2211#      ",
		"    ##1#       ",
		"     #1#       ",
		"     #1#       ",
		"     ##        ",
	],
	[
		"      ##       ",
		"     #44#      ",
		"     #43#      ",
		"  ###433###    ",
		"  #4433322#    ",
		"   #43322#     ",
		"  ##33322##    ",
		" #443332222#   ",
		"  #3433222#    ",
		"   ##322##     ",
		"    #321#      ",
		"     #1#       ",
		"     #1#       ",
		"     #1#       ",
		"     ##        ",
	],
]

# Shared between the menu, the pile and the airborne leaves.
static var _cache := {}

static func texture(color: int, form: int) -> Texture2D:
	var index := color * 3 + form
	if not _cache.has(index):
		var image := Image.create_empty(15, 15, false, Image.FORMAT_RGBA8)
		var palette: Array = PALETTES[color]
		for y in 15:
			for x in 15:
				var pixel: String = SHAPES[form][y][x]
				if pixel != " ":
					image.set_pixel(x, y, Color(palette[0 if pixel == "#" else int(pixel)]))
		for y in 7: image.set_pixel(7 if y < 3 else 6, 5 + y, Color(palette[1]))
		for point in [Vector2i(5,7),Vector2i(6,8),Vector2i(8,8),Vector2i(9,7)]:
			image.set_pixelv(point, Color(palette[1]))
		_cache[index] = ImageTexture.create_from_image(image)
	return _cache[index]

static func leaf(canvas: CanvasItem, at: Vector2, width: float, angle: float, color: int, form: int) -> void:
	canvas.draw_set_transform(at, angle)
	canvas.draw_texture_rect(texture(color, form), Rect2(Vector2.ONE * -width/2, Vector2.ONE * width), false)
	canvas.draw_set_transform(Vector2.ZERO)

static func sparkle(canvas: CanvasItem, at: Vector2, r: float) -> void:
	for s in [Vector2(0.46,2), Vector2(1.7,0.46), Vector2(0.9,0.9)]:
		canvas.draw_rect(Rect2(at - s * r * 0.5, s * r), Color("fffaca"))

static func heart(canvas: CanvasItem, at: Vector2) -> void:
	var shape := ["0110110","1111111","1111111","0111110","0011100","0001000"]
	for y in shape.size():
		for x in 7:
			if shape[y][x] == "1":
				canvas.draw_rect(Rect2(at + Vector2(x-3,y-3) * 3, Vector2(3,3)), Color("f54d57"))
