extends SceneTree

class Broken extends SaveSystem:
	func save_pet(_pet: PetState) -> bool: return false

var passed := 0
var failed := 0
var folder := ""
var local := 0.0

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func _initialize() -> void:
	folder = preload("res://tests/helper_paths.gd").data_root().path_join("return-%d" % Time.get_ticks_usec())
	local = floorf(Time.get_unix_time_from_system() / 86400) * 86400 + 12 * 3600 + 900
	_boundaries()
	_returning()
	_suspended()
	_short_visits()
	_foreground()
	print("RETURN RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _boundaries() -> void:
	var needs := {"fullness":25.0,"hygiene":30.0}
	for row in [[10799,""],[10800,"sad"],[21599,"sad"],[21600,"weak"],[43199,"weak"],[43200,"sick"]]:
		check(WellbeingSystem.care_needed(needs,row[0],row[0]) == row[1],"threshold %d" % row[0])
	check(WellbeingSystem.care_needed({"fullness":36,"hygiene":36},0,43200) == "", "elapsed time alone does not make a healthy dog ill")
	check(WellbeingSystem.care_needed({"fullness":25,"hygiene":31},0,43200) == "weak","illness requires two unmet needs")
	var model := WellbeingSystem.new()
	model.advance(2 * 86400, false)
	model.advance(-1, true)
	check(model.lonely_seconds == 0 and model.care_gap == 0, "sleep and clock rollback")
	check(WellbeingSystem.scheduled_awake(22*3600,30*3600) == 0, "full night without waking")
	model.advance(9999999, true)
	model.shared_time("club")
	check(model.lonely_seconds == 0 and model.care_gap == 43200,"playing is company but does not feed Gloria")
	model.shared_time("clean")
	check(model.care_gap == 0,"care resets the physical clock")
	var pet := PetState.create(51)
	model.begin(pet)
	model.save_into(pet)
	for invalid in [-1,43201,"invalid",NAN]:
		pet.emotion.care_gap = invalid
		check(not WellbeingSystem.valid_saved(pet.emotion),"invalid care clock")
	pet.emotion.erase("care_gap")
	check(WellbeingSystem.valid_saved(pet.emotion), "v19 before care clock")
	var state := CareEpisode.prolonged_state(pet,"weak",1000,1)
	state.prolonged = 1
	check(not CareEpisode.valid(state),"validate prolonged flag")

func _load(path: String) -> GameSession:
	var s := GameSession.new()
	s.local_clock = func(): return local
	s.start(path, false)
	return s

func _fixture(hours: int) -> GameSession:
	var path := folder.path_join("save-%d.json" % hours)
	var now := Time.get_unix_time_from_system()
	var seen := now - hours * 3600.0
	var pet := PetState.create(51,seen)
	pet.pet_name = "Gloria"
	for key in pet.needs: pet.needs[key] = 96.0
	var model := WellbeingSystem.new()
	model.begin(pet)
	model.save_into(pet)
	pet.emotion.erase("care_gap")
	pet.emotion.merge({"at":seen,"zone":local-now,"pause_until":seen,"offset":0,"awake_until":0},true)
	check(SaveSystem.new(path).save_pet(pet), "fixture")
	var s := _load(path)
	check(s.save_ok and s.writable and s.pet.pet_id == pet.pet_id and s.pet.bond == pet.bond and s.pet.skills == pet.skills, "ordinary save, unchanged progress")
	return s

func _returning() -> void:
	for hours: int in [12,16,24,36,48,72,168]:
		var expected: String = {12:"",16:"sad",24:"weak",36:"weak",48:"sick",72:"sick",168:"sick"}[hours]
		var s := _fixture(hours)
		var food: float = s.pet.needs.fullness
		var gap := s.wellbeing.care_gap
		var path := s.storage.path
		check(CareEpisode.kind(s.pet) == expected, "initial %dh" % hours)
		s.free()
		s = _load(path)
		check(CareEpisode.kind(s.pet) == expected and absf(gap-s.wellbeing.care_gap)<1 and absf(food-s.pet.needs.fullness)<0.1, "no double catch-up or cure on reopen %dh" % hours)
		if hours >= 72:
			for k in ["fullness","hygiene","contact","play"]: check(s.pet.needs[k] == 15, "bounded floor "+k)
		if hours >= 16:
			check(s.pet.care_episode.get("prolonged",false) and CareEpisode.kind(s.pet,Time.get_unix_time_from_system()+7*86400) == expected, "waiting alone cannot heal")
			check(not s.act("play") and not s.act("toys") and not s.start_touch_game("tug") and not s.begin_training("sit", true) and not s.club.start(s,"pass","figa"), "no shortcuts")
		if hours == 16:
			check(s.episode.care(s,"sit"),"company")
			s.episode.tick(s,7)
			check(s.feeling_label()=="Spokojniejsza","gradual relief")
			s.episode.tick(s,7)
			check(CareEpisode.kind(s.pet)=="" and s.wellbeing.lonely_seconds==0 and s.play_readiness().is_empty(),"play after company")
		elif hours == 24:
			check(CareEpisode.priority(s.pet)=="fullness" and not s.episode.care(s,"water"), "feed first")
			check(s.act("feed"), "can still feed")
			s.arrive_at(s._approach_token)
			s.activity = "idle"
			s.activity_left = 0
			check(s.wellbeing.care_gap==0 and CareEpisode.next_action(s)=="water", "one meal does not skip recovery")
			check(s.episode.care(s,"water"), "water after feeding")
			s.destination_reached()
			s.home_drink.advance(s,4.3)
			check(s.episode.care(s,"blanket") and s.episode.care(s,"sit"), "blanket and rest")
			s.episode.tick(s,10)
			check(CareEpisode.kind(s.pet)=="" and s.play_readiness().is_empty(), "recovered from weakness")
		elif hours == 48:
			var storage := s.storage
			var before := s.pet.care_episode.duplicate(true)
			s.storage = Broken.new(path)
			check(not s.episode.care(s,"medicine") and s.pet.care_episode == before and s.wellbeing.care_gap==gap, "failed dose rolled back")
			s.storage = storage
			check(s.episode.care(s,"medicine") and s.wellbeing.care_gap==0 and not s.episode.care(s,"medicine"),"one dose")
			s.free()
			s = _load(path)
			check(s.pet.care_episode.stage==1 and CareEpisode.priority(s.pet)=="fullness" and not s.episode.care(s,"medicine"),"dose persists, next priority is food")
			s.pet.care_episode.until = Time.get_unix_time_from_system()-1
			s.episode.tick(s,1)
			check(CareEpisode.kind(s.pet)=="" and not s.play_readiness().is_empty(),"after medicine address the remaining needs")
		s.free()

func _suspended() -> void:
	var s := _fixture(0)
	s.suspend_session()
	var now := Time.get_unix_time_from_system()
	var seen := now-48*3600
	s.pet.last_seen_at = seen
	s.wellbeing.saved_at = seen
	s.pet.emotion.merge({"at":seen,"zone":local-now,"pause_until":seen},true)
	s.flush()
	check(s.pet.last_seen_at == seen,"late lifecycle notification cannot move timestamps")
	s.resume_session()
	s.resume_session()
	check(CareEpisode.kind(s.pet)=="sick" and s.wellbeing.care_gap==43200, "same outcome without terminating app")
	s.free()

# A glance every six hours used to hide the original absence on the next
# launch. Re-open a real serialized fixture, without completing any action.
func _short_visits() -> void:
	var start := local
	var s := _fixture(0)
	var storage := s.storage
	s.free()
	for step in range(1,9):
		local = start + step * 6 * 3600
		var pet: PetState = storage.load_pet().pet
		var now := Time.get_unix_time_from_system()
		pet.last_seen_at = now - 6 * 3600
		pet.emotion.merge({"at":pet.last_seen_at,"pause_until":pet.last_seen_at,
			"zone":fposmod(local-now+43200,86400)-43200},true)
		check(storage.save_pet(pet), "save between glances")
		s = _load(storage.path)
		check(s.save_ok and s.wellbeing.care_gap >= float(step) * 3600 - 1, "opening is not care")
		if step == 4 or step == 8:
			check(CareEpisode.kind(s.pet) == ("weak" if step == 4 else "sick"), "multiple unattended visits %d" % step)
		s.free()
	local = start

func _foreground() -> void:
	var s := _fixture(1)
	s.wellbeing.lonely_seconds = 10800
	s.attention_available = false
	s.episode.tick(s,5)
	check(CareEpisode.kind(s.pet)=="", "do not interrupt a round")
	s.attention_available = true
	s.episode.tick(s,5)
	check(CareEpisode.kind(s.pet)=="sad","idling does not postpone sadness")
	s.pet.needs.fullness = 20
	s.wellbeing.care_gap = 21600
	s.episode.tick(s,5)
	check(CareEpisode.kind(s.pet)=="weak", "neglected sadness becomes weakness")
	s.pet.needs.hygiene = 20
	s.wellbeing.care_gap = 43200
	s.episode.tick(s,5)
	check(CareEpisode.kind(s.pet)=="sick","unresolved weakness can become illness")
	s.free()
