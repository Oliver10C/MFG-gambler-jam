extends Area2D




@export var degrees_per_second: float = 500.0

func _process(delta: float) -> void:
	$Sprite2D.rotation += deg_to_rad(degrees_per_second) * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die_saw"):
		body.die_saw()
