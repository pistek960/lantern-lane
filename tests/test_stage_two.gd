extends SceneTree


func _initialize() -> void:
	call_deferred("_run_stage_test")


func _run_stage_test() -> void:
	var game_flow: Node = root.get_node("GameFlow")
	game_flow.set("current_stage", 2)
	game_flow.set("lanterns_lit", 0)
	game_flow.set("total_lanterns_lit", 3)
	var stage: Node2D = (load("res://scenes/forest_stage.tscn") as PackedScene).instantiate()
	root.add_child(stage)
	await process_frame
	await physics_frame

	var world_size: Vector2 = stage.get("world_size")
	var route: PackedVector2Array = stage.get("route_points")
	var lanterns: Array = stage.get("_lanterns")
	var player := stage.get_node("Player") as CharacterBody2D
	if world_size.x <= 2300.0 or world_size.y <= 1500.0:
		push_error("Willowglass Bend should be larger than Mosslight Meadow.")
		quit(1)
		return
	if route.size() <= 12 or lanterns.size() != 5:
		push_error("Willowglass Bend should have a longer route and five lanterns.")
		quit(1)
		return
	if player.get_child_count() < 5:
		push_error("Fireflies from the previous stage should follow into stage two.")
		quit(1)
		return

	var first_friend: Node2D = (stage.get("_friends") as Array)[0]
	var first_lantern: Node2D = lanterns[0]
	var friend_distance := first_friend.global_position.distance_to(first_lantern.global_position)
	var chime := stage.get_node("Chime") as AudioStreamPlayer
	var previous_pitch := 0.0
	for lantern: Node2D in lanterns:
		player.global_position = lantern.global_position
		player.emit_signal("light_requested")
		if chime.pitch_scale <= previous_pitch:
			push_error("Each stage-two chime should ring higher than the last.")
			quit(1)
			return
		previous_pitch = chime.pitch_scale
		if lantern == first_lantern:
			for _frame in 24:
				await process_frame
			if first_friend.global_position.distance_to(first_lantern.global_position) >= friend_distance:
				push_error("A nearby forest friend should drift toward a newly lit lantern.")
				quit(1)
				return
	if game_flow.get("lanterns_lit") != 5 or game_flow.get("total_lanterns_lit") != 8:
		push_error("All five stage-two lanterns should light and add to the journey total.")
		quit(1)
		return

	print("PASS: larger stage-two route, five lanterns, returning fireflies, and completion count")
	stage.queue_free()
	await create_timer(0.55).timeout
	await process_frame
	quit(0)
