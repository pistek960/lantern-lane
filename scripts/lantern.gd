extends Node2D

signal lit

@onready var mushroom: Sprite2D = $Mushroom

var is_lit: bool = false
var _age: float = 0.0
var _light_index: int = 0


func _ready() -> void:
	add_to_group("mushroom_lanterns")
	mushroom.modulate = Color("#a5a9a0")
	queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	if is_lit:
		mushroom.scale = Vector2.ONE * (0.58 + sin(_age * 2.6) * 0.018)
		queue_redraw()


func light(light_index: int) -> void:
	if is_lit:
		return
	is_lit = true
	_light_index = light_index
	mushroom.modulate = Color.WHITE
	queue_redraw()
	var bloom := create_tween()
	bloom.tween_property(mushroom, "scale", Vector2(0.72, 0.72), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bloom.tween_property(mushroom, "scale", Vector2(0.58, 0.58), 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lit.emit()


func _draw() -> void:
	if not is_lit:
		draw_circle(Vector2(0.0, 0.0), 26.0, Color("#f6d990", 0.045))
		return
	var pulse := 0.86 + 0.14 * sin(_age * 2.2 + float(_light_index))
	draw_circle(Vector2.ZERO, 76.0 * pulse, Color("#ffe4a8", 0.035))
	draw_circle(Vector2.ZERO, 49.0 * pulse, Color("#ffe4a8", 0.07))
	draw_circle(Vector2.ZERO, 26.0 * pulse, Color("#fff0bd", 0.12))
	for i in 5:
		var phase := _age * 0.8 + float(i) * TAU / 5.0
		var orbit := Vector2(cos(phase), sin(phase)) * (30.0 + sin(_age + float(i)) * 3.0)
		draw_circle(orbit, 2.0, Color("#fff4cf", 0.8))
