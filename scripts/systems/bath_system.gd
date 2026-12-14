class_name BathSystem
extends RefCounted

const LABELS := ["Namydl", "Spłucz", "Wytrzyj"]
const REQUIRED_DISTANCE := 60.0
var stage := 0
var coverage := [0.0, 0.0, 0.0]
var pointer := -2
var previous := Vector2.ZERO
var settled := false
var active := false

func start() -> void:
	stage = 0
	coverage = [0.0, 0.0, 0.0]
	pointer = -2
	settled = false
	active = true

func press(point: Vector2, id: int) -> void:
	if not active or stage >= 3 or pointer != -2: return
	pointer = id
	previous = point

func move(point: Vector2, id: int, zone: int) -> void:
	if not active or stage >= 3 or id != pointer: return
	var distance := point.distance_to(previous)
	# Small steps accumulate on fast touchscreens. Staying within the same
	# three-point radius, leaving the coat or jumping cannot wash a patch.
	if zone < 0 or zone > 2 or distance > 70:
		previous = point
		return
	if distance < 3: return
	previous = point
	coverage[zone] = minf(REQUIRED_DISTANCE, coverage[zone] + minf(distance, 16))

func fraction(zone: int) -> float:
	return coverage[zone] / REQUIRED_DISTANCE

func covered() -> bool:
	return coverage.min() >= REQUIRED_DISTANCE

func release(id: int, canceled: bool = false) -> bool:
	if pointer != id: return false
	pointer = -2
	if canceled or not active or stage >= 3: return false
	if not covered(): return false
	stage += 1
	coverage = [0.0, 0.0, 0.0]
	return true

func cancel() -> void:
	active = false
	pointer = -2
