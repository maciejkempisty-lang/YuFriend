extends "res://tools/draw_bobik.gd"
# Additional 25-pixel poses for the room. Keep the 36 original cels and all
# minigame indices untouched. Rebuild with --script res://tools/draw_bobik_daily.gd.
const FRONT := [
	"...xxxxxxx...", "..xmyyyhhmx..", ".xmhhyyhhmmx.", "xmhhttmttmmfx",
	"xmkktgggtkkmx","xtwktgsgtkwtx","xgkkgsvsgkkgx",".xgguvpvuggx.",
	"..xvvprpvvx..","...xxvvvxx...",".....xxx....."
]
const CHEST := [
	"..xxhhyhhxx..",".xmhhyhyhmmx.","xmhmvvvuvmhfx","xmhvuuuvvumfx",
	"xmmvuvuvvmmfx","xfmhuvvuhmhfx","xsxmfmmfmmxsx",".xxmhxxhmhxx.",
	"..xvvxxvvx...","...xx..xx...."
]
const REAR := [
	"....xxxxx....","..xxhyhhmxx..",".xhyhhyhmhmx.","xhyhhhmmhhhmx",
	"xmhmmhhmhfmfx","xfhmhmmfmhmfx","xmfhmmfffmmfx","xsmmffmmffmsx",
	".xxfmmssmmxx.","..xxxsxsxxx..","....xxxxx...."
]
const TUFT_WHITE := ["..xxx..",".xvvvx.","xvvuvvx","xvuvvux",".xuvux.","..xxx.."]
const REED := {
	"x":"633621","b":"985931","c":"bf7537","h":"dc9551","p":"ffbf6d",
	"i":"fee5ae","y":"ffdd67","a":"d8ab46","s":"af7927","g":"748137",
	"l":"bcc655","v":"e8d967","t":"508c7b","m":"8cbe99","u":"bae0b2",
	"r":"a94728","o":"fe862d","w":"fff2c2","d":"55322940"
}

func reed(at: Vector2i, rows: Array) -> void:
	for j in rows.size():
		for i in rows[j].length():
			var pigment: String = rows[j][i]
			if pigment!=".": sheet.set_pixel(at.x+i,at.y+j,Color(REED[pigment]))

func towards(air: bool, tilted: bool) -> void:
	var y := 8 if air else 9
	var ears := LINING if not tilted else FOLDED
	paint(6,y+5,CHEST)
	if air:
		paint(3,14,TOE)
		paint(16,14,TOE)
		paint(9,19,TOE)
		paint(14,18,TOE)
		paint(5,3,FOLDED,7)
		paint(13,3,FOLDED)
	else:
		paint(4,y-(5 if tilted else 7),ears,7)
		paint(13,3,LINING)
		paint(7,8,["xhmx....xhmx",".xmx....xmx"])
	paint(6,y,FRONT)
	if tilted: paint(7,y+5,["gggg...gggg"])

func away(air: bool) -> void:
	if air:
		paint(4,4,FOLDED,7)
		paint(14,4,FOLDED)
		paint(4,17,TOE)
		paint(16,16,TOE)
	else:
		paint(6,2,LINING,7)
		paint(13,2,LINING)
		paint(4,19,TOE)
		paint(15,19,TOE)
	paint(7,9,[".xxhhyhhxx.",".xmhhhmhmx.",".xshfhhfsx.","..xxxxxxx.."])
	paint(7,7,["...xxxxxx...","..xmyyhmmx..",".xmhhhhhhmx.",".xfhmhmhmfx.",".xsmmfffmsx.","..xxxxxx..."])
	paint(6,10 if air else 12,REAR)
	paint(9,14 if air else 17,TUFT_WHITE)

func daily_frame(idx: int) -> void:
	frame = idx
	match idx:
		0,1,5: towards(idx==5,idx==1)
		3,6: away(idx==6)
		2:
			paint(7,12,BODY)
			paint(4,19,FOOT)
			paint(13,20,TOE)
			face(3,10,"turn")
			paint(3,14,["xkt","xwt","xkt"])
		4:
			face(1,8,"listen")
			paint(6,12,BODY)
			paint(14,17,TUFT_WHITE)
		7:
			paint(6,7,BOUND)
			paint(2,14,LONG_PAW)
			paint(16,10,LONG_PAW,8)
			face(1,7,"binky")
		8,9,10,11,12,13:
			paint(7,12,BODY)
			paint(6,20,TOE)
			var lowered := idx==8 or idx==13
			var x := 2 if lowered else 4
			var y := 13 if lowered else (10 if idx==10 else 9)
			face(x,y,"sniff" if lowered else ("kiss" if idx==11 else "nose"))
			var start := 25*idx
			match idx:
				8: reed(Vector2i(start,18),["y..","ag.",".yg",".sa"])
				9: reed(Vector2i(start,12),[".v....","..y...","ayay..","..gyy.",".lg.ya",".....s"])
				10: reed(Vector2i(start+2,15),["v...",".gy.",".lya","...s"])
				11: reed(Vector2i(start+3,16),["yg",".s"])
				12:
					paint(7,14,["ttggggtt"])
					paint(4,16,[".xxr","xppx",".rr."])
					reed(Vector2i(start+1,19),["yy...","..a.g",".....","l...."])
				13: reed(Vector2i(start,17),[".xg...","xllg..","xvlg..",".ggg..","...g.."])

func basket() -> void:
	sheet=Image.create(36,24,false,Image.FORMAT_RGBA8)
	reed(Vector2i(0,17),[
		".....dddddddddddddddddddddddd.....",
		"...ddtttttttttttttttttttttttdd...",
		"..dtmuimuimuimuimuimuimuimuimuutd..",
		".dtmmmmmmmmmmmmmmmmmmmmmmmmmmmmtd.",
		".dttuuummmuummmuuummmuuummmuuuttd..",
		"..ddtttttttttttttttttttttttttdd...",
		"......dddddddddddddddddddddd......"])
	reed(Vector2i(3,0),[
		"..........g.............g....",
		".....s....gl....sh.....lg....",
		".....sa...glg...sy...glg...g.",
		".g...syg..gvg..syag.glg...gs.",
		".gl..gyvg.slyg.syggglg..slgs.",
		"..glg.gyvsslygsayllgvasaylg..",
		"s..glg.gyyyalyaygvlgyyyglg.gs",
		"syygvlsagvyylyvgvlgvyayygsayg",
		".sgyvgyvygvayygylgyyylgsyygg.",
		"..slyyvgaygyiiygyayylyggags..",
		".ggyaygyyyyyayvyaygyygvyyagg.",
		".xsyggyggagvaylgayysggagyysg.",
		"xppppipppppppppipppppippippbx",
		"xhhchhhchhhchhhchhhchhhchhhbx",
		".xbbbbbbbbbbbbbbbbbbbbbbbbbx.",
		".xbhphcchphcchphcchphcchphcx.",
		".xbcchphcchphcchphcchphcchbx.",
		"..xbhphcchphcchphcchphcchcx..",
		"..xbcchphcchphcchphcchphcbx..",
		"...xbbbbbbbbbbbbbbbbbbbbbx...",
		"....xxxxxxxxxxxxxxxxxxxxx...."])
	reed(Vector2i(13,12),["..g.g..","..lgl..",".xllgx.","xrrrrrx","xowooox",".rooor.","..ror..","...r..."])
	reed(Vector2i(30,14),["..ay..",".ys...",".s....","...v..","..g...",".ayyg."])
	var result := sheet.save_png("res://assets/sprites/bobik/hay.png")
	assert(result == OK)

func _initialize() -> void:
	sheet = Image.create(25*14,25,false,Image.FORMAT_RGBA8)
	for i in 14: daily_frame(i)
	var result := sheet.save_png("res://assets/sprites/bobik/daily.png")
	assert(result == OK)
	basket()
	quit()
