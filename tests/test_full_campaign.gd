extends SceneTree

const LANTERNS_PER_STAGE: Array[int] = [3, 5, 7]


func _initialize() -> void:
	call_deferred("_run_campaign")


func _run_campaign() -> void:
	var game_flow: Node = root.get_node("GameFlow")
	game_flow.set("current_stage", 1)
	game_flow.set("lanterns_lit", 0)
	game_flow.set("total_lanterns_lit", 0)
	var active_stage: Node2D = (load("res://scenes/forest_stage.tscn") as PackedScene).instantiate()
	root.add_child(active_stage)
	await process_frame

	for stage_index in range(3):
		var expected_lanterns: int = LANTERNS_PER_STAGE[stage_index]
		var lanterns: Array = active_stage.get("_lanterns")
		if lanterns.size() != expected_lanterns:
			push_error("Stage %d should contain %d lanterns." % [stage_index + 1, expected_lanterns])
			quit(1)
			return
		var player := active_stage.get_node("Player") as CharacterBody2D
		for lantern: Node2D in lanterns:
			player.global_position = lantern.global_position
			player.emit_signal("light_requested")
		if game_flow.get("lanterns_lit") != expected_lanterns:
			push_error("Every lantern in stage %d should be lightable." % [stage_index + 1])
			quit(1)
			return

		player.global_position = active_stage.get("home_position")
		await create_timer(1.2).timeout
		if stage_index < 2:
			active_stage = get_current_scene() as Node2D
			if active_stage == null or game_flow.get("current_stage") != stage_index + 2:
				push_error("Completing stage %d should open the next stage." % [stage_index + 1])
				quit(1)
				return
		else:
			var ending := get_current_scene()
			if ending == null or ending.scene_file_path != "res://scenes/ending.tscn":
				push_error("Completing Starfall Hollow should show the walked-home ending.")
				quit(1)
				return

	if game_flow.get("total_lanterns_lit") != 15:
		push_error("The full walk should light fifteen lanterns.")
		quit(1)
		return

	print("PASS: all three stages complete in sequence and reach the ending")
	quit(0)
