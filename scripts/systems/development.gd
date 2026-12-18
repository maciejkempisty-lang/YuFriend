extends RefCounted

# Small, optional v19 extension. The decision log rolls over, earned skills and
# the first shared events do not. No updates for elapsed time or ignored offers.
const Style := preload("res://scripts/systems/character_style.gd")
const PLAY := ["waterjet","sneak","balloon","detect","fort","coach"]
const GAMES := {
	"waterjet":"Wodne szaleństwo", "sneak":"Cicho, skradaj się!", "balloon":"Balonowa drużyna",
	"detect":"Detektywi zapachów", "fort":"Budujemy bazę", "coach":"Gloria trenerką",
	"party":"Swobodnie w czwórkę", "custom":"Własny tor", "neighbors":"Przy płocie"
}
const TALENTS := {
	"nose":["Wyjątkowy nos","Wyczuwa następny ślad.","Odszukaj trop."],
	"reflex":["Refleks","Ratuje jedno niecelne podanie.","Traf do partnera."],
	"kind":["Wrażliwość","Rozpoznaje, czego potrzebuje przyjaciel.","Zaczekaj lub pomóż."],
	"rhythm":["Wyczucie rytmu","Zaczyna utwór w orkiestrze.","Powtórz rytm."],
	"memory":["Dobra pamięć","Przypomina następny ruch.","Zapamiętaj pokaz."],
	"leader":["Urodzona liderka","Organizuje zabawę i prowadzi grupę.","Poprowadź lub naucz."]
}
# Observation, preference, growing trait, talent exercised.
const DEEDS := {
	"wait":["Zaczekała na swoją kolej.","care","empathy","kind"],
	"help":["Pomogła przyjacielowi wrócić do zabawy.","care","empathy","kind"],
	"share":["Oddała zabawkę i zaprosiła do wspólnej zabawy.","care","empathy","kind"],
	"slow":["Dostosowała tempo do przyjaciela.","close","empathy","kind"],
	"retry":["Po pomyłce spojrzała na Ciebie i spróbowała ponownie.","sport","persistent",""],
	"lead":["Pokazała pozostałym, jak zacząć zabawę.","lead","confident","leader"],
	"teach":["Pokazała Mice sztuczkę i pozwoliła jej spróbować.","lead","confident","leader"],
	"new":["Spróbowała własnego sposobu.","explore","independent",""],
	"trail":["Odnalazła ukryty trop.","explore","independent","nose"],
	"pass":["Posłała piłkę prosto do przyjaciela.","sport","confident","reflex"],
	"beat":["Wystukała rytm z przyjaciółmi.","joke","playful","rhythm"],
	"copy":["Zapamiętała kolejność ruchów.","lead","persistent","memory"],
	"mischief":["Sama wymyśliła, gdzie schować piłkę.","joke","playful",""],
	"brave":["Odważyła się spróbować trudniejszej drogi.","sport","brave",""],
	"rest":["Ułożyła się obok przyjaciela w trawie.","close","empathy","kind"],
	"cheer":["Podzieliła się radością z przyjaciółmi.","joke","playful",""]
}
const DOGS := ["figa","bruno","luna","mika"]
const PEOPLE := ["post","gardener","cat","bird","butterfly"]
const MIKA := ["Wygląda zza płotu.", "Odważyła się podejść.", "Przynosi swoją pierwszą zabawkę.", "Umie już powtórzyć gest.", "Pokonała przeszkodę!", "Sama zaprasza przyjaciół."]
const LOG_LIMIT := 12
const COURSE := {"hurdle":"Płotek","tube":"Tunel","cone":"Pachołek","ring":"Obręcz","slalom":"Slalom","mat":"Mata","stand":"Podest"}
const NO_GAME := ["meet","story","outing","ritual","lesson","plant","neighbors"]
const OLD := ["relay","mirror","trail","race","seek","rope","baton","dig","disc","chase","dance","mail","triangle","scouts","course","blanket","band","picnic","pack","roam"]

static func valid_course(items: Variant) -> bool:
	if not items is Array or items.size() < 1 or items.size() > 9: return false
	var seen := []
	for it in items:
		if not it is Dictionary or it.size() != 2 or it.get("type") not in COURSE: return false
		if not PetState.valid_count(it.get("cell")) or it.cell > 8 or it.cell in seen: return false
		seen.append(it.cell)
	return true

static func valid(d: Variant) -> bool:
	if not d is Dictionary: return false
	for k in d:
		if k not in ["talents","log","friends","courses","mentor"]: return false
	for k in ["talents","friends","courses"]:
		if not d.get(k,{}) is Dictionary: return false
	if not PetState.valid_count(d.get("mentor",0)) or d.get("mentor",0) >= MIKA.size(): return false
	for k in d.get("talents",{}):
		if k not in TALENTS or not PetState.valid_count(d.talents[k]) or d.talents[k] > 3: return false
	if not d.get("log",[]) is Array or d.get("log",[]).size() > LOG_LIMIT: return false
	for e in d.get("log",[]):
		if not e is Dictionary or e.size() != 2 or e.get("deed") not in DEEDS or not PetState.valid_count(e.get("day")): return false
	for who in d.get("friends",{}):
		var m: Variant = d.friends[who]
		if (who not in DOGS and who not in PEOPLE) or not m is Dictionary: return false
		if not PetState.valid_count(m.get("first")) or not m.get("played",{}) is Dictionary: return false
		for k in m:
			if k in ["first","played"]: continue
			if k not in ["help","win","adventure","greeting","care"] or not PetState.valid_count(m[k]): return false
		for key in m.get("played",{}):
			if key not in OLD and key not in GAMES: return false
			if not PetState.valid_count(m.played[key]): return false
	for slot in d.get("courses",{}):
		var c: Variant = d.courses[slot]
		if slot not in ["0","1","2"] or not c is Dictionary or c.size()!=2: return false
		if not c.get("name") is String or c.name.strip_edges().is_empty() or c.name.length()>18 or "\n" in c.name: return false
		if not valid_course(c.get("items")): return false
	return true

static func restore(d: Dictionary) -> void:
	if d.has("mentor"): d.mentor = int(d.mentor)
	for k in d.get("talents",{}): d.talents[k] = int(d.talents[k])
	for e in d.get("log",[]): e.day = int(e.day)
	for m in d.get("friends",{}).values():
		for k in m:
			if k != "played": m[k] = int(m[k])
		for key in m.get("played",{}): m.played[key] = int(m.played[key])
	for c in d.get("courses",{}).values():
		for it in c.items: it.cell = int(it.cell)

static func data(p: PetState) -> Dictionary:
	return p.social.get("development",{})

static func has(p: PetState, key: String) -> bool:
	return data(p).get("talents",{}).get(key,0) == 3

static func recent(p: PetState, key: String) -> bool:
	for e in data(p).get("log",[]).slice(0,4):
		if e.deed == key: return true
	return false

static func journal(p: PetState) -> String:
	var lines := ["\nTalenty"]
	for k in TALENTS:
		var t: Array = TALENTS[k]
		lines.append(t[0] + " · " + (t[1] if has(p,k) else t[2]))
	var seen := []
	for e in data(p).get("log",[]):
		if e.deed in seen: continue
		if seen.is_empty(): lines.append("\nZauważone zachowania")
		lines.append("• " + DEEDS[e.deed][0])
		seen.append(e.deed)
		if seen.size() == 5: break
	return "\n".join(lines)

# A talent earns at most one mark per completed encounter.
static func observe(p: PetState, day: int, choices: Array, who := "", other := "", note_style := true) -> Array:
	var d := data(p)
	var earned := []
	var traits := []
	var seen := []
	for k in choices:
		if k not in DEEDS or k in seen: continue
		var row: Array = DEEDS[k]
		if seen.is_empty() and note_style: Style.note(p,row[1],who,day,other)
		seen.append(k)
		if not d.has("log"): d.log = []
		d.log.push_front({"day":day,"deed":k})
		if d.log.size() > LOG_LIMIT: d.log.pop_back()
		if row[2] not in traits: traits.append(row[2])
		var id: String = row[3]
		if id.is_empty() or id in earned: continue
		earned.append(id)
		if not d.has("talents"): d.talents = {}
		d.talents[id] = mini(3,int(d.talents.get(id,0))+1)
		if d.talents[id] == 3: p.remember("talent_"+id,TALENTS[id][0],TALENTS[id][1])
	if not seen.is_empty(): p.social.development = d
	return traits

static func mentor(p: PetState) -> int:
	return int(data(p).get("mentor",0))

static func memory(p: PetState, who: String) -> Dictionary:
	return data(p).get("friends",{}).get(who,{})

static func met(p: PetState, who: String, day: int) -> void:
	if not memory(p,who).is_empty(): return
	var first := day
	for old in VisitorMemory.days(p,who): first = mini(first,old)
	for entry in p.journal:
		if entry.key=="visitor_"+who+"_met" and entry.at > 0:
			first = mini(first,PersonalitySystem.day_of(entry.at+Time.get_time_zone_from_system().bias*60))
	for e in p.social.get("growth",{}).get("album",[]):
		if e.guest == who: first = mini(first,int(e.day))
	var d := data(p)
	if not d.has("friends"): d.friends = {}
	d.friends[who] = {"first":maxi(0, first)}
	p.social.development = d

static func meeting(p: PetState, who: String, day: int, game: String) -> void:
	met(p,who,day)
	var d := data(p)
	var m: Dictionary = d.friends[who]
	if game in ["outing","story"] and not m.has("adventure"): m.adventure = day
	if game in ["meet","ritual"] and not m.has("greeting"): m.greeting = day
	if game not in NO_GAME:
		if not m.has("played"): m.played = {}
		m.played[game] = mini(PetState.MAX_EVENT_COUNT,int(m.played.get(game,0))+1)
	if who == "mika" and mentor(p) == 0: d.mentor = 1
	p.social.development = d

static func remember_round(p: PetState, who: String, day: int, game: String, choices: Array, won: bool, group: bool) -> void:
	var m := memory(p,who)
	if m.is_empty(): return
	if won and not m.has("win"): m.win = day
	if "help" in choices and not m.has("help"): m.help = day
	if "slow" in choices or "share" in choices or "help" in choices: m.care = day
	if who != "mika": return
	var stage := mentor(p)
	match stage:
		1:
			if game in ["outing","roam","relay","fort","party","balloon","pack","coach"]: stage = 2
		2:
			if game in ["coach","mirror","lesson","ritual"] or "teach" in choices: stage = 3
		3:
			if game in ["custom","course","baton","race","waterjet"] or "brave" in choices: stage = 4
		4:
			if group: stage = 5
	if stage > mentor(p):
		p.social.development.mentor = stage
		p.remember("mika_"+str(stage),"Mika · krok po kroku",MIKA[stage])

static func favorite(p: PetState, who: String) -> String:
	var played: Dictionary = memory(p,who).get("played",{})
	var best := ""
	for k in played:
		if played[k] > played.get(best,0): best = k
	return best

static func save_course(p: PetState, slot: int, label: String, items: Array) -> bool:
	if slot < 0 or slot > 2 or not valid_course(items): return false
	label = label.strip_edges().replace("\n"," ").left(18)
	if label.is_empty(): label = "Tor %d" % [slot+1]
	var d := data(p)
	if not d.has("courses"): d.courses = {}
	d.courses[str(slot)] = {"name":label,"items":items.duplicate(true)}
	p.social.development = d
	return true
