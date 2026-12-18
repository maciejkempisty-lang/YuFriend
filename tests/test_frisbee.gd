extends SceneTree

var passed := 0
var failed := 0
const START := Vector2(0.18, 0.435)

func _initialize() -> void:
	_gestures()
	_flight()
	_feedback()
	print("FRISBEE: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func _gestures() -> void:
	var g := SkillPlaySystem.new()
	g.start("frisbee", 25)
	check(absf(g.wind) <= 0.25, "first throw sheltered")
	for end in [Vector2(-1, 0.4), Vector2(1.3, 0.5), Vector2(0.6, -2), Vector2(0.6, 3)]:
		g.start("frisbee", 25)
		g.press(end)
		g.release(START)
		check(not g.held and g.phase == "aim", "cannot start outside")
		g.press(START)
		g.move(end)
		check(g.throw_preview and is_equal_approx(g.disk_power, 0.85), "bounded power at edge")
		g.release(end, true)
		check(g.phase == "aim" and not g.held and not g.throw_preview, "cancel")
		g.press(START)
		g.move(end)
		g.release(START)
		check(g.phase == "aim" and not g.throw_preview, "draw back to cancel")
		g.press(START)
		g.release(end)
		check(g.phase == "flight" and not g.jumped and not g.held, "down + up without drag event")
		g.release(end)
		check(not g.jumped, "duplicate up does not jump")
	for end in [START, START + Vector2(0.11, 0), Vector2(NAN, 1), Vector2.INF]:
		g.start("frisbee", 5)
		g.press(START)
		g.move(Vector2(0.9, 0.1))
		g.release(end)
		check(g.phase == "aim" and not g.held and not g.throw_preview, "short or invalid release")
	g.press(START)
	g.move(Vector2(0.45, 0.4))
	var short := g.disk_power
	g.move(Vector2(1.4, -0.5))
	check(g.disk_power > short and g.disk_loft == 1, "preview follows finger outside")
	g.advance(91)
	g.release(Vector2(1.4, -0.5))
	check(g.phase == "result" and not g.throw_preview and g.rounds == 0, "timeout disarms throw")
	g.start("frisbee", 1)
	g.press(START)
	g.release(Vector2(0.68, 0.435))
	g.advance(g.jump_target())
	g.press(START)
	g.release(START, true)
	g.press(START)
	g.move(Vector2(0.7, 0.4))
	g.release(START)
	check(not g.jumped, "neither cancelled touch nor drag is a jump")
	g.press(START)
	g.release(START)
	var at := g.jump_at
	g.advance(0.14)
	g.cue()
	check(g.jumped and g.jump_at == at and g.shot_score == 2, "one jump per flight")
	g.start("frisbee", 1)
	g.press(START)
	g.release(Vector2(0.67, 0.41))
	g.press(START)
	g.advance(4.0)
	g.release(Vector2(0.8, 0.25))
	check(g.phase == "aim" and not g.held and g.rounds == 1, "old touch cannot launch next shot")

func _flight() -> void:
	var g := SkillPlaySystem.new()
	g.start("frisbee", 31)
	g.press(START)
	g.move(START + Vector2(0.32, -0.4))
	var high := g.disk_position_at(0.5)
	var long_flight := g.flight_duration()
	var power := g.disk_power
	g.move(START + Vector2(0.32, 0.4))
	check(is_equal_approx(power, g.disk_power) and high.y < g.disk_position_at(0.5).y and long_flight > g.flight_duration(), "same length, different height and time")
	var target := g.disk_position_at(g.catch_progress())
	g.release(Vector2(1.2, 0.1))
	check(g.disk_position_at(g.catch_progress()) == target, "preview wins over final sample")
	g.advance(0.3)
	g.cue()
	g.advance(4)
	var shot := g.last_miss
	g.start("frisbee", 32)
	g.repeat_throw(shot)
	check(g.phase == "practice" and g.disk_position_at(g.catch_progress()) == target and is_equal_approx(g.prior_tap, 0.3), "practice remembers throw and previous tap")
	g.advance(91)
	g.cue()
	check(g.phase == "flight" and not g.jumped and g.shot_score == 0, "no automatic jump")
	g.start("frisbee", 3)
	g.repeat_throw({"power": 0.5, "wind": 0.0})
	check(g.disk_loft == 0 and g.prior_tap < 0 and g.throws.is_empty(), "old replay format and clean state")

func _feedback() -> void:
	var g := SkillPlaySystem.new()
	for fps in [15, 30, 60, 120]:
		for wind in [-1.0, 0.0, 1.0]:
			for drag in [Vector2(0.13, 0), Vector2(1.2, -0.9), Vector2(0.1, 1.5)]:
				for error in [-0.20, -0.13, 0.0, 0.13, 0.20]:
					g.start("frisbee", 15)
					g.wind = wind
					g.press(START)
					g.release(START + drag)
					var duration := g.flight_duration()
					var tap: float = g.jump_target() + error * duration
					g.advance(tap)
					var grade := 2 if error == 0 else (1 if absf(error) < 0.18 else 0)
					check(g.hint().contains("Teraz!") == (grade == 2), "hint follows scoring window")
					g.cue()
					check(g.shot_score == grade, "timing grade")
					var t := 0.0
					var on_field := true
					while g.phase == "flight" and t < 4:
						var p := g.disk_point()
						on_field = on_field and Rect2(0.08, 0.17, 0.84, 0.66).has_point(p)
						g.advance(1.0 / fps)
						t += 1.0 / fps
					check(on_field and g.phase == "land" and g.score == grade and g.caught == (grade > 0), "bounded flight and landing at %s fps" % fps)
