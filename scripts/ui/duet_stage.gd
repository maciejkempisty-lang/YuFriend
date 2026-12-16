extends Control

# This transparent input layer uses the same dog, camera and room as training.
# Only the controls are replaced. The player can leave before starting a trial.
const Routine := preload("res://scripts/systems/duet_routine.gd")
const CLIPS := {"come":"run", "sit":"sit_down", "stay":"sit_down", "roll":"roll", "paw":"give_paw", "bow":"play_bow", "bark":"bark_stand", "lie":"lie_down", "spin":"spin"}
var app: GameUI
var show_run := Routine.new()
var gesture := TrainingGesture.new()
var banner := PanelContainer.new()
var status: Label
var title: Label
var hint: Label
var panel := PanelContainer.new()
var choices := GridContainer.new()
var slots: Array[Button] = []
var action: Button
var alt: Button
var back: Button
var mode := ""
var sequence: Array[String] = []
var known: Array[String] = []
var key := ""
var elapsed := 0.0
var cue_time := 0.0
var cue_seen := false
var guided := false
var prior_focus: Control

func setup(parent: GameUI) -> void:
	app = parent
	hide()
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner.add_theme_stylebox_override("panel", app._style(Color("fff9ed"), 22, 12))
	status = app._label("", 17, app.INK, true)
	status.clip_text = true
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_child(status)
	add_child(banner)
	add_child(gesture)
	gesture.completed.connect(_performed)
	panel.add_theme_stylebox_override("panel", app._style(Color("fff9ed"), 23, 12))
	add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	panel.add_child(rows)
	title = app._label("", 17, app.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(title)
	hint = app._label("", 14)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(210, 40)
	rows.add_child(hint)
	choices.columns = 2
	rows.add_child(choices)
	for i in 4:
		var button := app._button("", _cycle.bind(i))
		button.add_theme_font_size_override("font_size", 13)
		button.clip_text = true
		slots.append(button)
		choices.add_child(button)
	action = app._button("", _go)
	rows.add_child(action)
	var actions := HBoxContainer.new()
	rows.add_child(actions)
	alt = app._button("", _other)
	back = app._button("Wróć", close)
	for button in [alt, back]:
		button.add_theme_font_size_override("font_size", 14)
		actions.add_child(button)

func _layout() -> void:
	var safe := app.safe_rect
	var box := app.sheet.get_rect()
	banner.position = app.header.position
	banner.size = app.header.size
	var caption := "Wspólny trening" if mode == "single" else "Nasz pokaz"
	if mode in ["duet", "perform"]:
		caption = ""
		for i in sequence.size(): caption += "●  " if i <= show_run.index else "○  "
	status.text = app.session.pet.pet_name + "   ·   " + caption
	var area := app.room.training_area
	gesture.position = area.position
	gesture.size = area.size.max(Vector2(1, 1))
	var width := minf(440, safe.size.x - 20)
	if app.layout_wide: width = minf(width, box.size.x)
	var height := panel.get_combined_minimum_size().y
	var center := box.get_center().x if app.layout_wide else safe.get_center().x
	var y := (safe.get_center().y if app.layout_wide else (box.position.y + safe.end.y) * 0.5) - height / 2
	panel.position = Vector2(center - width * 0.5, maxf(safe.position.y + 2, minf(safe.end.y - height - 4, y)))
	panel.size = Vector2(width, height)
	queue_redraw()

func _draw() -> void:
	var box := app.sheet.get_rect()
	if app.layout_wide:
		draw_rect(Rect2(box.position.x - 4, 0, size.x - box.position.x + 4, size.y), Color("f6ead3"))
	else:
		var y := minf(box.position.y - 2, panel.position.y - 3)
		draw_rect(Rect2(0, y, size.x, size.y - y), Color("f6ead3"))

func _enter() -> void:
	prior_focus = get_viewport().gui_get_focus_owner()
	if is_instance_valid(prior_focus): prior_focus.release_focus()
	app.session.player_activity()
	app.header.hide()
	app.room.set_interaction_focus(true)
	app.room.focus_pet()
	app.bubble_left = 0
	app.bubble.hide()
	app.gain_left = 0
	show()
	move_to_front()
	_layout()

func open_single(trick: String) -> void:
	if visible: return
	var s := app.session
	var reason := s.training.readiness(s.pet, trick)
	if not s.writable or s.suspended or s.busy(false) or not reason.is_empty():
		s.say(reason if not reason.is_empty() else "Poczekaj, aż skończę.")
		return
	_enter()
	_prepare(trick, false)

func open_show() -> void:
	if visible: return
	var reason := Routine.reason(app.session)
	if not reason.is_empty():
		app.training_feedback = reason
		app.training_feedback_left = 5
		app._refresh()
		return
	_enter()
	known = Routine.known(app.session.pet)
	var favorite := Routine.favorite(app.session)
	sequence.assign(known.slice(0, 3) if favorite.is_empty() else favorite)
	_edit()
	if not favorite.is_empty(): app.room.play_clip(CLIPS[sequence[0]] if sequence[0] != "come" else "head_tilt_stand")

func _edit() -> void:
	mode = "edit"
	gesture.hide()
	choices.show()
	title.text = "Nasz pokaz"
	title.clip_text = false
	hint.text = "Dotknij kroku, by go zmienić. Przy ★ pomogę Ci z gestem."
	action.show()
	action.text = "Zaczynamy razem"
	action.accessibility_name = action.text
	_labels()
	_layout()

func _labels() -> void:
	alt.visible = sequence.size() == 4
	alt.text = "Usuń czwarty"
	for i in slots.size():
		if i >= sequence.size(): slots[i].text = "+ Czwarty ruch"
		else:
			var trick := sequence[i]
			var help := " ★" if app.session.pet.skills[trick].mastery < 100 else ""
			slots[i].text = "%d. %s%s" % [i + 1, TrainingSystem.LABELS[trick], help]
		slots[i].accessibility_name = slots[i].text + ". Dotknij, by zmienić."

func _cycle(i: int) -> void:
	if mode != "edit": return
	if i == sequence.size(): sequence.append(known[i % known.size()])
	else:
		var next := known.find(sequence[i]) + 1
		sequence[i] = known[next % known.size()]
	_labels()

func _go() -> void:
	match mode:
		"edit":
			if show_run.begin(app.session, sequence): _prepare(sequence[0], true)
			else: hint.text = Routine.reason(app.session)
		"single", "duet":
			if gesture.key == "come" and gesture.side == 0: gesture.side = 1
			gesture.complete()
		"finish":
			if show_run.remember(app.session):
				action.disabled = true
				action.text = "Pokaz zapamiętany"
				hint.text = "Przy kolejnej wizycie powitamy się pierwszym ruchem."
			else: hint.text = "Nie udało się zapamiętać układu. Spróbuj jeszcze raz."

func _other() -> void:
	if mode == "edit" and sequence.size() == 4:
		sequence.pop_back()
		_labels()
	elif mode == "finish":
		action.disabled = false
		_edit()
	elif mode in ["duet", "single"]: _prepare(key, mode == "duet")

func _prepare(trick: String, duet: bool) -> void:
	mode = "duet" if duet else "single"
	key = trick
	choices.hide()
	gesture.show()
	gesture.prepare(key)
	elapsed = 0
	cue_time = 0
	cue_seen = false
	guided = float(app.session.pet.skills[key].mastery) < 100
	title.text = ("Ruch %d/%d · " % [show_run.index + 1, sequence.size()] if duet else "") + str(TrainingSystem.LABELS[key])
	hint.text = gesture.message
	action.disabled = false
	action.show()
	action.text = "Wykonaj z pomocą"
	action.accessibility_name = "Wykonaj " + str(TrainingSystem.LABELS[key]) + " jednym dotknięciem"
	alt.show()
	alt.text = "Powtórz krok"
	app.room.play_clip({"stay":"sit_down", "roll":"lie_down", "come":"head_tilt_stand"}.get(key, "idle"))
	_layout()

func _performed() -> void:
	if not visible or mode not in ["duet", "single"]: return
	var s := app.session
	if s.suspended or not s.writable or app.selected_tab != "training" or s.is_sleeping():
		close()
		return
	s.player_activity()
	if mode == "single":
		var where := gesture.side
		if key == "spin": app.room.animator.facing_left = gesture.turn < 0
		close()
		if s.begin_training(key, true) and key == "come" and where != 0:
			app.room.target_world = _destination(where)
		return
	if not Routine.reason(s).is_empty():
		close()
		return
	mode = "perform"
	elapsed = 0
	action.hide()
	alt.hide()
	hint.text = "Razem! " + str(TrainingSystem.LABELS[key])
	if key == "come": app.room.move_to(_destination(gesture.side))
	if key == "spin": app.room.animator.facing_left = gesture.turn < 0
	if not (key in ["paw", "bow", "bark", "sit"] and gesture.cue_open):
		app.room.play_clip(CLIPS[key])
	_layout()

func _destination(direction: int) -> Vector2:
	var from := app.room.pet_world
	var middle := clampf(from.x, RoomLayout.WALK_AREA.position.x + 105, RoomLayout.WALK_AREA.end.x - 105)
	return RoomLayout.clamp_walk(Vector2(middle + 90 * direction, from.y))

func _next() -> void:
	var s := app.session
	if not show_run.acknowledge(s, show_run.index, key):
		close()
		return
	if show_run.completed:
		mode = "finish"
		app.room.play_clip("tail_wag_stand")
		gesture.hide()
		title.text = "Brawo, %s!" % s.pet.pet_name
		title.clip_text = true
		hint.text = "Wszystkie ruchy razem. Zapamiętamy ten układ?"
		action.text = "Zapamiętaj pokaz"
		action.accessibility_name = action.text
		action.show()
		alt.text = "Zmień układ"
		alt.show()
		_layout()
	else: _prepare(sequence[show_run.index], true)

func _process(delta: float) -> void:
	if not visible: return
	var s := app.session
	if s.suspended or not s.writable or s.is_sleeping() or app.selected_tab != "training":
		close()
		return
	if mode in ["edit", "duet", "perform"] and not Routine.reason(s).is_empty():
		s.say(Routine.reason(s))
		close()
		return
	if mode == "single" and not s.training.readiness(s.pet, key).is_empty():
		close()
		return
	_layout()
	elapsed += minf(delta, 0.1)
	if mode == "perform":
		if elapsed >= 2.0 and not app.room.moving and app.room.animator.pending.is_empty() and app.room.animator.remaining <= 0.0: _next()
		return
	if mode not in ["duet", "single"]: return
	gesture.dog = app.room.pet_screen_bounds()
	gesture.dog.position -= gesture.position
	gesture.facing_left = app.room.animator.facing_left
	if key in ["paw", "bow", "bark", "sit"]: _update_cue(delta)
	hint.text = ("★ " if guided and mode == "duet" else "") + gesture.message

func _update_cue(delta: float) -> void:
	var animator := app.room.animator
	if not cue_seen and elapsed >= 0.7:
		app.room.play_clip(CLIPS[key])
		cue_seen = true
	# Match the authored frames. The first frames of give_paw are still seated.
	var pose_frames := {"paw": Vector2i(4, 8), "bow": Vector2i(3, 5), "bark": Vector2i(3, 4), "sit": Vector2i(PetAnimator.SIT_CONTACT_FRAME, 5)}
	var window: Vector2i = pose_frames[key]
	var visible_pose: bool = animator.current == CLIPS[key] and animator.sprite.frame >= window.x and animator.sprite.frame <= window.y
	if visible_pose: cue_time = 1.15 if key == "bark" else (0.50 if guided else 0.22)
	else: cue_time = maxf(0, cue_time - delta)
	gesture.cue_open = cue_time > 0
	if gesture.cue_open and gesture.taps == 0:
		gesture.message = "Teraz! " + str(TrainingGesture.HINTS[key])
	elif not gesture.cue_open and elapsed > 3.4:
		elapsed = 0
		cue_seen = false
		gesture.message = TrainingGesture.HINTS[key]
		app.room.play_clip("idle")

func close() -> void:
	if not visible: return
	hide()
	app.header.visible = app.selected_tab != "journal"
	mode = ""
	gesture.reset()
	show_run.cancel()
	action.disabled = false
	action.accessibility_name = ""
	if not app.session.is_sleeping() and not app.session.suspended:
		app.room.play_clip("idle")
	if is_instance_valid(prior_focus) and prior_focus.is_visible_in_tree(): prior_focus.grab_focus()
	app._refresh()
