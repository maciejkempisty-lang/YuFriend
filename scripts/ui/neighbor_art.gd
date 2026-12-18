extends RefCounted

# Small pixel actors share their poses between the fence and the playfield.
const COATS := {
	"mika": ["743b23", "e68938", "ffc572", "fff6da", "308c96", "ae5929"],
	"figa": ["262d37", "414352", "605766", "fff3d4", "d95538", "ce8050"],
	"bruno": ["603427", "b76c3d", "e39b52", "fff0ce", "36716c", "603b32"],
	"luna": ["493a38", "776052", "bd9672", "f6dfb3", "835379", "3b3436"]
}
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
	# Work on the same apparent ~40-pixel silhouette as the puppy. Keep
	# all pivots on the grid, with both hind feet touching y=0.
	var ink := Color(colors[0])
	var coat := Color(colors[1])
	var light := Color(colors[2])
	var cream := Color(colors[3])
	var dark := coat.lerp(ink,0.54)
	var p := {"x":ink,"f":coat,"h":light,"w":cream,"o":dark,"e":Color("241925"),
		"s":cream.lerp(Color("986450"),0.32),"a":Color("ffcd95"),"b":Color("fff9e0"),"r":Color("cd6553")}
	var run := pose in ["spin","run"]
	var low := pose=="lie"
	var sit := pose in ["sit","paw"]
	var bent := pose in ["bow","sniff"]
	var step := sin(t*14.0) if run else 0.0
	var lift := roundi(absf(step)*2)
	var bob := roundi(sin(t*(6 if pose=="sniff" else 2.8)))
	var wag := roundi(sin(t*(14 if pose=="joy" else 6))*2.0)
	var stride := roundi(4*step)
	var short := 3 if kind=="mika" else 0
	var rump := -16 if not sit else -14
	var back := -13 if sit or low else -22+short-lift
	# Tail stays attached to the haunch as the spine pivots.
	if short>0:
		stamp(c,STUB,rump-2,back+3+wag/2,p)
	elif sit or low:
		if kind == "luna": stamp(c, BRUSH_DOWN, rump-11, -9, p)
		else: stamp(c,TAIL_DOWN,rump-8,-10,p)
	elif kind == "luna":
		stamp(c, BRUSH, rump-10, back+3+wag, p)
	elif kind == "figa":
		stamp(c, PLUME, rump-9, back-5+wag, p)
	else:
		stamp(c,TAIL,rump-9,back-3+wag,p)
	# Body and feet have separate pivots. A seated haunch supports the
	# weight when the front paw is raised, a bow keeps both elbows low.
	if not low and not sit:
		stamp(c,FAR_LEG,-10+stride,-13-lift,p)
	if not low and not bent:
		stamp(c,FAR_LEG,8-stride,-13-lift,p)
	if sit:
		stamp(c,SEATED,-15,-24,p)
		if pose=="paw": stamp(c,OFFER,5,-18,p)
		else: stamp(c,LEG,1,-17,p)
	elif low:
		stamp(c,RELAX,-17,-13,p)
		stamp(c,FRONT,2,-7,p)
	else:
		stamp(c,BENDING if bent else BODY,-16,back,p)
		if kind=="bruno": stamp(c,SADDLE,-11,back+1,p)
		if kind=="luna": stamp(c,RUFF,-15,back+1,p)
		stamp(c,HIND,-15-stride,-14-lift,p)
		if bent: stamp(c,FRONT,1,-7,p)
		elif short>0: stamp(c,SHORT_LEG,1+stride,-13-lift,p)
		else: stamp(c,LEG,1+stride,-17-lift,p)
	var hx := -1 if sit else (3 if bent else 1)
	var hy := (-39 if sit else (-24 if bent or low else -37+short-lift)) + bob
	var collar_y := mini(-6,hy+18)
	if not low and not bent:
		stamp(c,BIB,hx-1,collar_y-3,p)
		c.draw_rect(Rect2(hx,collar_y,14,2),Color(colors[4]))
		c.draw_rect(Rect2(hx+9,collar_y+2,3,3),Color("c58337"))
		c.draw_rect(Rect2(hx+9,collar_y+2,2,2),Color("ffdf80"))
	# Keep the eye on the same grid in every pose. The ear, cheek and
	# tail silhouettes distinguish the dogs even in a small group.
	if kind != "bruno":
		stamp(c, EAR, hx+9, hy-(5 if kind == "luna" else 4), p)
	stamp(c, HEAD, hx, hy, p)
	match kind:
		"bruno":
			stamp(c, DROP, hx-3, hy+4+lift, p)
		"figa":
			stamp(c, COLLIE_CHEST, hx-2, hy+13, p)
			stamp(c, FOLD, hx-4, hy-3+lift, p)
		"luna":
			stamp(c, MANE, hx-5, hy+6, p)
			stamp(c, EAR, hx-2, hy-5+lift, p, true)
			stamp(c, MASK, hx+9, hy+2, p)
		"mika":
			stamp(c, EAR, hx-1, hy-6+lift, p, true)
	if kind in ["figa", "luna"] and not low and not bent:
		c.draw_rect(Rect2(hx+3,collar_y-1,2,2), Color(colors[4]))
		c.draw_rect(Rect2(hx+5,collar_y,4,2), Color(colors[4]))
	if fposmod(t,4.7)<0.12:
		c.draw_rect(Rect2(hx+12,hy+7,4,5),coat)
		c.draw_rect(Rect2(hx+12,hy+10,4,1),ink)
	if pose in ["joy","run","bow"]: c.draw_rect(Rect2(hx+17,hy+16,3,2),p.r)

const FOLD := [
	"     xxxx",
	"   xxhhhhx",
	"  xhhffhfxx",
	" xhfffooffx",
	"xhhffooofffx",
	"xhffooxofffx",
	" xfooxsxfffx",
	" xooxssxffo",
	"  xxassxfoo",
	"    xoxffo",
	"     xooo",
	"      xx"]
const COLLIE_CHEST := [
	"  xhfffsww",
	" xhfffsww",
	"xofffswws",
	" xooswwsw",
	"   xswwww",
	"  xswbwsw",
	"   xwswws",
	"   xssws",
	"    xsws",
	"    xss",
	"     x"]
const PLUME := [
	"    xxx",
	"  xxwwx",
	" xwbbwx",
	"xwbbwsx",
	"xwbwwsx",
	" xwswsfx",
	" xswshffxx",
	" xssfhfhfhxx",
	"  xxofffffffx",
	"   xofffffffx",
	"   xxoofooffx",
	"     xxooxxx",
	"       xx"]
const BRUSH := [
	"           xxxx",
	"         xxhhhhx",
	"        xhhffhfx",
	"       xhfffhffx",
	"     xxhhffofffx",
	"   xxhhhffoooofx",
	" xxhffhffoooffx",
	"xfofffhffoooxx",
	" xxooooffoox",
	" xoooxoooxx",
	"  xxxx xx"]
const BRUSH_DOWN := [
	"          xxxx",
	"        xxhfffx",
	"       xhhffffx",
	"     xxhhhffofx",
	"   xxhffhffoofx",
	" xxhfffffoooox",
	"xooffffooooxx",
	" xxxooooxxx",
	"    xxxx"]
const MANE := [
	"    xhfffff",
	"   xhhffoh",
	"   xhffohfh",
	" xxhfffofhf",
	"  xhfffhfhfw",
	" xhhffhfffw",
	"xhhffhfffsww",
	" xffffofswww",
	"  xffoffswsww",
	" xhffofssww",
	"  xofofswws",
	"  xoofswws",
	" xoffssws",
	"  xofssw",
	"   xofs",
	"    xo"]
const MASK := [
	"ffffff",
	"ffffhff",
	"ffhhffof",
	"fhfffoof",
	"ffooooof",
	" of    oo",
	" oo    oo",
	"  h    oo",
	"       ooo",
	"      ooooo",
	"      ssoooos"]
const TAIL := [" xx","xwwx","xswwx","xswwwx"," xswffxxx"," xshhhhhhxx","  xofffffffx","   xoofffffx","    xxoooffx","      xxxxx"]
const TAIL_DOWN := [" xx","xwwx","xswwxx","xswwffxxx"," xshhhhhhhx"," xoffffffffx","  xoooffffffx","   xxoooffffx","     xxxxxxx"]
const STUB := [" xxx","xwhhx","xswhhx"," xsfffx","  xxxx"]
const SADDLE := ["    xxxxxx","  xxxxxxxxxxx"," xxxxxxxxxxxxxx"," xxxxxxxxxxxxxxx","  oxxxxxxxxxxxxx","    ooxxxxxxxxxo","       ooxxxxxo","           oo"]
const SEATED := [
	"                  xxxx",
	"                xxhhhfxx",
	"               xhhhhffffx",
	"              xhhffhfffoox",
	"             xhhffhfffffswx",
	"            xhhffffffooswwx",
	"           xhhffhffffoswwwwx",
	"          xfhfffffffooswwwwx",
	"         xhhffhfffffoswwswwx",
	"       xxhhffffffffoswwwwsx",
	"     xxhhfffffffffoooswswwx",
	"    xhhhhffhfffffooosswwsx",
	"   xhhffhffffffffooossswx",
	"  xhhfffffhhfffffooosssx",
	" xhhffffffffffoooffoosx",
	" xhfffhfhhffffoxooooox",
	"xhhfffffffhffffxoooox",
	"xhfffffofffffofxooox",
	"xffhfffossssoofxxxx",
	"xooffooswwwswxxx",
	" xoffffowwwwwwswx",
	" xoooffoswwwwswswx",
	"  xxooosswswswswsx",
	"    xxxxxxxxxxxxx"]
const BODY := [
	"                   xxxxx",
	"     xxxxxx     xxxhhhhhxx",
	"   xxhhhhhhxxxxxhhhhffffffx",
	"  xhhffhhhhhhhhhffhfffffffxx",
	" xhhffhfffhffffhfffffffswwwwx",
	" xhfffffffhfffffffhfffswwwwwx",
	"xhhffhfffffffhffffffooswwwwwwx",
	"xhfffffffffffffffffooswwwwswwx",
	"xhfhhffhfffofffffffosswsswwwsx",
	"xfffffhhfffooofofofoswwwwwssx",
	"xffoffffffooooooofoooswwswsx",
	"xoooffffooxxxxxxoofooosssxx",
	" xoooffoox      xxofooosx",
	"  xooffox         xxooxx",
	"   xxxx"]
const BENDING := [
	"     xxxx",
	"   xxhhhhxxx",
	"  xhhhhfhhhhxx",
	" xhhffhffhffhhxx",
	" xhffffhffffffhhxx",
	"xhhffhfffffffhfhhfxx",
	"xhffffffffffhffffhhfxxx",
	"xhfffhffhfffffffffffhhhhxx",
	"xfffhffffoffffhfffffhhffffx",
	"xffofffffoooofofffffffoffffx",
	"xoooffffooxxoooffffoooswwswwx",
	" xxoooffox  xooooffooswwwwwwx",
	"   xooox     xxoooooswswwwwsx",
	"    xxx        xxooswwwwsswx",
	"                 xxoswwwwsx",
	"                   xossswx",
	"                    xxxxx"]
const RELAX := ["      xxxxx","    xxhhhhhxxxxxxx","   xhhffhhhhhhhhhhxxxx","  xhhfffffffhffffhfhfhxx"," xhfffffhhffffffffhfffffxx"," xhfffhhfhhfffhfffffsswwwx","xhhfffffffffffhffffoswwssx","xhffffoofffffoofooswswwwx","xfffoofooswwwwfoooswwssx","xooofffffoswwwwwwsssssxx"," xooffffooswwsswwswswx","  xxooffooswswswswswx","    xxxxxxxxxxxxxxxx"]
const BIB := [" xfswwswwwwsssx"," xosswwwwwwwwwsx","  xosssswwsswsx","  xossssssssssxx","  xosssssssssswx"," xoswwwwwswwwwx"," xfswwswwwwwwsx","  xoswwwwwswsx","  xfswswwwssx","  xossswwssx","   xosssssx","    xxsssx","      xxx"]
const FAR_LEG := [" xooox"," xooox"," xooox"," xooox","  xoox","  xoox","  xoox","  xoox","  xssx","  xssxx","  xswwwx","  xswswx","   xxxx"]
const LEG := [" xhhfffx"," xhfffx"," xhffox"," xfffox","  xhffx","  xffox","  xffox","  xfffxx","   xffox","   xffox","   xffox","   xswox","   xswwxx","  xwwwwwsx","  xwwswswx","  xsswswsx","   xxxxxx"]
const SHORT_LEG := [" xhhfffx"," xhfffx"," xhffox"," xfffox","  xhffx","  xffox","  xffox","  xswox","  xswwxx"," xwwwwwsx"," xwwswswx"," xsswswsx","  xxxxxx"]
const HIND := [" xhhfffh"," xhfffhff"," xffhffffx"," xffhfffox"," xffffffox"," xoooffox"," xffffox","xofhoox","xoffox","xofssx"," xsswwxx"," xwwswswx"," xsswswsx","  xxxxxx"]
const OFFER := [" xhffffffxxxxxx"," xhhfffhhhhhhssxx"," xhfffffffoswwwwsx"," xfffffoooswwswswx","  xoooffooswwswswx","   xoooxxxssssssx","    xxx   xxxxxx"]
const FRONT := [" xhhhffo"," xhfffhxx"," xhffhhhhxxxxx","  xhfffooswwwwxx","   xoooffoswswswx","    xxoosswswswsx","      xxxxxxxxxx"]
const HEAD := [
	"     xxhxxxxxx",
	"   xxhhhhhhhhfxx",
	"  xhhffhfhhwwhhfx",
	" xhhfffffffwwwffx",
	" xhfffffffffwwhffx",
	"xhhffffffffhhwwffx",
	"xhfhhffffffffffwwx",
	"xhffffffffffxeefwwx",
	"xfffofffffffebefwwx",
	"xfffoffhffffeeefwwwxxxx",
	"xfoofffhhfffseofwwweeeex",
	"xfoohhfffffhssfwwwwweeex",
	"xooffhhffhfwwwwwwwwwsex",
	" xooffhffwwwwwwrwwwswex",
	" xooffffwwwwwswweeeeex",
	"  xooofwwwwwwswwwwwsx",
	"   xoooswwswwwssssxx",
	"    xxosswwwwwwsxx",
	"      xxsssssxxx",
	"        xxxxx"
]
const EAR := ["      xx","     xhx","    xhhx","   xhfax","  xhfaax"," xhfraax","xhfrrasx","xffoosfx","xffooffx"," xffffx","  xffx"]
const DROP := ["  xxxx"," xhfhfxx","xhhfffffx","xhfhofffx","xffoffofx","xffoffofx","xffoffoox","xffoffoox","xooffoox","xofooox"," xofoox","  xoox","   xx"]
const RUFF := ["   xhf","  xhfff"," xhfffw","  xffww"," xoofwww","xofwwww"," xowww","  xss"]
