extends RefCounted

# A small, optional extension of the existing v19 companion record. It is
# independent of the four neighbourhood dogs, rewards and needs.
const GAMES := ["tunnel","detective","music"]
const MOMENTS := ["ball","hello","nap","window","paw","garden","leaf","show","tunnel","detective","music"]
const STORIES := ["leaf","choose","sill","den","wet","trick"]
const RECENT := 6
const Growth := preload("res://scripts/systems/social_growth.gd")

static func valid(m: Variant) -> bool:
	if not m is Dictionary or m.get("spot") not in ["rug","window"] or not m.get("wait") is bool: return false
	if m.get("first") not in ["gloria","bobik"]: return false
	for k in m:
		match k:
			"first","spot","wait": pass
			"last":
				if m[k] not in ["gloria","bobik"]: return false
			"reply":
				if m[k] not in ["paw","player","nose","later"]: return false
			"story":
				if m[k] not in STORIES: return false
			"recent":
				if not m[k] is Array or m[k].size()>RECENT: return false
				for game in m[k]:
					if game not in GAMES: return false
			"favourite":
				if m[k] not in GAMES: return false
			"confidence":
				if not PetState.valid_count(m[k]) or m[k]>2: return false
			"left","before_ball","asleep","shortcut","leaf_seen","imitated":
				if not m[k] is bool: return false
			"window","rug","hello","paw","nap","rounds","garden","tunnel","detective","music":
				if not PetState.valid_count(m[k]) or m[k] > 12: return false
			"rhythm":
				if not m[k] is String or m[k].length() < 2 or m[k].length() > 4: return false
				for key in m[k]:
					if key not in ["p","b"]: return false
			"pictures":
				if not m[k] is Array or m[k].size()>MOMENTS.size(): return false
				for key in m[k]:
					if key not in MOMENTS or m[k].count(key)>1: return false
			_: return false
	return true

static func of(p: PetState) -> Dictionary:
	return p.social.get("bobik",{})

static func ensure(p: PetState) -> Dictionary:
	if not p.social.has("bobik"):
		p.social.bobik = {"first":"bobik","before_ball":true,"spot":"rug","wait":false}
	return p.social.bobik

static func note(p: PetState, key: String) -> void:
	var m := ensure(p)
	m[key] = mini(12,int(m.get(key,0))+1)
	if key in ["window","rug"]:
		var other := "window" if key=="rug" else "rug"
		# A single sighting cannot overwrite a favourite or a legacy spot.
		if m[key]>=2 and m[key]>m.get(other,0): m.spot=key
		if m[key]==12 and m.get(other,0)>0: m[other]=int(m[other])-1

static func offer(p: PetState, who: String) -> void:
	var m := ensure(p)
	if m.get("before_ball",false):
		m.first=who
		m.erase("before_ball")
	m.last=who
	m.erase("reply")

static func answer(p: PetState, how: String) -> void:
	var m := ensure(p)
	m.reply=how
	m.erase("left")
	if how=="player": m.wait=true
	m.confidence=mini(2,int(m.get("confidence",0))+1)
	note(p,"rounds")
	note(p,"rug")

static func familiar(p: PetState) -> bool:
	var m:=of(p)
	return m.get("confidence",0)>=2

# A sleeping pet may be reloaded many times without waking up.
static func share_nap(p: PetState) -> bool:
	var m:=ensure(p)
	if m.get("asleep",false): return false
	m.asleep=true
	note(p,"nap")
	return true

# Build 92 recorded approaches but no sleep marker. If upgrading during
# sleep, keep that count until the first wake. Never infer a new meeting.
static func restore_sleep(p: PetState) -> void:
	var m:=of(p)
	if m.get("nap",0)>0 and not m.has("asleep"): m.asleep=p.resting

static func wake(p: PetState) -> void:
	var m:=of(p)
	if m.has("asleep"): m.asleep=false

static func set_story(p: PetState, stage: String) -> void:
	if stage.is_empty(): of(p).erase("story")
	elif stage in STORIES: ensure(p).story=stage

static func leaders(m: Dictionary) -> Array:
	var choices: Array=[]
	var best:=0
	for key in GAMES:
		var times:=int(m.recent.count(key)) if m.has("recent") else int(m.get(key,0))
		if times>best:
			choices.clear()
			best=times
		if times>0 and times==best: choices.append(key)
	return choices

static func favourite(p: PetState, turn:=0) -> String:
	var m:=of(p)
	var top:=leaders(m)
	if top.is_empty(): return ""
	if m.get("favourite","") in top: return m.favourite
	return top[posmod(turn,top.size())]

static func remember_choice(p: PetState, game: String) -> void:
	var m:=ensure(p)
	if not m.has("recent"): m.recent=[]
	m.recent.append(game)
	if m.recent.size()>RECENT: m.recent.pop_front()
	var top:=leaders(m)
	if top.size()==1: m.favourite=top[0]
	elif not m.get("favourite","") in top: m.erase("favourite")

static func finish(s: GameSession, game: String, rhythm: String, first_choice:=true, duet:=false) -> bool:
	if game not in GAMES or not s.active or s.suspended or not s.writable or s.is_sleeping() or not CareEpisode.priority(s.pet).is_empty(): return false
	var previous := of(s.pet).duplicate(true)
	var m := ensure(s.pet)
	if game=="music" and not duet: m.rhythm=rhythm
	if valid(m):
		if first_choice: remember_choice(s.pet,game)
		note(s.pet,game)
		if game=="tunnel": note(s.pet,"rug")
		if s.flush(): return true
	if previous.is_empty(): s.pet.social.erase("bobik")
	else: s.pet.social.bobik=previous
	return false

static func approach(p: PetState) -> String:
	var t := Growth.values(p)
	if t.empathy>maxi(t.independent,t.playful): return "gentle"
	if t.independent>=t.playful: return "bring"
	return "feint"

static func invites(p: PetState, roll: float) -> bool:
	var m := of(p)
	if m.is_empty() or m.get("left",false): return false
	var t := Growth.values(p)
	var chance := 0.14+float(t.confident+t.independent)/370.0
	chance += 0.26 if m.get("last")=="bobik" else -0.15
	return roll<clampf(chance,0.12,0.88)
