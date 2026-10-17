extends Node2D

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var player: Character = $Player
@onready var npc: Character = $NPC
@onready var turn_manager: TurnManager = $TurnManager

var astar: AStarGrid2D
var action_list: Dictionary = {}
var is_processing_turn: bool = false


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Set up pathfinding grid
	_setup_astar()
	
	# Mark Player team and role
	player.is_player = true
	player.team = Character.Team.PLAYER
	
	# Mark NPC team as hostile
	npc.team = Character.Team.HOSTILE
	
	# Register characters to the turn manager
	turn_manager.register_character(player)
	turn_manager.register_character(npc)

	# If pending save data exists, restore game state
	if not SaveManager.pending_save_data.is_empty():
		# Restore player state
		var player_data = SaveManager.pending_save_data.get("player", SaveManager.pending_save_data)
		player.load_data(player_data)
		
		# Restore NPC state if available
		if SaveManager.pending_save_data.has("npc"):
			npc.load_data(SaveManager.pending_save_data["npc"])
		
		# Restore total simulation ticks
		turn_manager.total_ticks = int(SaveManager.pending_save_data.get("total_ticks", 0))
		
		# Clear pending save data after loading
		SaveManager.pending_save_data = {}


# Initializes the A* 2D pathfinding grid matching the tile map bounds
func _setup_astar() -> void:
	# Create a new pathfinding grid instance
	astar = AStarGrid2D.new()
	
	# Configure bounds and region based on used tile map cells
	var bounds: Rect2i = tile_map.get_used_rect()
	astar.region = bounds
	
	# Restrict movement to 4 orthogonal directions (can be expanded to 8 in the future)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	
	# Finalize and build grid structures
	astar.update()


# ==============================================================================
# Turn System & Action Processing
# ==============================================================================

# Starts and maintains the single synchronized turn cycle
func _start_turn_cycle() -> void:
	# If a turn cycle is already running, exit immediately
	# Incoming actions are safely stored in action_list and will be processed in this cycle
	if is_processing_turn:
		return
	
	# Acquire the turn processing lock
	is_processing_turn = true
	
	# Keep advancing ticks and stepping as long as any player has active actions or path remaining
	while has_active_player_actions():
		await _take_step()
	
	# Allow any NPCs that earned a turn during this round to complete their step
	while has_ready_npcs():
		await _take_step()
	
	# Release the lock once all characters have finished their turns for this round
	is_processing_turn = false

# Advances time and lets the next ready character act
func _take_step() -> void:
	# 1. Advance simulation ticks until at least one character has enough energy
	var ready_characters: Array[Character] = turn_manager.advance_ticks_until_ready()
	if ready_characters.is_empty():
		return
	
	var actor = ready_characters[0]
	
	# 2. Player Turn
	if actor.is_player:
		if action_list.has(actor):
			# If actor has no existing path, calculate path to destination
			if not actor.has_path():
				var destination: Vector2i = action_list[actor].get("destination", actor.grid_pos)
				_refresh_astar_obstacles(actor)
				var path = astar.get_id_path(actor.grid_pos, destination)
				actor.set_path(path)
			
			# If no valid path was found, cancel action
			if not actor.has_path():
				action_list.erase(actor)
				return
			
			# Check if the immediate next tile on the path is blocked
			var next_tile = actor.path[0]
			if is_tile_blocked_for(actor, next_tile):
				# The immediate tile ahead is blocked; attempt to find a detour to destination
				var destination: Vector2i = action_list[actor].get("destination", actor.grid_pos)
				_refresh_astar_obstacles(actor)
				var new_path = astar.get_id_path(actor.grid_pos, destination)
				actor.set_path(new_path)
				
				# If no detour exists or next tile is still blocked, abort
				if not actor.has_path() or is_tile_blocked_for(actor, actor.path[0]):
					print("[Movement] Next tile %s blocked by hostile entity! Aborting." % str(next_tile))
					actor.clear_path()
					action_list.erase(actor)
					return
			
			# Consume energy and animate single-tile step
			actor.consume_energy()
			actor.continue_path()
			await actor.step_completed
			
			# Remove from action list once the entire path has finished
			if not actor.has_path():
				action_list.erase(actor)
		else:
			# Player has no queued action while another actor acts; wait a full turn
			actor.consume_energy()
	
	# 3. NPC Turn
	else:
		var npc_ctrl = actor.get_node_or_null("NPCController")
		if npc_ctrl:
			npc_ctrl.take_turn()
			await actor.step_completed


# Returns true if any NPC currently has enough energy to act
func has_ready_npcs() -> bool:
	for character in turn_manager.characters:
		if not character.is_player and character.can_act():
			return true
	
	return false


# Returns true if any player has a queued action or is still walking their path
func has_active_player_actions() -> bool:
	# Check if any player has an action waiting in the action list
	if not action_list.is_empty():
		return true
	
	# Check if any player still has remaining path tiles to complete
	for character in turn_manager.characters:
		if character.is_player and character.has_path():
			return true
	
	return false


# ==============================================================================
# Pathfinding & Collision Checks
# ==============================================================================

# Marks hostile characters as solid obstacles in AStar relative to the moving actor
func _refresh_astar_obstacles(for_actor: Character = player) -> void:
	# 1. Reset all points on the grid to passable
	astar.fill_solid_region(astar.region, false)
	
	# 2. Mark characters that for_actor cannot share a tile with as solid
	for actor in turn_manager.characters:
		if actor != for_actor and not for_actor.can_share_tile_with(actor):
			astar.set_point_solid(actor.grid_pos, true)

# Checks if a tile is blocked by any character that actor cannot share a tile with
func is_tile_blocked_for(actor: Character, tile: Vector2i) -> bool:
	for other in turn_manager.characters:
		if other != actor and other.grid_pos == tile:
			if not actor.can_share_tile_with(other):
				return true
	return false


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Triggered when PlayerController requests movement to a destination tile
func _on_player_controller_move_requested(destination: Vector2i) -> void:
	# Ignore click if clicking the player's own tile
	if destination == player.grid_pos:
		return
	
	# Ignore click if destination is currently occupied by an impassable entity
	if is_tile_blocked_for(player, destination):
		return
	
	# 1. Queue this player's action into the action list
	action_list[player] = {
		"action": "move",
		"destination": destination,
	}
	
	# 2. Start the synchronized turn cycle (if not already running)
	_start_turn_cycle()

# Triggered when PauseMenu requests saving the current game state
func _on_pause_menu_save_requested() -> void:
	var save_data = {
		"version": 1,
		"total_ticks": turn_manager.total_ticks,
		"player": player.save(),
		"npc": npc.save(),
	}

	var file_name = SaveManager.current_save_file
	if file_name.is_empty():
		file_name = SaveManager.get_next_save_file_name()
	SaveManager.save_game(file_name, save_data)
	print("Saved to ", file_name)


# Triggered when PauseMenu requests loading a specific save file
func _on_pause_menu_load_requested(file_name: String) -> void:
	var save_data = SaveManager.load_game(file_name)
	if save_data.is_empty():
		print("Failed to load save file: ", file_name)
		return
	
	# Load player state
	var player_data = save_data.get("player", save_data)
	player.load_data(player_data)
	
	# Load NPC state if present in the save
	if save_data.has("npc"):
		npc.load_data(save_data["npc"])
	
	# Restore tick counter and close pause menu
	turn_manager.total_ticks = int(save_data.get("total_ticks", 0))
	$PauseMenu.visible = false
	print("Loaded from: ", file_name)
