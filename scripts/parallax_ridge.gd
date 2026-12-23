extends Node2D

@export var parallax_factor: float = 0.78

var _camera: Camera2D


func _ready() -> void:
	_camera = get_viewport().get_camera_2d()
	if not has_meta("parallax_factor"):
		push_warning("Parallax ridge has no parallax factor metadata.")
	else:
		parallax_factor = float(get_meta("parallax_factor"))


func _process(_delta: float) -> void:
	if not is_instance_valid(_camera):
		_camera = get_viewport().get_camera_2d()
	if is_instance_valid(_camera):
		global_position = _camera.global_position * (1.0 - parallax_factor)
