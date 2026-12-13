extends Node2D
var level_string = str("level_" + str(Globals.level) + ".tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	match Globals.level:
		1: $crank.rotation_degrees= 123.7
		2: $crank.rotation_degrees= 159
		3: $crank.rotation_degrees= 188.5
		4: $crank.rotation_degrees= 222
		5: $crank.rotation_degrees= 250
		6: $crank.rotation_degrees= 284
		7: $crank.rotation_degrees= 317
		8: $crank.rotation_degrees= 347
		9: $crank.rotation_degrees= 16
		10: $crank.rotation_degrees= 56
		11: 
			$crank.rotation_degrees= 56
			var tween = create_tween()
			var tween2 = create_tween()
			tween.tween_property($crank,"rotation_degrees", -271, 5)
			tween2.tween_property($Node2D/Dots11, "modulate:a", 1, 5)
			await tween.finished
	print($crank.rotation_degrees)
	$Timer.start()


func _on_timer_timeout() -> void:
	get_tree().change_scene_to_file("res://scenes/" + level_string)
