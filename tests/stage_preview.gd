extends Node

@export_range(2, 3) var stage_number: int = 2


func _ready() -> void:
	GameFlow.current_stage = stage_number
	GameFlow.lanterns_lit = 0
	GameFlow.total_lanterns_lit = 3 if stage_number == 2 else 8
	get_tree().change_scene_to_file("res://scenes/forest_stage.tscn")
