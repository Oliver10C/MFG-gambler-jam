extends Node2D
var buttons = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if buttons == 1:
		$door/anim.play("one_button")
	elif buttons == 2:
		$door/anim.play("two_button")



func _on_button_body_entered(body: Node2D) -> void:
	if body is player:
		buttons += 1
		$button/anim.play("down")
		$button.monitorable = false

func _on_button_2_body_entered(body: Node2D) -> void:
	if body is player:
		buttons += 1
		$button2/anim.play("down")
		$button2.monitorable = false


func _on_door_opened_body_entered(body: Node2D) -> void:
	if body is player and buttons == 2:
		buttons = 3
		$door/anim.play("break")
		await $door/anim.animation_finished
		$door/CollisionShape2D.set_deferred("disabled", true)
