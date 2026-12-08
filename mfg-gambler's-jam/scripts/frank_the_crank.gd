class_name player
extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -700.0
var stop_movement = false

func _physics_process(delta: float) -> void:
	print(get_parent().name.to_int() +1 )
	if stop_movement == true:
		set_physics_process(false)
	
	var direction := Input.get_axis("move_left", "move_right")
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_pressed("pause"):
		velocity.x = 0
	if direction != 0:
		if direction > 0:
			if Input.is_action_pressed("pause") == false:
				velocity.x = 1 * SPEED
			rotation_degrees += 3
		else:
			if Input.is_action_pressed("pause") == false:
				velocity.x = -1 * SPEED
			rotation_degrees += -3
		
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	if direction:
		pass
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func die_oil():
	stop_movement = true
	velocity = Vector2(0,0)
	var tween = create_tween()
	var tween2 = create_tween()
	tween.tween_property(self, "rotation_degrees", -90, 2)
	tween2.tween_property(self, "global_position:y", global_position.y+80, 2)
	await tween2.finished
	get_tree().reload_current_scene()

func die_saw():
	stop_movement = true
	velocity = Vector2(0,0)
	var tween = create_tween()
	tween.tween_property($anim,"position", Vector2(randf_range(-3000,3000),randf_range(-3000,3000)),1.5)
	await tween.finished
	get_tree().reload_current_scene()
	
