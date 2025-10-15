extends Node2D

const TILE_SIZE = 32
var target_position: Vector2
var moving := false
var move_speed := 200

@export var pushable := true

func snap_to_grid(pos: Vector2) -> Vector2:
	# Snap to 16-pixel grid (centers of tiles)
	return Vector2(
		round(pos.x / 16.0) * 16.0,
		round(pos.y / 16.0) * 16.0
	)

func _ready() -> void:
	position = snap_to_grid(position)
	target_position = position
	print("Rock snapped to grid at: ", position)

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
	for obj in pushables:
		if obj != self and obj.position.distance_to(world_pos) < 1.0:
			return obj
	return null

func try_push(direction: Vector2) -> bool:
	if not pushable or moving:
		return false
	
	var new_pos = position + direction * TILE_SIZE
	
	if is_tile_blocked(new_pos):
		return false
	
	var other_pushable = get_pushable_at(new_pos)
	if other_pushable:
		if other_pushable.has_method("try_push"):
			if not other_pushable.try_push(direction):
				return false
		else:
			return false
	
	target_position = new_pos
	moving = true
	return true

func _process(delta: float) -> void:
	if moving:
		var step = move_speed * delta
		position = position.move_toward(target_position, step)
		
		if position.distance_to(target_position) < 1.0:
			position = snap_to_grid(target_position)
			moving = false
