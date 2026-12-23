extends Node

var current_stage: int = 1
var lanterns_lit: int = 0
var total_lanterns_lit: int = 0


func start_new_walk() -> void:
	current_stage = 1
	lanterns_lit = 0
	total_lanterns_lit = 0
	get_tree().change_scene_to_file("res://scenes/forest_stage.tscn")


func record_lantern_lit() -> void:
	lanterns_lit += 1
	total_lanterns_lit += 1


func complete_stage() -> void:
	if current_stage < 3:
		current_stage += 1
		lanterns_lit = 0
		get_tree().change_scene_to_file("res://scenes/forest_stage.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/ending.tscn")
