extends RefCounted

# A friend keeps an important gesture and the most recent ending even after
# the short activity feed has rolled over. Both endings remain in the journal.
const STYLE := preload("res://scripts/systems/character_style.gd")
const DOGS := ["figa","bruno","luna","mika"]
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
const EPISODES := {
	"arrival":{"who":"mika","title":"Nowa na podwórku","first":"hold","ask":"Mika zerka zza furtki. Jak ją powitamy?",
		"paths":[["Siadam obok",["sit","hold","paw"],"Mika podeszła i oparła łapkę o moją.","close"],
			["Toczę piłkę",["return","hold","catch"],"Mika złapała piłkę. Teraz sama ją przynosi!","care"]]},
	"lesson":{"who":"mika","title":"Pierwsza lekcja","first":"bow","ask":"Mika chce się czegoś nauczyć. Co jej pokażemy?",
		"paths":[["Daj łapkę",["sit","paw","paw"],"Mika wita się teraz łapką.","lead"],
			["Mały płotek",["hold","jump","jump"],"Mika sama ruszyła na tor!","sport"]]},
	"lost":{"who":"bruno","title":"Kto zgubił zabawkę?","first":"track","ask":"W trawie leży kłębek. Bruno czuje też zapach paczki.",
		"paths":[["Do kota",["track","dig","return"],"Kot odzyskał kłębek i zaprosił nas do turlania.","care"],
			["Do furtki",["parcel","door","open"],"W paczce był drugi kłębek! Bruno zapamiętał schowek.","explore"]]},
	"roles":{"who":"figa","title":"Dzień zamiany ról","first":"pass","ask":"Figa oddaje prowadzenie. Co teraz?",
		"paths":[["Prowadzę",["route","jump","pass"],"Poprowadziłam Figę. Teraz czeka na mój znak.","lead"],
			["Zmieniamy się",["hold","pass","catch"],"Figa odkryła, jak przyjemnie podawać na zmianę.","care"]]},
	"surprise":{"who":"luna","title":"Przyjęcie niespodzianka","first":"parcel","ask":"Luna znalazła paczkę. Co przygotujemy dla przyjaciół?",
		"paths":[["Prezent",["door","open","return"],"Luna rozdała piłki. Zaczęło się wielkie turlanie!","joke"],
			["Cichy piknik",["track","sit","lie"],"Znalazłyśmy cichy zakątek. Luna chętnie tam wraca.","close"]]}
}
const FOLLOW := {
	"arrival":["roam","relay"],"lesson":["mirror","baton"],"lost":["trail","dig"],
	"roles":["race","relay"],"surprise":["relay","roam"]
}

static func tale(key: String) -> Dictionary:
	return EPISODES.get(key,TALES.get(key,{}))

static func latest(p: PetState, who: String) -> String:
	return p.social.get("friends_memory",{}).get("latest",{}).get(who,"")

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
		if k not in ["paths","gestures","garden","latest"] or not data[k] is Dictionary: return false
	for k in data.get("paths",{}):
		if tale(k).is_empty() or not PetState.valid_count(data.paths[k]) or data.paths[k] > 1: return false
	for who in data.get("latest",{}):
		var id: Variant = data.latest[who]
		if id not in EPISODES or EPISODES[id].who != who or not data.get("paths",{}).has(id): return false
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
	if memory == "help": return {"mika":"Mika pamięta, jak jej pomogłaś. Próbuje sama!","bruno":"Bruno pamięta pomoc. Dziś sam wskaże trop.","figa":"Figa pamięta pomoc i zwalnia przy przeszkodach.","luna":"Luna pamięta pomoc. Poczeka na Twój ruch."}[who]
	if who == "figa" and memory == "turn": return "Figa pamięta swoją kolej. Teraz sama oddaje Ci piłkę."
	if memory == "present": return "Figa przynosi piłkę z paczki!" if who == "figa" else "Bruno chce pokazać, gdzie schował prezent."
	if memory == "rest" and who == "luna": return "Luna znów czeka na Ciebie w cieniu."
	var id := latest(p,who)
	if not id.is_empty(): return EPISODES[id].paths[path(p,id)][2]
	return text

static func offer(p: PetState, who: String) -> String:
	var end := path(p,who)
	var memory := gesture(p,who)
	if who == "figa" and memory in ["turn","present"]: return "relay"
	if who == "bruno" and memory in ["help","present"]: return "trail"
	if memory == "help": return "baton" if who == "figa" else "mirror"
	if memory == "rest" and who == "luna": return "roam"
	var id := latest(p,who)
	if not id.is_empty(): return FOLLOW[id][path(p,id)]
	if end >= 0 and who in OFFERS: return OFFERS[who][end]
	return ""

static func finish(p: PetState, who: String, branch: int, day: int) -> String:
	var d: Dictionary = p.social.get("friends_memory",{})
	if not d.has("paths"): d.paths = {}
	d.paths[who] = branch
	var friend: String = tale(who).get("who",who)
	if who in EPISODES:
		if not d.has("latest"): d.latest = {}
		d.latest[friend] = who
	elif d.has("latest"): d.latest.erase(who)
	p.social.friends_memory = d
	var ending: Array = tale(who).paths[branch]
	var title: String = tale(who).title
	p.remember("ending_%s_%d" % [who,branch],title + " · " + ending[0],ending[2])
	STYLE.note(p,ending[3],friend,day)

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
