extends Node2D

@export var orbit_index: int = 0
@export var orbit_total: int = 1

var _age: float = 0.0


func _process(delta: float) -> void:
	_age += delta
	var angle := _age * 1.15 + float(orbit_index) * TAU / maxf(float(orbit_total), 1.0)
	var radius := 31.0 + sin(_age * 1.7 + float(orbit_index)) * 5.0
	position = Vector2(cos(angle) * radius, -18.0 + sin(angle) * radius * 0.62)
	queue_redraw()


func _draw() -> void:
	var pulse := 0.76 + 0.24 * sin(_age * 5.0 + float(orbit_index))
	draw_circle(Vector2.ZERO, 7.0 * pulse, Color("#fff1a8", 0.09))
	draw_circle(Vector2.ZERO, 4.0 * pulse, Color("#fff1a8", 0.26))
	draw_circle(Vector2.ZERO, 1.9 * pulse, Color("#fff7c5"))
