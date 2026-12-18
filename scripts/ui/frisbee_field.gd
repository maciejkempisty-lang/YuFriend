extends RefCounted

# Paint the guide behind Gloria, and the rim, glints and score above her.
const INK := Color("342942")
const SKY := Color("fff7de")
const GOLD := Color("ffd462")
const MINT := Color("82e6c6")
const CORAL := Color("ff9460")
const PLUM := Color("352e50f2")
var panel := StyleBoxFlat.new()

func _init() -> void:
	panel.bg_color = PLUM
	panel.set_corner_radius_all(15)
	panel.shadow_color = Color("2c253b40")
	panel.shadow_offset = Vector2(0, 2)
	panel.shadow_size = 1

func _star(c: CanvasItem, at: Vector2, radius: float, color: Color) -> void:
	var shape := PackedVector2Array()
	for i in 10:
		shape.append(at + Vector2.UP.rotated(i * PI / 5) * radius * (1.0 if i % 2 == 0 else 0.53))
	c.draw_colored_polygon(shape, color)
	shape.append(shape[0])
	c.draw_polyline(shape, INK, 1.3, true)

func _text(c: Control, at: Vector2, width: float, label: String, color := SKY) -> void:
	c.draw_string(c.get_theme_default_font(), at, label, HORIZONTAL_ALIGNMENT_CENTER, width, 14, color)

func _status(c: Control, g: SkillPlaySystem) -> void:
	# Announce the catch at contact. The model settles the score at landing.
	var contact := g.phase == "flight" and g.caught
	var active := g.phase in ["aim", "flight"]
	var right := c.size.x - 88
	c.draw_style_box(panel, Rect2(8, 8, 153 if not g.drill else 90, 30))
	if g.drill:
		_text(c, Vector2(8, 28), 90, "Trening", GOLD)
	else:
		for i in 5:
			var p := Vector2(23 + i * 18, 23)
			var grade := g.throws[i] if i < g.throws.size() else -1
			if contact and i == g.rounds: grade = g.shot_score
			if grade == 2:
				_star(c, p, 9.5, GOLD)
			elif grade == 1:
				c.draw_circle(p, 6, MINT, true, -1, true)
				c.draw_polyline(PackedVector2Array([p + Vector2(-3, 0), p + Vector2(-1, 2), p + Vector2(3, -2)]), INK, 1.6, true)
			elif grade == 0:
				for side in [-1, 1]:
					var d := Vector2(4, 4 * side)
					c.draw_line(p - d, p + d, CORAL, 2.5, true)
			elif i == g.rounds and active:
				c.draw_circle(p, 8, SKY, true, -1, true)
				_text(c, p + Vector2(-8, 5), 16, str(i + 1), INK)
			else:
				c.draw_circle(p, 5, Color("9b95b4"), false, 1.6, true)
		c.draw_line(Vector2(108, 15), Vector2(108, 31), Color("847b9b"), 1)
		_text(c, Vector2(110, 28), 47, "%d pkt" % (g.score + (g.shot_score if contact else 0)))
	c.draw_style_box(panel, Rect2(right, 8, 80, 30))
	if g.phase == "result" and not g.drill:
		_text(c, Vector2(right, 28), 80, "Seria %d" % g.best_streak, GOLD)
		return
	var tip := Vector2(right + 18, 23)
	var dir := 1 if g.wind >= 0 else -1
	for i in 3:
		var y := (i - 1) * 5
		var distance := 10.0 if i == 1 else 4.0
		c.draw_line(tip + Vector2((-10 + absf(y)) * dir, y), tip + Vector2(distance * dir, y), MINT, 2)
	c.draw_polyline(PackedVector2Array([tip + Vector2(5 * dir, -6), tip + Vector2(11 * dir, 0), tip + Vector2(5 * dir, 6)]), MINT, 2.3, true)
	_text(c, Vector2(right + 31, 28), 44, "%d%%" % roundi(absf(g.wind) * 100))

func _meter(c: Control, g: SkillPlaySystem) -> void:
	var width := c.size.x
	var at := Vector2(10, c.size.y - 36)
	var y := at.y + 14
	if g.phase == "result" and not g.drill:
		c.draw_style_box(panel, Rect2(Vector2(width/2 - 55, at.y), Vector2(110, 29)))
		for i in 3:
			_star(c, Vector2(width / 2 + (i - 1) * 30, y), 12, GOLD if i < g.stars else Color("857d9a"))
		return
	if g.phase == "aim":
		if not g.throw_preview: return
		c.draw_style_box(panel, Rect2(at, Vector2(width - 20, 28)))
		var power := g.disk_power / g.MAX_POWER
		var height := "Wysoko" if g.disk_loft > 0.25 else "Nisko" if g.disk_loft < -0.25 else "Prosto"
		_text(c, at + Vector2(3, 19), 80, "Moc %d%%" % roundi(power * 100))
		_text(c, Vector2(width - 90, y + 5), 78, height)
		var bar := (width - 184) / 12
		for i in 12:
			c.draw_rect(Rect2(96 + i * bar, y - 5, bar - 2, 10), GOLD.lerp(CORAL, i / 11.0) if i < roundi(power * 12) else Color("686184"))
		return
	# All ticks are times of the tap, not times of contact with the disc.
	var duration := g.flight_duration()
	var span := width - 58
	var start := Vector2(29, y)
	var goal := start + Vector2.RIGHT * span * g.jump_target() / duration
	c.draw_style_box(panel, Rect2(at, Vector2(width - 20, 28)))
	c.draw_line(start, start + Vector2(span, 0), Color("726987"), 5)
	for half in [g.DISC_CATCH, g.DISC_PERFECT]:
		var d: Vector2 = Vector2.RIGHT * span * half
		c.draw_line(goal - d, goal + d, MINT if half == g.DISC_PERFECT else Color("438682"), 11)
	_star(c, goal, 12, GOLD)
	if g.drill and g.prior_tap >= 0:
		var old := start + Vector2.RIGHT * span * g.prior_tap / duration
		c.draw_line(old + Vector2.UP * 8, old + Vector2.DOWN * 8, CORAL, 3)
	if g.phase == "practice" or (g.phase != "flight" and not g.jumped): return
	var tap := g.jump_at if g.jumped else g.elapsed
	var cursor := start + Vector2.RIGHT * span * clampf(tap / duration, 0, 1)
	c.draw_circle(cursor, 8.5, INK, true, -1, true)
	c.draw_circle(cursor, 6.5, SKY if not g.jumped else [CORAL, MINT, GOLD][g.shot_score], true, -1, true)
	c.draw_circle(cursor, 2.8, INK, true, -1, true)

func _guide(c: Control, g: SkillPlaySystem) -> void:
	var field := c.size
	var active := g.phase == "flight"
	if g.phase == "aim" and not g.throw_preview:
		var origin := g.disk_point() * field
		for i in 3:
			var p := origin + Vector2(34 + i * 11 + 3 * sin(g.elapsed * 4), -10 - 4 * i)
			var shape := PackedVector2Array([p + Vector2(-5, -4), p, p + Vector2(-2, 6)])
			c.draw_polyline(shape, INK, 5, true)
			c.draw_polyline(shape, SKY, 2.5, true)
		return
	if g.phase not in ["aim", "practice", "flight"] or g.disk_attached(): return
	var target := g.disk_position_at(g.catch_progress()) * field
	for i in range(1, 22):
		var t := i / 22.0
		var p := g.disk_position_at(t) * field
		if active and t <= g.elapsed / g.flight_duration(): continue
		if p.distance_to(target) < 22: continue
		var radius := 3.2 if i % 2 else 2.3
		c.draw_circle(p, radius + 1.0, Color("42354eda"), true, -1, true)
		c.draw_circle(p, radius, SKY, true, -1, true)
	if g.jumped and g.shot_score == 0: return
	var ready := active and not g.jumped and g.jump_grade(g.elapsed) == 2
	var color := GOLD if ready else MINT
	c.draw_circle(target, 19, Color(color, 0.21), true, -1, true)
	c.draw_circle(target, 19, INK, false, 6, true)
	c.draw_circle(target, 19, color, false, 3, true)
	if active and not g.jumped:
		var radius := 19 + 14 * clampf((g.jump_target() - g.elapsed) / g.jump_target(), 0, 1)
		for i in 4:
			var angle := i * PI / 2
			c.draw_arc(target, radius, angle - 0.35, angle + 0.35, 9, SKY, 2.5, true)
	if ready:
		for i in 8:
			var ray := Vector2.UP.rotated(i * PI / 4)
			c.draw_line(target + ray * 24, target + ray * 30, SKY, 3, true)

func _breeze(c: Control, g: SkillPlaySystem, night: bool) -> void:
	# Leave the flight path clear. The grass and short gusts follow the wind.
	var stem := Color("628343") if not night else Color("50645e")
	var petal := Color("fff4d8") if not night else Color("acb8bb")
	const TUFTS := [0.03, 0.07, 0.23, 0.70, 0.91, 0.97]
	for i in TUFTS.size():
		var x: float = TUFTS[i]
		var p := (Vector2(x, 0.68 + (i % 3) * 0.072) * c.size).round()
		var sway := roundf(g.wind * (1.7 + sin(g.total * 4 + i)))
		c.draw_rect(Rect2(p, Vector2(8, 2)), Color(stem, 0.52))
		for d in 3:
			c.draw_rect(Rect2(p + Vector2(sway + d * 4 - 1, -2 - (d % 2) * 2), Vector2(2, 3)), stem)
		if i in [1, 4]:
			var bloom := p + Vector2(sway + 4, -7)
			c.draw_rect(Rect2(bloom - Vector2(3, 1), Vector2(6, 2)), petal)
			c.draw_rect(Rect2(bloom - Vector2(1, 3), Vector2(2, 6)), petal)
			c.draw_rect(Rect2(bloom - Vector2.ONE, Vector2(2, 2)), GOLD)
	if absf(g.wind) < 0.18: return
	for i in 3:
		var t := fposmod(g.total * (0.25 + 0.3 * absf(g.wind)) + i * 0.32, 1)
		var pos := Vector2(lerpf(-20, c.size.x + 20, t if g.wind > 0 else 1 - t), c.size.y * (0.54 + 0.055 * i))
		var tail := Vector2.RIGHT * (16 + 17 * absf(g.wind)) * signf(g.wind)
		c.draw_line(pos - tail, pos, Color(SKY, sin(PI * t) * 0.5), 2)
		c.draw_line(pos - tail * 0.7 + Vector2.DOWN * 4, pos - tail * 0.3 + Vector2.DOWN * 4, Color(SKY, sin(PI * t) * 0.3), 2)

func draw_field(c: Control, g: SkillPlaySystem, puppy: PetAnimator, night: bool) -> void:
	_breeze(c, g, night)
	var ground := 0.81 * c.size.y
	var shadow := Vector2(puppy.position.x, ground)
	var strength := clampf(1.0 - (ground - puppy.position.y) / c.size.y, 0.55, 1.0)
	c.draw_set_transform(shadow, 0, Vector2(1, 0.18))
	c.draw_circle(Vector2.ZERO, c.size.x * 0.105 * strength, Color("314632", 0.33 * strength))
	if not g.disk_attached():
		c.draw_set_transform(Vector2(g.disk_point().x * c.size.x, ground), 0, Vector2(1, 0.24))
		c.draw_circle(Vector2.ZERO, 15, Color("31463255"))
	c.draw_set_transform(Vector2.ZERO)
	_guide(c, g)
	_status(c, g)
	_meter(c, g)

# The dog reaches the rim at the apex. Use the mouth anchor of the actual
# animation frame, including when a slow frame skips over the apex.
func position_dog(field: Vector2, g: SkillPlaySystem, puppy: PetAnimator) -> void:
	var pos := g.dog_point() * field
	pos.x = clampf(pos.x, field.x * 0.145, field.x * 0.82)
	if g.returning_disc():
		pos.x = lerpf(pos.x, field.x * 0.16, smoothstep(0.28, 0.89, g.elapsed))
	if g.phase in ["flight", "land"] and g.jumped:
		var time := g.elapsed + (g.flight_duration() if g.phase == "land" else 0.0)
		var ascent := clampf((time - g.jump_at) / g.JUMP_PEAK, 0, 2)
		var leap := ascent * (2.0 - ascent)
		if g.shot_score > 0:
			var contact := g.disk_position_at((g.jump_at + g.JUMP_PEAK) / g.flight_duration()) * field
			var offset := _grip(puppy)
			pos.y = lerpf(pos.y, contact.y - offset.y, leap)
			var reach := minf(g.disk_point().x * field.x - offset.x, pos.x + field.x * 0.10)
			pos.x = lerpf(pos.x, reach, leap)
		else:
			pos.y -= 0.16 * field.y * leap
	puppy.position = pos

func _grip(puppy: PetAnimator) -> Vector2:
	return puppy.ball_grip_point() * puppy.scale + Vector2(-8 if puppy.facing_left else 8, 0)

func _rim(c: CanvasItem, point: Vector2, angle: float, spin: float) -> void:
	c.draw_set_transform(point, angle, Vector2(1, 0.42))
	c.draw_circle(Vector2(0, 6), 19, INK, true, -1, true)
	c.draw_circle(Vector2(0, 5), 17, Color("df5233"), true, -1, true)
	c.draw_circle(Vector2.ZERO, 19, INK, true, -1, true)
	c.draw_circle(Vector2.ZERO, 17, CORAL, true, -1, true)
	c.draw_circle(Vector2.ZERO, 13, Color("ed5738"), true, -1, true)
	c.draw_circle(Vector2.ZERO, 11, GOLD, true, -1, true)
	c.draw_circle(Vector2.ZERO, 8, Color("ff8152"), true, -1, true)
	c.draw_arc(Vector2.ZERO, 15, spin, spin + 1.4, 12, SKY, 3.2, true)
	c.draw_arc(Vector2.ZERO, 15, spin + PI, spin + PI + 0.7, 9, SKY, 3.2, true)
	c.draw_set_transform(Vector2.ZERO)

func draw_disc(c: CanvasItem, field: Vector2, g: SkillPlaySystem, puppy: PetAnimator) -> void:
	var point := g.disk_point() * field
	var angle := -0.15
	var spin := 3.6
	if g.disk_attached():
		point = puppy.position + _grip(puppy)
		point.x = clampf(point.x, 20, field.x - 20)
		angle = -0.22 if puppy.facing_left else 0.22
		var burst := (g.elapsed - g.catch_at) / 0.44
		if g.phase == "flight" and burst < 1:
			var center := g.disk_position_at(g.catch_at / g.flight_duration()) * field
			for i in 5:
				var pos := center + Vector2.RIGHT.rotated(-1.42 + i * 0.51) * (27 + 20 * burst)
				_star(c, pos, lerpf(7.0, 1.0, burst), GOLD if g.shot_score == 2 else MINT)
	elif g.phase == "flight":
		var t := g.elapsed / g.flight_duration()
		var tangent := (g.disk_position_at(t + 0.01) - g.disk_position_at(t - 0.01)) * field
		angle = tangent.angle() * 0.42
		spin += g.elapsed * 14
		for i in range(6, 0, -1):
			var before := g.disk_position_at(t - i * 0.027) * field
			var after := g.disk_position_at(t - (i - 1) * 0.027) * field
			c.draw_line(before, after, Color(SKY, 0.9 - 0.13 * i), 8 - i, true)
	elif g.phase in ["land", "result"]:
		angle = 0.0
		if g.phase == "land" and g.elapsed < 0.3:
			var bounce := sin(g.elapsed * PI / 0.3)
			point.y -= 9 * bounce
			angle = 0.2 * bounce
	else:
		point.y += 2.5 * sin(g.elapsed * 3)
	_rim(c, point, angle, spin)
