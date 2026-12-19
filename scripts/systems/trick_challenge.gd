extends RefCounted

# The illustrated guide, demo and touch scoring share the same rug coordinates.
# A completed gesture is separate from the optional three-star challenge.
const NAMES := {
	"roll": ["Łuk", "Fala", "Slalom"],
	"bow": ["Polana", "Ósemka", "Bryza"]
}
const FLOWER := Vector2(270,187)
const LANDING := 32.0
const TARGETS := [0.25,0.5,0.75]
const FINISH := 0.84
var route := 0
var mirrored := false
var from_right: bool:
	get: return (route==1)!=mirrored
var collected := [false,false,false]
var pointer := Vector2.ZERO
var progress := 0.0
var contact := Vector2.ZERO
var stars := 0

func reset() -> void:
	collected.fill(false)
	progress = 0.0
	pointer = track(0)
	stars = 0

func track(t: float) -> Vector2:
	var x := lerpf(52,348,1-t if from_right else t)
	var y := 278.0 - 20*sin(PI*t)
	if route==1: y = 266 - 25*sin(TAU*t)
	if route==2: y = 262 + 29*sin(3*PI*t)
	return Vector2(x,y)

func grab(at: Vector2) -> bool:
	if at.distance_to(track(0))>48: return false
	contact = at
	return true

# Sweep the whole touch segment, even when iOS sends only one drag before
# the touch ends outside the rug. A backtrack can pick up a missed star.
func drag(at: Vector2) -> void:
	var next := track(0)+at-contact
	if next.is_equal_approx(pointer): return
	var span := track(1).x-track(0).x
	progress = clampf((next.x-track(0).x)/span,0,1)
	for i in TARGETS.size():
		if collected[i]: continue
		var point := track(TARGETS[i])
		var near := Geometry2D.get_closest_point_to_segment(point,pointer,next)
		if near.distance_to(point) <= [26.0,22.0,19.0][route]:
			collected[i] = true
			stars += 1
	pointer = next

func flight_time() -> float:
	return [2.05,1.88,1.62][route]

# Both passes through the flower count. On the return leg the butterfly
# takes a different arc so waiting for another visit feels natural.
func flight(seconds: float) -> Vector2:
	var phase := fposmod(seconds/flight_time(),2.0)-1.0
	if route==1: phase *= 0.66+0.34*absf(phase)
	var u := absf(phase)
	var height := 114.0*smoothstep(0,0.94,u)
	var side := sin(phase*PI)
	var offset := 87.0*smoothstep(0.0,0.95,u)+side*19
	if route==1: offset = 79.0*sin(phase*TAU)*sin(u*PI)
	if route==2:
		offset = -101.0*smoothstep(0.0,0.85,u)+side*32
		height += 13.0*sin(3*PI*u)*sin(u*PI)
	return FLOWER+Vector2(offset,-height)

func score_bow(at: Vector2, seconds: float) -> int:
	if at.distance_to(FLOWER)>56: return 0
	var gap := flight(seconds).distance_to(FLOWER)
	if gap>LANDING: return 0
	if gap<=10: return 3
	return 2 if gap<=21 else 1
