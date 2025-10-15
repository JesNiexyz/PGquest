extends Node2D

const TILE_SIZE = 32
var target_position: Vector2
var moving := false
var move_speed := 200
var pushed_object: Node2D = null

func snap_to_grid(pos: Vector2) -> Vector2:
	# Snap to 16-pixel grid (centers of tiles)
	return Vector2(
		round(pos.x / 16.0) * 16.0,
		round(pos.y / 16.0) * 16.0
	)

func _ready() -> void:
	target_position = position
	print("Player starting position: ", position)

func is_tile_blocked(world_pos: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	if not space_state:
		return true
	
	var query = PhysicsPointQueryParameters2D.new()
	query.position = world_pos
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	
	var result = space_state.intersect_point(query, 1)
	return result.size() > 0

func get_pushable_at(world_pos: Vector2) -> Node2D:
	var pushables = get_tree().get_nodes_in_group("pushable")
	print("  [DEBUG] Checking for pushables at: ", world_pos)
	print("  [DEBUG] Total pushables in scene: ", pushables.size())
	
	for obj in pushables:
		var distance = obj.position.distance_to(world_pos)
		print("  [DEBUG]   Rock '", obj.name, "' at ", obj.position, " - Distance: ", distance)
		
		if distance < 1.0:
			print("  [DEBUG]   ✅ FOUND pushable!")
			return obj
	
	print("  [DEBUG]   ❌ No pushable found")
	return null

func try_move(direction: Vector2) -> bool:
	var new_pos = position + direction * TILE_SIZE
	print("\n🎮 [MOVE] Player at ", position, " trying to move to ", new_pos, " (direction: ", direction, ")")
	
	# Check for walls
	print("  [CHECK] Is tile blocked (walls)?")
	if is_tile_blocked(new_pos):
		print("  ❌ BLOCKED by wall")
		return false
	
	# Check for pushables
	print("  [CHECK] Looking for pushable objects...")
	var pushable = get_pushable_at(new_pos)
	
	if pushable:
		print("  [FOUND] Pushable object: ", pushable.name)
		print("  [PUSH] Attempting to push ", pushable.name, " in direction ", direction)
		
		if pushable.has_method("try_push"):
			if pushable.try_push(direction):
				print("  ✅ PUSH SUCCESSFUL - Player can move")
				pushed_object = pushable
				target_position = new_pos
				moving = true
				return true
			else:
				print("  ❌ PUSH FAILED - Something blocked the push")
				return false
		else:
			print("  ❌ Object has no try_push method")
			return false
	
	# Clear path
	print("  ✅ Path clear, moving normally")
	target_position = new_pos
	moving = true
	return true

func _process(delta: float) -> void:
	if not moving:
		var direction := Vector2.ZERO
		
		if Input.is_action_just_pressed("ui_right"):
			direction = Vector2.RIGHT
		elif Input.is_action_just_pressed("ui_left"):
			direction = Vector2.LEFT
		elif Input.is_action_just_pressed("ui_up"):
			direction = Vector2.UP
		elif Input.is_action_just_pressed("ui_down"):
			direction = Vector2.DOWN
		
		if direction != Vector2.ZERO:
			try_move(direction)
	else:
		if pushed_object != null and pushed_object.moving:
			return
		else:
			pushed_object = null
		
		var step = move_speed * delta
		position = position.move_toward(target_position, step)
		
		if position.distance_to(target_position) < 1.0:
			position = snap_to_grid(target_position)
			moving = false
