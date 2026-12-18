extends RefCounted

# A small, optional extension of the existing v19 companion record. It is
# independent of the four neighbourhood dogs, rewards and needs.
const GAMES := ["tunnel","detective","music"]
const MOMENTS := ["ball","hello","nap","window","paw","garden","tunnel","detective","music"]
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
			"left","before_ball":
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
	note(p,"rounds")
	note(p,"rug")

static func favourite(p: PetState) -> String:
	var name := ""
	var best := 0
	for key in GAMES:
		var times := int(of(p).get(key,0))
		if times>best:
			name=key
			best=times
	return name

static func finish(s: GameSession, game: String, rhythm: String) -> bool:
	if game not in GAMES or not s.active or s.suspended or not s.writable or s.is_sleeping() or not CareEpisode.priority(s.pet).is_empty(): return false
	var previous := of(s.pet).duplicate(true)
	var m := ensure(s.pet)
	if game=="music": m.rhythm=rhythm
	if valid(m):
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
