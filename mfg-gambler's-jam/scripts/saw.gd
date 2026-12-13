extends Area2D

var play_noise = false


@export var degrees_per_second: float = 500.0

func _process(delta: float) -> void:
	
	$Sprite2D.rotation += deg_to_rad(degrees_per_second) * delta
	if play_noise == true:
		if $Saw.playing == false:
			$Saw.play()
	else:
		$Saw.stop()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die_saw"):
		body.die_saw()


func _on_noise_area_body_entered(body: Node2D) -> void:
	if body is player:
		play_noise = true

func _on_noise_area_body_exited(body: Node2D) -> void:
	if body is player:
		play_noise = false
