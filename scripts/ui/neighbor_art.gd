extends RefCounted

# Small pixel actors share their poses between the fence and the playfield.
const COATS := {
	"figa": ["262d37", "414352", "605766", "fff3d4", "d95538", "ce8050"],
	"bruno": ["603427", "b76c3d", "e39b52", "fff0ce", "36716c", "603b32"],
	"luna": ["493a38", "776052", "bd9672", "f6dfb3", "835379", "3b3436"]
}
const HEAD := [
	"   xxxxxxxx    ",
	"  xhhhhhhhhx   ",
	" xhfffwwffffx  ",
	" xfffffwffffx  ",
	" xfffofwwfofx  ",
	" xfffxfwwfxfx  ",
	"xwfffefwwfefwx ",
	"xwwfwfwwwwwfwwx",
	" xwwwwwwwwwwwwx",
	"  xwwwwwwwxxxwx",
	"   xwwwwwxxxwx ",
	"    xxwwwwwxx  ",
	"      xxxxxx   "
]
const EAR := ["   xx", "  xfx", " xofx", " xohx", "xofhx", "xxxx "]
const DROP := ["  xxxx ", " xffffx", "xfhhffx", "xfhfffx", "xfffffx", "xffffff", "xfffffx", " xfffx ", "  xxx  "]
const PERSON := [
	"   xxxxxxxx    ",
	"  xhhhhhhhhx   ",
	"  xhfffffffxx  ",
	" xfffffffffffxx",
	"  xoooooooxxx  ",
	"  xoowwwwwx    ",
	"  xoowwwewx    ",
	"  xowwwwowwx   ",
	"  xxowwwwwx    ",
	"   xxwwxxx     ",
	"  xffxwwxfx    ",
	" xfffhxxhffx   ",
	" xfhffhhfffx   ",
	" xfhffhhfffx   ",
	" xfhffhhfffx   ",
	" xfhffhhfffx   ",
	" xxhhfhhfffxx  ",
	"  xxxxxxxxxxx  ",
	"   xffx xffx   ",
	"   xffx xffx   ",
	"   xffx xffx   ",
	"   xoox xoox   ",
	"   xoooxxooox  ",
	"   xxxxxxxxxx  "
]
static func stamp(c: CanvasItem, rows: Array, x: int, y: int, p: Dictionary, mirror := false) -> void:
	for j in rows.size():
		var row: String = rows[j]
		for i in row.length():
			if row[i] == " ": continue
			c.draw_rect(Rect2(x + (row.length() - 1 - i if mirror else i), y + j, 1, 1), p[row[i]])

static func paint(c: CanvasItem, kind: String, pose: String, t: float) -> void:
	if kind in ["post", "gardener"]:
		var hat := kind == "gardener"
		var shirt := Color("628554") if hat else Color("4a75a0")
		var palette := {"x": Color("523a33"), "h": Color("e5bf74") if hat else Color("8bbdd5"), "w": Color("ffcc92"), "o": Color("77422c"), "e": Color("33221d"), "f": shirt}
		stamp(c, PERSON, -7, -24, palette)
		if hat: c.draw_rect(Rect2(-8, -21, 18, 1), palette.h)
		var dy := -2 if pose in ["joy", "paw", "fetch"] else roundi(sin(t * 3))
		c.draw_rect(Rect2(1, -11 + dy, 8, 3), palette.x)
		c.draw_rect(Rect2(2, -11 + dy, 6, 2), shirt)
		c.draw_rect(Rect2(7, -11 + dy, 2, 2), palette.w)
		if hat:
			c.draw_rect(Rect2(8, -10 + dy, 5, 4), Color("ab5f39"))
			c.draw_rect(Rect2(7, -11 + dy, 7, 2), Color("dd8844"))
			c.draw_rect(Rect2(10, -15 + dy, 1, 4), Color("35724a"))
			c.draw_rect(Rect2(8, -15 + dy, 5, 2), Color("87ab45"))
			c.draw_rect(Rect2(10, -17 + dy, 3, 2), Color("d4d85b"))
		else:
			c.draw_rect(Rect2(6, -15 + dy, 9, 6), Color("75452c"))
			c.draw_rect(Rect2(7, -14 + dy, 7, 4), Color("d79a5e"))
			c.draw_rect(Rect2(10, -14 + dy, 2, 4), Color("ffe2a5"))
		return
	if not COATS.has(kind): return
	var colors: Array = COATS[kind]
	var p := {"x": Color(colors[0]), "f": Color(colors[1]), "h": Color(colors[2]), "w": Color(colors[3]), "o": Color(colors[5]), "e": Color("201921")}
	var wave := sin(t * (15 if pose == "joy" else 8))
	var low := pose == "lie"
	var bow := pose in ["bow", "sniff"]
	var seated := pose in ["sit", "paw"]
	var running := pose in ["run", "spin"]
	var back := -5 if seated or low else -10
	var front := -5 if low or bow else (-13 if seated else -10)
	var stride := roundi(sin(t * 16) * 3) if running else 0
	var bend := roundi(wave * 3)
	var tail := back - 4 + bend if not seated and not low else -3
	for i in 10:
		var y := roundi(lerpf(back, tail, i / 9.0) - sin(i * 0.4) * 1.3)
		c.draw_rect(Rect2(-10 - i, y - 1, 2, 4), p.x)
		c.draw_rect(Rect2(-10 - i, y, 2, 2), p.f if i < 7 else p.w)
	for i in 4:
		var x := [-7, 6, -10, 5][i] as int
		x += stride if i in [1, 2] else -stride
		var y := back if i % 2 == 0 else front
		var foot := -6 if pose == "paw" and i == 3 else 0
		if i == 3 and pose == "paw": x += 5
		c.draw_rect(Rect2(x, y, 4, foot - y), p.x)
		c.draw_rect(Rect2(x + 1, y, 2, maxi(1, foot - y - 1)), p.f)
		c.draw_rect(Rect2(x, foot - 3, 6, 3), p.x)
		c.draw_rect(Rect2(x + 1, foot - 2, 4, 1), p.w)
	for i in 22:
		var y := roundi(lerpf(back, front, i / 21.0))
		var h := 5 if i > 1 and i < 20 else 3
		c.draw_rect(Rect2(i - 12, y - h, 1, 2 * h), p.x)
		c.draw_rect(Rect2(i - 12, y - h + 1, 1, 2 * h - 2), p.f if i < 16 else p.w)
		if i < 16: c.draw_rect(Rect2(i - 12, y - h + 1, 1, 2), p.o if kind == "bruno" else p.h)
	if low or bow:
		c.draw_rect(Rect2(7, -3, 11, 3), p.x)
		c.draw_rect(Rect2(8, -2, 9, 1), p.w)
	var xh := 1 if seated else (4 if bow else 2)
	var yh := front - 12 + (3 if bow or low else 0) + (roundi(sin(t * 7)) if pose == "sniff" else 0)
	if kind != "bruno":
		stamp(c, EAR, xh, yh - 4, p, true)
		stamp(c, EAR, xh + 7, yh - 4, p)
	stamp(c, HEAD, xh, yh, p)
	if kind == "bruno": stamp(c, DROP, xh - 4, yh + 2, p)
	c.draw_rect(Rect2(xh + 5, yh + 4, 1, 1), Color("fff9dc"))
	c.draw_rect(Rect2(xh + 10, yh + 4, 1, 1), Color("fff9dc"))
	if pose in ["joy", "run", "bow"]: c.draw_rect(Rect2(xh + 9, yh + 11, 2, 2), Color("ed8271"))
	c.draw_rect(Rect2(xh - 1, yh + 12, 9, 2), Color(colors[4]))
	c.draw_rect(Rect2(xh + 2, yh + 14, 3, 2), Color(colors[4]))
	c.draw_rect(Rect2(xh + 3, yh + 14, 1, 1), Color("fdea91"))
