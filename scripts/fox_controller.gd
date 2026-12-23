extends CharacterBody2D

signal light_requested

const FIREFLY_SCRIPT := preload("res://scripts/firefly.gd")

@export var walk_speed: float = 190.0
@export var acceleration: float = 1050.0
@export var braking: float = 1350.0
@export var hop_duration: float = 0.42
@export var hop_height: float = 34.0

@onready var visuals: Node2D = $Visuals
@onready var fox_sprite: Sprite2D = $Visuals/Fox
@onready var held_lantern: Sprite2D = $Visuals/Lantern

var _hop_elapsed: float = 0.0
var _is_hopping: bool = false
var _last_direction: Vector2 = Vector2.DOWN
var _firefly_count: int = 0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	fox_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for index in GameFlow.total_lanterns_lit:
		add_firefly(index + 1)


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := direction * walk_speed
	var rate := acceleration if direction.length_squared() > 0.0 else braking
	velocity = velocity.move_toward(target_velocity, rate * delta)
	move_and_slide()

	if direction.length_squared() > 0.01:
		_last_direction = direction
		fox_sprite.flip_h = direction.x < -0.15
		held_lantern.position.x = -21.0 if fox_sprite.flip_h else 21.0

	if Input.is_action_just_pressed("light"):
		light_requested.emit()
	if Input.is_action_just_pressed("hop") and not _is_hopping:
		_start_hop()


func _process(delta: float) -> void:
	if not _is_hopping:
		return
	_hop_elapsed += delta
	var progress := clampf(_hop_elapsed / hop_duration, 0.0, 1.0)
	var arc := sin(progress * PI)
	# Keep the collision body grounded; only the art takes the hop arc.
	visuals.position.y = -arc * hop_height
	visuals.scale = Vector2(1.0 + arc * 0.1, 1.0 - arc * 0.08)
	if progress >= 1.0:
		_is_hopping = false
		visuals.position.y = 0.0
		visuals.scale = Vector2(1.13, 0.82)
		var settle := create_tween()
		settle.tween_property(visuals, "scale", Vector2.ONE, 0.19).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func add_firefly(index: int) -> void:
	_firefly_count += 1
	var firefly := Node2D.new()
	firefly.set_script(FIREFLY_SCRIPT)
	firefly.set("orbit_index", index)
	firefly.set("orbit_total", _firefly_count)
	add_child(firefly)


func facing_direction() -> Vector2:
	return _last_direction


func _start_hop() -> void:
	_is_hopping = true
	_hop_elapsed = 0.0
	var anticipation := create_tween()
	anticipation.tween_property(visuals, "scale", Vector2(0.9, 1.12), 0.07)
