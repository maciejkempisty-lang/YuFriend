extends SceneTree
# Original pixel cels. Every layer is drawn on the same integer grid.
# Run with Godot --headless --path . -s tools/draw_bobik.gd to rebuild the strip.
const COLORS := {
	"x":"462820", "d":"603b30", "b":"805039", "f":"9e6741", "m":"bd7c46",
	"h":"df9950", "y":"f6b868", "l":"ffcf88", "g":"60473f", "s":"806356",
	"t":"997968", "u":"be9d83", "c":"f6c587", "v":"ffdfac", "w":"fff2d6",
	"r":"a34f45", "p":"e98274", "a":"ffaf92", "k":"20171a", "o":"fffdf1"
}
const FAR := [
	".xxxx", "xppadx", "xpaaadx", "xraappx", "xrapprx", "xrapprdx",
	"xdapprdx", ".xppprdx", ".xrprgdx", ".xdprgsx", "..xrggsx", "..xdgsbx", "...xgbbx", "...xxxx"
]
const EAR := [
	"..........xxxx", "........xxymbdx", "......xxhmsggdx", ".....xhhmsgddx",
	"....xyhftggxx", "...xhhstggx", "..xhmstggx", ".xhmstggx", "xhmstggx",
	"xmsggdx", "xsgddx", ".xddx"
]
const UP := [
	"....xxx", "...xymbx", "..xlhfbx", "..xhmgsx", ".xyftgsx", ".xhmgsdx", ".xhtggx",
	"xymtggx", "xhmsgdx", "xftsgx", "xmsggx", "xsgddx", "xgddx", ".xxx"
]
const BACK := [
	"..........xxxxx", "......xxxxhhffdx", "...xxxhyyhmstgdx", ".xxhmhmfttsgdxx",
	"xhhmfttsggdxx", "xmstgggxxxx", "xggdxxx", ".xxx"
]
const FACE := [
	"......xxxxxxx", "....xxhyyhhmmxx", "...xhylllyhhmmfx", "..xhhyyhhmmhmffbx",
	".xmhmhmmmfffttffx", ".xfmtssttuuttssmbx", "xftsssgggstusstmbx",
	"xsggggkkkgsstsfhfx", "xggdgkookkgssfmhfx", "xdgggkkkdkgssthmfx",
	"xdgsgkkkkkgtstfmbx", "xggssgkkkgtuttsbx", "xvvggsttuutttsbx",
	"xwwggsstttsssbx", "xwwvbgsssgssdx", ".xwwvvvtssddx", "..xxvcbbdxx", "....xxxx"
]
const MUZZLE := [
	"..xvg", ".xwwv", "xraapc", "xppprw", ".xrrwwv", "..xxcvv", "....xxx"
]
const SHUT := ["gtsssst","sggggss","skgggks","tgkkkgt","sttutts","gtuuttt"]
const CHEST := [
	".....xxxxxx", "...xxhmmhhhbxx", "..xfmhyylhhmmmx", ".xbtmylyyhhmmffx",
	"xgbmhllyhmmfttssx","xsmhlyhhmftttggsx","xfmyhmmhftggssgdx",
	"xmhhyhmftssttbbbdx","xhcvyhmsttsttfmmfx","xcvvyhmssgffhmhhmx",
	"xvwwvhyfmfhmhyhmmx","xvwwvchhhyyyhhmfbx","xwwwwvchyyhmmffbdx",
	"xvwwwvchhfffbssgdx",".xcvvcmfbsssgggdx","..xbccbgsddddddx","...xxxxxxxxxxxx"
]
const RUMP := [
	"......xxxxxxxx","....xxmhhhhhmbxx","..xxmhhhyhmfmffbx",".xfhhmhyhmftstffbx",
	"xfhhmftmftsuutsmmbx","xhhmttssftuuttsfmfbx","xmfttsssmhtttsfhmtbx",
	"xfttssssfhmmffhmstsbx","xsggssssfmhhhmftsutgx","xgssttstffmfftstuttgx",
	"xbtutuffsbgsssttttsdx","xfsttmhfbggsttssffbdx",".xbhmhfbdgsttffhhmfbdx",
	"..xbmfbdxgstfmhhyyhmbx","...xbbdxgssfmhymhhmfbdx","....xxxdgstfmhhmmftsgdx",
	"......xdgsfmmfftstssbdx",".......xdggssttssggbdx","........xbddggggdbbdx",".........xxxxxxxxxxx"
]
const HAUNCH := [
	"....sttttb", "..xstuuufbx", ".xstttsttmfx", ".xtstsfmhhmbx", "xstsfmhhhmfbx",
	"xgsfmhhmfsssx", "xgsmhhmfttssx", "xgsmmfsttsgbx", "xdggssttsgbbx", ".xddggsgbbdx", "..xxxxxxxx"
]
const TAIL := ["..xxx", ".xvvwx", "xcwwwvx", "xwwwwvx", "xcwwvcx", "xcvvcmx", ".xcchx", "..xxx"]
const PAW := ["..xmmmfbx","..xfhhfbx",".xccyyfbx","xvvvcchbx","xcycyhmbx",".xxxxxxx"]
const LEG := ["...xmmbx","...xhmbx","..xfhmfx","..xfhmfx",".xfmmbx","xvvychx","xccyhmx",".xxxxx"]
const TILE := 44
var sheet := Image.create(TILE * 12,TILE,false,Image.FORMAT_RGBA8)
var frame := 0

func paint(ox: int, oy: int, rows: Array) -> void:
	for y in rows.size():
		for x in rows[y].length():
			var letter: String = rows[y][x]
			if letter == ".": continue
			assert(ox+x >= 0 and ox+x < TILE and oy+y >= 0 and oy+y < TILE)
			sheet.set_pixel(frame*TILE+ox+x, oy+y, Color(COLORS[letter]))

func rabbit(pose: String) -> void:
	var low := pose in ["nose","sniff","push"]
	var lie := pose in ["rest","doze"]
	var leap := pose in ["rise","fly"]
	var tuck := pose == "land"
	var up := pose == "listen"
	var y := 1 if tuck else (-2 if leap else 0)
	var x := 1 if low or leap else 3
	var head := 22 if lie else ((22 if pose == "sniff" else 19) if low else (12 if up else 14)+y)
	paint(35,(31 if lie else 27)+y,TAIL)
	if not lie:
		paint(10 if not leap else 14,34 if not leap else 28,PAW)
		paint(24,33 if not leap else 29,PAW)
	paint(16,(20 if lie else 17)+y,RUMP)
	paint(29,(27 if lie else 26)+y,["hmtstt","fsssttu","ssstuut","ggsttss"])
	paint(13,(23 if lie else 20)+y,CHEST)
	if not leap:
		paint(26,29 if lie else 27 + y,HAUNCH)
		paint(24,34,PAW)
		paint(11 if lie else 15,34 if lie else 32,PAW if lie else LEG)
		if not lie: paint(12,26+y,[".bvcvh","xwvvvhy","xwwwvchm",".xwwvchm","..xcchm","...xbb"])
	else:
		paint(25,25,HAUNCH)
		paint(33 if pose=="fly" else 29,31,LEG)
		paint(10 if pose=="fly" else 14,29,LEG)
	# Behind the forehead the far ear shows its pink lining. Near ear pivots.
	if lie: paint(x+10,head-5,BACK)
	elif pose=="push": paint(x+8,head-11,FAR)
	elif leap or low: paint(x+8,head-8,EAR)
	else: paint(x+7,head-11,FAR)
	paint(x+2, head, FACE)
	if pose in ["doze","blink"]: paint(x+7,head+6,SHUT)
	paint(x,head+(9 if pose in ["blink","nose"] else 10),MUZZLE)
	if up: paint(x+13,head-11,UP)
	elif low or lie or leap or pose=="turn": paint(x+14,head+(1 if lie else -3),BACK)
	else: paint(x+14,head-7,EAR)
	if lie: paint(27,38,["fmflhmsbd","mbhmbfbbd","xxxxxxxx"])
	frame += 1

func _initialize() -> void:
	sheet.fill(Color.TRANSPARENT)
	for pose in ["idle","blink","listen","turn","nose","sniff","push","land","rise","fly","rest","doze"]:
		rabbit(pose)
	assert(sheet.save_png("res://assets/sprites/bobik/bobik.png")==OK)
	quit()
