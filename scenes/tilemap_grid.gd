extends TileMapLayer

const TILE_SIZE = 32

func _ready() -> void:
	print("TileMapLayer ", name, " at position: ", position)

func snap_to_grid() -> void:
	position = Vector2(
		round(position.x / TILE_SIZE) * TILE_SIZE,
		round(position.y / TILE_SIZE) * TILE_SIZE
	)
