extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -700.0


func _physics_process(delta: float) -> void:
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
