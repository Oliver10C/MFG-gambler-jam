extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$anim.play("bubble")


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die_oil"):
		body.die_oil(self)
