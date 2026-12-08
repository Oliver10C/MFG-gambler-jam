extends Area2D
var next_level = false

func _on_body_entered(body: Node2D) -> void:
	if body is player:
		body.visible = false
		await get_tree().create_timer(2.0).timeout
		
