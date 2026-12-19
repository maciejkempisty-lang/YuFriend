extends SceneTree
# Original 21 px cels for the training rug. Rebuild with
# godot --headless --path . --script res://tools/draw_trick_props.gd
const INK := {
	"x":"502344","b":"71325d","r":"bc405a","c":"ff7359","p":"ffac85",
	"o":"c96924","g":"ffac28","y":"ffe057","l":"fff494","w":"fffce5",
	"m":"328f98","a":"52e5cf","i":"b5fff3","v":"824ab7","f":"c493ff"
}
# Each wing is drawn up to the centreline. The thorax and antennae
# stay fixed while the two halves fold up around it.
const WINGS := [
	[
		".xxxx....", "xbccpxx..", "xcwwwccx.", "xpwygpcxx", "xcgygccrx",
		"xrgccrbbx", ".xrcrxgxb", "..xxbrycx", ".xbcxrcpx", ".xcpcrcrx",
		".xpcgwcx.", "..xrcpx..", "...xxx..."
	],[
		"....xxx..", "...xpcpx.", "...xwwccx", "...xcywpx", "....xgycx",
		"....xcrcx", "....xrbxb", ".....xcrx", "....xcgcx", "....xwpcx",
		"....xrcx.", ".....xx.."
	],[
		".......xx", "......xpc", "......xwc", "......xyc", ".......xr",
		".......xb", "........x", ".......xc", ".......xp", ".......xx"
	]
]
const STAR := [
	".......xxx.......", "......xylgx......", "......xwlgo......",
	".....xwllygo.....", ".....xylyygo.....", ".xxxxwlyyyyoxxxx.",
	"xwllllyyyyyyggggx", "xwyyyyyyyyyyyygox", ".xgyyxyyyyyxygox.",
	"..xgyxyyyyyxyox..", "...xgyyxxxyygx...", "...xyyyyyyyygx...",
	"..xwyyygggyyyox..", "..xyyggxxxggyox..", "..xggox...xogox..",
	"...xxx.....xxx..."
]
const FLOWER := [
	"......xxxx.......", ".....xwiiax......", ".....xwiiax......",
	"..xxxxaiiamxxx...", ".xwiiaamaawiiix..", "xwiiaaxxxmaiiiax.",
	"xiiaaxwylgxmaiax.", "xaiamxlyygxmaamx.", ".xamaxyggoxxmmx..",
	"..xxaaxxxoaax....", "..xiiaamawiiix...", ".xwiiaamaxwiaax..",
	".xaiiaxmxxiaaax..", "..xamx....xmmx...", "...xx......xx...."
]

func _initialize() -> void:
	var image := Image.create(21*5,21,false,Image.FORMAT_RGBA8)
	for pose in 5:
		if pose<3:
			for side in [-1,1]:
				stamp(image,pose,WINGS[pose],-10,4,side)
			stamp(image,pose,["x.....x",".x...x.","..x.x..","..xxx..",".xbxbx.","..xxx..","..xgx..","..xcx..","..xrx..","...x..."],-3,3)
		else:
			stamp(image,pose,STAR if pose==3 else FLOWER,-8,3,1)
	var result := image.save_png("res://assets/art/home/sztuczki.png")
	quit(0 if result==OK else 1)

func stamp(image: Image, pose: int, rows: Array, x: int, y: int, direction := 1) -> void:
	for j in rows.size():
		for i in rows[j].length():
			var pixel: String = rows[j][i]
			if pixel!=".":
				image.set_pixel(21*pose+10+direction*(x+i),y+j,Color(INK[pixel]))
