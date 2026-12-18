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
const BEAT := 0.62
const NOTE_GLOW := 0.42
const WINDOW := 0.185
const SHORT_RIFFS := ["pbb","bpp","bpb","pbp","bbp","ppb"]
const LONG_RIFFS := ["pbpb","bppb","pbbp","bbpp","ppbp","bppp","bpbb","ppbb","bpbp","pbbb"]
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
var patterns: Array[String] = []
var beat_index := -1
var next_note_at := 0.0
var last_tap := 0.0
var in_time := false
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
	var valid_song := known.length() in range(2,5) and known.count("p")+known.count("b")==known.length()
	score = known if valid_song else "pbbp"
	perfect = 0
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
	step=0
	clean=true
	error=false
	composition=""
	pulse=""
	pulse_left=0
	previous=-1
	sound=""
	if game=="music":
		var previous_riffs := patterns
		patterns = [score if variant else (known.left(2) if valid_song else "pb")]
		for choices in [SHORT_RIFFS,LONG_RIFFS]:
			var options: Array = choices.duplicate()
			if previous_riffs.size()>patterns.size(): options.erase(previous_riffs[patterns.size()])
			patterns.append(options.pick_random())
		entered=""
		beat_index=-1
		if variant:
			_phase("part","Stukaj z nami na zmianę, po jednej nucie.")
			return
	_next()

func _next() -> void:
	error=false
	entered=""
	if step==3:
		if game=="music": _phase("compose","Ułóż 2–4 dźwięki. Zagramy je dla Ciebie!")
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
	sound="duo_final" if game=="music" else "success"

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

func phrase() -> String:
	if phase in ["compose","lead_in","echo","result"]: return composition
	return patterns[step]

# A two-hit warm-up, an even triple and a short-long-short finale.
# The same intervals drive playback, the bouncing star and scoring.
func gap(after: int) -> float:
	if phase in ["echo","lead_in"]: return 0.52
	var seconds := BEAT
	if step==1: seconds=0.56
	elif step==2: seconds=0.76 if after==1 else 0.44
	return seconds*(1.3 if error else 1.0)

func beat_progress() -> float:
	if phase!="repeat" or entered.is_empty(): return -1
	return (time-last_tap)/gap(entered.length()-1)

func _beat(key: String) -> void:
	pulse=key
	pulse_left=NOTE_GLOW
	sound=("duo_chord_" if phase=="echo" else "duo_")+key

func _play_sequence(custom: bool) -> void:
	entered=""
	coached=false
	in_time=true
	pulse_left=0
	beat_index=-1
	next_note_at=0.10 if custom else 0.55
	_phase("echo" if custom else "listen","Wasza melodia w pełnym brzmieniu!" if custom else ("Wolniej. Patrz, który bębenek gra." if error else "Patrz, jak gwiazdka skacze w rytm."))

func replay_music() -> void:
	if game!="music": return
	if phase in ["repeat","solo"]: _play_sequence(false)
	elif phase=="result": _play_sequence(true)

func undo_note() -> void:
	if phase!="compose" or composition.is_empty(): return
	composition=composition.left(-1)
	pulse_left=0
	message="Ułóż 2–4 dźwięki. Zagramy je dla Ciebie!"
	rev+=1

func play_custom() -> void:
	if phase=="compose" and composition.length() in range(2,5):
		_phase("lead_in","A teraz razem!")

func pick_role(key: String) -> void:
	if phase!="part" or key not in ["p","b"]: return
	role=key
	_play_sequence(false)

func player_turn() -> bool:
	# The chosen lead determines who starts, not which instrument to tap.
	return entered.length()<score.length() and entered.length()%2==(0 if score[0]==role else 1)

func _duet_next() -> void:
	coached=false
	if entered.length()==score.length():
		composition=score
		_phase("lead_in","A teraz razem!")
	elif player_turn():
		_phase("solo","Twoja nuta! Stuknij w odpowiedni bębenek.")
	else: _phase("partner","Teraz my. Zaraz Twoja kolej!")

func _duet_note() -> void:
	var key:=score[entered.length()]
	entered+=key
	_beat(key)
	_phase("interval","Gramy na zmianę.")

func music_hint() -> void:
	if phase not in ["solo","repeat"]: return
	coached=true
	message="Stuknij w "+("łapkę Glorii." if phrase()[entered.length()]=="p" else "uszka Bobika.")
	rev+=1

func beat(key: String) -> void:
	if game!="music" or key not in ["p","b"]: return
	if phase=="solo":
		if key==score[entered.length()]: _duet_note()
		else:
			clean=false
			music_hint()
	elif phase=="compose" and composition.length()<4:
		composition+=key
		_beat(key)
		if composition.length()==4: message="Gotowe! Zagraj całość albo cofnij nutę."
		rev+=1
	elif phase=="repeat":
		_beat(key)
		if phrase()[entered.length()]!=key:
			clean=false
			if error:
				in_time=false
				music_hint()
			else:
				error=true
				_phase("retry","Prawie! Zagramy to samo wolniej.")
			return
		if not entered.is_empty() and absf(time-last_tap-gap(entered.length()-1))>WINDOW:
			in_time=false
		last_tap=time
		entered+=key
		coached=false
		if entered==phrase():
			if in_time: perfect+=1
			_phase("matched","W punkt! Gwiazdka za tempo." if in_time else "Dobra kolejność! Piątka dla Was!")
		else:
			message="Stuknij, gdy gwiazdka doleci do nuty." if in_time else "Dokończ w swoim tempie."
			rev+=1

func _advance_song() -> void:
	if time<next_note_at: return
	if beat_index+1<phrase().length():
		beat_index+=1
		_beat(phrase()[beat_index])
		# A stalled frame must not swallow a note or fire two at once.
		next_note_at=maxf(next_note_at+gap(beat_index),time+0.32)
	elif phase=="echo": _end()
	elif variant: _duet_next()
	else: _phase("repeat","Powtórz rytm na bębenkach.")

func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0: return
	time+=delta
	pulse_left=maxf(0,pulse_left-delta)
	match phase:
		"partner":
			if time>=0.36: _duet_note()
		"interval":
			if time>=0.34: _duet_next()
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
		"listen","echo": _advance_song()
		"lead_in":
			if time>=0.50: _play_sequence(true)
		"retry":
			if time>=1: _play_sequence(false)
		"found","matched":
			if time>=float({"found":1.65,"matched":1.1}[phase]):
				step+=1
				_next()
