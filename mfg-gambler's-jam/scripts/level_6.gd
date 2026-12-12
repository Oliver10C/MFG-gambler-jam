extends Node2D

var started = false



func _on_crush_start_body_entered(body: Node2D) -> void:
	if body is player and started == false:
		started = true
		var tween = create_tween()
		tween.tween_property($crusher,"position:x",9250,30).set_trans(Tween.TRANS_LINEAR)
