extends SceneTree

const Game:=preload("res://scripts/systems/blanket_game.gd")
var passed:=0
var failed:=0
var states:=0
var daily_layouts: Dictionary={}

func check(ok: bool, label: String) -> void:
	if ok: passed+=1
	else:
		failed+=1
		push_error(label)

func _initialize() -> void:
	var game:=Game.new()
	check(game.count()==30,"thirty puzzles")
	for i in game.count():
		game.begin(i)
		verify(game)
	for day in 28:
		game.begin(0,"",day)
		verify(game)
		var pattern:=str([game.start,game.goal,game.switches,game.tunnel,game.pillows])
		check(not daily_layouts.has(pattern),"unique daily puzzle")
		daily_layouts[pattern]=true
		game.begin(0,"",day+28)
		check(str([game.start,game.goal,game.switches,game.tunnel,game.pillows])==pattern,"daily cycle")
	var path:=preload("res://tests/helper_paths.gd").data_root().path_join("blanket-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(path)
	records(path.path_join("pet.json"))
	print("BLANKET ",passed," passed, ",failed," failed, ",states," positions")
	quit(1 if failed else 0)

func verify(g: Game) -> void:
	var label:=g.title+" "
	var start:=g.state
	var obstacles:=g.pillows+g.tunnel+g.switches
	obstacles.append_array([start.x,start.y,g.goal.x,g.goal.y])
	if start.z!=-1: obstacles.append(start.z)
	var cells_ok:=true
	for cell in obstacles:
		if cell<0 or cell>24 or obstacles.count(cell)!=1: cells_ok=false
	check(cells_ok and g.goal.y==g.goal.x+1 and g.goal.x%5!=4,label+"geometry")
	check(g.tunnel.size() in [0,2] and g.switches.size() in [0,2],label+"pairs")
	check(not g.move(-1) and not g.move(4) and g.history.is_empty(),label+"no accidental move")
	var path:=g.solution()
	check(path.size()==g.par and g.tip<0 and g.state==start,label+"minimum")
	var tunnel_used:=false
	var push_used:=false
	for d in path:
		var s:=g.state
		check(g.hint()==d and g.move(d) and g.tip==-1,label+"hint")
		if g.state.y!=s.y and g.state.y in g.tunnel: tunnel_used=true
		if g.state.z!=s.z: push_used=true
		var copy:=g.state
		check(g.undo() and g.state==s and g.move(d) and g.state==copy,label+"undo and redo")
	check(g.won() and g.best==g.par and not g.move(0) and g.solution().is_empty(),label+"goal")
	check((tunnel_used or g.tunnel.is_empty()) and (push_used or start.z<0),label+"special route")
	g.restart()
	check(not g.won() and not g.undo() and g.state==start and g.best==g.par,label+"restart")
	# Prove a route to the blanket exists from every reachable state, even
	# after a detour or an unplanned cushion push. Do not rely on undo here.
	var todo: Array[Vector4i]=[start]
	var incoming:Dictionary={start:[]}
	var ends:Array[Vector4i]=[]
	var i:=0
	var valid:=true
	while i<todo.size():
		var s:=todo[i]
		i+=1
		if s.x==g.goal.x and s.y==g.goal.y and s.w:
			ends.append(s)
			continue
		for d in 4:
			var n:=g.after(s,d)
			if n==s: continue
			if n.x==n.y or n.x==n.z or n.y==n.z or n.x in g.pillows or n.y in g.pillows or n.x in g.tunnel: valid=false
			if n.x<0 or n.y<0 or n.x>=25 or n.y>=25 or n.w<s.w: valid=false
			if n.z>=0 and (n.z in g.pillows or n.z in g.tunnel or n.z in g.switches or n.z==g.goal.x or n.z==g.goal.y): valid=false
			if n.w!=s.w and (n.x!=g.switches[0] or n.y!=g.switches[1]): valid=false
			if not incoming.has(n):
				incoming[n]=[]
				todo.append(n)
			incoming[n].append(s)
	states+=todo.size()
	var reached:Dictionary={}
	for n in ends: reached[n]=true
	i=0
	while i<ends.size():
		for n in incoming[ends[i]]:
			if not reached.has(n):
				ends.append(n)
				reached[n]=true
		i+=1
	check(valid,label+"collision and latch")
	check(reached.size()==todo.size(),label+"no dead ends")

func records(file: String) -> void:
	var g:=Game.new()
	check(SkillRecords.write_duo(file,"bobik_rhythm",3),"seed earlier score")
	var before:=FileAccess.get_sha256(file+".games.cfg")
	g.begin(0,file)
	g.move(0)
	g.hint()
	check(FileAccess.get_sha256(file+".games.cfg")==before,"no writes before win")
	g.restart()
	for d in [1,3,0,0]: g.move(d)
	check(g.best==4 and Game.records(file)[0]==4,"first win")
	g.restart()
	for d in g.solution(): g.move(d)
	check(g.best==2 and Game.records(file)[0]==2,"improved result")
	g.begin(0,file)
	for d in [1,3,0,0]: g.move(d)
	check(g.best==2 and Game.records(file)[0]==2,"longer route cannot erase best")
	g.begin(0,file,100)
	for d in g.solution(): g.move(d)
	g.begin(0,file,101)
	check(g.best==0 and Game.records(file)[0]==2,"daily separate")
	g.begin(0,file,100)
	check(g.best==g.par and SkillRecords.read(file,"bobik_rhythm").score==3,"earlier records")
	check(not FileAccess.file_exists(file) and Game.records(file+"other")[0]==0,"no main write or cross-profile leakage")
	var cfg:=ConfigFile.new()
	cfg.set_value(g.SECTION,"level_01","oops")
	cfg.set_value(g.SECTION,"level_02",1)
	cfg.save(file+".games.cfg")
	check(Game.records(file).slice(0,2)==[0,0],"discard invalid records")
	g.begin(0,file.path_join("missing/pet.json"))
	for d in g.solution(): g.move(d)
	check(g.record_error and g.won() and g.best==0,"write failure visible, no false best")
