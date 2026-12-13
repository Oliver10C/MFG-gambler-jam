extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body is player:
		body.visible = false
		body.stop_movement = true
		await get_tree().create_timer(2.0).timeout
		Globals.level += 1
		get_tree().change_scene_to_file("res://scenes/in_between_lvls.tscn")
		
