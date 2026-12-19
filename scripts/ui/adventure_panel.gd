class_name AdventurePanel
extends RefCounted

# All entry points open this same optional Today panel.
static func show_plan(app: GameUI) -> void:
	for child in app.get_children():
		if child is AcceptDialog and child.title == "Dziś" and child.visible: return
	var ui := ProgressionPanels.panel(app, "Dziś")
	var intro := app._label("Wybierz coś, jeśli masz ochotę. Niczego nie trzeba nadrabiać.", 14, app.MUTED)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.box.add_child(intro)
	var cards := VBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	ui.box.add_child(cards)
	var last_view: Array = []
	var refresh := func():
		var suggestions := TodayPlan.suggestions(app.session.pet, app.session._local_now(), app.session.wellbeing, app.session.in_yard)
		var scene := app.tricks.Studio.suggestion(app.session.pet,app.session._local_now())
		if scene!="" and app.tricks.Studio.reason(app.session)=="" and not app.session.wellbeing.misses_company():
			var pick := {"id":"scene","title":"Scenka na dziś","detail":app.tricks.Studio.SCENES[scene][0],"button":"Zagrajmy razem"}
			var index := suggestions.find_custom(func(card): return card.id=="trick")
			if index>=0: suggestions[index] = pick
			else: suggestions.insert(maxi(0,suggestions.size()-1),pick)
		for suggestion in suggestions:
			suggestion.reason = ActivityAccess.reason(app.session, suggestion.id)
			if not suggestion.get("action", "").is_empty():
				if app.session.in_yard:
					suggestion.action = "home"
					suggestion.button = "Wróć do domu"
				suggestion.reason = care_reason(app.session, suggestion.action)
		if suggestions == last_view: return
		last_view.assign(suggestions.duplicate(true))
		for child in cards.get_children():
			cards.remove_child(child)
			child.queue_free()
		for suggestion in suggestions:
			var title := app._label(suggestion.title, 16, app.INK, true)
			title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cards.add_child(title)
			var detail := app._label(suggestion.reason if not suggestion.reason.is_empty() else suggestion.detail, 13, app.MUTED)
			detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cards.add_child(detail)
			var task: String = suggestion.id
			var action: String = suggestion.get("action", "")
			var button := app._button(suggestion.button, func():
				var reason := ActivityAccess.reason(app.session, task) if action.is_empty() else care_reason(app.session, action)
				if not reason.is_empty():
					app.session.last_issue = "activity_blocked" if action.is_empty() else "care_changed"
					detail.text = reason
					return
				ui.dialog.hide()
				if action.is_empty(): open_activity(app, task)
				else:
					app._select_tab("care")
					if action == "home": app._toggle_yard()
					elif action in ["feed", "rest", "clean"]: app.session.act(action)
					elif not app.session.episode.care(app.session, action) and app.session.save_ok:
						app.session.say("Sprawdź, czego teraz potrzebuję."))
			button.disabled = not suggestion.reason.is_empty()
			cards.add_child(button)
	var timer := Timer.new()
	timer.wait_time = 1
	ui.dialog.add_child(timer)
	timer.timeout.connect(refresh)
	timer.start()
	refresh.call()
	ui.dialog.visibility_changed.connect(app._update_attention)
	app._position_dialog(ui.dialog, Vector2i(360, 560))
	ui.dialog.popup()
	app._update_attention()

static func care_reason(s: GameSession, action: String) -> String:
	if action == "home": return ActivityAccess.doorway(s, false)
	if not s.writable or s.suspended or s.is_sleeping() or s.busy(): return "Teraz odpocznijmy chwilę."
	var first := CareEpisode.priority(s.pet)
	var expected: String = CompanionVoice.NEEDS[first][1] if CompanionVoice.NEEDS.has(first) else CareEpisode.next_action(s)
	if s.in_yard or expected != action: return "Sprawdź, czego teraz potrzebuję."
	return ""

static func open_activity(app: GameUI, task: String) -> void:
	if task in ActivityAccess.OUTSIDE or task.begins_with("play/"):
		app.open_activity(task.trim_prefix("play/"))
		return
	if task == "wake":
		app._select_tab("care")
		if app.session.is_sleeping(): app.session.act("rest")
	elif task == "album":
		app._select_tab("journal")
	elif task == "scene":
		app._select_tab("care")
		app.tricks.open("scenes")
		var scene := app.tricks.Studio.suggestion(app.session.pet,app.session._local_now())
		if app.tricks.visible and scene!="": app.tricks._scene(scene)
	elif task == "trick":
		app._select_tab("training")
	else:
		app._select_tab("care")
		if task == "rest":
			if app.session.in_yard: app._toggle_yard()
			elif not app.session.is_sleeping(): app.session.act("rest")
		else:
			app.room.focus_pet(false)
