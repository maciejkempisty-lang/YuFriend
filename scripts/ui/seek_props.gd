extends RefCounted

# Small, original yard props on the same integer grid as the animals.
# Each cover is opaque in the centre so Bobik can peek over its rim.
const INK := "603a2b"
const W := 44
const H := 34
var sheet: Image

func make() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for paint in [_shrub, _basket, _logs, _pot, _crate, _straw]:
		sheet = Image.create_empty(W,H,false,Image.FORMAT_RGBA8)
		paint.call()
		textures.append(ImageTexture.create_from_image(sheet))
	return textures

func _box(x: int, y: int, w: int, h: int, color: String) -> void:
	sheet.fill_rect(Rect2i(x,y,w,h),Color(color))

func _oval(x: int, y: int, rx: int, ry: int, color: String) -> void:
	for i in range(-ry,ry+1):
		var r := roundi(rx*sqrt(1.0-pow(float(i)/(ry+0.25),2)))
		_box(x-r,y+i,2*r+1,1,color)

func _flower(x: int,y: int,petal: String,heart: String) -> void:
	_box(x-1,y-3,3,7,petal)
	_box(x-3,y-1,7,3,petal)
	_box(x-1,y-1,3,3,heart)
	_box(x-1,y-1,2,1,"fff1a7")

func _shrub() -> void:
	var clumps := [[10,22,9],[18,16,10],[28,14,9],[34,21,8],[23,23,10]]
	for a in clumps: _oval(a[0],a[1],a[2],a[2]-1,"324c30")
	for a in clumps:
		_oval(a[0],a[1],a[2]-1,a[2]-2,"437040")
		_oval(a[0]-1,a[1]-2,a[2]-2,a[2]-3,"679b43")
		_oval(a[0]-1,a[1]-4,a[2]-4,3,"a1c94b")
	for a in [[8,18],[13,13],[25,9],[30,12],[23,18],[32,19],[15,24],[25,26],[4,23],[36,25]]:
		_box(a[0],a[1],3,2,"cadd66")
		_box(a[0]+3,a[1]+2,2,1,"9ac441")
	for a in [[14,18],[28,15],[24,24]]:
		_flower(a[0],a[1],"ffac9a","ca4e56")

func _basket() -> void:
	for radius in [14,12]:
		_oval(22,16,radius,radius,"75452c" if radius==14 else "e5a450")
	_oval(22,16,10,10,"00000000")
	for a in [[4,15,36,9],[6,24,32,5],[8,29,28,3]]:
		_box(a[0],a[1],a[2],a[3],INK)
	_box(6,16,32,8,"ae5d30")
	_box(8,22,28,7,"ae5d30")
	_box(10,27,24,4,"ae5d30")
	for y in range(18,30,3):
		for x in range(8+(y%2)*2,35,5):
			if y > 25 and (x<10 or x>30): continue
			_box(x,y,4,2,"edac5a" if x<28 else "cc783c")
			_box(x,y,3,1,"ffcc77" if x<28 else "eb9b43")
	_box(2,13,40,5,INK)
	_box(3,14,38,3,"dc8841")
	_box(4,14,34,1,"ffd487")
	# Blue gingham napkin.
	_box(9,12,16,12,"523c38")
	for i in 5:
		for j in 4:
			_box(10+3*i,12+3*j,3,3,["fffae4","96dae0","5098b4"][i%2+j%2])
	for i in 4: _box(10+4*i,24,2,1,"fff1da")

func _log(x: int,y: int) -> void:
	_box(x,y-6,16,13,INK)
	_oval(x+14,y,6,6,INK)
	_box(x+2,y-5,13,10,"9d4e2d")
	_oval(x+14,y,5,5,"9d4e2d")
	_box(x+2,y-5,14,2,"ed9b52")
	_box(x+6,y-2,12,1,"c57433")
	_box(x+5,y+2,9,2,"733a29")
	_oval(x,y,6,6,INK)
	_oval(x,y,5,5,"f0ab5a")
	_oval(x-1,y-1,4,4,"ffd68b")
	_oval(x,y,3,3,"cc7845")
	_oval(x,y,2,2,"ffd291")
	_box(x,y,1,1,INK)

func _logs() -> void:
	_log(22,25)
	_log(8,25)
	_log(15,13)
	_box(24,5,2,5,"46542e")
	_box(25,4,5,3,"629039")
	_box(27,3,4,2,"a7ce4d")
	_box(20,4,4,3,"86ae31")

func _pot() -> void:
	for a in [[11,10],[22,5],[32,10]]:
		_box(a[0],a[1],2,10,"356346")
		_oval(a[0]-3,a[1]+4,3,2,"528432")
		_box(a[0]-5,a[1]+3,4,1,"a6cb49")
		_flower(a[0],a[1],"fffbe0","e99b26")
	_box(5,14,34,7,INK)
	_box(6,15,32,5,"d95638")
	_box(7,15,27,3,"ff9c62")
	_box(8,16,7,1,"ffcd86")
	for i in 3:
		_box(8+i*2,21+4*i,28-4*i,4,INK)
		_box(9+i*2,21+4*i,26-4*i,3,"b9432b")
		_box(10+i*2,21+4*i,20-4*i,3,"ec7440")
		_box(12+i*2,21+4*i,3,2,"ffb36b")
	_box(11,24,22,2,"ffe48c")

func _crate() -> void:
	for a in [[11,14],[19,10],[29,10],[35,15],[23,16]]:
		var x: int = a[0]
		var y: int = a[1]
		_box(x,y-7,1,4,INK)
		_box(x+1,y-6,4,2,"417537")
		_box(x+3,y-7,3,2,"8db33c")
		_oval(x,y,5,5,"803326")
		_oval(x,y,4,4,"c3312e")
		_oval(x-1,y-1,3,3,"f65332")
		_box(x-2,y-2,2,2,"ffc28b")
	_box(3,16,38,16,INK)
	for y in [17,24]:
		_box(4,y,36,6,"b57239")
		_box(5,y,31,4,"ebb064")
		_box(5,y,27,1,"ffda8a")
		_box(15,y+2,8,1,"d58c4d")
	for x in [6,33]:
		_box(x-1,16,6,16,INK)
		_box(x,17,4,14,"cb864a")
		_box(x,17,1,13,"ffbf78")
		for y in [19,26]: _box(x+1,y,2,2,INK)

func _straw() -> void:
	_box(2,12,40,16,"855125")
	_box(5,10,34,21,"855125")
	_box(7,8,30,24,"855125")
	_box(4,13,36,14,"cb7926")
	_box(6,11,32,19,"e8a336")
	_box(9,9,26,21,"edb337")
	_box(8,10,27,5,"ffdd64")
	_box(4,17,35,8,"f4bb39")
	for i in 24:
		var x := 6 + (i*13)%26
		var y := 10 + (i*7)%19
		_box(x,y,4+(i%3),1,"fff292" if i%2 else "cd7624")
	for x in [12,28]:
		_box(x,8,5,24,"83382a")
		_box(x+1,9,3,22,"ca4332")
		_box(x+1,10,2,5,"ff9273")
	for x in [9,20,23,26]:
		_box(x,5+x%3,1,6,"b86d29")
		_box(x+1,4+x%3,1,6,"ffe077")
