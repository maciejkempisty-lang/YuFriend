extends RefCounted

# Session-only rules. No result or partial gesture is restored after leaving.
const Memory := preload("res://scripts/systems/bobik_memory.gd")
const TITLES := {"tunnel":"Piłka przez tunel","detective":"Dwoje detektywów","music":"Łapka, tup, nuta"}
const INTRO := {"tunnel":"Potocz piłkę do Bobika","detective":"Znajdź cykającego świerszcza","music":"Powtórz rytm i ułóż własny"}
const CAPTION := {"tunnel":"Piłka wróciła przez tunel!","detective":"Razem znaleźliśmy świerszcza","music":"Nasza pierwsza melodia"}
const PATHS := [Vector2(0.57,0.70),Vector2(0.60,0.56),Vector2(0.56,0.82)]
const BEAT := 0.63
var game := ""
var phase := ""
var step := 0
var time := 0.0
var rev := 0
var message := ""
var error := false
var previous := -1
var target := -1
var patterns := ["pb","bpp","pbpb"]
var entered := ""
var composition := ""
var pulse := ""
var pulse_left := 0.0
var sound := ""
var held := false
var anchor := Vector2.ZERO
var aim := Vector2.ZERO
var endpoint := Vector2.ZERO
var clean := true
var revision_at_down := -1

func _phase(key: String, line: String) -> void:
	phase=key
	time=0.0
	message=line
	held=false
	rev+=1

func begin(key: String, known: String = "") -> void:
	game=key
	step=0
	clean=true
	error=false
	composition=""
	pulse=""
	pulse_left=0
	previous=-1
	sound=""
	patterns=["pb","bpp","pbpb"]
	if known.length()>=2: patterns[0]=known.left(2)
	_next()

func _next() -> void:
	error=false
	entered=""
	if step==3:
		if game=="music": _phase("compose","Ułóż własną odpowiedź. Wybierz od dwóch do czterech dźwięków.")
		else: _end()
		return
	match game:
		"tunnel":
			aim=origin()
			_phase("aim","Przeciągnij piłkę do wejścia tunelu i puść, gdy pojawi się ✓.")
		"detective":
			target=randi_range(0,3) if previous<0 else (previous+randi_range(1,3))%4
			previous=target
			_phase("show","Ucho wskazuje stronę, nos wskazuje rząd. Obserwuj oboje.")
		"music": _play_sequence(false)

func _end() -> void:
	_phase("result",CAPTION[game])
	sound="success"

func origin() -> Vector2:
	return Vector2(0.21,[0.74,0.81,0.66][mini(step,2)])

func gate() -> Vector2:
	return PATHS[mini(step,2)]

func aligned() -> bool:
	return absf(aim.x-gate().x)<0.135 and absf(aim.y-gate().y)<0.135

func down(p: Vector2, radius: Vector2) -> void:
	if phase!="aim" or held or ((p-origin())/radius).length()>1.0: return
	anchor=p
	held=true
	aim=origin()
	revision_at_down=rev

func move(p: Vector2) -> void:
	if held: aim=(origin()+p-anchor).clamp(Vector2(0.06,0.24),Vector2(0.94,0.94))

func up(p: Vector2, cancelled: bool) -> void:
	if phase!="aim" or not held: return
	move(p)
	held=false
	if cancelled or revision_at_down!=rev or aim.distance_to(origin())<0.05:
		aim=origin()
		return
	sound="ball_roll"
	if aligned():
		error=false
		_phase("through","Trafienie! Bobik czeka po drugiej stronie.")
	else:
		error=true
		clean=false
		endpoint=aim
		var why := "Odrobinę mocniej." if aim.x<gate().x-0.13 else ("Spróbuj delikatniej." if aim.x>gate().x+0.13 else "Popraw kierunek.")
		_phase("retrieve",why+" Przyniosę piłkę.")

func ball() -> Vector2:
	var far := Vector2(0.83,gate().y)
	var near := origin()
	match phase:
		"through": return near.lerp(far,smoothstep(0.0,1.20,time))
		"return": return far.lerp(Vector2(0.26,near.y),smoothstep(0.26,1.6,time))
		"retrieve": return near.lerp(endpoint,smoothstep(0.0,0.74,time)*(1.0-smoothstep(1.5,2.38,time)))
	return near

func clue(index: int) -> String:
	if step%2==1: index=1-index
	if index==0: return "Prawo" if target%2 else "Lewo"
	return "Blisko" if target>=2 else "Daleko"

func choose(index: int) -> void:
	if phase!="search" or index not in range(4): return
	if index!=target:
		clean=false
		error=true
		_phase("show","Posłuchajmy jeszcze raz. Bobik pokaże stronę, a ja rząd.")
		sound="earth"
	else:
		_phase("found","Jest! Świerszcz chowa się w następnej kępce." if step<2 else "Znaleźliśmy go!")
		sound="chirp"

func _beat(key: String) -> void:
	pulse=key
	pulse_left=0.45
	sound="step" if key=="p" else "ball_bounce"

func _play_sequence(custom: bool) -> void:
	entered=""
	_phase("echo" if custom else "listen","Nasza odpowiedź!" if custom else ("Jeszcze raz, powoli…" if error else "Patrz i słuchaj…"))
	_beat(composition[0] if custom else patterns[step][0])

func play_custom() -> void:
	if phase=="compose" and composition.length()>=2: _play_sequence(true)

func beat(key: String) -> void:
	if key not in ["p","b"]: return
	if phase=="compose":
		composition+=key
		_beat(key)
		if composition.length()==4: _phase("lead_in","Teraz zagramy razem!")
		else: rev+=1
	elif phase=="repeat":
		_beat(key)
		entered+=key
		if not patterns[step].begins_with(entered):
			error=true
			clean=false
			_phase("retry","Prawie! Posłuchaj ponownie.")
		elif entered==patterns[step]: _phase("matched","Tak! Gramy razem.")
		else: rev+=1

func advance(delta: float) -> void:
	var before:=time
	time+=delta
	pulse_left=maxf(0,pulse_left-delta)
	match phase:
		"through":
			if time>=1.55:
				_phase("return","Bobik odsyła piłkę. Zobacz, pod jakim kątem!")
				sound="ball_bounce"
		"retrieve":
			if time>=2.6:
				aim=origin()
				_phase("aim","Spróbuj ponownie. Celuj w środek wejścia.")
		"show":
			if time>=2.8: _phase("search","Wybierz kępkę na przecięciu obu wskazówek.")
		"listen","echo":
			var seq: String=composition if phase=="echo" else patterns[step]
			var interval := BEAT*(1.3 if error else 1.0)
			var n:=floori(time/interval)
			if n<seq.length() and n>floori(before/interval): _beat(seq[n])
			if time>=interval*seq.length()+0.38:
				if phase=="echo": _end()
				else: _phase("repeat","Twoja kolej. Powtórz rytm łapki i tupnięcia.")
		"lead_in":
			if time>=0.65: play_echo()
		"retry":
			if time>=1: _play_sequence(false)
		"return","found","matched":
			if time>=float({"return":2.1,"found":1.65,"matched":1.1}[phase]):
				step+=1
				_next()

func play_echo() -> void:
	if phase=="lead_in": _play_sequence(true)
