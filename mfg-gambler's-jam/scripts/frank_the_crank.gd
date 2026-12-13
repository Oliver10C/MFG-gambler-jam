class_name player
extends CharacterBody2D

const SPEED = 300.0
var JUMP_VELOCITY = -700.0
var stop_movement = false
@export_enum("normal","sticky","grapple","cannon","all") var mode: String = "normal"
const GRAVITY := 980.0
var surface_normal := Vector2.UP # Tracks the last touched surface (starts as floor)
var jump_timer := 0.0
var last_normal := Vector2.UP
var stick_grace_timer: float = 0.0
var pause_dropping: bool = false
var grappling = false
var grapple_location: Vector2 = Vector2(0,0)
var has_grapple_target: bool = false
var grapple_speed = 800
var floor_touch = false
var high_jumping = false
var form = "normal"

func _ready() -> void:
	$Beatbox.play()

func _physics_process(delta: float) -> void:
	if stop_movement == true:
		set_physics_process(false)
	if mode == "normal":
		$grapple.set_deferred("process_mode", PROCESS_MODE_DISABLED)
		$anim.play("normal")
		normal_mode(delta)
	elif mode == "sticky":
		$grapple.set_deferred("process_mode", PROCESS_MODE_DISABLED)
		$anim.play("sticky")
		sticky_mode(delta)
	elif mode == "grapple":
		$grapple.set_deferred("process_mode", PROCESS_MODE_INHERIT)
		$anim.play("grapple")
		grapple_mode(delta)
	elif mode == "cannon":
		$grapple.set_deferred("process_mode", PROCESS_MODE_DISABLED)
		$anim.play("cannon")
		cannon_mode(delta)
	elif mode == "all":
		$grapple.set_deferred("process_mode", PROCESS_MODE_INHERIT)
		$anim.play("all")
		all_mode(delta)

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
		$Jump.play()
		velocity.y = JUMP_VELOCITY
	if direction:
		pass
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
func sticky_mode(delta: float) -> void:
	if jump_timer > 0.0:
		jump_timer -= delta
		if is_on_ceiling() or is_on_wall():
			jump_timer = 0.0

	# Check pause drop state: detach and use normal gravity until hitting the floor or releasing pause
	if Input.is_action_pressed("pause"):
		if not is_on_floor():
			pause_dropping = true
			stick_grace_timer = 0.0
		else:
			pause_dropping = false
	else:
		pause_dropping = false

	var direction := Input.get_axis("move_left", "move_right")
	var collision_count := get_slide_collision_count()
	var was_in_air := stick_grace_timer <= 0.0

	# 1. Update last_normal on contact (skip if pause_dropping is active)
	if collision_count > 0 and jump_timer <= 0.0 and not pause_dropping:
		stick_grace_timer = 0.2
		var best_normal := get_slide_collision(collision_count - 1).get_normal()
		if direction != 0:
			var travel_dir := last_normal.rotated(PI / 2.0) * direction
			for i in collision_count:
				var n := get_slide_collision(i).get_normal()
				if n.dot(travel_dir) < -0.5:
					best_normal = n
					break

		if was_in_air:
			last_normal = best_normal.normalized()
		else:
			last_normal = last_normal.slerp(best_normal, 0.7).normalized()
	else:
		stick_grace_timer -= delta
		if stick_grace_timer > 0.0 and direction != 0 and jump_timer <= 0.0 and not pause_dropping:
			last_normal = last_normal.rotated(direction * 15.0 * delta).normalized()

	var on_surface := stick_grace_timer > 0.0 and jump_timer <= 0.0 and not pause_dropping

	# 2. Apply normal gravity in mid-air / pause_dropping, or stick to the surface
	if not on_surface:
		velocity += get_gravity() * delta
	else:
		velocity = -last_normal * 300.0

	# 3. Move along the floor, wall, or ceiling (or rotate in place when paused)
	if Input.is_action_pressed("pause"):
		if on_surface:
			# On the floor while holding pause: stay planted
			velocity = -last_normal * 300.0
		else:
			# Falling with normal gravity: stop horizontal velocity
			velocity.x = 0.0
		if direction != 0:
			rotation_degrees += 3.0 * direction
	elif direction != 0:
		if on_surface:
			var tangent := last_normal.rotated(PI / 2.0)
			velocity = (tangent * direction * SPEED) + (-last_normal * 300.0)
		elif jump_timer <= 0.0:
			velocity.x = direction * SPEED
		rotation_degrees += 3.0 * direction
	else:
		if on_surface:
			velocity = -last_normal * 300.0
		elif jump_timer <= 0.0:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	# 4. Propel directly opposite the wall, floor, or ceiling on jump
	if Input.is_action_just_pressed("jump") and on_surface:
		$Jump.play()
		jump_timer = 0.2
		stick_grace_timer = 0.0
		if is_on_wall():
			velocity = get_wall_normal() * abs(JUMP_VELOCITY)
		elif is_on_floor():
			velocity.y = -abs(JUMP_VELOCITY)
		elif is_on_ceiling():
			velocity.y = abs(JUMP_VELOCITY)
		else:
			velocity = last_normal * abs(JUMP_VELOCITY)

	move_and_slide()
func grapple_mode(delta: float):
	var direction := Input.get_axis("move_left", "move_right")
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if grappling == true:
		var grap_direction: Vector2 = global_position.direction_to(grapple_location)
		velocity = grap_direction * grapple_speed
		move_and_slide()
		
		# Stop grappling once you collide with the tile (or get close enough)
		
	if Input.is_action_pressed("pause"):
		velocity.x = 0
		
	if Input.is_action_pressed("jump"):
		$grapple/grapple_hook.monitoring = true
		velocity.x = 0
		if not $grapple/grapple_hook.get_overlapping_bodies().any(func(body): return body is TileMapLayer):
			$grapple/grapple_hook/grapple_box.shape.size.x += 32
			$grapple/grapple_hook/grapple_box.position.x += 16
			$grapple/grapple_hook/grapple.size.x += 32
			
	else:
		$grapple/grapple_hook/grapple_box.shape.size.x = 0
		$grapple/grapple_hook/grapple_box.position.x = 0
		$grapple/grapple_hook/grapple.size.x = 0
		$grapple/grapple_hook.monitoring = false
		grappling = false
		has_grapple_target = false
		
	if direction != 0:
		if direction > 0:
			if Input.is_action_pressed("jump") == false:
				if Input.is_action_pressed("pause") == false:
					velocity.x = 1 * SPEED
				rotation_degrees += 3
		else:
			if Input.is_action_pressed("jump") == false:
				if Input.is_action_pressed("pause") == false:
					velocity.x = -1 * SPEED
				rotation_degrees += -3
	if direction == 0:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()
func cannon_mode(delta: float):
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
	if is_on_floor():
		high_jumping = false
	if Input.is_action_just_pressed("jump") and is_on_floor():
		
		for i in get_slide_collision_count():
			if get_slide_collision(i).get_local_shape() == $handle:
				floor_touch = true
		if floor_touch == true:
			$Jump.play()
			high_jumping = true
			velocity = -global_transform.x * 1500
			print(velocity)
			floor_touch = false
		else:
			$Jump.play()
			velocity.y = JUMP_VELOCITY
	if direction:
		pass
	else:
		if high_jumping == false:
			velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()





func all_mode(delta: float) -> void:
	if Input.is_action_just_pressed("change_form"):
		if form == "normal":
			form = "grapple"
		elif form == "grapple":
			form = "cannon"
		elif form == "cannon":
			form = "normal"
	
	if jump_timer > 0.0:
		jump_timer -= delta
		if is_on_ceiling() or is_on_wall():
			jump_timer = 0.0
	if grappling == true:
		var grap_direction: Vector2 = global_position.direction_to(grapple_location)
		velocity = grap_direction * grapple_speed
		move_and_slide()
	# Check pause drop state: detach and use normal gravity until hitting the floor or releasing pause
	if Input.is_action_pressed("pause"):
		if not is_on_floor():
			pause_dropping = true
			stick_grace_timer = 0.0
		else:
			pause_dropping = false
	else:
		pause_dropping = false

	var direction := Input.get_axis("move_left", "move_right")
	var collision_count := get_slide_collision_count()
	var was_in_air := stick_grace_timer <= 0.0

	# 1. Update last_normal on contact (skip if pause_dropping is active)
	if collision_count > 0 and jump_timer <= 0.0 and not pause_dropping:
		stick_grace_timer = 0.2
		var best_normal := get_slide_collision(collision_count - 1).get_normal()
		if direction != 0:
			var travel_dir := last_normal.rotated(PI / 2.0) * direction
			for i in collision_count:
				var n := get_slide_collision(i).get_normal()
				if n.dot(travel_dir) < -0.5:
					best_normal = n
					break

		if was_in_air:
			last_normal = best_normal.normalized()
		else:
			last_normal = last_normal.slerp(best_normal, 0.7).normalized()
	else:
		stick_grace_timer -= delta
		if stick_grace_timer > 0.0 and direction != 0 and jump_timer <= 0.0 and not pause_dropping:
			last_normal = last_normal.rotated(direction * 15.0 * delta).normalized()

	var on_surface := stick_grace_timer > 0.0 and jump_timer <= 0.0 and not pause_dropping

	# 2. Apply normal gravity in mid-air / pause_dropping, or stick to the surface
	if not on_surface:
		velocity += get_gravity() * delta
	else:
		velocity = -last_normal * 300.0

	# 3. Move along the floor, wall, or ceiling (or rotate in place when paused)
	if Input.is_action_pressed("pause"):
		if on_surface:
			# On the floor while holding pause: stay planted
			velocity = -last_normal * 300.0
		else:
			# Falling with normal gravity: stop horizontal velocity
			velocity.x = 0.0
		if direction != 0:
			rotation_degrees += 3.0 * direction
	elif direction != 0:
		if on_surface:
			var tangent := last_normal.rotated(PI / 2.0)
			velocity = (tangent * direction * SPEED) + (-last_normal * 300.0)
		elif jump_timer <= 0.0:
			velocity.x = direction * SPEED
		rotation_degrees += 3.0 * direction
	else:
		if on_surface:
			velocity = -last_normal * 300.0
		elif jump_timer <= 0.0 or direction == 0:
			if high_jumping == false:
				velocity.x = move_toward(velocity.x, 0, SPEED)

	# 4. Propel directly opposite the wall, floor, or ceiling on jump
	if Input.is_action_pressed("jump") and on_surface:
		if form == "normal":
			$Jump.play()
			jump_timer = 0.2
			stick_grace_timer = 0.0
			if is_on_wall():
				velocity = get_wall_normal() * abs(JUMP_VELOCITY)
			elif is_on_floor():
				velocity.y = -abs(JUMP_VELOCITY)
			elif is_on_ceiling():
				velocity.y = abs(JUMP_VELOCITY)
			else:
				velocity = last_normal * abs(JUMP_VELOCITY)
		elif form == "grapple":
			$grapple/grapple_hook.monitoring = true
			velocity.x = 0
			if not $grapple/grapple_hook.get_overlapping_bodies().any(func(body): return body is TileMapLayer):
				$grapple/grapple_hook/grapple_box.shape.size.x += 32
				$grapple/grapple_hook/grapple_box.position.x += 16
				$grapple/grapple_hook/grapple.size.x += 32
				
		elif form == "cannon":
			for i in get_slide_collision_count():
				if get_slide_collision(i).get_local_shape() == $handle:
					floor_touch = true
			if floor_touch == true:
				$Jump.play()
				high_jumping = true
				velocity = -global_transform.x * 1500
				print(velocity)
				floor_touch = false
			else:
				$Jump.play()
				velocity.y = JUMP_VELOCITY
	else:
		$grapple/grapple_hook/grapple_box.shape.size.x = 0
		$grapple/grapple_hook/grapple_box.position.x = 0
		$grapple/grapple_hook/grapple.size.x = 0
		$grapple/grapple_hook.monitoring = false
		grappling = false
		has_grapple_target = false
	move_and_slide()



func die_oil(hazard: Area2D = null):
	stop_movement = true
	velocity = Vector2(0,0)
	var tween = create_tween()
	var tween2 = create_tween()
	random_death_noise()
	if hazard.rotation_degrees == 0:
		tween.tween_property(self, "rotation_degrees", -90, 2)
		tween2.tween_property(self, "global_position:y", global_position.y+80, 2)
	elif hazard.rotation_degrees == 180:
		tween.tween_property(self, "rotation_degrees", 90, 2)
		tween2.tween_property(self, "global_position:y", global_position.y-80, 2)
	await tween2.finished
	get_tree().reload_current_scene()
func die_saw():
	stop_movement = true
	velocity = Vector2(0,0)
	random_death_noise()
	var tween = create_tween()
	tween.tween_property($anim,"position", Vector2(randf_range(-3000,3000),randf_range(-3000,3000)),1.5)
	await tween.finished
	get_tree().reload_current_scene()
func random_death_noise():
	var one = randi_range(1,3)
	if $Death1.playing == false and $Death2.playing == false and $Death3.playing == false:
		if one == 1:
			$Death1.play(1)
		elif one == 2:
			$Death2.play(1)
		elif one == 3:
			$Death3.play(1)


func _on_grapple_hook_body_shape_entered(body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	if has_grapple_target:
		return
		
	if body is TileMapLayer:
		velocity = Vector2(0,0)
		grappling = true
		var tile_coords: Vector2i = body.get_coords_for_body_rid(body_rid)
		grapple_location = body.to_global(body.map_to_local(tile_coords))
		has_grapple_target = true
