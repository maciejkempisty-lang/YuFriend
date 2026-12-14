class_name CuddleSystem
extends RefCounted

# Distance in control points, independent of event rate, direction and gesture speed.
const HAPPY_DISTANCE := 32.0
const PURR_INTERVAL := 0.9
# The first two values match WellbeingSystem.favorite() in existing saves.
const EAR := 0
const CHIN := 1
const BODY := 2
const FAVORITE_DISTANCE := 8.0
var phase := "idle"
var distance := 0.0
var favorite := 0
var settled := false
var feedback := ""
var reaction := "idle_lie"
var purr_left := 0.0
var favorite_distance := 0.0
var favorite_hit: bool:
	get: return favorite_distance >= FAVORITE_DISTANCE

func start(spot: int) -> void:
	phase = "stroke"
	distance = 0.0
	favorite = spot
	settled = false
	feedback = "Pogłaszcz mnie tam, gdzie chcesz."
	reaction = "idle_lie"
	purr_left = 0.0
	release()

func running() -> bool:
	return phase == "stroke"

func advance(seconds: float) -> void:
	purr_left = maxf(0, purr_left - seconds)

func stroke(length: float, spot: int = BODY) -> bool:
	if phase == "idle" or not is_finite(length) or length <= 0: return false
	distance = minf(HAPPY_DISTANCE, distance + length)
	if distance >= HAPPY_DISTANCE: phase = "result"
	if spot == favorite:
		favorite_distance += length
	match spot:
		EAR:
			reaction = "petted_stand"
			feedback = "Mrrr… za uszkiem!"
		CHIN:
			reaction = "chin_lift"
			feedback = "O tak, pod brodą!"
		_:
			reaction = "tail_wag_stand" if phase == "result" else "petted_stand"
			feedback = "Ale mi dobrze!" if phase == "result" else "Mrrr… jak mi dobrze."
	if favorite_hit and spot == favorite:
		feedback = "Tu lubię najbardziej! " + ["Za uszkiem.", "Pod brodą."][favorite]
	if purr_left > 0: return false
	purr_left = PURR_INTERVAL
	return true

func release() -> void:
	favorite_distance = 0.0

func cancel() -> void:
	phase = "idle"
	release()
