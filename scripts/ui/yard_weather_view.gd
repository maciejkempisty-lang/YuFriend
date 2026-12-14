class_name YardWeatherView
extends Node2D

var kind := "sun"
var night := false
var animate := true
var clock := 0.0

func _process(delta: float) -> void:
	if not visible or not animate or (kind == "sun" and not night): return
	clock += delta
	queue_redraw()

func pixel(point: Vector2, extent: Vector2, tint: Color) -> void:
	draw_rect(Rect2((point / 3).round() * 3, extent), tint)

func _draw() -> void:
	# The sky, moon and distant clouds already belong to the panorama.
	# Rain, reflections and a few fireflies are a separate non-interactive layer.
	if kind == "rain":
		draw_rect(Rect2(0, -2400, RoomLayout.SIZE.x, 3360), Color(0.15, 0.23, 0.36, 0.24))
		for i in 76:
			var x := fposmod(i * 97 - clock * 24, RoomLayout.SIZE.x)
			var y := -126 + fposmod(i * 53 + clock * 150, 594)
			pixel(Vector2(x, y), Vector2(3, 9), Color(0.72, 0.86, 0.94, 0.60))
		return
	if night:
		for i in 12:
			var x := 66.0 + i * 120 + sin(clock * 0.6 + i) * 18
			if x > 510 and x < 930: continue
			var y := 144 + (i * 43) % 126 + cos(clock + i) * 12
			var glow := 0.56 + 0.4 * sin(clock * 1.8 + i)
			pixel(Vector2(x - 6, y - 6), Vector2(15, 15), Color(1.0, 0.84, 0.47, 0.15 * glow))
			pixel(Vector2(x, y), Vector2(3, 3), Color(1.0, 0.95, 0.63, glow))
	elif kind == "after_rain":
		for i in 5:
			var sheen := 0.6 + 0.4 * sin(clock * 2.0 + i)
			pixel(Vector2(474 + i * 3, 302 - i * 3), Vector2(3, 3), Color(0.85, 0.93, 0.89, sheen))
