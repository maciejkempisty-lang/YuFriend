extends RefCounted

# Same red maple leaf on the rug and by the four tufts of grass.
const COLORS := {"x":Color("89352e"), "r":Color("d4482a"), "t":Color("f67a35"), "y":Color("ffd074")}
const SHAPE := ["......x......",".....xtx.....","..x..xtx..x..","..xtxryrxtx..","..xttryrtrx..",
	"x..rttyttr..x","xtrrrtytrrrtx",".xttryyyrttx.","..xrtryrtrx..","..xxrryrrxx..",
	"....xxyxx....","......x......",".......x....."]

static func draw(canvas: CanvasItem, at: Vector2, unit: float, angle:=0.0, shade:=false) -> void:
	canvas.draw_set_transform(at.round(),angle,Vector2.ONE*unit)
	for y in SHAPE.size():
		var line:String=SHAPE[y]
		for x in line.length():
			if line[x]=="." : continue
			canvas.draw_rect(Rect2(x-6,y-6,1.03,1.03),Color("50334570") if shade else COLORS[line[x]])
	canvas.draw_set_transform(Vector2.ZERO)
