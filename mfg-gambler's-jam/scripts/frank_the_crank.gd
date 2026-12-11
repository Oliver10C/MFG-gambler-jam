class_name player
extends CharacterBody2D


const SPEED = 300.0
var JUMP_VELOCITY = -700.0
var stop_movement = false
var mode = "sticky"

func _physics_process(delta: float) -> void:
	
	
	if stop_movement == true:
		set_physics_process(false)
	if mode == "normal":
		normal_mode(delta)
	elif mode == "sticky":
		sticky_mode(delta)
	

func normal_mode(delta: float):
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
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if direction:
		pass
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
func sticky_mode(delta: float):
	var direction := Input.get_axis("move_left", "move_right")
	# Add the gravity.
	if not is_on_floor() and not is_on_ceiling() and not is_on_wall():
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
	if is_on_floor() == true:
		JUMP_VELOCITY = -700
		PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, 980)
	elif is_on_ceiling() == true:
		JUMP_VELOCITY = 700
		PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, -980)
	elif is_on_wall():
		if get_wall_normal() == Vector2(1,0):
			PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, 980)
			PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY_VECTOR, Vector2.LEFT)
		elif get_wall_normal() == Vector2(1,0):
			PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, -980)
			PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY_VECTOR, Vector2.RIGHT)
	if Input.is_action_just_pressed("jump") and is_on_floor() or is_on_ceiling() or is_on_wall():
	
		velocity.y = JUMP_VELOCITY
	if direction:
		pass
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)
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
