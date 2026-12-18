extends RefCounted

# A moving window of actual choices, independent of the six earned traits.
# No clock ticks or missed invitations can change these preferences.
const LIMIT := 24
const STYLES := {
	"explore": ["Odkrywczyni", "Chętnie podąża za tropem i sprawdza nowe miejsca.", "trail", "sniff"],
	"lead": ["Liderka", "Lubi pokazywać innym, co robić dalej.", "tap", "play_bow"],
	"care": ["Opiekunka", "Często czeka na przyjaciół i pomaga im w zabawie.", "gift", "give_paw"],
	"joke": ["Psotnica", "Najchętniej zaczyna gonitwę lub coś chowa.", "hide", "roll"],
	"sport": ["Sportsmenka", "Chętnie wraca na tor i powtarza ćwiczenia.", "trick", "spin"],
	"close": ["Przytulanka", "Często wybiera spokojne chwile blisko innych.", "rest", "petted_stand"]
}
const PLAY := {
	"explore": ["dig","trail","mail"], "lead": ["mirror","dance","relay"],
	"care": ["relay","mirror","roam"], "joke": ["seek","chase","rope"],
	"sport": ["baton","race","disc"], "close": ["roam","dance","mirror"]
}
const TO_STYLE := {
	"cups":"explore","cups2":"explore","cuddle":"close","ball":"lead","training":"sport",
	"tug":"joke","tag":"joke","frisbee":"sport","bubbles":"joke","freestyle":"lead",
	"yard_course":"sport","timed_course":"sport","leaves":"joke","socks":"joke",
	"waterjet":"joke","sneak":"explore","balloon":"sport","detect":"explore","fort":"lead","coach":"care"
}
const SHOW := {"spin":"spin","roll":"roll","paw":"give_paw","bow":"play_bow","sit":"sit_down","lie":"lie_down","bark":"bark_stand"}

static func valid(values: Variant) -> bool:
	if not values is Array or values.size() > LIMIT: return false
	for entry in values:
		if not entry is Dictionary or entry.size() != (4 if entry.has("other") else 3) or entry.get("style") not in STYLES: return false
		if entry.has("other"):
			if entry.other not in ["figa","bruno","mika","luna"] or entry.get("friend") not in ["figa","bruno","mika","luna"] or entry.other == entry.friend: return false
		if entry.get("friend") not in ["","figa","bruno","mika","luna","cat","post","gardener","butterfly","bird"]: return false
		if not PetState.valid_count(entry.get("day")): return false
	return true

static func note(p: PetState, style: String, who: String, day: int, other := "") -> void:
	if style not in STYLES or day < 0 or day > PetState.MAX_EVENT_COUNT: return
	var events: Array = p.social.get("style", [])
	var entry := {"day":day,"style":style,"friend":who}
	if not other.is_empty(): entry.other = other
	# A marathon of the same activity cannot erase a long-standing preference.
	if events.count(entry) >= 2: return
	events.push_front(entry)
	if events.size() > LIMIT: events.pop_back()
	p.social.style = events

static func favorites(p: PetState, who := "") -> Array:
	var scores := {}
	var days := {}
	for e in p.social.get("style", []):
		var k: String = e.style
		if not days.has(k): days[k] = []
		if e.day not in days[k]: days[k].append(e.day)
		scores[k] = int(scores.get(k, 0)) + (2 if not who.is_empty() and (e.friend == who or e.get("other","") == who) else 1)
	var order := scores.keys()
	order.sort_custom(func(a,b): return scores[a] > scores[b])
	var out := []
	for k in order:
		if scores[k] >= 3 and days[k].size() >= 2: out.append(k)
		if out.size() == 2: break
	return out

static func dominant(p: PetState, who := "") -> String:
	var keys := favorites(p,who)
	return "" if keys.is_empty() else keys[0]

static func profile(p: PetState) -> Array[String]:
	var lines: Array[String] = []
	for key in favorites(p):
		lines.append(STYLES[key][0] + " · " + STYLES[key][1])
	return lines

static func greeting(style: String) -> Dictionary:
	return {"clip":STYLES[style][3], "text":{
		"explore":"O, jesteś! Sprawdzimy, co słychać na dworze?",
		"lead":"Chodź, coś Ci pokażę!", "care":"Dobrze, że jesteś. Łapka na powitanie!",
		"joke":"Zgadniesz, co chcę dziś schować?", "sport":"Patrz, jaki obrót!",
		"close":"Już jesteś! Przytulisz mnie na chwilę?"}[style]}

static func best_trick(p: PetState) -> String:
	var best := ""
	for k in SHOW:
		if p.skills[k].mastery < 75: continue
		if best.is_empty() or p.skills[k].successes > p.skills[best].successes: best = k
	return best

static func choose_game(p: PetState, who: String, last: String, turn: int, suggestion := false) -> String:
	var style := dominant(p, who)
	var choices: Array = PLAY.get(style, {"figa":["relay","baton","race"],"bruno":["dig","trail","seek"],"luna":["roam","mirror","dance"],"mika":["mirror","roam","relay"]}.get(who,[])).duplicate()
	if choices.is_empty(): return "meet"
	if p.life.mood == "curious" and "dig" not in choices: choices.push_front("dig")
	if suggestion or turn % 3 != 0: choices.erase(last)
	elif last in choices: return last
	return choices[posmod(turn,choices.size())]
