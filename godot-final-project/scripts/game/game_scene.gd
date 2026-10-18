extends Node2D

# Save version. Increase when save format changes
const SAVE_VERSION: int = 2
# The player ID for local player
const LOCAL_PLAYER_ID: String = "local"

# Pathfinding grid matching the tile map
var astar: AStarGrid2D

# Store list of characters
var entities: Dictionary[int, Character] = {}
# Store list of player controlled characters
var players: Dictionary[String, Character] = {}
# ID for new entities
var next_entity_id: int = 1
# Store action + player character
var pending_actions: Dictionary[String, Dictionary] = {}

# Lock to keep only one turn cycle running at a time
var is_processing_turn: bool = false

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var player: Character = $Player
@onready var npc: Character = $NPC
@onready var turn_manager: TurnManager = $TurnManager


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Set up pathfinding grid
	_setup_astar()

	# Mark Player team and role
	player.player_id = LOCAL_PLAYER_ID
	player.team = Character.Team.PLAYER

	# Mark NPC team as hostile
	npc.team = Character.Team.HOSTILE

	# Register characters to the turn manager
	_register_character(player)
	_register_character(npc)

	# If pending save data exists, restore game state
	if not SaveManager.pending_save_data.is_empty():
		_apply_save_data(SaveManager.pending_save_data)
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
# Entity Registration
# ==============================================================================

# Registers a character to entities, and to players if it's a player
func _register_character(character: Character) -> void:
	# Assign a new ID if the character doesn't have one
	if character.entity_id < 0:
		character.entity_id = next_entity_id
		next_entity_id += 1

	# Add to entities and if player, add to players
	entities[character.entity_id] = character
	if character.is_player:
		players[character.player_id] = character

	# Allow character to take turn
	turn_manager.register_character(character)


# ==============================================================================
# Action Pipeline
# ==============================================================================

# The single entry point for all player actions
func submit_action(player_id: String, action: Dictionary) -> void:
	# Get the character this player controls
	var actor: Character = players.get(player_id)
	if actor == null:
		push_warning("[Actions] Unknown player: %s" % player_id)
		return

	# Check action validity
	if not _is_action_valid(actor, action):
		return

	# Replace current actions with new actions
	actor.clear_path()
	pending_actions[player_id] = action

	# Start the synchronized turn cycle (if not already running)
	_start_turn_cycle()


# Returns true if the actor is allowed to perform the action
func _is_action_valid(actor: Character, action: Dictionary) -> bool:
	match action.get("type", ""):
		Actions.MOVE:
			var destination = action.get("destination")

			# The destination must be a tile position
			if not (destination is Vector2i):
				return false

			# Ignore clicks on the actor's own tile
			if destination == actor.grid_pos:
				return false

			return true

	# Unknown action types are always rejected
	return false


# ==============================================================================
# Turn System & Action Processing
# ==============================================================================

# Starts and maintains the single synchronized turn cycle
func _start_turn_cycle() -> void:
	# If a turn cycle is already running, exit immediately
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

	var actor: Character = ready_characters[0]

	# 2. Player Turn
	if actor.is_player:
		var action: Dictionary = pending_actions.get(actor.player_id, {})

		# Player has no queued action while another actor acts; wait a full turn
		if action.is_empty():
			actor.consume_energy()
			return

		# Perform one step of the action, then remove it once it's finished
		var is_finished: bool = await _perform_action(actor, action)
		if is_finished and is_same(pending_actions.get(actor.player_id), action):
			pending_actions.erase(actor.player_id)

	# 3. NPC Turn
	else:
		var npc_ctrl = actor.get_node_or_null("NPCController")
		if npc_ctrl:
			npc_ctrl.take_turn()
			await actor.step_completed


# Performs one step of an action. Returns true when the action is finished
func _perform_action(actor: Character, action: Dictionary) -> bool:
	match action["type"]:
		Actions.MOVE:
			return await _perform_move(actor, action)

	# Unknown actions finish immediately so they can't block the turn cycle
	push_warning("[Actions] No handler for action type: %s" % action["type"])
	return true


# Moves the actor one tile towards the destination. Returns true when the move is finished
func _perform_move(actor: Character, action: Dictionary) -> bool:
	# Clicks outside the map aim for the nearest tile on the map's edge
	var destination: Vector2i = _clamp_to_map(action["destination"])

	# Calculate a path if there is none yet, or if the next tile has become blocked
	if not actor.has_path() or is_tile_blocked_for(actor, actor.path[0]):
		_refresh_astar_obstacles(actor)
		# true = if the destination can't be reached, path to the closest reachable tile instead
		actor.set_path(astar.get_id_path(actor.grid_pos, destination, true))

	# No tiles left to walk: the actor has arrived, or is as close as it can get
	if not actor.has_path():
		return true

	# Consume energy and animate single-tile step
	actor.consume_energy()
	actor.continue_path()
	await actor.step_completed

	# The move is finished once the whole path has been walked
	return not actor.has_path()


# Returns true if any NPC currently has enough energy to act
func has_ready_npcs() -> bool:
	for character in turn_manager.characters:
		if not character.is_player and character.can_act():
			return true

	return false


# Returns true if any player has a queued action or is still walking their path
func has_active_player_actions() -> bool:
	# Check if any player has an action waiting
	if not pending_actions.is_empty():
		return true

	# Check if any player still has remaining path tiles to complete
	for character in players.values():
		if character.has_path():
			return true

	return false


# ==============================================================================
# Pathfinding & Collision Checks
# ==============================================================================

# Marks hostile characters as solid obstacles in AStar relative to the moving actor
func _refresh_astar_obstacles(for_actor: Character) -> void:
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


# Returns the tile inside the map that is closest to the given tile
func _clamp_to_map(tile: Vector2i) -> Vector2i:
	return tile.clamp(astar.region.position, astar.region.end - Vector2i.ONE)


# ==============================================================================
# Save & Load
# ==============================================================================

# Collects the whole game state into a Dictionary that can be written to a save file
func _build_save_data() -> Dictionary:
	# Save every character under its entity ID
	var character_data: Dictionary = {}
	for entity_id in entities:
		character_data[str(entity_id)] = entities[entity_id].save()

	return {
		"version": SAVE_VERSION,
		"total_ticks": turn_manager.total_ticks,
		"next_entity_id": next_entity_id,
		"characters": character_data,
	}


# Restores the game state from a save Dictionary
func _apply_save_data(save_data: Dictionary) -> void:
	# Refuse saves written in an older format
	if int(save_data.get("version", 1)) < SAVE_VERSION:
		push_warning("[Save] Save file uses an old format and can't be loaded")
		return

	# Cancel anything players were doing before the load
	pending_actions.clear()
	for character in entities.values():
		character.clear_path()

	# Restore each character by its entity ID
	var character_data: Dictionary = save_data.get("characters", {})
	for id_text in character_data:
		var entity_id: int = int(id_text)
		if entities.has(entity_id):
			entities[entity_id].load_data(character_data[id_text])

	# Restore world counters
	turn_manager.total_ticks = int(save_data.get("total_ticks", 0))
	next_entity_id = max(next_entity_id, int(save_data.get("next_entity_id", next_entity_id)))


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Triggered when PlayerController requests an action for the local player
func _on_player_controller_action_requested(action: Dictionary) -> void:
	submit_action(LOCAL_PLAYER_ID, action)


# Triggered when PauseMenu requests saving the current game state
func _on_pause_menu_save_requested() -> void:
	var save_data: Dictionary = _build_save_data()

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

	_apply_save_data(save_data)

	$PauseMenu.visible = false
	print("Loaded from: ", file_name)
