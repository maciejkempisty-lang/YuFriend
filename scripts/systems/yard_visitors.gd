class_name YardVisitors
extends RefCounted

const Neighbors := preload("res://scripts/systems/neighborhood.gd")

# Runtime encounters are temporary; VisitorMemory stores bounded album milestones.
const SESSION_LIMIT := 3
const FIRST_WAIT := 15.0
const BETWEEN_VISITS := 75.0
const KINDS := ["bird", "butterfly", "cat"]
const LABELS := {"bird": "Ptak przy płocie", "butterfly": "Motyl przy płocie", "cat": "Kot sąsiada"}
const FENCE := Vector2(1010, 205)
const SAFE_SPOT := Vector2(810, 310)
var kind := ""
var phase := ""
var reaction := ""
var familiar := false
var invitation := ""
var offered := false

func posture() -> String:
	if phase == "together": return "joy"
	if kind == "mika": return "paw" if offered else "sit"
	if kind == "luna": return "lie"
	if kind == "bruno": return "sniff"
	if kind == "figa": return "bow" if not offered else "joy"
	return "stand"
var remaining := 0.0
var response_left := 0.0
var wait_left := FIRST_WAIT
var visits := 0

func begin_visit() -> void:
	visits = 0
	wait_left = FIRST_WAIT

func active() -> bool:
	return not kind.is_empty()

static func reaction_for(traits: Dictionary, guest: String, familiarity: int = 0) -> String:
	var comfort := clampi(familiarity, 0, VisitorMemory.LIMIT)
	var stimulus: float = {"bird": 0.8, "butterfly": 0.55, "cat": 1.0}.get(guest, 0.8)
	if float(traits.sensitivity) * stimulus - float(traits.sociability) * 0.2 - comfort * 0.11 > 0.52:
		return "wary" if comfort > 0 else "shy"
	# Young, excitable dogs can bark. Patience and recognition open up quieter greetings.
	if comfort > 0 or (traits.patience >= 0.5 and (guest in Neighbors.NEW or traits.sociability >= 0.6)):
		match guest:
			"mika": return "bow" if comfort >= 1 else "calm"
			"figa": return "bow" if comfort > 0 else "bark"
			"bruno": return "sniff" if comfort > 0 else "curious"
			"luna": return "lie" if comfort >= 2 else "calm"
			"gardener": return "sniff" if comfort >= 1 else "curious"
			"post": return "paw" if familiarity >= 4 else "sit"
			"cat":
				if traits.curiosity >= 0.5: return "lie" if comfort >= 3 else "wary"
			"bird":
				if traits.curiosity >= 0.5: return "listen" if comfort < 2 else "sit"
			"butterfly":
				if traits.curiosity >= 0.5: return "bow" if comfort >= 3 else "curious"
	if float(traits.curiosity) * 0.7 + float(traits.sociability) * 0.3 - float(traits.patience) * 0.25 > 0.55 + comfort * 0.04: return "bark"
	return "curious" if float(traits.curiosity) >= 0.5 else "calm"

func available(s: GameSession) -> bool:
	return not s.bobik_play and s.activity == "idle" and s.in_yard and s.writable and not s.suspended and not s.is_sleeping() and not s.busy() and not s.training_view_active and s.outdoor_commands.phase.is_empty() and float(s.pet.needs.energy) >= 35 and DailyRhythm.phase(s.pet, s._local_now()) != "night"

func start(s: GameSession, guest: String, scheduled := false) -> bool:
	if guest not in Neighbors.ALL or visits >= SESSION_LIMIT or not available(s): return false
	# Save the rotation together with the meeting, so restarting never starves
	# the third guest. Failed storage must not consume a visit or its turn.
	var was_known := VisitorMemory.known(s.pet, guest)
	var next := (KINDS.find(guest) + 1) % KINDS.size() if guest in KINDS else -1
	if not VisitorMemory.record(s, guest, false, next, scheduled): return false
	s._cancel_motion()
	s.invitation.clear()
	s._follow_target = Vector2.INF
	visits += 1
	kind = guest
	phase = "watch"
	familiar = was_known
	reaction = reaction_for(s.pet.traits, guest, Neighbors.level(s.pet, guest))
	var v := Neighbors.Growth.values(s.pet)
	var friendship := Neighbors.Growth.relation(s.pet, guest)
	if reaction == "shy" and v.brave >= 50: reaction = "wary"
	if reaction == "bark" and (s.pet.life.mood in ["calm", "sleepy"] or s.pet.fatigue >= 45): reaction = "calm"
	if reaction == "wary" and int(friendship.get("trust", 0)) >= 25: reaction = "sniff"
	if guest in Neighbors.DOGS and reaction not in ["shy","wary"] and (s.pet.fatigue >= 60 or s.pet.needs.energy < 40): reaction = "lie"
	offered = false
	invitation = ""
	if guest in Neighbors.DOGS and reaction not in ["shy", "wary"]:
		var suggested := Neighbors.Growth.preference(s.pet, guest)
		if suggested == "roam": invitation = "Odpoczniemy razem?"
		elif suggested == friendship.get("last", ""): invitation = "Rewanż? " + Neighbors.title(suggested)
		else: invitation = "Zaproszenie · " + Neighbors.title(suggested)
	var personal := Neighbors.Growth.Friends.reply(s.pet,guest)
	if not personal.is_empty() and reaction not in ["shy","wary","lie"] and s.pet.needs.energy >= 40 and s.pet.fatigue < 50:
		invitation = personal
	remaining = 30
	s.activity = "visitor"
	s.activity_left = 0
	s.pose = "stand"
	if reaction in ["shy", "curious"]:
		phase = "approach"
		s.destination_requested.emit(SAFE_SPOT if reaction == "shy" else Vector2(980, 310))
		s.clip_requested.emit("walk")
	else:
		s.clip_requested.emit({"bark":"bark_stand", "wary":"head_tilt_stand", "listen":"head_tilt_stand", "sniff":"sniff", "bow":"play_bow", "paw":"give_paw", "lie":"lie_down", "sit":"sit_down"}.get(reaction, "tail_wag_stand"))
	if guest in Neighbors.DOGS and s.attention_available and reaction not in ["shy","wary","lie"]:
		s.sound_requested.emit("voice_"+guest)
	if guest == "bird" and s.attention_available: s.sound_requested.emit("bird_call")
	s.say(hint())
	s.visitor_appeared.emit()
	s.changed.emit()
	return true

func hint() -> String:
	if not active(): return ""
	if phase == "recall": return "Wraca do Ciebie… spokojnie czekamy."
	if phase == "soothe": return "Spokojnie, jestem przy Tobie…"
	if phase == "greet": return "Spokojne powitanie. Dajemy sobie czas na poznanie."
	if phase == "together": return "Chwila razem przy płocie. Tak rośnie przyjaźń."
	if offered and not invitation.is_empty():
		if invitation.begins_with(Neighbors.NAMES[kind]) or kind == "cat": return invitation
		return Neighbors.NAMES[kind] + " · " + invitation
	if kind in Neighbors.NEW and reaction not in ["shy", "wary"]:
		return Neighbors.NAMES[kind] + (" · Znowu razem! " if familiar else " · ") + str({"mika": "Wygląda zza płotu.", "figa": "Zaprasza do piłki.", "bruno": "Złapał trop!", "luna": "Czeka w cieniu.", "post": "Paczka dla nas!", "gardener": "Przyniosła nasiona."}[kind])
	var text: String = {"bow":"Zaprasza ukłonem", "lie":"Kładzie się obok", "sit":"Siada spokojnie", "sniff":"Poznaje zapach", "listen":"Nasłuchuje", "paw":"Podaje łapę", "wary": "Zna ten zapach, obserwuje ostrożnie", "shy": "Cofa się niepewnie", "bark": "Szczeka z emocji", "curious": "Podchodzi zaciekawiona", "calm": "Spokojnie obserwuje"}[reaction]
	return "%s · %s%s" % [Neighbors.NAMES[kind], "Znowu razem! " if familiar else "", text]

func respond(s: GameSession, choice: String) -> bool:
	if not active() or phase in ["soothe", "recall", "greet", "together"] or choice not in ["soothe", "recall", "greet", "together"] or s.suspended or not s.writable: return false
	if choice == "together" and Neighbors.level(s.pet, kind) < 1:
		s.say("Najpierw spokojnie się przywitajmy. Wspólna chwila przyjdzie później.")
		return false
	# Cancel only presentation movement: the encounter remains alive until arrival.
	s.activity_cancelled.emit()
	phase = choice
	if choice == "recall":
		remaining = 30
		s.destination_requested.emit(SAFE_SPOT)
		s.clip_requested.emit("walk")
	else:
		response_left = 6.0 if choice == "together" else (3.0 if choice == "greet" else 2.5)
		remaining = maxf(remaining, response_left + 1)
		s.clip_requested.emit("head_tilt_stand" if reaction in ["shy", "wary"] else ("play_bow" if choice == "together" else "tail_wag_stand"))
	s.say(hint())
	s.changed.emit()
	return true

func arrived(s: GameSession) -> void:
	if phase == "recall":
		finish(s, "Już przy Tobie. Gość rusza dalej.", true)
	elif phase == "approach":
		phase = "watch"
		s.clip_requested.emit("head_tilt_stand" if reaction == "shy" else "sniff")

func advance(s: GameSession, delta: float) -> void:
	if active():
		if not s.in_yard or s.suspended or not s.writable or s.is_sleeping() or float(s.pet.needs.energy) < 28 or DailyRhythm.phase(s.pet, s._local_now()) == "night":
			finish(s, "Gość rusza dalej. Czas odpocząć.")
			return
		remaining -= delta
		if not offered and not invitation.is_empty() and phase == "watch" and remaining <= 24 and s.attention_available:
			offered = true
			s.say(hint())
			s.changed.emit()
		if phase in ["soothe", "greet", "together"]:
			response_left -= delta
			if response_left <= 0:
				finish(s, "Miło było pobyć razem. Do następnego spotkania!" if phase in ["greet", "together"] else "Spokojniej. Gość rusza dalej.", true)
				return
		if remaining <= 0: finish(s, "Gość rusza dalej. Znowu spokojne podwórko.")
		return
	if not s.friends_enabled: return
	# A spontaneous stroll counts as watching. Arrival still waits for idle,
	# preserving player actions, training, games and the sleep schedule.
	if visits >= SESSION_LIMIT or not s.attention_available or not s.in_yard or s.suspended or not s.writable or s.is_sleeping() or s.busy() or s.training_view_active or s.outdoor_commands.phase != "" or float(s.pet.needs.energy) < 35 or DailyRhythm.phase(s.pet, s._local_now()) == "night": return
	if s.activity not in ["idle", "walk"]: return
	wait_left = maxf(0, wait_left - delta)
	if wait_left == 0 and available(s):
		var guest := Neighbors.next_guest(s.pet, KINDS[int(s.pet.yard_routines.get("visitor_next", 0))])
		if not CareEpisode.kind(s.pet).is_empty(): return
		start(s, guest, true)

func cancel() -> void:
	if not active(): return
	kind = ""
	phase = ""
	reaction = ""
	remaining = 0
	response_left = 0
	wait_left = BETWEEN_VISITS

func finish(s: GameSession, message: String, peaceful: bool = false) -> void:
	if peaceful and active() and s.in_yard and not s.suspended and float(s.pet.needs.energy) >= 28 and DailyRhythm.phase(s.pet, s._local_now()) != "night":
		if VisitorMemory.record(s, kind, true): message += " Pamiątka czeka w Albumie."
		elif not s.save_ok: message += " Nie udało się zapisać pamiątki."
	cancel()
	s._cancel_motion()
	s.activity = "idle"
	s.activity_left = 0
	s.clip_requested.emit("idle")
	s.say(message)
	s.changed.emit()
