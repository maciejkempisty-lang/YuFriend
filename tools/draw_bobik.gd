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
var sheet := Image.create(TILE * 24,TILE,false,Image.FORMAT_RGBA8)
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

# Second row of the contact sheet. Use the same pigments, fur and light as
# the first twelve cels. Foot contact and the ear roots stay on the grid.
const FOOT := ["....xxxxxxx","..xxhlllymfxx",".xhccvvvccchbx","xvvvvvccchhmbx","xcycyhmmffbbx",".xxxxxxxxxxx"]
const TUFT := [".....xxx","...xxvvwx","..xvvwwwx",".xchyycvx","xmmhcyyx","xbfhmbx",".xxxxx"]
func extra(pose: String) -> void:
	var washing := pose in ["lick","wash"]
	var thump := pose in ["lift","stamp"]
	var jump := pose in ["twist","binky"]
	var reach := pose in ["reach","stretch","nestle"]
	var face := Vector2i(1,15)
	match pose:
		"peek":
			# The rim of the tunnel hides the body.
			paint(20,12,FAR)
			paint(14,22,FACE)
			paint(12,31,MUZZLE)
			paint(26,17,EAR)
			paint(25,34,PAW)
			frame+=1
			return
		"kiss": face=Vector2i(0,15)
		"lift": face=Vector2i(4,12)
		"stamp": face=Vector2i(2,16)
		"twist": face=Vector2i(4,10)
		"binky": face=Vector2i(3,8)
		"lick": face=Vector2i(5,16)
		"wash": face=Vector2i(5,14)
		"reach": face=Vector2i(0,18)
		"stretch": face=Vector2i(0,21)
		"nestle": face=Vector2i(0,22)
		"yawn": face=Vector2i(2,11)
	var hip := Vector2i(17,17)
	if jump: hip = Vector2i(17,8 if pose=="binky" else 12)
	elif reach: hip = Vector2i(18,21 if pose=="nestle" else 17)
	elif washing: hip.x=18
	elif pose=="lift": hip.y-=2
	paint(hip.x+16,hip.y+8,TAIL)
	if not jump:
		paint(9,34,PAW)
		paint(22,33,PAW)
	else:
		paint(9,23,LEG)
		paint(33,23,LEG)
	paint(hip.x,hip.y,RUMP)
	paint(hip.x+10,hip.y+10,["mmfssmb","htsttss","sssuuus","gsssttu"])
	var chest := Vector2i(12 if not washing else 14,21)
	if reach: chest = Vector2i(10,23)
	if jump: chest = Vector2i(12,hip.y+2)
	if pose == "lift" or pose=="yawn": chest.y=18
	paint(chest.x,chest.y,CHEST)
	paint(hip.x+9,hip.y+9,HAUNCH)
	if jump:
		paint(10,hip.y+14 if pose=="twist" else 19,LEG)
		paint(28,hip.y+15 if pose=="twist" else 17,LEG)
	elif thump:
		paint(12,32,LEG)
		if pose=="lift":
			paint(23,28,["..xxx","xxhmmxx","xcvvyhmxx","xvwwvcyhmx",".xvccyhmfx","..xxxxxxx"])
		else: paint(19,34,FOOT)
	else:
		paint(24,34,PAW)
		if reach: paint(3 if pose=="stretch" else 7,34,FOOT)
		elif not washing: paint(13,32,LEG)
		else: paint(14,34,PAW)
	if jump:
		paint(face.x+7,face.y-6,BACK if pose=="binky" else EAR)
	elif reach:
		paint(face.x+7,face.y-6,EAR)
	else: paint(face.x+8,face.y-11,FAR)
	paint(face.x+2,face.y,FACE)
	if pose in ["kiss","binky","wash","stretch","nestle","yawn"]: paint(face.x+7,face.y+6,SHUT)
	paint(face.x,face.y+9,MUZZLE)
	if pose=="yawn":
		paint(5,25,["xxxxxxxx","xrdkkkdx","xrdkkkdx",".xpaapx",".xppprx","..xvvx","...xx"])
	if reach or jump or pose in ["stamp","kiss"]:
		paint(face.x+14,face.y-3 if pose!="nestle" else face.y+1,BACK)
	elif thump or pose=="wash": paint(face.x+14,face.y-11,UP)
	else: paint(face.x+14,face.y-7,EAR)
	if washing:
		paint(6,27,TUFT)
		paint(12,21 if pose=="wash" else 26,TUFT)
		paint(12,27 if pose=="wash" else 31,["..xhmmfx",".xhhyhmx",".xcyyhmx",".xvcyhbx","..xxxx"])
	if pose=="nestle": paint(19,38,[".xstttmmmmmfbx","..xxxxxxxxxxx"])
	frame+=1

func _initialize() -> void:
	sheet.fill(Color.TRANSPARENT)
	for pose in ["idle","blink","listen","turn","nose","sniff","push","land","rise","fly","rest","doze"]:
		rabbit(pose)
	for pose in ["peek","kiss","lift","stamp","twist","binky","lick","wash","reach","stretch","nestle","yawn"]:
		extra(pose)
	assert(frame == 24)
	assert(sheet.save_png("res://assets/sprites/bobik/bobik.png")==OK)
	quit()
