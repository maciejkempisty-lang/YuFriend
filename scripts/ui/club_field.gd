extends Control

const N := preload("res://scripts/systems/neighborhood.gd")
const NewArt := preload("res://scripts/ui/adventure_art.gd")
const Design := preload("res://scripts/systems/course_design.gd")
var editor: Design
const PackArt := preload("res://scripts/ui/pack_art.gd")
const DuoArt := preload("res://scripts/ui/duo_art.gd")
const Round := preload("res://scripts/systems/team_round.gd")
const Lesson := preload("res://scripts/systems/academy_lesson.gd")
const GOLD := Color("ffe398")
const GREEN := Color("235347")
var run: Round
var guest := FenceVisitorView.new()
var buddy := FenceVisitorView.new()
var cat := FenceVisitorView.new()
var companion := ""
var pup := PetAnimator.new()
var front := Node2D.new()
var outside := true
var last_clip := ""
var finger := -1
var secondary := -1
var start_distance := 0.0
var pulse := 0.0
var ball := Vector2.INF
var preview := ""
var friends_enabled := true
var other := ""
var height_unit := 1.0

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(cat)
	add_child(buddy)
	add_child(pup)
	pup.set_skin(load("res://data/skins/puppy_pixel.tres"))
	add_child(guest)
	add_child(front)
	front.draw.connect(_props)
	visibility_changed.connect(reset_input)

func reset_input() -> void:
	finger = -1
	secondary = -1
	if editor!=null: editor.touch("cancel",Vector2.ZERO)
	if run != null and run.active(): run.touch("cancel", Vector2.ZERO)

func _gui_input(e: InputEvent) -> void:
	if run == null or (editor==null and not run.active()) or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		if e.pressed: _down(e.position, e.index)
		else: _up(e.position, e.index, e.canceled)
	elif e is InputEventScreenDrag: _move(e.position, e.index)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _down(e.position, -2)
		else: _up(e.position, -2, false)
	elif e is InputEventMouseMotion and finger == -2: _move(e.position, -2)
	else: return
	accept_event()

func _down(pos: Vector2, id: int) -> void:
	if finger == -1:
		finger = id
		if editor!=null:
			editor.touch("down",pos/size)
			return
		if run.phase == "group" and run.trio.free_mode:
			var actors := [pup,guest,buddy]
			var nearest := INF
			for i in 3:
				var distance := pos.distance_to(actors[i].position - Vector2(0,height_unit*0.4))
				if distance < nearest:
					run.trio.actor = i
					nearest = distance
		run.touch("down", pos / size)
	elif run.phase == "lesson" and run.lesson.key == "drop" and secondary == -1:
		secondary = id
		start_distance = (pos / size).distance_to(run.lesson.pointer)

func _move(pos: Vector2, id: int) -> void:
	if finger==id and editor!=null: editor.touch("move",pos/size)
	elif finger == id: run.touch("move", pos / size)
	elif secondary == id and finger != -1: run.lesson.spread((pos / size).distance_to(run.lesson.pointer) - start_distance)

func _up(pos: Vector2, id: int, cancelled: bool) -> void:
	if secondary == id:
		secondary = -1
		if cancelled: reset_input()
	elif finger == id:
		finger = -1
		secondary = -1
		if editor!=null: editor.touch("cancel" if cancelled else "up",pos/size)
		else: run.touch("cancel" if cancelled else "up", pos / size)

func _process(delta: float) -> void:
	if not is_visible_in_tree() or run == null or size.x <= 0 or size.y <= 0: return
	pulse += delta
	var playing := not run.phase.is_empty()
	other = run.guest if playing else preview
	guest.present(other)
	var group := playing and Round.group_game(run.game)
	var lesson_group := playing and run.game == "lesson" and run.lesson.key == "together"
	var extra := companion if not playing else ""
	if group and run.trio.dogs.size()>2: extra = run.trio.dogs[2]
	if lesson_group: extra = "figa" if other != "figa" else "bruno"
	buddy.present(extra)
	var visitor := "cat" if not playing and not extra.is_empty() and outside else ""
	if group and run.trio.dogs.size()==4: visitor = run.trio.dogs[3]
	elif group and run.trio is Round.Adventures and run.trio.event in ["cat","butterfly"]: visitor = run.trio.event
	cat.present(visitor)
	if editor!=null:
		pup.hide()
		guest.hide()
		buddy.hide()
		cat.hide()
		queue_redraw()
		front.queue_redraw()
		return
	var g := Vector2(0.23, 0.78)
	var f := Vector2(0.77, 0.78)
	var clip := "tail_wag_stand"
	var pose := "stand"
	var face_right := false
	ball = Vector2.INF
	height_unit = minf(size.x * 0.23, size.y * 0.46)
	pup.visible = true
	guest.visible = not other.is_empty()
	pup.facing_left = false
	if other.is_empty(): g.x = 0.5
	if not playing:
		pose = {"figa": "bow", "bruno": "sniff", "mika":"paw", "luna": "sit"}.get(other, "stand")
		if other == "figa": ball = Vector2(0.5, 0.75)
		if other == "bruno": clip = "sniff"
		if other == "luna": clip = "sit_down"
	else:
		var step := run.phase
		var m := run.motion
		var u := clampf(run.fraction(), 0, 1)
		var arc := sin(u * PI)
		if step == "adventure":
			var layout := DuoArt.actors(run.pair)
			g = layout.g
			f = layout.f
			pup.facing_left = layout.left
			face_right = layout.right
			height_unit *= layout.scale
			clip = layout.clip
			pose = layout.pose
		if run.game == "relay":
			ball = Vector2(0.5, 0.72)
			if step in ["greet", "pass"]: pose = "bow"
			if step in ["free", "bring"]: pose = "sit"
			if step == "rush":
				f.x = 0.70 + cos(pulse * 5) * 0.018
				pose = "run"
			if step == "bring":
				g.x = 0.37
				ball = Vector2(0.49, 0.64)
			if step == "pass": ball = run.pointer if run.held else Round.ORIGIN
			match m:
				"stay":
					clip = "sit_down"
					pose = "run"
					f.x -= arc * 0.17
					ball.x += 0.12 * sin(maxf(0, (u - 0.42) / 0.58) * PI)
				"return_ball":
					ball = Round.GOAL.lerp(Round.ORIGIN,u) - Vector2(0,arc*0.13)
					pose = "bow"
					clip = "play_bow"
				"send":
					ball = Round.ORIGIN.lerp(Round.GOAL, minf(1, u * 1.35)) - Vector2(0, arc * 0.17)
					pose = "bow"
				"fetch", "come":
					pose = "sit"
					clip = "run"
					g.x += 0.14 * (u if m == "fetch" else 1 - u)
					if m == "come": ball = Vector2(g.x + 0.12, 0.65)
				"bow", "sit": clip = Lesson.CLIPS[m]
		if run.game == "mirror":
			if step == "watch": pose = run.sequence[run.shown]
			if m.begins_with("copy_"): pose = run.primary
			if m in Lesson.CLIPS: clip = Lesson.CLIPS[m]
			if pose == "spin": f.x += sin(run.time * TAU / run.mirror_period()) * 0.06
		if run.game == "race" and step in ["race", "movie"]:
			var v := run.race_progress() if step == "race" else 1.0
			g = Vector2(0.17 + 0.37 * v, 0.83)
			var lead := clampf(run.race_time / (run.window() * 0.78 / run.speed()) - (run.turn if step == "race" else run.turn - 1), 0, 1)
			f = Vector2(0.18 + 0.60 * (v if run.calm else lead), 0.55)
			if m == "jump": g.y -= arc * 0.28
			if m in ["left", "right"]: g.x += arc * (0.14 if m == "right" else -0.14)
			clip = "run"
			pose = "run"
			height_unit *= 0.69
		if run.game == "rope":
			var pull := 0.03 * sin(pulse * 7)
			g.x = 0.25 - pull
			f.x = 0.75 - pull
			pose = "bow"
			clip = "play_bow" if step == "relax" else "shake"
		if step in ["scent", "search", "cover", "flower", "seed"] or m in ["found", "hide", "sniff"]:
			g = Vector2(0.22, 0.57)
			f = Vector2(0.78, 0.57)
			height_unit *= 0.67
			clip = "sniff"
			if step == "search":
				guest.hide()
				if run.excluded >= 0:
					g.x = lerpf(0.22, (run.excluded+0.5)/3, minf(1,run.time*3))
					g.y += 0.10 * minf(1,run.time*3)
			if step == "cover": pose = "sit"
			if step == "flower": f = Vector2((run.clue + 0.5) / 3, 0.64)
			if m in ["found", "hide", "sniff"] and not run.places.is_empty():
				var p := (float(run.places.back()) + 0.5) / 3
				if m == "hide":
					g = Vector2(0.22, 0.57).lerp(Vector2(p, 0.83), minf(1, u * 2.5))
					var first := (run.first_check + 0.5)/3.0 if run.first_check >= 0 else 0.78
					f.x = lerpf(0.78, first, minf(1,u/0.53)) if u < 0.53 else lerpf(first,p,(u-0.53)/0.47)
					pose = "sniff"
				else:
					g.x = lerpf(0.22, p, u)
					f.x = p
					pose = "joy"
		if step == "lesson" or ((run.game == "lesson" or (run.ritual and other == "post")) and step == "movie"):
			var l := run.lesson
			if l.key in ["fetch", "find"]:
				g.y = 0.55
				f.y = 0.53
				height_unit *= 0.72
			if l.key == "stay" and other != "bird":
				ball = Vector2(0.48, 0.76)
				f.x -= 0.06 * (1 + sin(pulse * 4))
				pose = "run" if other in N.DOGS else "stand"
			if l.key == "lie": pose = "lie"
			if l.key == "bow": pose = "bow"
			if l.key == "five":
				g.x = 0.33
				clip = "give_paw" if l.elapsed >= 0.8 else "sit_down"
			if l.key == "drop":
				if l.held: ball = l.pointer
				else: ball = Lesson.BALL
			if not l.points.is_empty() and l.key != "drop":
				g = l.points[clampi(l.progress - 1, 0, l.points.size() - 1)]
				if l.held: g = l.pointer.clamp(Vector2(0.12, 0.36), Vector2(0.85, 0.84))
				f = Vector2(0.68, 0.40)
				height_unit *= 0.76
			if step == "movie":
				clip = m
				if l.key == "fetch": g.x = lerpf(0.23, l.spot(l.target).x, arc)
				if l.key == "drop": ball = Lesson.BALL + Vector2(0.09 * u, 0.13 * u)
				if l.key == "bed": g = l.points.back()
		if run.game in ["meet", "ritual"]:
			if other == "figa": pose = "bow" if step == "bow" or run.turn == 0 else "joy"
			if other == "luna": pose = "lie"
			if step == "accept": clip = "sit_down"
			if m in Lesson.CLIPS: clip = Lesson.CLIPS[m]
			if m == "wait": f.x -= 0.18 * u
			if m == "fetch": g.x += arc * 0.26
			if other == "bird": f.y -= 0.045 * absf(sin(pulse * 5))
		if run.offer_help() or run.request_hint:
			pose = "sit"
			clip = "head_tilt_stand"
		if step in ["praise", "result"]:
			clip = _praise_clip(run.disposition) if step == "result" and run.saved else "tail_wag_stand"
			pose = "joy"
			if run.game == "roam":
				var pose_at_finish := DuoArt.actors(run.pair)
				clip = pose_at_finish.clip
				pose = pose_at_finish.pose
				g = pose_at_finish.g
				f = pose_at_finish.f
				pup.facing_left = pose_at_finish.left
				face_right = pose_at_finish.right
				height_unit *= pose_at_finish.scale
			elif run.game == "dance":
				pose = run.primary
				clip = Lesson.CLIPS.get(run.primary, "tail_wag_stand")
			elif run.game == "story" and run.pair.action == "lie":
				clip = "lie_down"
				pose = "lie"
				g.x = 0.36
				f.x = 0.64
			if run.ritual:
				clip = {"luna": "lie_down", "cat": "lie_down", "post": "give_paw", "mika":"give_paw", "figa": "play_bow", "bruno": "sniff"}.get(other, "spin")
				if other == "luna": pose = "lie"
				if other == "bruno": pose = "sniff"
			if not run.ritual and other == "luna" and run.game == "meet": clip = "idle_lie"
	if group:
		var team := NewArt.layout(run.trio,pulse,step_done()) if run.trio is Round.Adventures else PackArt.layout(run.trio,pulse,step_done())
		height_unit *= 0.62 if run.trio.action != "tag" else 0.53
		if run.game=="custom": height_unit *= 0.81
		elif run.game in ["party","coach","neighbors","waterjet","balloon"]: height_unit *= 1.16
		if run.trio.dogs.size()==4:
			cat.position = team.points[3]*size
			cat.posture = team.poses[3]
			cat.scale = Vector2(-1 if team.faces[3] else 1,1)*height_unit/42
		elif cat.visible:
			cat.position = Vector2(0.50,0.38)*size
			cat.scale = Vector2.ONE*height_unit/64
		g = team.points[0]
		f = team.points[1]
		buddy.position = team.points[2]*size
		pup.facing_left = not team.faces[0]
		face_right = team.faces[1]
		clip = team.clip
		pose = team.poses[1]
		buddy.posture = team.poses[2]
		buddy.scale = Vector2(-1 if team.faces[2] else 1,1)*height_unit/42
	elif not extra.is_empty():
		height_unit *= 0.65
		var wave := sin(pulse*3)
		var leap := sin(PI*run.fraction())*0.22 if lesson_group and run.phase == "movie" else 0.0
		g = Vector2(0.18,0.65 if lesson_group else 0.79)
		f = Vector2(0.50,0.43 if lesson_group else 0.67+wave*0.025)
		buddy.position = Vector2(0.82,0.65 if lesson_group else 0.79-wave*0.035)*size
		if lesson_group:
			g.y -= leap
			f.y -= leap
			buddy.position.y -= leap*size.y
		face_right = true
		clip = "run" if leap > 0 else ("play_bow" if wave>0 else "head_tilt_stand")
		pose = "run" if leap > 0 else ("bow" if wave > 0 else "joy")
		buddy.posture = "run" if leap > 0 else ("bow" if wave < 0 else "sit")
		buddy.scale = Vector2.ONE*height_unit/42
		if not lesson_group:
			cat.position = Vector2(0.80,0.42)*size
			cat.scale = Vector2.ONE*height_unit/72
			ball = Vector2(0.66+0.12*wave,0.79)
	if playing and run.game == "lesson" and not outside and run.lesson.key not in Lesson.CASES and not lesson_group:
		guest.hide()
		if run.phase in ["praise", "result"]: g.x = 0.5
	if not friends_enabled:
		guest.hide()
		buddy.hide()
		cat.hide()
	if playing and run.request_hint: clip = "head_tilt_stand"
	guest.position = f * size
	guest.posture = pose
	var factor := height_unit / (42 if other in N.NEW else 48)
	guest.scale = Vector2.ONE * factor
	if face_right or playing and ((run.game == "race" and run.phase in ["race", "movie"]) or (pose == "spin" and run.time < run.mirror_period() * 0.5)): guest.scale.x *= -1
	pup.position = g * size
	pup.scale = Vector2.ONE * (height_unit / maxf(1, pup.skin.display_height)) * 1.12
	if clip != last_clip or (clip in ["give_paw", "play_bow"] and pup.current != clip and pup.pending.is_empty()):
		pup.remaining = 0
		pup.request_clip(clip)
		last_clip = clip
	queue_redraw()
	front.queue_redraw()

func step_done() -> bool:
	return run.phase in ["praise","result"]

func _praise_clip(style: String) -> String:
	if style.is_empty(): return "tail_wag_stand"
	return N.Growth.Style.STYLES[style][3]

func _draw() -> void:
	if size.y <= 0 or size.x <= 0: return
	var scenario := run != null and run.game == "lesson" and not run.phase.is_empty() and run.lesson.key in Lesson.CASES
	var landscape := RoomArtwork.YARD_DAY if outside or scenario else RoomArtwork.ROOM_DAY
	var source := landscape.get_size()
	var crop := size / maxf(size.x / source.x, size.y / source.y)
	draw_texture_rect_region(landscape, Rect2(Vector2.ZERO, size), Rect2((source - crop) * 0.5, crop))
	if editor!=null or (run!=null and not run.phase.is_empty() and run.game in Round.Dev.GAMES):
		NewArt.lawn(self,landscape,source,crop,editor!=null or run.game=="custom")
	for actor in [guest, pup, buddy, cat]:
		if not actor.visible: continue
		draw_set_transform(actor.position, 0, Vector2(1, 0.16))
		draw_circle(Vector2.ZERO, height_unit * 0.52, Color("263e323f"))
		draw_set_transform(Vector2.ZERO)
	if run == null: return
	if run.game == "race" and run.phase in ["race", "movie"]:
		var x := size.x * 0.64
		draw_line(Vector2(x, size.y * 0.46), Vector2(x, size.y * 0.92), Color("fff5d5"), 3)
		var obstacle: String = run.motion if run.phase == "movie" else run.sequence[run.turn]
		if obstacle == "jump":
			draw_rect(Rect2(x - 12, size.y * 0.72, 24, 7), Color("b25733"))
			for dx in [-14, 12]: draw_rect(Rect2(x + dx, size.y * 0.66, 4, size.y * 0.2), Color("f7dea0"))
		else:
			var dir := 1 if obstacle == "right" else -1
			var p := Vector2(x + 25, size.y * 0.65)
			draw_line(p - Vector2(12, 0), p + Vector2(12, 0), GREEN, 4)
			for sy in [-1, 1]: draw_line(p + Vector2(12 * dir, 0), p + Vector2(2 * dir, sy * 9), GREEN, 4)

func _ring(at: Vector2, radius: float, color := GOLD) -> void:
	front.draw_circle(at, radius, Color("28433140"))
	front.draw_arc(at, radius, 0, TAU, 40, GREEN, 5, true)
	front.draw_arc(at, radius, 0, TAU, 40, color, 2.4, true)

func _paw(at: Vector2, color: Color, unit := 1.0) -> void:
	front.draw_circle(at, 5 * unit, color)
	for k in 3: front.draw_circle(at + Vector2(k * 6 - 6, -7 + abs(k - 1) * 2) * unit, 2.6 * unit, color)

func _ball(at: Vector2) -> void:
	front.draw_circle(at, 12, Color("914521"))
	front.draw_circle(at, 10, Color("eb8849"))
	front.draw_arc(at + Vector2(4, 5), 10, 3.55, 5.1, 14, Color("fff1bd"), 2, true)

func _item(at: Vector2, i: int) -> void:
	match i:
		0: _ball(at)
		1:
			front.draw_line(at - Vector2(12, 5), at + Vector2(12, 5), Color("854627"), 7, true)
			front.draw_line(at, at + Vector2(4, -8), Color("854627"), 4)
		2:
			front.draw_rect(Rect2(at - Vector2(12, 10), Vector2(24, 20)), Color("aa6839"))
			front.draw_rect(Rect2(at - Vector2(11, 9), Vector2(22, 16)), Color("e9a364"))
			front.draw_rect(Rect2(at - Vector2(2, 10), Vector2(4, 20)), Color("fff1bd"))

func _stamp(at: Vector2, i: int) -> void:
	front.draw_circle(at, 17, Color("fff4d8"))
	match i:
		0: _paw(at + Vector2(0, 3), GREEN)
		1: front.draw_arc(at, 9, 0, TAU, 30, Color("b65b39"), 4)
		2: front.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -11), at + Vector2(11, 9), at + Vector2(-11, 9)]), Color("5862aa"))

func _props() -> void:
	if run == null or not visible: return
	if editor!=null:
		NewArt.course(self,editor.items,editor.selected,true)
		if editor.drag>=0: _ring(editor.pointer*size,16)
		return
	if run.game in Round.Dev.GAMES and not run.phase.is_empty():
		NewArt.props(self,run.trio,step_done())
		return
	if run.game in Round.Trio.INTRO and not run.phase.is_empty():
		PackArt.props(self,run.trio,step_done())
		return
	if run.phase == "adventure": DuoArt.props(self, run.pair)
	if run.phase == "pass":
		_ring(Round.GOAL * size, 21 + 2 * sin(pulse * 4))
	if ball.is_finite(): _ball(ball * size)
	if run.phase in ["race", "pull", "relax"]:
		var x := 0.10 * size.x
		var span := 0.80 * size.x
		var base := 0.18 * size.y
		var opening := 0.52 if run.phase == "race" else 0.72
		var pc := run.race_progress() if run.phase == "race" else minf(1, run.fraction() * 0.72 + maxf(0, run.time - run.duration) * 0.23)
		front.draw_rect(Rect2(x, base, span, 11), Color("f7ead3"))
		front.draw_rect(Rect2(x + span * opening, base, span * (1 - opening), 11), Color("36834f"))
		front.draw_circle(Vector2(x + pc * span, base + 5), 9, GREEN)
		front.draw_circle(Vector2(x + pc * span, base + 5), 6, GOLD)
	if run.game == "rope" and run.active() and run.phase != "praise":
		var a := pup.transform * pup.ball_grip_point() - Vector2(3, 0)
		var b := guest.position + Vector2(-height_unit * 0.57, -height_unit * 0.18)
		var mid := a.lerp(b, 0.5) + Vector2(0, 13 if run.phase == "pull" else 3)
		var line := PackedVector2Array([a, mid, b])
		front.draw_polyline(line, Color("935037"), 8, true)
		front.draw_polyline(line, Color("f6ce85"), 4, true)
		front.draw_circle(mid, 7, Color("ca5545"))
	if run.phase in ["cover", "search", "scent", "flower", "seed"]:
		for i in 3:
			var at := size * Vector2((i + 0.5) / 3, 0.79)
			if run.phase in ["cover", "search"]:
				var hint := run.phase == "search" and i == run.clue and run.clue_visible()
				var motion := roundf(3 * sin(pulse * 15)) if hint else 0.0
				for d in [-12, 11, 0]:
					var offset := Vector2(d + motion, -12 if d == 0 else -1)
					front.draw_circle(at + offset, 17, Color("45754c"))
					front.draw_circle(at + offset - Vector2(0, 4), 13, Color("83a94c"))
				if run.phase == "search" and i == run.excluded:
					front.draw_line(at-Vector2(7,7), at+Vector2(7,7), Color.WHITE,3)
					front.draw_line(at-Vector2(-7,7), at+Vector2(-7,7), Color.WHITE,3)
				if hint: _signal_friend(at, motion)
			elif run.phase == "scent":
				var active: bool = i == run.sequence[run.turn] and run.clue_visible()
				_stamp(at, 0 if active else 1 + (i % 2))
			else:
				for j in 5: front.draw_circle(at + Vector2.from_angle(j * TAU / 5) * 7, 6, [Color("fff2cc"), Color("f4a8ba"), Color("a6cfff")][i] if run.phase == "flower" else Color("529058"))
				front.draw_circle(at, 6, Color("ffd068") if run.phase == "flower" or i == run.clue else GREEN)
	if run.phase == "yarn_back" or (run.phase == "movie" and run.motion in ["yarn","send_yarn"]):
		var pos := 0.34
		if run.motion == "yarn": pos = lerpf(0.7,0.34,run.fraction())
		if run.motion == "send_yarn": pos = lerpf(0.34,0.7,run.fraction())
		DuoArt._yarn(front,Vector2(pos,0.75)*size)
	if run.guest == "gardener" and run.phase in ["water", "movie", "praise", "result"] and run.game in ["meet", "ritual","plant"]:
		var seedling := Vector2(0.5, 0.8) * size
		front.draw_line(seedling, seedling - Vector2(0, 26), GREEN, 4)
		front.draw_circle(seedling - Vector2(7, 12), 6, Color("629a48"))
		if run.game != "plant" or run.garden_stage > 0: front.draw_circle(seedling + Vector2(7, -17), 6, Color("558a47"))
		if run.phase in ["praise", "result"] and (run.game != "plant" or run.garden_stage == 2):
			for j in 5: front.draw_circle(seedling - Vector2(0, 27) + Vector2.from_angle(j * TAU / 5) * 7, 6, [Color("ffe277"), Color("efa0b0"),Color("94b6ed")][run.flower])
			front.draw_circle(seedling - Vector2(0, 27), 6, Color("e99147"))
		if run.motion == "water":
			for j in 3: front.draw_circle(seedling + Vector2(j * 8 - 8, -60 + fmod(pulse * 65 + j * 17, 40)), 3, Color("83daee"))
	if run.phase in ["praise","result"]:
		DuoArt.souvenir(self,run.pair)
	if run.phase == "song":
		for i in range(run.clue + 1):
			var at := Vector2(size.x / 2 + (i - run.clue * 0.5) * 25, 0.24 * size.y)
			var ink := Color("ea8331") if i < run.turn else GREEN
			front.draw_circle(at, 6 if i == run.turn else 5, ink)
			front.draw_line(at + Vector2(4, 0), at + Vector2(4, -16), ink, 3)
	if run.guest == "bird" and run.game in ["meet","ritual"] and run.phase in ["praise","result"]:
		var tip := Vector2(0.48, 0.79) * size
		for j in 9:
			var width := 1.0 + 5.0 * sin(j * PI / 9)
			var point := tip + Vector2(2, -2) * (j + 2)
			front.draw_line(point - Vector2(width, width * 0.5), point + Vector2(width * 0.5, width), Color("8ac5e2"), 3)
		front.draw_line(tip, tip + Vector2(21, -21), Color("315874"), 1.5)
	if run.phase == "lesson": _lesson_marks()
	if run.phase == "result" and not run.result.begins_with("Błąd"):
		for x in [0.25, 0.75]:
			var h := Vector2(x * size.x, size.y * 0.20 + 3 * sin(pulse * 3))
			var pink := Color("d75248")
			front.draw_circle(h + Vector2(-4, 0), 6, pink)
			front.draw_circle(h + Vector2(4, 0), 6, pink)
			front.draw_colored_polygon(PackedVector2Array([h + Vector2(-10, 1), h + Vector2(10, 1), h + Vector2(0, 12)]), pink)

func _signal_friend(at: Vector2, sway: float) -> void:
	var tip := at + Vector2(sway,-29)
	match run.guest:
		"figa":
			var end := tip + Vector2(12+sway*2,-16)
			front.draw_line(tip,end,Color("713d2d"),10)
			front.draw_line(tip,end,Color("ee8f42"),6)
			front.draw_circle(end,4,Color("fff3dc"))
		"bruno":
			for i in 3: _paw(at + Vector2(i*12-12,12+i*7), GOLD, 0.56)
		"mika":
			for x in [-6,6]:
				front.draw_circle(tip+Vector2(x,1),6,Color("fff4de"))
				front.draw_circle(tip+Vector2(x+sway,1),3,Color("433032"))
		"luna":
			front.draw_colored_polygon(PackedVector2Array([tip+Vector2(-8,2),tip+Vector2(-4,-18),tip+Vector2(8,2)]),Color("f9dfc3"))
			front.draw_line(tip,tip-Vector2(3,10),Color("cb7867"),4)

func _lesson_marks() -> void:
	var l := run.lesson
	if l.stage >= 2:
		var passing := Vector2(fmod(pulse * 0.24, 1.2) - 0.1, 0.38) * size
		front.draw_circle(passing + Vector2(0, 3 * sin(pulse * 5)), 9, Color("7d85c8"))
	if l.key == "leave":
		_ball(Vector2(fmod(pulse * 0.31, 1.3) - 0.15, 0.87) * size)
		_ring(Lesson.HOLD * size, 23)
		front.draw_arc(Lesson.HOLD * size, 26, -PI / 2, -PI / 2 + TAU * minf(1, l.seconds / 1.2), 36, Color("64ae59"), 5, true)
	elif l.key == "five" and l.elapsed >= 0.8:
		_ring(Lesson.PAW * size, 22)
		_paw(Lesson.PAW * size, GOLD)
	elif l.key in ["fetch", "find"]:
		if l.key == "find": _stamp(Lesson.SAMPLE * size, l.target)
		for i in 3:
			var at := l.spot(i) * size
			if l.key == "find": _stamp(at, i)
			else: _item(at, i)
			if l.stage == 0 and i == l.target and (l.key == "fetch" or l.progress == 1): _ring(at, 22)
	elif not l.points.is_empty():
		for i in l.points.size():
			var at := l.points[i] * size
			if i > 0 and l.stage == 0:
				front.draw_dashed_line(l.points[i - 1] * size, at, Color("fff5d8"), 3, 5)
			if l.key == "bed" and i == 1:
				front.draw_circle(at, 24, Color("965e48"))
				front.draw_circle(at, 19, Color("eba673"))
			if l.key == "weave":
				for dx in [-19, 19]:
					front.draw_rect(Rect2(at + Vector2(dx, -14), Vector2(4, 26)), Color("b84f34"))
			_ring(at, 16, GOLD if i == l.progress else Color("fff4df"))
			if i == 0 or l.key == "together": _paw(at, GOLD if i <= l.progress else Color("fff3cf"))
			elif i == l.progress: front.draw_circle(at, 4, GOLD)
