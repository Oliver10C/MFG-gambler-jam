extends Node2D




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$crank_heffley.look_at(get_global_mouse_position())

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/in_between_lvls.tscn")
