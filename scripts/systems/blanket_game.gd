extends RefCounted

# One swipe is one simultaneous move. Vector4i stores the puppy, rabbit,
# movable cushion (-1 if absent) and the latched gate (0 shut, 1 open).
const Boards := preload("res://scripts/systems/blanket_boards.gd")
const DIRECTIONS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const WORDS := ["w górę","w prawo","w dół","w lewo"]
const SECTION := "blanket_104"
const WIDTH := 5
var index := 0
var day := -1
var title := ""
var par := 0
var state := Vector4i()
var start := Vector4i()
var goal := Vector2i()
var pillows: Array[int] = []
var tunnel: Array[int] = []
var switches: Array[int] = []
var history: Array[Vector4i] = []
var tip := -1
var best := 0
var file := ""
var record_error := false
var previous_best := 0

static func count() -> int:
	return Boards.CAMPAIGN.size()

static func daily_count() -> int:
	return Boards.DAILY.size()

static func _record_key(level: int, today: int) -> String:
	return "day_%d"%today if today>=0 else "level_%02d"%(level+1)

static func _read_best(cfg: ConfigFile, key: String, minimum: int) -> int:
	var value: Variant=cfg.get_value(SECTION,key,0)
	return value if value is int and value>=minimum else 0

static func records(path: String) -> Array[int]:
	var cfg:=ConfigFile.new()
	if not path.is_empty() and cfg.load(path+".games.cfg")!=OK: cfg=ConfigFile.new()
	var result: Array[int]=[]
	for i in count():
		result.append(_read_best(cfg,_record_key(i,-1),Boards.CAMPAIGN[i][1]))
	return result

func begin(level: int, path: String="", today: int=-1) -> void:
	file=path
	day=today
	index=posmod(today,daily_count()) if today>=0 else clampi(level,0,count()-1)
	var board: Array=Boards.DAILY[index] if day>=0 else Boards.CAMPAIGN[index]
	title=board[0]
	par=board[1]
	var layout: String=board[2]
	if day>=0 and floori(float(day)/daily_count())%2:
		var rows:=layout.split("/")
		rows.reverse()
		layout="/".join(rows)
	layout=layout.replace("/","")
	pillows.clear()
	tunnel.clear()
	switches.clear()
	for i in layout.length():
		match layout[i]:
			"#": pillows.append(i)
			"o": tunnel.append(i)
	goal=Vector2i(layout.find("g"),layout.find("b"))
	if layout.contains("1"): switches.assign([layout.find("1"),layout.find("2")])
	start=Vector4i(layout.find("G"),layout.find("B"),layout.find("*"),int(switches.is_empty()))
	best=0
	if not file.is_empty():
		var cfg:=ConfigFile.new()
		if cfg.load(file+".games.cfg")==OK:
			best=_read_best(cfg,_record_key(index,day),par)
	restart()

func restart() -> void:
	state=start
	history.clear()
	tip=-1
	record_error=false
	previous_best=best

func won() -> bool:
	return state.x==goal.x and state.y==goal.y and state.w==1

func _next(cell: int, direction: int) -> int:
	var pos: Vector2i=Vector2i(cell%WIDTH,cell/WIDTH)+DIRECTIONS[direction]
	if pos.x<0 or pos.y<0 or pos.x>=WIDTH or pos.y>=WIDTH: return -1
	return pos.y*WIDTH+pos.x

func _wall(cell: int, open: int) -> bool:
	return cell<0 or cell in pillows or (not open and (cell==goal.x or cell==goal.y))

func after(s: Vector4i, direction: int) -> Vector4i:
	if direction<0 or direction>=4: return s
	var dog:=_next(s.x,direction)
	var bun:=_next(s.y,direction)
	var cushion:=s.z
	# Bobik jumps exactly one cushion. Both tunnel mouths work in either direction.
	if bun>=0 and (bun in pillows or bun==cushion): bun=_next(bun,direction)
	if _wall(bun,s.w) or bun==cushion: bun=s.y
	elif bun in tunnel: bun=tunnel[1] if bun==tunnel[0] else tunnel[0]
	if _wall(dog,s.w) or dog in tunnel: dog=s.x
	if dog==cushion:
		var dest:=_next(cushion,direction)
		# Keep both bedding tiles, buttons and exits clear. Never push into Bobik.
		if _wall(dest,0) or dest in switches or dest in tunnel or dest==s.y or dest==bun: dog=s.x
		else: cushion=dest
	if dog==bun: return s
	var opened:=s.w
	if not opened and dog==switches[0] and bun==switches[1]: opened=1
	return Vector4i(dog,bun,cushion,opened)

func move(direction: int) -> bool:
	if won(): return false
	var next:=after(state,direction)
	tip=-1
	if next==state: return false
	history.append(state)
	state=next
	if won():
		previous_best=best
		if best==0 or history.size()<best:
			record_error=not _save_best(history.size())
	return true

func undo() -> bool:
	if history.is_empty(): return false
	state=history.pop_back()
	tip=-1
	record_error=false
	return true

# Only requested on demand. The queue visits each distinct configuration once.
func solution() -> Array[int]:
	var result: Array[int]=[]
	if won(): return result
	var queue: Array[Vector4i]=[state]
	var parent: Dictionary={state:state}
	var inputs: Dictionary={}
	var head:=0
	while head<queue.size():
		var pos:=queue[head]
		head+=1
		for d in 4:
			var next:=after(pos,d)
			if parent.has(next): continue
			parent[next]=pos
			inputs[next]=d
			if next.x==goal.x and next.y==goal.y and next.w:
				while next!=state:
					result.push_front(inputs[next])
					next=parent[next]
				return result
			queue.append(next)
	return result

func hint() -> int:
	var route:=solution()
	tip=-1 if route.is_empty() else route[0]
	return tip

func _save_best(moves: int) -> bool:
	if file.is_empty():
		best=moves
		return true
	var path:=file+".games.cfg"
	var cfg:=ConfigFile.new()
	if cfg.load(path) not in [OK,ERR_FILE_NOT_FOUND]: return false
	var id:=_record_key(index,day)
	var existing:=_read_best(cfg,id,par)
	if existing>0 and existing<=moves:
		best=existing
		return true
	cfg.set_value(SECTION,id,moves)
	if cfg.save(path+".tmp")!=OK or DirAccess.rename_absolute(path+".tmp",path)!=OK: return false
	best=moves
	return true
