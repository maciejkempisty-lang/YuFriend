extends RefCounted

# Session-only rules. No result or partial gesture is restored after leaving.
const Memory := preload("res://scripts/systems/bobik_memory.gd")
const TITLES := {"tunnel":"Piłka przez tunel","detective":"Dwoje detektywów","music":"Łapka, tup, nuta"}
const VARIANTS := {"tunnel":"Tunel na kółkach","detective":"Podmuch wiatru","music":"Duet"}
const FINALES := {"tunnel":"Odebraliśmy wszystkie podania!","detective":"Złapaliśmy listek!","music":"To był nasz duet!"}
const INTRO := {"tunnel":"Potocz piłkę do Bobika","detective":"Znajdź cykającego świerszcza","music":"Powtórz rytm i ułóż własny"}
const CAPTION := {"tunnel":"Trzy podania z Bobikiem!","detective":"Razem znaleźliśmy świerszcza","music":"Nasza pierwsza melodia"}
const PATHS := [Vector2(0.557,0.69), Vector2(0.57,0.56), Vector2(0.557,0.79)]
const BALL_SPOT := Vector2(0.26,0.71)
const EXIT_X := 0.823
const BEAT := 0.63
var game := ""
var phase := ""
var variant := false
var lane := 0
var last_lane := -1
var chosen_lane := -1
var coached := false
var paths: Array = []
var passes: Array[bool] = []
var perfect := 0
var assisted := false
var centered := false
var on_beat := false
var release_gate := Vector2.ZERO
var return_start := 0.0
var travel_direction := 1
var start_patch := 0
var role := ""
var score := ""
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

func begin(key: String, known: String = "", extra:=false) -> void:
	game=key
	variant=extra
	last_lane=-1
	chosen_lane=-1
	coached=false
	role=""
	score=known if known.length() in range(2,5) else "pbbp"
	if game == "tunnel":
		paths = PATHS.duplicate()
		if randi_range(0,1):
			paths[1] = PATHS[2]
			paths[2] = PATHS[1]
		if variant:
			paths.assign([Vector2(0.557,0.68),Vector2(0.57,0.68),Vector2(0.55,0.68)])
		travel_direction = -1 if randi_range(0,1) else 1
		lane = randi_range(0,1)
		passes.clear()
		perfect = 0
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
	if variant and game=="music":
		patterns[0]=score
		_phase("part","Wybierz, z kim zagrasz. Drugie z nas uzupełni rytm.")
	else: _next()

func _next() -> void:
	error=false
	entered=""
	if step==3:
		if game=="music": _phase("compose","Ułóż własną odpowiedź. Wybierz od dwóch do czterech dźwięków.")
		else: _end()
		return
	match game:
		"tunnel":
			chosen_lane = -1
			coached = false
			assisted = false
			centered = false
			on_beat = false
			if step > 0: lane = 1-last_lane if step == 1 else randi_range(0,1)
			aim = origin()
			_phase("aim","Przeciągnij piłkę do środka tunelu i puść." if not variant else "Tunel się rusza. Puść, gdy cel zmieni się w ✓.")
		"detective":
			target=randi_range(0,3) if previous<0 else (previous+randi_range(1,3))%4
			previous=target
			# One axis changes. XOR cannot cross the edge or wrap diagonally.
			start_patch=(target ^ (1 if randi_range(0,1)==0 else 2)) if variant else target
			_phase("show","Ucho wskazuje stronę, nos wskazuje rząd. Obserwuj oboje.")
		"music": _play_sequence(false)

func _end() -> void:
	_phase("result",FINALES[game] if variant else CAPTION[game])
	sound="success"

func spot(index: int) -> Vector2:
	return Vector2(0.353,0.52 if index == 0 else 0.84)

func origin() -> Vector2:
	return spot(last_lane) if last_lane >= 0 else BALL_SPOT

func gate() -> Vector2:
	if phase != "aim": return release_gate
	var pos: Vector2 = paths[mini(step,2)]
	if variant:
		pos.y += sin(time * [1.32,1.85,2.4][step]) * 0.136 * travel_direction
	return pos

# Geometry follows the oval mouth of the tunnel, including at the extremes
# of the moving version. The small inner ring gives a precision bonus.
func aim_distance() -> float:
	return ((aim - gate()) / Vector2(0.094,0.102)).length()

func aligned() -> bool:
	return phase == "aim" and aim_distance() <= 1.0

func sweet_spot() -> bool:
	return centered and not assisted and absf(time-catch_time()) <= 0.36

func down(p: Vector2, radius: Vector2) -> void:
	if phase != "aim" or held or not p.is_finite() or not radius.is_finite(): return
	if radius.x <= 0 or radius.y <= 0 or ((p-origin())/radius).length() > 1.0: return
	anchor = p
	held = true
	aim = origin()
	revision_at_down = rev

func move(p: Vector2) -> void:
	if held and p.is_finite(): aim = (origin()+p-anchor).clamp(Vector2(0.06,0.24),Vector2(0.94,0.94))

func assist_pass() -> void:
	if phase != "aim" or held: return
	assisted = true
	clean = false
	down(origin(),Vector2.ONE*0.1)
	up(gate(),false)

func up(p: Vector2, cancelled: bool) -> void:
	if phase != "aim" or not held: return
	move(p)
	held = false
	if cancelled or not p.is_finite() or revision_at_down != rev or aim.distance_to(origin()) < 0.05:
		aim = origin()
		return
	sound = "ball_roll"
	release_gate = gate()
	if aligned():
		error = false
		centered = aim_distance() <= 0.49
		_phase("through","W sam środek! Popatrz na Bobika." if centered and not assisted else "Piłka do Bobika! Patrz, którędy ją odeśle.")
	else:
		error = true
		assisted = true
		clean = false
		endpoint = aim
		var why := "Odrobinę mocniej." if aim.x < gate().x-0.09 else ("Trochę za daleko." if aim.x > gate().x+0.09 else "Popraw kierunek.")
		_phase("retrieve",why+" Przyniosę piłkę.")

func catch_time() -> float:
	if coached: return 2.45
	return ([1.54,1.34,1.14] if variant else [2.05,1.86,1.64])[mini(2,step)]

func progress() -> float:
	if phase == "catch": return clampf(time/catch_time(),0.0,1.0)
	if phase in ["caught","miss"]:
		return lerpf(return_start,1.0,smoothstep(0,0.62,time))
	return 0.0

func return_point(t: float) -> Vector2:
	# The return takes a curved path around the fabric tunnel.
	var far := Vector2(EXIT_X,gate().y)
	var goal := spot(lane)
	var p := far.lerp(goal,t)
	var bend := (0.396 if lane==0 else 0.92) - (far.y+goal.y)*0.5
	p.y += sin(t*PI)*bend
	return p

func ball() -> Vector2:
	var far := Vector2(EXIT_X,gate().y)
	var near := origin()
	match phase:
		"catch","caught","miss":
			var p := return_point(progress())
			if phase == "miss": p.x = lerpf(p.x,0.04,smoothstep(0.6,1.08,time))
			return p
		"through":
			if time < 0.6: return near.lerp(release_gate,smoothstep(0,0.6,time))
			return release_gate.lerp(far,smoothstep(0.6,1.25,time))
		"retrieve": return near.lerp(endpoint,smoothstep(0.0,0.56,time)*(1.0-smoothstep(1.0,1.78,time)))
	return near

func catch_lane(index: int) -> void:
	if phase != "catch" or index not in [0,1]: return
	chosen_lane = index
	return_start = progress()
	error = index != lane
	sound = "ball_bounce"
	if error:
		assisted = true
		clean = false
		_phase("miss","Piłka uciekła! Bobik poda jeszcze raz, wolniej.")
	else:
		on_beat = sweet_spot()
		passes.append(not assisted)
		if on_beat: perfect += 1
		_phase("caught","W punkt! Prosto w łapki." if on_beat else ("Jest! Teraz podajemy z tego miejsca." if step < 2 else "Ostatnia piłka złapana!"))

func _wait_catch() -> void:
	var direction := "górą" if lane == 0 else "dołem"
	_phase("catch","Bobik podaje "+direction+". Stuknij w łapkę, gdy dotrze piłka.")
	sound = "ball_bounce"

func tunnel_record() -> String:
	return "tunnel_moving" if variant else "tunnel"

func wind() -> Vector2i:
	return Vector2i(target%2-start_patch%2,(target>>1)-(start_patch>>1))

func replay_wind() -> void:
	if not variant or game!="detective" or phase!="search": return
	_phase("wind","Spójrz, w którą stronę ugina się trawa.")
	sound="earth"

func clue(index: int) -> String:
	var initial:=start_patch if variant else target
	if step%2==1: index=1-index
	if index==0: return "Prawo" if initial%2 else "Lewo"
	return "Blisko" if initial>=2 else "Daleko"

func choose(index: int) -> void:
	if phase!="search" or index not in range(4): return
	if index!=target:
		clean=false
		error=true
		if variant:
			replay_wind()
			message="Jeszcze raz. Przesuń się o jedno pole zgodnie ze strzałką."
		else: _phase("show","Posłuchajmy jeszcze raz. Bobik pokaże stronę, a ja rząd.")
		sound="earth"
	else:
		var object:="Listek" if variant else "Świerszcz"
		_phase("found","Jest! "+object+" chowa się w następnej kępce." if step<2 else "Znaleźliśmy go!")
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

func pick_role(key: String) -> void:
	if phase!="part" or key not in ["p","b"]: return
	role=key
	_play_sequence(false)

func player_turn() -> bool:
	if entered.length()>=score.length(): return false
	if score.contains("p") and score.contains("b"): return score[entered.length()]==role
	return entered.length()%2==(0 if role=="p" else 1)

func _duet_next() -> void:
	coached=false
	if entered.length()==score.length():
		composition=score
		_phase("lead_in","A teraz razem!")
	elif player_turn():
		_phase("solo","Twoja kolej. Który dźwięk uzupełni rytm?")
	else: _phase("partner","Posłuchaj, teraz gra partner.")

func _duet_note() -> void:
	var key:=score[entered.length()]
	entered+=key
	_beat(key)
	_phase("interval","Razem w rytmie…")

func beat(key: String) -> void:
	if key not in ["p","b"]: return
	if phase=="solo":
		if key==score[entered.length()]: _duet_note()
		else:
			clean=false
			message="Spokojnie. Teraz "+("łapka." if score[entered.length()]=="p" else "tupnięcie.")
			rev+=1
	elif phase=="compose":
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
	if not is_finite(delta) or delta <= 0: return
	var before:=time
	time+=delta
	pulse_left=maxf(0,pulse_left-delta)
	match phase:
		"partner":
			if time>=0.48: _duet_note()
		"interval":
			if time>=0.53: _duet_next()
		"miss":
			if time>=1.9:
				coached=true
				chosen_lane=-1
				_wait_catch()
		"caught":
			if time>=(2.0 if coached else 1.25):
				last_lane=lane
				step+=1
				_next()
		"through":
			if time >= 1.55: _wait_catch()
		"retrieve":
			if time >= 1.9:
				aim = origin()
				_phase("aim","Jeszcze raz! Przeciągnij piłkę do środka tunelu.")
		"show":
			if time>=2.8:
				if variant:
					_phase("wind","Listek przefrunął o jedno pole. Śledź podmuch.")
					sound="earth"
				else: _phase("search","Wybierz kępkę na przecięciu obu wskazówek.")
		"wind":
			if time>=1.85: _phase("search","Od wskazanej kępki przesuń się o jedno pole zgodnie ze strzałką.")
		"listen","echo":
			var seq: String=composition if phase=="echo" else patterns[step]
			var interval := BEAT*(1.3 if error else 1.0)
			var n:=floori(time/interval)
			if n<seq.length() and n>floori(before/interval): _beat(seq[n])
			if time>=interval*seq.length()+0.38:
				if phase=="echo": _end()
				elif variant: _duet_next()
				else: _phase("repeat","Twoja kolej. Powtórz rytm łapki i tupnięcia.")
		"lead_in":
			if time>=0.65: play_echo()
		"retry":
			if time>=1: _play_sequence(false)
		"found","matched":
			if time>=float({"found":1.65,"matched":1.1}[phase]):
				step+=1
				_next()

func play_echo() -> void:
	if phase=="lead_in": _play_sequence(true)
