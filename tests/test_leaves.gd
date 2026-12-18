extends SceneTree

const Game := preload("res://scripts/systems/leaf_play.gd")
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		if failed < 8: push_error(label)

func _initialize() -> void:
	_layouts()
	_gestures()
	_session()
	print("LEAVES: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _layouts() -> void:
	var game := Game.new()
	for seed_value in range(1,501):
		game.start(seed_value)
		for stage in 3:
			var id := " %d/%d" % [seed_value, stage]
			var dt: float = 1.0 / [15,30,60,120][seed_value%4]
			game.advance(seed_value * 0.21)
			check(game.items.size() == Game.COUNTS[stage], "leaf count"+id)
			check(game.items.filter(func(a): return a.color == 4).size() == mini(1,stage), "gold"+id)
			var route: Array = Game.ROUTES[stage]
			game.begin(game.items[0].pos / Game.FIELD)
			for i in range(1,route.size()):
				# Cut the corners a little, as a natural sweep does.
				var target := game.items[i].pos
				if i+1 < route.size():
					target = target.lerp((game.items[i-1].pos+game.items[i+1].pos)/2, 0.5)
				var from := game.pile
				var steps := ceili(0.13/dt)
				for k in range(1,steps+1):
					game.advance(dt)
					game.move(from.lerp(target,float(k)/steps)/Game.FIELD)
			game.release(game.pile/Game.FIELD, false)
			check(game.phase=="rush" and game.earned.back(),"reachable star"+id)
			check(game.score==game.gathered.size()+(0 if stage==0 else 2),"gold counts once"+id)
			game.advance(3.0)
			game.next_jump()
		check(game.phase=="done" and game.earned.count(true)==3 and game.points<=Game.MAX_SCORE, "three jumps %d"%seed_value)

func _gestures() -> void:
	var play := SkillPlaySystem.new()
	play.start("leaves",421)
	var game := play.leaves
	play.press(Vector2(-0.2,0.5))
	check(not play.held,"outside press ignored")
	play.advance(150)
	check(play.running() and game.phase=="ready","no timeout")
	var first := game.items[0].pos/Game.FIELD
	play.press(first)
	play.advance(80)
	check(game.remaining==Game.REACH and game.score==1,"stationary finger")
	play.release(first)
	check(game.phase=="ready" and game.earned.is_empty(),"tap")
	play.press(first)
	play.move(game.items[1].pos/Game.FIELD)
	play.release(Vector2.INF,true)
	check(game.score==0 and not play.held and game.earned.is_empty(),"system cancellation")
	play.press(first)
	play.release(game.items[4].pos/Game.FIELD)
	check(game.gathered.size()>=3,"fast swipe collects intermediate leaves")
	play.advance(3)
	game.next_jump()
	var gold := game.items[4].pos/Game.FIELD
	play.press(gold)
	check(game.score==3,"gold score")
	play.release(gold)
	check(game.phase=="ready" and game.earned.size()==1,"only gold cannot consume a jump")
	play.press(gold)
	play.move(game.items[3].pos/Game.FIELD)
	for corner in [Vector2(-1,1),Vector2(2,2),Vector2(-1,0)]: play.move(corner)
	var stopped := game.pile
	check(game.remaining==0 and play.held and game.phase=="drag","reach exhausted")
	play.release(Vector2(1.2,-0.5))
	check(game.pile==stopped and game.phase=="rush","release beyond field")
	play.advance(3)
	game.next_jump()
	var item := game.items[0]
	var from := item.pos
	play.press((from+Vector2(0,6))/Game.FIELD)
	for i in 45: play.advance(1.0/60)
	check(game.remaining==Game.REACH and item.caught and game.items[1].pos!=game.items[1].home,"wind without reach loss")
	play.release(Vector2.ZERO,true)
	var target := game.items[3]
	var start := target.home+Vector2(38,0)
	for i in 120:
		if target.pos.distance_to(start)>Game.RADIUS: break
		play.advance(1.0/30)
	play.press(start/Game.FIELD)
	check(not target.caught,"gold outside radius")
	for i in 180: play.advance(1.0/30)
	check(target.caught and game.remaining==Game.REACH,"wind delivers gold to waiting finger")
	play.release(game.items[4].pos/Game.FIELD)
	play.advance(3)
	check(play.phase=="result" and play.rounds==3 and play.success,"done")
	play.start("leaves",421)
	check(game.items[0].pos/Game.FIELD==first and game.earned.is_empty() and not play.settled,"same layout")

func _session() -> void:
	var s := GameSession.new()
	var path := preload("res://tests/helper_paths.gd").data_root().path_join("leaf-%d/pet.json"%Time.get_ticks_usec())
	s.local_clock = func(): return 100*86400.0+12*3600
	s.start(path)
	s.initiatives_enabled = false
	s.pet.resting = false
	for k in s.pet.needs: s.pet.needs[k]=96.0
	check(not s.start_touch_game("leaves"),"yard only")
	s.in_yard = true
	s.pet.needs.energy=1.0
	check(not s.start_touch_game("leaves"),"needs before play")
	s.pet.needs.energy=90.0
	var old: Dictionary = s.pet.social.games.duplicate()
	var bond := s.pet.bond
	var game := s.play.leaves
	for jumps in [1,2,3,3]:
		check(s.start_touch_game("leaves",{"layout":654}),"start")
		for i in jumps:
			s.play_press(game.items[0].pos / Game.FIELD)
			s.play_release(game.items[1].pos / Game.FIELD)
			s.play.advance(3)
			s._settle_touch_game()
			game.next_jump()
		if jumps < 3:
			check(s.pet.bond == bond and SkillRecords.read(path,"leaves").score==0,"no incomplete reward")
		else:
			var after := s.pet.to_dict()
			s._settle_touch_game()
			check(s.pet.to_dict()==after and s.play.settled,"idempotent settlement")
			check(is_equal_approx(s.pet.bond,bond+0.35),"normal reward with cooldown")
			check(s.pet.social.games==old and SkillRecords.read(path,"leaves").score==6,"independent record with zero stars")
		s.cancel_touch_game()
	var saved := s.storage.load_pet()
	check(saved.writable and SharedActivities.count(saved.pet,"leaves")==1,"one learned game on disk")
	var history: Dictionary = saved.pet.social.activities
	check(not history.counts.has("leaves") and not history.recent.has("leaves") and not history.get("counted_at",{}).has("leaves"),"legacy v19 keys unchanged")
	var now: float = history.leaves.at
	SharedActivities.record(saved.pet,"leaves",now+31)
	SharedActivities.record(saved.pet,"leaves",now+62)
	check(SharedActivities.favorite(saved.pet)=="leaves","preference learned")
	var bad: Dictionary = saved.pet.social.activities.duplicate(true)
	bad.leaves.count = -1
	check(not SharedActivities.valid(bad),"reject malformed counter")
	s.free()
