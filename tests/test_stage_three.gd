extends SceneTree


func _initialize() -> void:
	call_deferred("_run_stage_test")


func _run_stage_test() -> void:
	var game_flow: Node = root.get_node("GameFlow")
	game_flow.set("current_stage", 3)
	game_flow.set("lanterns_lit", 0)
	game_flow.set("total_lanterns_lit", 8)
	var stage: Node2D = (load("res://scenes/forest_stage.tscn") as PackedScene).instantiate()
	root.add_child(stage)
	await process_frame
	await physics_frame

	var world_size: Vector2 = stage.get("world_size")
	var route: PackedVector2Array = stage.get("route_points")
	var lanterns: Array = stage.get("_lanterns")
	var player := stage.get_node("Player") as CharacterBody2D
	if world_size.x <= 3150.0 or world_size.y <= 1850.0:
		push_error("Starfall Hollow should be larger than Willowglass Bend.")
		quit(1)
		return
	if route.size() <= 14 or lanterns.size() != 7:
		push_error("Starfall Hollow should have the longest route and seven lanterns.")
		quit(1)
		return
	if player.get_child_count() < 10:
		push_error("All eight fireflies from earlier stages should follow the fox.")
		quit(1)
		return

	var chime := stage.get_node("Chime") as AudioStreamPlayer
	var previous_pitch := 0.0
	for lantern: Node2D in lanterns:
		player.global_position = lantern.global_position
		player.emit_signal("light_requested")
		if chime.pitch_scale <= previous_pitch:
			push_error("Each stage-three chime should ring higher than the last.")
			quit(1)
			return
		previous_pitch = chime.pitch_scale
	if game_flow.get("lanterns_lit") != 7 or game_flow.get("total_lanterns_lit") != 15:
		push_error("All seven stage-three lanterns should complete the fifteen-light journey.")
		quit(1)
		return

	player.global_position = stage.get("home_position")
	await create_timer(1.25).timeout
	var current_scene := get_current_scene()
	if current_scene == null or current_scene.scene_file_path != "res://scenes/ending.tscn":
		push_error("Walking home after the final lantern should open the ending scene.")
		quit(1)
		return

	print("PASS: longest route, seven lanterns, rising chimes, and walked-home ending")
	quit(0)
