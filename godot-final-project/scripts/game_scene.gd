extends Node2D

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var character: Character = $Character
@onready var npc: Character = $NPC
@onready var turn_manager: TurnManager = $TurnManager

var astar: AStarGrid2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Set up pathfinding algorithm
	_setup_astar()
	# Adds characters to the turn manager list of actors
	turn_manager.register_character(character)
	turn_manager.register_character(npc)
	# Don't remember what this does
	character.step_completed.connect(_on_character_step_completed)
	# If pending save data is not empty
	if not SaveManager.pending_save_data.is_empty():
		# load save data
		character.load_data(SaveManager.pending_save_data)
		# Clear pending save data
		SaveManager.pending_save_data = {}

# Sets up the pathfinding algorithm
func _setup_astar() -> void:
	# Creates a new pathfinding grid in memory
	astar = AStarGrid2D.new()
	# Get boundaries of the map
	var bounds: Rect2i = tile_map.get_used_rect()
	# Tells the pathfinder the problem size
	astar.region = bounds
	# Restricts the movement to 4 directions (to be changed in the future)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	# Finalizes the grid
	astar.update()


# When Player Controller calls move requested
func _on_player_controller_move_requested(destination: Vector2i) -> void:
	# If character is already moving
	if character.is_moving:
		return
	
	# Calculate path and store it on character
	var path = astar.get_id_path(character.grid_pos, destination)
	character.set_path(path)
	
	# Start the first step
	_take_step()

func _take_step() -> void:
	# If character doesn't have path
	if not character.has_path():
		return
	
	# Advance ticks until character has 100 energy
	while not character.can_act():
		var starting_ticks = turn_manager.total_ticks
		var ready_characters = turn_manager.advance_ticks_until_ready()
		var ticks_passed = turn_manager.total_ticks - starting_ticks
		print("[TurnManager] Step turn: Ticked %d times. Total ticks: %d" % [ticks_passed, turn_manager.total_ticks])
		
		# Let any other ready characters (like NPCs) take their turn!
		for actor in ready_characters:
			if actor != character:
				var npc_ctrl = actor.get_node_or_null("NPCController")
				if npc_ctrl:
					npc_ctrl.take_turn()
	
	# Consume 100 energy for this single step
	character.consume_energy()
	
	# Animate 1 tile step
	character.continue_path()


# Called whenever the character finishes moving 1 tile
func _on_character_step_completed() -> void:
	# If there are still tiles left in the path, take the next step!
	if character.has_path():
		_take_step()


# Called by pause menu to request saving
func _on_pause_menu_save_requested() -> void:
	# Dictionary holding all save data
	var save_data = character.save()
	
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
