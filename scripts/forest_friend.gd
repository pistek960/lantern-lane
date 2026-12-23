extends Node2D

@export var drift_speed: float = 37.0

@onready var sprite: Sprite2D = $Sprite

var _age: float = 0.0
var _home_position: Vector2
var _light_target: Vector2 = Vector2.ZERO
var _has_target: bool = false


func _ready() -> void:
	_home_position = global_position
	sprite.modulate = Color("#c4c0d0")


func drift_toward_light(target: Vector2) -> void:
	_light_target = target
	_has_target = true
	sprite.modulate = Color.WHITE


func _process(delta: float) -> void:
	_age += delta
	if _has_target:
		var offset := _light_target - global_position
		if offset.length() > 24.0:
			global_position += offset.normalized() * drift_speed * delta
	else:
		global_position = _home_position + Vector2(0.0, sin(_age * 1.7) * 4.0)
	sprite.rotation = sin(_age * 1.2) * 0.06
