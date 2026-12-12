class_name player
extends CharacterBody2D


const SPEED = 300.0
var JUMP_VELOCITY = -700.0
var stop_movement = false
var mode = "normal"
const GRAVITY := 980.0
var surface_normal := Vector2.UP # Tracks the last touched surface (starts as floor)
var jump_timer := 0.0
var last_normal := Vector2.UP


func _physics_process(delta: float) -> void:
	
	
	if stop_movement == true:
		set_physics_process(false)
	if mode == "normal":
		$anim.play("normal")
		normal_mode(delta)
	elif mode == "sticky":
		$anim.play("sticky")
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
func sticky_mode(delta: float) -> void:
	if jump_timer > 0.0:
		jump_timer -= delta

	var direction := Input.get_axis("move_left", "move_right")
	var on_surface := (is_on_floor() or is_on_wall() or is_on_ceiling()) and jump_timer <= 0.0

	# 1. Update last_normal whenever touching any surface
	var collision_count := get_slide_collision_count()
	if collision_count > 0 and jump_timer <= 0.0:
		var normal_sum := Vector2.ZERO
		for i in collision_count:
			normal_sum += get_slide_collision(i).get_normal()
		if normal_sum != Vector2.ZERO:
			last_normal = normal_sum.normalized()

	# 2. Apply normal gravity in mid-air, or stick to the surface
	if not on_surface:
		velocity += get_gravity() * delta
	else:
		velocity = -last_normal * 150.0

	# 3. Move along the floor, wall, or ceiling
	if Input.is_action_pressed("pause"):
		if on_surface:
			velocity = -last_normal * 150.0
		else:
			velocity.x = 0.0
	elif direction != 0:
		if on_surface:
			var tangent := last_normal.rotated(PI / 2.0)
			velocity = (tangent * direction * SPEED) + (-last_normal * 150.0)
		elif jump_timer <= 0.0:
			# Only allow horizontal air steering after the initial wall-jump propel finishes
			velocity.x = direction * SPEED
		rotation_degrees += 3.0 * direction
	else:
		if on_surface:
			velocity = -last_normal * 150.0
		elif jump_timer <= 0.0:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	# 4. Propel directly opposite the wall, floor, or ceiling on jump
	if Input.is_action_just_pressed("jump") and on_surface:
		jump_timer = 0.2 # Protects the propel velocity from being overwritten immediately
		if is_on_wall():
			# get_wall_normal() points directly away from the wall
			velocity = get_wall_normal() * abs(JUMP_VELOCITY)
		elif is_on_floor():
			velocity.y = -abs(JUMP_VELOCITY)
		elif is_on_ceiling():
			velocity.y = abs(JUMP_VELOCITY)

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
