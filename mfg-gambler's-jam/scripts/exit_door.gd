extends Area2D

func _on_body_entered(body: Node2D) -> void:
	var next_level = get_tree().current_scene.name.to_int() + 1
	var level_string = str("level_" + str(next_level) + ".tscn")
	if body is player:
		body.visible = false
		body.stop_movement = true
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://scenes/" + level_string)
		
