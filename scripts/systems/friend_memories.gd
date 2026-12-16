extends RefCounted

# A friend keeps an important gesture and the most recent ending even after
# the short activity feed has rolled over. Both endings remain in the journal.
const STYLE := preload("res://scripts/systems/character_style.gd")
const DOGS := ["figa","bruno","luna"]
const FLOWERS := ["Tulipan","Malwa","Len"]
const TALES := {
	"figa": {
		"title":"Wielki rewanż Figi", "first":"bow", "ask":"Figa ustawiła płotki. Ścigacie się czy skaczecie razem?",
		"paths":[["Wyścig",["route","under","route"],"Na mecie Figa od razu poprosiła o rewanż!","sport"],
			["Jeden zespół",["hold","jump","pass"],"Figa zaczekała przy belce. Skoczyłyśmy razem.","care"]]},
	"bruno": {
		"title":"Sekretna kryjówka Bruna", "first":"track", "ask":"Bruno znalazł schowek. Kto poprowadzi dalej?",
		"paths":[["Prowadzę",["track","dig","open"],"Bruno oddał mi prowadzenie. Znalazłam jego skarb!","lead"],
			["Idę za Brunem",["hold","track","dig"],"Bruno pokazał mi swoją leśną ścieżkę.","explore"]]},
	"luna": {
		"title":"Spokojny wieczór z Luną", "first":"sit", "ask":"Luna kładzie łapkę na piłce. Na co mamy ochotę?",
		"paths":[["Chwila ciszy",["hold","lie"],"Odpoczęłyśmy obok siebie w cieniu.","close"],
			["Powolne podania",["return","hold","catch"],"Luna zaufała mi i sama potoczyła piłkę.","care"]]},
	"cat": {
		"title":"Koci przyjaciel", "first":"hold", "ask":"Kot przyniósł kłębek. Co teraz?",
		"paths":[["Toczymy kłębek",["return","hold","return"],"Kot zaczął naszą własną zabawę kłębkiem.","joke"],
			["Zostaję obok",["sit","hold","lie"],"Kot ułożył się tuż obok mnie.","close"]]},
	"post": {
		"title":"Niespodzianka na podwórku", "first":"parcel", "ask":"Listonosz ma prezent dla przyjaciela. Komu go zaniesiemy?",
		"paths":[["Piłka dla Figi",["door","open","return"],"Figa ma nową piłkę i zaprasza do gry!","care"],
			["Skarb dla Bruna",["door","track","dig"],"Bruno odkrył prezent w swojej kryjówce.","explore"]]}
}
const REPLIES := {
	"figa":["Figa czeka na rewanż przy płotkach.","Figa zaprasza do wspólnej sztafety."],
	"bruno":["Bruno czeka, aż wskażesz drogę.","Bruno chce znów pokazać Ci trop."],
	"luna":["Luna zostawiła Ci miejsce w cieniu.","Luna przynosi piłkę do spokojnych podań."],
	"cat":["Kot sam turla kłębek pod Twoje łapy.","Kot przychodzi położyć się obok."],
	"post":["Listonosz powierza Ci kolejną paczkę dla Figi.","Listonosz zaprasza na poszukiwanie przesyłki dla Bruna."]
}
const OFFERS := {"figa":["race","baton"], "bruno":["dig","trail"], "luna":["roam","relay"]}

static func valid(data: Variant) -> bool:
	if not data is Dictionary: return false
	for k in data:
		if k not in ["paths","gestures","garden"] or not data[k] is Dictionary: return false
	for k in data.get("paths",{}):
		if k not in TALES or not PetState.valid_count(data.paths[k]) or data.paths[k] > 1: return false
	for k in data.get("gestures",{}):
		if k not in DOGS or data.gestures[k] not in ["help","turn","rest","present"]: return false
	if data.has("garden"):
		var g: Dictionary = data.garden
		if g.size() != 3 or not PetState.valid_count(g.get("day")): return false
		if not PetState.valid_count(g.get("seed")) or g.seed >= FLOWERS.size(): return false
		if not PetState.valid_count(g.get("stage")) or g.stage > 2: return false
	return true

static func restore(data: Dictionary) -> void:
	for key in data.get("paths",{}): data.paths[key] = int(data.paths[key])
	for key in data.get("garden",{}): data.garden[key] = int(data.garden[key])

static func path(p: PetState, who: String) -> int:
	return int(p.social.get("friends_memory",{}).get("paths",{}).get(who,-1))

static func gesture(p: PetState, who: String) -> String:
	return p.social.get("friends_memory",{}).get("gestures",{}).get(who,"")

static func keep(p: PetState, who: String, key: String) -> void:
	if who not in DOGS or key not in ["help","turn","rest","present"]: return
	var d: Dictionary = p.social.get("friends_memory",{})
	if not d.has("gestures"): d.gestures = {}
	d.gestures[who] = key
	p.social.friends_memory = d

static func reply(p: PetState, who: String) -> String:
	var end := path(p,who)
	var memory := gesture(p,who)
	var text := ""
	if end >= 0: text = REPLIES[who][end]
	if memory == "help": return {"bruno":"Bruno pamięta pomoc. Dziś sam wskaże trop.","figa":"Figa pamięta pomoc i zwalnia przy przeszkodach.","luna":"Luna pamięta pomoc. Poczeka na Twój ruch."}[who]
	if who == "figa" and memory == "turn": return "Figa pamięta swoją kolej. Teraz sama oddaje Ci piłkę."
	if memory == "present": return "Figa przynosi piłkę z paczki!" if who == "figa" else "Bruno chce pokazać, gdzie schował prezent."
	if memory == "rest" and who == "luna": return "Luna znów czeka na Ciebie w cieniu."
	return text

static func offer(p: PetState, who: String) -> String:
	var end := path(p,who)
	var memory := gesture(p,who)
	if who == "figa" and memory in ["turn","present"]: return "relay"
	if who == "bruno" and memory in ["help","present"]: return "trail"
	if memory == "help": return "baton" if who == "figa" else "mirror"
	if memory == "rest" and who == "luna": return "roam"
	if end >= 0 and who in OFFERS: return OFFERS[who][end]
	return ""

static func finish(p: PetState, who: String, branch: int, day: int) -> String:
	var d: Dictionary = p.social.get("friends_memory",{})
	if not d.has("paths"): d.paths = {}
	d.paths[who] = branch
	p.social.friends_memory = d
	var ending: Array = TALES[who].paths[branch]
	var title: String = TALES[who].title
	p.remember("ending_%s_%d" % [who,branch],title + " · " + ending[0],ending[2])
	STYLE.note(p,ending[3],who,day)
	if who == "post": keep(p,"figa" if branch == 0 else "bruno","present")
	return ending[2]

static func garden(p: PetState) -> Dictionary:
	return p.social.get("friends_memory",{}).get("garden",{})

static func garden_text(p: PetState) -> String:
	var g := garden(p)
	if g.is_empty(): return "Wybierz roślinę i podlewaj ją podczas spotkań."
	return FLOWERS[g.seed] + " · " + ["kiełek","pierwsze listki","kwitnie!"][g.stage]

static func plant(p: PetState, seed: int, day: int) -> void:
	var d: Dictionary = p.social.get("friends_memory",{})
	var g := garden(p)
	if g.is_empty() or g.seed != seed:
		g = {"seed":seed,"day":day,"stage":0}
	elif day > g.day:
		g.day = day
		g.stage = mini(2,g.stage + 1)
	d.garden = g
	p.social.friends_memory = d
	if g.stage == 2: p.remember("garden_friend_" + str(seed),FLOWERS[seed],"Razem z ogrodniczką wyhodowaliśmy kwiat.")
