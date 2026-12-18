extends SceneTree

var passed := 0
var failed := 0
var local := 100 * 86400.0 + 12 * 3600
var now := floorf(Time.get_unix_time_from_system())
var base := preload("res://tests/helper_paths.gd").data_root().path_join("favorite-%d" % Time.get_ticks_usec())

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(label)

func game(folder: String) -> GameSession:
	var s := GameSession.new()
	s.local_clock = func(): return local
	s.start(base.path_join(folder).path_join("pet.json"))
	s.weather.override_kind = "sun"
	s.change_yard(true)
	s.visitors.wait_left = INF
	s._brain_left = INF
	s.pet.needs.energy = 92
	s.pet.needs.fullness = 92
	s.pet.needs.hygiene = 96
	return s

func sniff(s: GameSession, spot: int) -> void:
	check(s.start_sniff(spot), "sniff starts")
	s.destination_reached()
	s._finish_sniff()

func _initialize() -> void:
	var s := game("first")
	check(SharedActivities.favorite_place(s.pet).is_empty() and not s.pet.social.has("activities"), "unmodified v19")
	s.place_visit_at = now - 2400
	check(s.start_sniff(0), "walk")
	s.suspend_session()
	s.resume_session()
	s.change_yard(true)
	check(not s.pet.social.has("activities"), "background cancels incomplete sniff")
	sniff(s, -1)
	check(not s.pet.social.has("activities"), "automatic search has no preference")
	for index in 3:
		s.place_visit_at = now - 2400 + 600 * index
		sniff(s, 1)
		sniff(s, 1)
		check(s.pet.social.activities.places.size() == index + 1 and s.pet.social.activities.places[0].spots.size() == 1, "one choice per visit")
		check(SharedActivities.favorite_place(s.pet) == ("bush_1" if index == 2 else ""), "threshold")
	check(not YardInvitations.options(s).has("yard_bush_1"), "never right after the choice")
	var copy: Dictionary = s.pet.social.activities.duplicate(true)
	s.free()
	s = game("first")
	check(SharedActivities.favorite_place(s.pet) == "bush_1" and s.place_visit_at == copy.places[0].at, "restart retains preference and current visit")
	check(not SharedActivities.record_place(s.pet, "bush_1", s.place_visit_at), "quick restart cannot double count")
	s.place_visit_at = now
	check(s.offer_initiative("yard_bush_1", now), "learned bush offered next visit")
	s.destination_reached()
	check(s.invitation.arrived and CompanionVoice.new().describe(s).action == "invite:yard_bush_1", "arrive and look back")
	var bond := s.pet.bond
	s.decline_invitation()
	check(s.pet.bond == bond and s.pet.social.activities == copy, "no penalty")
	check(s.offer_initiative("yard_bush_1", now+600) and s.accept_invitation(), "player accepts")
	s.destination_reached()
	s._finish_sniff()
	check(s.pet.social.activities == copy, "dog's invitation cannot teach itself")
	s.pet.needs.hygiene = 90
	check(s.offer_initiative("yard_bush_1", now+1200) and s.yard_rest.start(s, "drink") and s.invitation.is_empty(), "water immediately takes priority")
	s.yard_rest.finish(s)
	s.weather.override_kind = "rain"
	check(not s.offer_initiative("yard_bush_1", now+1800), "weather")
	s.weather.override_kind = "sun"
	s.pet.needs.energy = 40
	check(not s.offer_initiative("yard_bush_1", now+1800), "energy")
	s.pet.needs.energy = 80
	local += 3600
	check(not s.offer_initiative("yard_bush_1", now+1800), "scheduled nap")
	local -= 3600
	SharedActivities.rest_after(s.pet, now+1800)
	check(not s.offer_initiative("yard_bush_1", now+1801), "quiet")
	for i in 10: SharedActivities.record_place(s.pet, "bush_2", now+3000+600*i)
	check(SharedActivities.favorite_place(s.pet) == "bush_2" and s.pet.social.activities.places.size() == 8, "preference can change")
	check(s.pet.journal.filter(func(entry): return entry.key == "favorite_place").size() == 1 and s.pet.bond == bond, "one memory, no bond farming")
	var invalid: Dictionary = s.pet.social.activities.duplicate(true)
	invalid.places[0].spots = ["shade", "shade"]
	check(not SharedActivities.valid(invalid), "reject duplicate spots")
	invalid.places[0].spots = ["other"]
	check(not SharedActivities.valid(invalid), "reject unknown places")
	s.free()
	s = game("second")
	s.place_visit_at = now-3000
	s.yard_rest.start(s, "drink", true)
	s.destination_reached()
	s.yard_rest.advance(s, 5)
	s.destination_reached()
	s.yard_rest.advance(s, 4)
	s.yard_rest.finish(s)
	check(not s.pet.social.has("activities"), "automatic rest after drink does not teach")
	s.yard_rest.start(s, "bed")
	s.destination_reached()
	s.yard_rest.advance(s, 2)
	s.yard_rest.finish(s)
	check(not s.pet.social.has("activities"), "brief cancelled rest")
	for index in 3:
		s.place_visit_at = now-2400+600*index
		check(s.yard_rest.start(s, "bed"), "selected shade")
		s.destination_reached()
		s.yard_rest.advance(s, 4)
		s.yard_rest.finish(s)
	s.free()
	s = game("second")
	check(SharedActivities.favorite_place(s.pet) == "shade", "another dog prefers shade after restart")
	s.place_visit_at = now
	check(s.offer_initiative("yard_shade", now) and s.accept_invitation(), "shade invitation")
	s.destination_reached()
	s.yard_rest.advance(s, 4)
	check(s.pet.social.activities.places.size() == 3, "invited shade never reinforces itself")
	s.yard_rest.finish(s)
	for i in 5: SharedActivities.record(s.pet, "cuddle", now - 2400 + i * 40)
	for i in 3: SharedActivities.record(s.pet, "bubbles", now - 1200 + i * 40)
	check(not TodayPlan.suggestions(s.pet, local, null, true).any(func(item): return item.id == "play/bubbles"), "retired games stay out of Today")
	for i in 3: SharedActivities.record(s.pet, "frisbee", now - 850 + i * 40)
	check(TodayPlan.suggestions(s.pet, local, null, true).any(func(item): return item.id == "play/frisbee"), "an optional already known game")
	check(not TodayPlan.suggestions(s.pet, local).any(func(item): return item.id == "play/frisbee"), "no yard game suggested at home")
	SharedActivities.rest_after(s.pet)
	check(not TodayPlan.suggestions(s.pet, local, null, true).any(func(item): return item.id == "play/frisbee"), "no new game during quiet time")
	s.free()
	print("FAVORITE PLACES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
