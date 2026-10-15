extends Node2D

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var character: Character = $Character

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


func _on_player_controller_move_requested(destination: Vector2i) -> void:
	var path = astar.get_id_path(character.grid_pos, destination)
	character.set_path(path)


func _on_pause_menu_save_requested() -> void:
	# Dictionary holding all save data
	var save_data = character.save()
	# Opens or create save file in write mode
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	# JSON.stringify converts JSON to string
	# file.store_string writes string to file
	file.store_string(JSON.stringify(save_data))
	# Flush to disk
	file.close()
	# Debug
	print("Saved: ", save_data)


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
	character.load_data(save_data)
	# Close pause menu
	$PauseMenu.visible = false
	# Debug message
	print("Loaded: ", save_data)
