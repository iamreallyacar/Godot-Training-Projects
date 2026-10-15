extends Node2D

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var character: Character = $Character

var astar: AStarGrid2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_astar()
	if not SaveManager.pending_save_data.is_empty():
		character.load_data(SaveManager.pending_save_data)
		SaveManager.pending_save_data = {}


func _setup_astar() -> void:
	# Creates a new pathfinding grid in memory
	astar = AStarGrid2D.new()
	# Tells the pathfinder the problem size
	astar.region = Rect2i(0, 0, 10, 10)
	# Restricts the movement to 4 directions (to be changed in the future)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	# Finalizes the grid
	astar.update()


# When Player Controller calls move requested
func _on_player_controller_move_requested(destination: Vector2i) -> void:
	# Passes destination vector to astar to get path
	var path = astar.get_id_path(character.grid_pos, destination)
	# Set the path for the character
	character.set_path(path)


# Called by pause menu to request saving
func _on_pause_menu_save_requested() -> void:
	# Dictionary holding all save data
	var save_data = character.save()
	
	# Determines save file name
	# Determines save file name
	var file_name = SaveManager.current_save_file
	if file_name.is_empty():
		file_name = SaveManager.get_next_save_file_name()

	SaveManager.save_game(file_name, save_data)
	print("Saved to ", file_name, ": ", save_data)


# Called by pause menu to request loading
func _on_pause_menu_load_requested(file_name: String) -> void:
	var save_data = SaveManager.load_game(file_name)
	if save_data.is_empty():
		print("Failed to load save file: ", file_name)
		return

	# Update player position to coordinates
	character.load_data(save_data)
	# Close pause menu
	$PauseMenu.visible = false
	# Debug message
	print("Loaded from: ", file_name, ": ", save_data)
