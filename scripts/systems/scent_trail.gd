extends RefCounted

# A round uses the existing treat invitation and "cups" memory. Only the
# player's choices survive a demonstration. Nothing is saved before praise.
const PAD_Y := 0.75
const ROUNDS := 3
const LEAD_IN := 0.48
var route: Array[int] = []
var stage := 0
var index := 0
var clean := 0
var retries := 0
var last_pad := -1
var flash := 0.0
var pressed := -1
var guided := false

func pad(id: int) -> Vector2:
	return Vector2(0.20 + 0.30 * id, PAD_Y)

func pad_at(point: Vector2) -> int:
	for id in 3:
		if Rect2(pad(id) - Vector2(0.135, 0.135), Vector2(0.27, 0.27)).has_point(point):
			return id
	return -1

func press(game: TouchPlaySystem, point: Vector2) -> void:
	if game.held or game.phase not in ["hide", "repeat"] or not game._valid_point(point): return
	pressed = pad_at(point)
	game.held = pressed >= 0

func move(game: TouchPlaySystem, point: Vector2) -> void:
	if game.held and (not game._valid_point(point) or pressed != pad_at(point)): pressed = -1

func release(game: TouchPlaySystem, point: Vector2, cancelled: bool) -> void:
	if not game.held: return
	game.held = false
	var id := pressed
	pressed = -1
	if cancelled or id < 0 or not game._valid_point(point) or pad_at(point) != id: return
	if game.phase == "hide":
		game.treat_cup = id
		route.assign([(id + game._rng.randi_range(1, 2)) % 3, id])
		game.phase = "ready"
		return
	if game.phase != "repeat": return
	last_pad = id
	flash = 0.26
	if id != route[index]:
		game.phase = "retry"
		game.elapsed = 0
		retries += 1
		return
	index += 1
	if index == route.size():
		if retries == 0: clean += 1
		stage += 1
		game.phase = "found" if stage == ROUNDS else "next"
		game.elapsed = 0

func cue(game: TouchPlaySystem) -> void:
	if game.phase not in ["ready", "repeat"]: return
	if game.phase == "repeat": retries += 1
	_show(game)

func _show(game: TouchPlaySystem) -> void:
	index = 0
	last_pad = -1
	pressed = -1
	game.held = false
	game.phase = "watch"
	game.elapsed = 0
	guided = retries >= 2

func interval() -> float:
	return 0.78 if retries == 0 else 1.03

func lit_pad(game: TouchPlaySystem) -> int:
	if game.phase == "watch":
		var t := game.elapsed - LEAD_IN
		var step := floori(t / interval())
		if step >= 0 and step < route.size() and fposmod(t, interval()) < interval() * 0.78:
			return route[step]
	if game.phase == "repeat":
		if guided: return route[index]
		if flash > 0: return last_pad
	if game.phase in ["ready", "found", "result", "next"]: return game.treat_cup
	return -1

func advance(game: TouchPlaySystem, delta: float) -> void:
	flash = maxf(0, flash - delta)
	game.elapsed += delta
	match game.phase:
		"watch":
			if game.elapsed >= LEAD_IN + interval() * route.size():
				game.phase = "repeat"
				game.elapsed = 0
		"retry":
			if game.elapsed >= 0.85: _show(game)
		"next":
			if game.elapsed >= 0.9:
				# Extend the familiar trail at the start. The last paw always
				# leads back to the cushion chosen by the player.
				route.push_front((route[0] + game._rng.randi_range(1, 2)) % 3)
				retries = 0
				_show(game)

func hint(phase: String) -> String:
	match phase:
		"hide": return "Dotknij poduszki, pod którą schowasz smakołyk."
		"ready": return "Zapamiętaj, które poduszki zaświecą się po kolei."
		"watch": return "Patrz uważnie. Za chwilę powtórzysz mój trop."
		"repeat": return "Dotykaj podświetlonych poduszek." if guided else "Teraz Ty! Powtórz kolejność dotknięć."
		"retry": return "Spróbujmy wolniej. Pokażę ten sam trop."
		"next": return "Brawo! Teraz o jeden krok więcej."
		"found": return "Mam smakołyk! Pochwalisz mnie?"
	return "Wszystkie tropy odnalezione! Bez pomocy %d/3." % clean
