extends SceneTree


func _initialize() -> void:
	call_deferred("_run_stage_test")


func _run_stage_test() -> void:
	var stage_scene: PackedScene = load("res://scenes/forest_stage.tscn")
	var stage := stage_scene.instantiate()
	root.add_child(stage)
	await process_frame
	await physics_frame

	var player := stage.get_node("Player") as CharacterBody2D
	var start_position := player.global_position
	Input.action_press("move_right")
	for _frame in 48:
		await physics_frame
	Input.action_release("move_right")
	assert(player.global_position.x > start_position.x + 80.0, "Fox should walk smoothly with the move action.")

	Input.action_press("hop")
	await physics_frame
	await physics_frame
	Input.action_release("hop")
	await process_frame
	var visuals: Node2D = player.get_node("Visuals")
	if visuals.position.y >= 0.0:
		push_error("The hop action should lift the fox's visuals.")
		quit(1)
		return

	var first_lantern := stage.get_node("MushroomLantern") as Node2D
	player.global_position = first_lantern.global_position
	var game_flow: Node = root.get_node("GameFlow")
	if not InputMap.has_action("light"):
		push_error("The project must define the light interaction action.")
		quit(1)
		return
	Input.action_press("light")
	await physics_frame
	await physics_frame
	Input.action_release("light")
	if game_flow.get("lanterns_lit") != 1 or not first_lantern.get("is_lit"):
		push_error("The nearby mushroom should light on the first interaction.")
		quit(1)
		return
	if player.get_child_count() < 3:
		push_error("A new firefly should join the player after lighting a mushroom.")
		quit(1)
		return
	if not stage.get_node("Chime").playing:
		push_error("Lighting a mushroom should play its chime.")
		quit(1)
		return

	print("PASS: movement, nearby lantern, firefly join, and chime")
	await create_timer(0.55).timeout
	stage.queue_free()
	await process_frame
	quit(0)
