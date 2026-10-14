extends Node2D

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var player = $Player

var astar: AStarGrid2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_astar()


func _setup_astar() -> void:
	# Creates a new pathfinding grid in memory
	astar = AStarGrid2D.new()
	# Tells the pathfinder the problem size
	astar.region = Rect2i(0, 0, 10, 10)
	# Restricts the movement to 4 directions (to be changed in the future)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	# Finalizes the grid
	astar.update()


func _unhandled_input(event: InputEvent) -> void:
	# If input event is a mouse button
	# If input events is left mouse button
	# If input event is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# get_global_mouse_position() gets mouse position
		# tile_map.to_local() converts mouse position to local coordinates
		# tile_map.local_to_map converts pixel position to tile grid coordinate
		var tile_coord = tile_map.local_to_map(tile_map.to_local(get_global_mouse_position()))
		# Prevents pathfinding to outside map
		if Rect2i(0, 0, 10, 10).has_point(tile_coord):
			# Calculates path
			var path = astar.get_id_path(player.grid_pos, tile_coord)
			# Gives path to player
			player.set_path(path)


func _on_pause_menu_save_requested() -> void:
	# Dictionary holding all save data
	var save_data = {
		"player_x": player.grid_pos.x,
		"player_y": player.grid_pos.y,
	}
	# Opens or create save file in write mode
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	# JSON.stringify converts JSON to string
	# file.store_string writes string to file
	file.store_string(JSON.stringify(save_data))
	# Flush to disk
	file.close()
	# Debug
	print("Game saved at: ", player.grid_pos)


func _on_pause_menu_load_requested() -> void:
	# Check for existing save file
	if not FileAccess.file_exists("user://save.json"):
		print("No save file found!")
		return
	# Read save file into file
	var file = FileAccess.open("user://save.json", FileAccess.READ)
	# Convert string to JSON
	var save_data = JSON.parse_string(file.get_as_text())
	# Close file
	file.close()
	# Update player position to coordinates
	player.snap_to_tile(Vector2i(int(save_data["player_x"]), int(save_data["player_y"])))
	# Close pause menu
	$PauseMenu.visible = false
	# Debug message
	print("Game loaded! Player at: ", player.grid_pos)
