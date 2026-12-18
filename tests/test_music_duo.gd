extends SceneTree

const Games := preload("res://scripts/systems/bobik_games.gd")
var g:=Games.new()
var passed:=0
var failed:=0

func check(ok: bool, label: String) -> void:
	if ok: passed+=1
	else:
		failed+=1
		push_error(label)

func wait_for(phase: String, delta:=0.033) -> void:
	for i in ceili(12/delta):
		if g.phase==phase: return
		g.advance(delta)
	check(false,"waiting for "+phase+" in "+g.phase)

func _initialize() -> void:
	# Both voices play, including when a frame is longer than one note.
	for dt in [1.0/120,1.0/60,1.0/24,0.89]:
		g.begin("music")
		var heard:=""
		for i in ceili(9/dt):
			g.advance(dt)
			if not g.sound.is_empty():
				heard+=g.sound.right(1)
				g.sound=""
			if g.phase=="repeat": break
		check(heard=="pb" and g.phase=="repeat","two audible cues despite long frame")
	for i in 48:
		var old:=g.patterns
		g.begin("music","bppb")
		check(g.patterns[0]=="bp","opens with saved phrase")
		for stage in [1,2]:
			var pattern:=g.patterns[stage]
			check(pattern.length()==stage+2 and pattern.contains("p") and pattern.contains("b"),"mixed phrase")
			check(pattern!=old[stage],"fresh rematch")
	g.begin("music","x!")
	check(g.patterns[0]=="pb" and g.score=="pbbp","invalid song ignored")
	g.beat("p")
	g.play_custom()
	check(g.phase=="listen" and g.entered=="","early touches ignored")
	for stage in 3:
		wait_for("repeat")
		var target:=g.phrase()
		check(g.step==stage and g.beat_index==stage+1,"full phrase")
		if stage==1:
			g.beat(target[0])
			g.replay_music()
			wait_for("repeat")
			check(g.entered=="" and g.phrase()==target,"listen again without changing melody")
		if stage==2:
			var speed:=g.gap(0)
			g.beat("p" if target[0]=="b" else "b")
			check(g.phase=="retry","wrong beat")
			wait_for("repeat")
			check(g.error and g.gap(0)>speed and target==g.phrase(),"slow retry")
			g.beat("p" if target[0]=="b" else "b")
			check(g.coached and g.entered.is_empty(),"a second mistake keeps the place")
			g.replay_music()
			wait_for("repeat")
			check(g.gap(1)>g.gap(0),"short long short")
		g.advance(75.0)
		for i in target.length():
			if i>0:
				g.advance(g.gap(i-1))
				check(is_equal_approx(g.beat_progress(),1.0),"cue and tempo window agree")
			g.beat(target[i])
			check(g.sound=="duo_"+target[i],"distinct instrument")
		check(g.phase=="matched" and g.perfect==stage+1,"timed phrase")
	wait_for("compose")
	g.undo_note()
	g.beat("p")
	g.play_custom()
	check(g.phase=="compose" and g.composition=="p","two notes minimum")
	for note in "bpbp": g.beat(note)
	check(g.composition=="pbpb","editable four-note limit")
	g.undo_note()
	g.beat("p")
	g.play_custom()
	check(g.composition=="pbpp" and g.phase=="lead_in","last note can be corrected")
	wait_for("echo")
	check(g.perfect==3,"score still present")
	for turn in 2:
		var voices:=""
		for i in 150:
			g.advance(0.03)
			if g.sound.begins_with("duo_chord_"):
				voices+=g.sound.right(1)
				g.sound=""
			if g.phase=="result": break
		check(voices=="pbpp" and g.sound=="duo_final" and g.perfect==3,"harmonised performance")
		if turn==0: g.replay_music()
	g.begin("music","pbbp")
	for stage in 3:
		wait_for("repeat")
		for key in g.phrase():
			g.advance(45.0)
			g.beat(key)
		check(g.phase=="matched" and g.perfect==0,"no timeout or free timing points")
	wait_for("compose")
	for length in range(2,5):
		for bits in 1<<length:
			var song:=""
			for i in length: song+="p" if bits&(1<<i) else "b"
			for role in ["p","b"]:
				g.begin("music",song,true)
				g.pick_role(role)
				var times:=0
				for frame in 400:
					g.advance(0.04)
					if g.phase=="solo":
						var index:=g.entered.length()
						check(index%2==(0 if song[0]==role else 1),"alternating, regardless of melody")
						g.advance(10)
						g.beat("p" if song[index]=="b" else "b")
						check(g.entered.length()==index and g.coached,"wrong solo holds its place")
						g.beat(song[index])
						times+=1
					if g.phase=="result": break
				check(g.phase=="result" and g.composition==song and times in range(1,length),"both played "+song)
	print("MUSIC DUO ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
