extends SceneTree
# Original B cels. Every row is drawn directly on the same 25 px grid.
# Rebuild with godot --headless --path . --script tools/draw_bobik.gd.
const COLORS := {
	"x":"482617", "s":"73422b", "m":"bf7742", "f":"995b34",
	"h":"e99e54", "y":"ffca77", "u":"f6c68b", "t":"a2795d",
	"g":"755241", "v":"fff0c8", "k":"261611", "w":"fffdf3",
	"p":"ef8975", "r":"b8554e"
}
const TILE := 25
# Order is shared by the room, the adventures and the three games.
const POSES := [
	"idle","blink","listen","turn","nose","sniff","push","land","rise","fly","rest","doze",
	"peek","kiss","lift","stamp","twist","binky","lick","wash","reach","stretch","nestle","yawn",
	"back","ear","glance","leaf","pat","skip","lean","dream","inhale","full","flick","twitch"
]
var sheet := Image.create(TILE * POSES.size(), TILE, false, Image.FORMAT_RGBA8)
var frame := 0

# The hindquarters, soft bib and feet overlap behind the cheek.
const BODY := [
	".....xxxxx", "...xmyyhhmxx", "..xhhhhyyhhmx", ".xymmmhhmffhmx",
	"xhyfhhffhmhmsx", "xvtusffhuummsxx", "xuvuuhsmmmhmsxvx",
	"xuvvymsmmhmsxuvx", "xvvumsxfhmmfsxx", "uvhhmsxmmmssx",
	"xusxuumxvuusx", "xxxxxxxxxxxxx"
]
const CHEEK := [
	".....xxxxxx", "...xxhyyhhhsx", "..xhhhhyhhmsx", ".xhhmmmmmhmx",
	".xfttgkkttm", ".xgtkwkkttm", ".xggkkkgttf", ".xxggssgtus",
	"xpvuttttuv", ".xvvuutuv", "..xxvvs", "....xx"
]
const CLOSED := ["ttgtttt", "gtktgtt", "gggkkkt", "xggssgt"]
const BLINK := ["ttgtttt", "gtttttt", "ggkkkkt", "xggssgt"]
const LINING := ["..xxx", ".xuppx", ".xvppx", ".xvppx", "..xppx", "..xprx", "...xrs"]
const PERK := ["......xxx", ".....xhhyx", "....xhyhmx", "...xhyhms", "..xhyhmsx",
	".xhmfmsx", "xmhmfsx", "..ssx"]
const HIGH := ["...xxx", "..xhyx", "..xyhmx", ".xhyhmx", ".xhhmsx", ".xhmmsx", "xhmfsx", "xmfsx", "xssx"]
const SIDE := [".......xxxx","....xxxhhymx","..xxhyyhmsx",".xhmhmfsxx","xmffssxx",".sxxxx"]
const FOLDED := ["......xxx","....xxhhmx","...xhhymx","..xmhfsx",".xmfsxx","..xxx"]
const RELAXED := ["......xxxx", "...xxxhyyx", ".xxhhmmfsx", "xhmffssxx", "xxxxx"]
const FOOT := ["...xxx","..xhmmx",".xvuhmx","xvvuusx",".xxxxx"]
const TOE := ["..xx",".xmmx","xvuux",".xxx"]
const LONG_PAW := [".....xxx","...xxhmx",".xxuvhmx","xvvvuux",".xxxxx"]
const TUFT := ["..xx",".xvvx","xvuux","xmhx",".xx"]
const SLEEP := [
	"........xxx", "......xxhhmx", ".....xhhymx", "....xmhfsxxxxxxx",
	"...xmfsxxhhhyhhmxx", "....xxxxxmhxxxhhhmx", "..xxhyyhhxxhymxxhmsx",
	".xhmhhhmmhmmfsxxhmms", ".xmmhmmmxfsxxhhhmmmsx", ".xttgttttsxuhhmmhmsxvx",
	".xstktttttmsxhhmmmsuvx", "xvvgtkkkttsxsmmhmsfxx", "xppvvuuufxuvxuvuusx",
	".xxxssxxxxxxxxxxxx"
]
const BOUND := [
	"......xxxxxxx", "....xxhhyyhhmxx", "..xxmhhhhhmmhhmx", ".xfhhmmhhmfhhmmsx",
	"xvhyhmfhmhhuummsxx", "xvuhhmhsmmhhmmsxvx", "xvuhhmsxfmmhmsxuvx",
	".xuuhmsxmhmmfsxx", "..xusxmmmmsxx", "...xxxxxxxx"
]
const LEAF := ["..r.r.", "r.rypr", "pryhrp", ".pyrp.", "..rr..", "...s.."]

func paint(ox: int, oy: int, rows: Array, mirror_width := 0) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for i in row.length():
			var pigment := row[i]
			if pigment == ".": continue
			var x := ox + (mirror_width - 1 - i if mirror_width > 0 else i)
			assert(x >= 0 and x < TILE and oy+y >= 0 and oy+y < TILE, POSES[frame])
			sheet.set_pixel(frame*TILE+x, oy+y, Color(COLORS[pigment]))

func face(x: int, y: int, pose: String) -> void:
	if pose == "glance":
		# Only the head looks over the shoulder. Keep the nose on the right.
		paint(14, y-7, LINING)
		paint(8, y, CHEEK, 13)
		paint(4, y-5, SIDE, 12)
		return
	if pose in ["nose","sniff","rise","fly","twist","binky","skip","stretch","lean","nestle","reach"]:
		paint(x+3, y-5, FOLDED)
	else:
		paint(x+2, y-7, LINING)
	paint(x, y, CHEEK)
	if pose == "blink": paint(x+2, y+4, BLINK)
	elif pose in ["kiss","binky","wash","stretch","nestle","lean","yawn"]:
		paint(x+2, y+4, CLOSED)
	if pose in ["listen","lift","wash","back"]: paint(x+9, y-8, HIGH)
	elif pose in ["turn","nose","sniff","push","land","stamp","kiss","skip","reach","twist","ear"]:
		paint(x+9, y-3, SIDE)
	elif pose in ["rise","fly","binky","stretch","nestle","lean"]:
		paint(x+9, y-1, RELAXED)
	else: paint(x+9, y-6, PERK)

func sleep_pose(pose: String) -> void:
	# Leave the cheek, belly and paws planted even at the crest of a breath.
	var rows := SLEEP.duplicate()
	if pose in ["inhale","full"]:
		rows[3] = "....xmhfsxx" + ("xxxxx" if pose == "full" else "xxxx")
		rows[4] = "...xmfsxxhhyyhhhmxx"
		rows[5] = "....xxxxxmhxxxhhhmx"
		if pose == "full":
			rows[2] = ".....xhhymxxxxx"
			rows[3] = "....xmhfsxhhhyhmx"
			rows[4] = "...xmfsxxhhmyyhhmx"
	elif pose in ["flick","twitch"]:
		rows[0] = ".......xhhmx" if pose == "flick" else ".......xhymx"
		rows[1] = "......xhhymx" if pose == "flick" else "......xhhmx"
		rows[2] = ".....xhmfmx"
		paint(9,9,["xxx"] if pose == "flick" else ["xhx"])
		if pose == "twitch": paint(9,8,["xx"])
	elif pose in ["rest","doze"]:
		rows[0] = ""
		rows[1] = ".......xxxx"
		rows[2] = ".....xxhhymx"
		rows[3] = "....xhhmfsxxxxxx"
		if pose == "rest":
			rows[9] = ".xttgkktttsxuhhmmhmsxvx"
			rows[10] = ".xstkwkkttmsxhhmmmsuvx"
			rows[11] = "xvvgtkkgttsxsmmhmsfxx"
		else: rows[10] = ".xstggggttmsxhhmmmsuvx"
	paint(1,10,rows)

func draw_pose(pose: String) -> void:
	if pose in ["rest","doze","dream","inhale","full","flick","twitch"]:
		sleep_pose(pose)
		return
	if pose == "peek":
		# Forepaws on the near end of the tunnel.
		paint(8,17,[".xxhmsx","xvvyhmxx","xuvuhmmx","xvhyhmmsx"])
		paint(8,20,TOE)
		paint(14,20,TOE)
		face(5,10,pose)
		return
	if pose in ["rise","fly","twist","binky","skip"]:
		var x := 1 if pose in ["fly","skip"] else 2
		var y := 8 if pose in ["rise","fly"] else 6
		if pose == "twist" or pose == "binky": x = 3
		paint(6,y+1,BOUND)
		if pose in ["fly","skip"]:
			paint(2,y+7,LONG_PAW)
			paint(16,y+6,LONG_PAW,8)
		elif pose == "rise":
			paint(7,y+7,TOE)
			paint(15,y+9,FOOT)
		else:
			paint(6,y+7,TOE)
			paint(15,y+6,FOOT,7)
		face(x, y if pose != "binky" else y-1, pose)
		if pose == "skip": paint(7,15,TOE)
		if pose in ["twist","binky","rise"]: paint(21,y+5,["vvx","uvx","xx"])
		return
	var body := BODY.duplicate()
	var y := 10
	var x := 1
	match pose:
		"listen": y = 9
		"nose","reach": y = 12
		"sniff","push","stretch","lean": y = 12
		"nestle": x = 2; y = 12
		"land","stamp": y = 11
		"back","lift": x = 3; y = 9
		"lick","wash": x = 3
		"leaf": x = 3; y = 12
		"kiss","pat": x = 0
		"glance":
			body[0] = "....xxxxxxx"
			body[1] = "..xxhyyhhmxx"
		"ear": y = 9
	if pose == "lift":
		body[9] = "uvhhmsxmmssx"
		body[10] = "xusxuumxxxx"
		body[11] = "xxxxxxx"
	if pose in ["land","stamp"]:
		body.remove_at(1)
	if pose == "back":
		body.insert(2,"..xhmhyhhmmmfx")
	paint(7,24-body.size(),body)
	if pose == "lift": paint(19,18,["xvx","uvx","xx"])
	if pose in ["sniff","nose","stretch","lean","nestle"]: paint(14,11,[".xxx","xhhmx"])
	if pose in ["stretch","lean","nestle"]: paint(3,19,LONG_PAW)
	if pose == "reach": paint(4,19,FOOT)
	if pose == "lift": paint(13,17,FOOT)
	if pose == "stamp": paint(10,19,LONG_PAW)
	if pose == "back": paint(6,17,TOE)
	if pose == "glance":
		paint(7,14,["xhmhmxx","xmhhmms","xhhyhmms","xvvyhms","xvuhmmx","xvuhmx",".xmmx"])
		paint(7,20,TOE)
	face(x,y,pose)
	match pose:
		"yawn": paint(2,17,["xxrrx","xpkkx",".xrpx","..xvx","...xx"])
		"lick","wash":
			paint(4,15 if pose == "wash" else 18,TUFT)
			paint(8,14 if pose == "wash" else 17,TUFT)
			paint(8,18 if pose == "wash" else 20,["xmmx","xusx",".xx"])
		"leaf": paint(0,18,LEAF)
		"pat": paint(1,18,LONG_PAW)
		"ear": paint(4,2,[".xxx","xupx","xupx","xppx"])
		"nose": paint(2,20,["xptt",".xuv"])
		"sniff": paint(1,20,["xxggg","xputt",".xvvu","..xxx"])
		"push": paint(1,20,["xxgg","xput","xvvu",".xx"])
		"lean": paint(1,20,[".xtt","xpvu",".xvv","..xx"])

func _initialize() -> void:
	sheet.fill(Color.TRANSPARENT)
	for pose in POSES:
		draw_pose(pose)
		frame += 1
	var error := sheet.save_png("res://assets/sprites/bobik/bobik.png")
	if error != OK: push_error(error_string(error))
	quit(error)
