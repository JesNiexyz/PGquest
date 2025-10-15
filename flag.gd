extends Node2D

const TILE_SIZE = 32

func _ready() -> void:
	print("Flag spawned at: ", position)

func _process(delta: float) -> void:
	check_win_condition()

func check_win_condition() -> void:
	var player = get_tree().get_first_node_in_group("player")
	
	if player == null:
		return
	
	# Check if player is on the flag (within 1 pixel tolerance)
	if position.distance_to(player.position) < 1.0:
		print("🏁 LEVEL WON!")
		win_level()

func win_level() -> void:
	print("✨ You won the level!")
	# You can add more here later:
	# - Play victory sound
	# - Show victory screen
	# - Load next level
	# - Reset level
	get_tree().paused = true  # Pause the game for now
