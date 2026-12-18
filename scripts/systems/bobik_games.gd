extends RefCounted

# Session-only rules. No result or partial gesture is restored after leaving.
const Memory := preload("res://scripts/systems/bobik_memory.gd")
const TITLES := {"tunnel":"Piłka przez tunel","detective":"Dwoje detektywów","music":"Łapka, tup, nuta"}
const VARIANTS := {"tunnel":"Odbierz podanie","detective":"Podmuch wiatru","music":"Duet"}
const FINALES := {"tunnel":"Odebraliśmy wszystkie podania!","detective":"Złapaliśmy listek!","music":"To był nasz duet!"}
const INTRO := {"tunnel":"Potocz piłkę do Bobika","detective":"Znajdź cykającego świerszcza","music":"Powtórz rytm i ułóż własny"}
const CAPTION := {"tunnel":"Piłka wróciła przez tunel!","detective":"Razem znaleźliśmy świerszcza","music":"Nasza pierwsza melodia"}
const PATHS := [Vector2(0.57,0.70),Vector2(0.60,0.56),Vector2(0.56,0.82)]
const BEAT := 0.63
var game := ""
var phase := ""
var variant := false
var lane := 0
var last_lane := -1
var chosen_lane := -1
var coached := false
var paths: Array = []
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
	paths=PATHS.duplicate()
	if variant and game=="tunnel":
		paths[1]=Vector2(randf_range(0.50,0.61),randf_range(0.50,0.61))
		paths[2]=Vector2(randf_range(0.51,0.62),randf_range(0.75,0.85))
		lane=randi_range(0,1)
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
			chosen_lane=-1
			coached=false
			if variant and step>0: lane=1-last_lane if step==1 else randi_range(0,1)
			aim=origin()
			_phase("aim","Przeciągnij piłkę do wejścia tunelu i puść, gdy pojawi się ✓.")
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
	return Vector2(0.325,0.57 if index==0 else 0.84)

func origin() -> Vector2:
	if variant and last_lane>=0: return spot(last_lane)
	return Vector2(0.21,[0.74,0.81,0.66][mini(step,2)])

func gate() -> Vector2:
	return paths[mini(step,2)] if paths.size()==3 else PATHS[mini(step,2)]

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
		"catch": return far
		"caught","miss":
			var duration:=1.65 if coached else 0.92
			var goal:=spot(lane)
			if phase=="miss": goal.x=0.07
			return far.lerp(goal,smoothstep(0.12,duration,time))
		"through": return near.lerp(far,smoothstep(0.0,1.20,time))
		"return": return far.lerp(Vector2(0.26,near.y),smoothstep(0.26,1.6,time))
		"retrieve": return near.lerp(endpoint,smoothstep(0.0,0.74,time)*(1.0-smoothstep(1.5,2.38,time)))
	return near

func catch_lane(index: int) -> void:
	if phase!="catch" or index not in [0,1]: return
	chosen_lane=index
	error=index!=lane
	sound="ball_bounce"
	if error:
		clean=false
		_phase("miss","Piłka uciekła! Spróbuj jeszcze raz, teraz wolniej.")
	else: _phase("caught","Mam ją! Teraz podajemy z tego miejsca." if step<2 else "Ostatnia piłka złapana!")

func _wait_catch() -> void:
	var direction:="górą" if lane==0 else "dołem"
	_phase("catch","Bobik odsyła "+direction+". Przesuń łapkę albo dotknij toru.")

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
			if time>=1.55 and variant: _wait_catch()
			elif time>=1.55:
				_phase("return","Bobik odsyła piłkę. Zobacz, pod jakim kątem!")
				sound="ball_bounce"
		"retrieve":
			if time>=2.6:
				aim=origin()
				_phase("aim","Spróbuj ponownie. Celuj w środek wejścia.")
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
		"return","found","matched":
			if time>=float({"return":2.1,"found":1.65,"matched":1.1}[phase]):
				step+=1
				_next()

func play_echo() -> void:
	if phase=="lead_in": _play_sequence(true)
