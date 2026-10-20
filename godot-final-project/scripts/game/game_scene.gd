extends Node2D

# Save version. Increase when save format changes
const SAVE_VERSION: int = 6
# Seconds to pause after each step, so movement can be followed by eye
const STEP_DELAY: float = 0.1

# Scenes used to build entities at runtime
const CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/character.tscn")
const PLAYER_CONTROLLER_SCENE: PackedScene = preload("res://scenes/characters/controllers/player_controller.tscn")
const GROUND_ITEM_SCENE: PackedScene = preload("res://scenes/items/ground_item.tscn")

# The scene to build for each kind of entity
const ENTITY_SCENES: Dictionary = {
	"character": CHARACTER_SCENE,
	"ground_item": GROUND_ITEM_SCENE,
}

# The entities a new world starts with, written like saved entity data
const STARTING_ENTITIES: Array[Dictionary] = [
	{
		"kind": "character",
		"species": "res://data/species/placeholder_species.tres",
		"class": "res://data/classes/placeholder_class.tres",
		"team": Character.Team.HOSTILE,
		"grid_x": 5,
		"grid_y": 5,
	},
	{
		"kind": "ground_item",
		"item": "res://data/items/wood.tres",
		"count": 5,
		"grid_x": 3,
		"grid_y": 2,
	},
	{
		"kind": "ground_item",
		"item": "res://data/items/sword.tres",
		"count": 1,
		"grid_x": 2,
		"grid_y": 4,
	},
]

# The character every newly joined player gets
const NEW_PLAYER_CHARACTER: Dictionary = {
	"kind": "character",
	"species": "res://data/species/placeholder_species.tres",
	"class": "res://data/classes/placeholder_class.tres",
	"team": Character.Team.PLAYER,
	"grid_x": 0,
	"grid_y": 0,
	"inventory": [
		{"slot": 0, "item": "res://data/items/wood.tres", "count": 10},
		{"slot": 1, "item": "res://data/items/sword.tres", "count": 1},
	],
}

# Pathfinding grid matching the tile map
var astar: AStarGrid2D

# Every entity in the world
var entities: Dictionary[int, Entity] = {}
# Store list of player controlled characters
var players: Dictionary[String, Character] = {}

# Players who are in the game right now (host only)
var joined_player_ids: Array[String] = []
# Saved characters of players who aren't in the game, by player ID, until they come back (host only)
var away_players: Dictionary[String, Dictionary] = {}
# ID for new entities
var next_entity_id: int = 1
# Store action + player character
var pending_actions: Dictionary[String, Dictionary] = {}

# Lock to keep only one turn cycle running at a time
var is_processing_turn: bool = false

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var turn_manager: TurnManager = $TurnManager
@onready var ground_items_root: Node2D = $GroundItems
@onready var characters_root: Node2D = $Characters
@onready var inventory_window: InventoryWindow = $InventoryWindow

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Set up pathfinding grid
	_setup_astar()

	# Clients get the world from the host instead of building their own
	if multiplayer.is_server():
		_start_as_host()
	else:
		_start_as_client()


# Builds the world from a save or from scratch, then adds the host's player
func _start_as_host() -> void:
	$PauseMenu.set_host_mode(true)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

	# Load the pending save if there is one, otherwise start a new world
	var is_loaded: bool = false
	if not SaveManager.pending_save_data.is_empty():
		is_loaded = _apply_save_data(SaveManager.pending_save_data)
		SaveManager.pending_save_data = {}
		# A refused save must not be overwritten by the new world, so save to a new file instead
		if not is_loaded:
			SaveManager.current_save_file = ""

	if not is_loaded:
		_spawn_starting_entities()

	# The host's own player is always in the game
	Network.register_player(multiplayer.get_unique_id(), Network.local_player_id)
	joined_player_ids.append(Network.local_player_id)
	_match_characters_to_joined_players()


# Waits for the connection to the host, then asks to join
func _start_as_client() -> void:
	$PauseMenu.set_host_mode(false)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_return_to_title)
	multiplayer.server_disconnected.connect(_return_to_title)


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
# Entity Registry & Spawning
# ==============================================================================

# Creates an entity from its data and adds it to the world
func spawn_entity(data: Dictionary, entity_id: int = -1) -> Entity:
	# Pick the scene for this kind of entity
	var kind: String = str(data.get("kind", ""))
	if not ENTITY_SCENES.has(kind):
		push_warning("[Entities] Unknown kind: %s" % kind)
		return null

	# Build the entity from its data before it enters the scene tree
	var entity: Entity = ENTITY_SCENES[kind].instantiate()
	entity.tile_map = tile_map
	entity.entity_id = entity_id
	entity.load_data(data)

	# Items go in their own container so they draw under characters
	var character := entity as Character
	if character:
		characters_root.add_child(character)
	else:
		ground_items_root.add_child(entity)
	_register_entity(entity)

	# Characters also need someone (or something) to control them
	if character:
		_set_up_character(character)

	# Tell every client to create the same entity
	if multiplayer.is_server():
		_client_spawn_entity.rpc(entity.save(), entity.entity_id)

	return entity


# Gives a character its controls or NPC AI, and syncs its inventory (host only)
func _set_up_character(character: Character) -> void:
	# Decide who controls it from this computer: this person, the NPC AI (host only), or nobody
	if character.player_id == Network.local_player_id:
		_add_local_player_controls(character)
	elif not character.is_player and multiplayer.is_server():
		var npc_controller := NPCController.new()
		npc_controller.name = "NPCController"
		character.add_child(npc_controller)

	# Send inventory changes to the player who owns it
	if multiplayer.is_server():
		character.inventory.changed.connect(_on_character_inventory_changed.bind(character))


# Lets the person at this computer control the character, and follows it with the camera
func _add_local_player_controls(character: Character) -> void:
	# Input turns into actions for this character
	var controller: PlayerController = PLAYER_CONTROLLER_SCENE.instantiate()
	controller.tile_map = tile_map
	controller.action_requested.connect(_on_player_controller_action_requested)
	character.add_child(controller)

	# The inventory window shows this character's inventory
	inventory_window.set_inventory(character.inventory)

	# The camera follows the character
	var camera := Camera2D.new()
	character.add_child(camera)
	camera.make_current()


# Removes an entity from the world and from every lookup table
func despawn_entity(entity_id: int) -> void:
	var entity: Entity = entities.get(entity_id)
	if entity == null:
		return

	# Forget it everywhere before freeing it, so nothing holds a broken reference
	entities.erase(entity_id)
	var character := entity as Character
	if character:
		if character.is_player:
			players.erase(character.player_id)
			pending_actions.erase(character.player_id)
		turn_manager.unregister_character(character)

	entity.queue_free()

	# Tell every client to remove it too
	if multiplayer.is_server():
		_client_despawn_entity.rpc(entity_id)


# Spawns a player's character: the one they had before if they were away, otherwise a new one
func _spawn_player_character(player_id: String) -> void:
	var data: Dictionary = away_players.get(player_id, {})
	away_players.erase(player_id)
	if data.is_empty():
		data = NEW_PLAYER_CHARACTER.duplicate()
		data["player_id"] = player_id
	spawn_entity(data)


# Host: gives every joined player a character, and puts away the characters of players who left
func _match_characters_to_joined_players() -> void:
	# keys() returns a copy, so despawning inside the loop is safe
	for player_id in players.keys():
		if player_id not in joined_player_ids:
			away_players[player_id] = players[player_id].save()
			despawn_entity(players[player_id].entity_id)

	for player_id in joined_player_ids:
		if not players.has(player_id):
			_spawn_player_character(player_id)


# Fills a new world with the starting entities
func _spawn_starting_entities() -> void:
	for entity_data in STARTING_ENTITIES:
		spawn_entity(entity_data)


# Adds an entity to the lookup tables. Characters also join the players table and the turn order
func _register_entity(entity: Entity) -> void:
	# Assign a new ID if the entity doesn't have one
	if entity.entity_id < 0:
		entity.entity_id = next_entity_id

	# Never hand out an ID that's already taken, including ones restored from a save
	next_entity_id = max(next_entity_id, entity.entity_id + 1)
	entities[entity.entity_id] = entity

	# Only characters can be players and take turns
	var character := entity as Character
	if character:
		if character.is_player:
			players[character.player_id] = character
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

			# Reject moves that can't take a single step right now (own tile, blocked, map edge)
			if _find_path(actor, destination).size() < 2:
				return false

			return true
		
		Actions.PICK_UP:
			# Always allowed: with nothing on the tile, it's a wait
			return true

		Actions.DROP:
			# Slot and count come from the network, so check their types before using them
			if not (action.get("slot") is int and action.get("count") is int):
				return false
			return _can_drop(actor, action)
	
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

	# Keep going until no player has anything to do and no NPC is ready
	_end_stuck_player_actions()
	while has_active_player_actions() or has_ready_npcs():
		await _take_paced_step()
		_end_stuck_player_actions()

	# Release the lock once all characters have finished their turns for this round
	is_processing_turn = false


# Takes one step, then pauses briefly if someone acted
func _take_paced_step() -> void:
	if _take_step():
		# false = the timer stops while the game is paused
		await get_tree().create_timer(STEP_DELAY, false).timeout


# Ends player actions that can't make progress right now, before any time passes
func _end_stuck_player_actions() -> void:
	# keys() returns a copy, so erasing inside the loop is safe
	for player_id in pending_actions.keys():
		var actor: Character = players[player_id]
		if not _can_progress(actor, pending_actions[player_id]):
			pending_actions.erase(player_id)
			actor.clear_path()


# Returns true if the action can do something on the actor's next turn
func _can_progress(actor: Character, action: Dictionary) -> bool:
	match action["type"]:
		Actions.MOVE:
			# The current path is still usable
			if actor.has_path() and not is_tile_blocked_for(actor, actor.path[0]):
				return true

			# Otherwise, check whether a new path could take at least one step
			return _find_path(actor, action["destination"]).size() >= 2

		Actions.DROP:
			# The slot may have changed since the action was sent
			return _can_drop(actor, action)

	return true


# Advances time and lets the next ready character act. Returns true if someone acted
func _take_step() -> bool:
	# 1. Advance simulation ticks until at least one character has enough energy
	var ready_characters: Array[Character] = turn_manager.advance_ticks_until_ready()
	if ready_characters.is_empty():
		return false

	var actor: Character = ready_characters[0]

	# 2. Player Turn
	if actor.is_player:
		var action: Dictionary = pending_actions.get(actor.player_id, {})

		# Player has no queued action while another actor acts; wait a full turn
		if action.is_empty():
			actor.consume_energy()
			return false

		# Perform one step of the action, then remove it once it's finished
		if _perform_action(actor, action):
			pending_actions.erase(actor.player_id)
		return true

	# 3. NPC Turn: the controller picks an action, which runs like a player's
	var npc_controller := actor.get_node_or_null("NPCController") as NPCController
	if npc_controller:
		actor.clear_path()
		_perform_action(actor, npc_controller.choose_action())

	# An NPC's turn always ends, even if it couldn't move or has no controller
	if actor.can_act():
		actor.consume_energy()
	return true


# Performs one step of an action. Returns true when the action is finished
func _perform_action(actor: Character, action: Dictionary) -> bool:
	match action["type"]:
		Actions.MOVE:
			return _perform_move(actor, action)
		Actions.PICK_UP:
			return _perform_pick_up(actor)
		Actions.DROP:
			return _perform_drop(actor, action)

	# Unknown actions finish immediately so they can't block the turn cycle
	push_warning("[Actions] No handler for action type: %s" % action["type"])
	return true


# Moves the actor one tile towards the destination. Returns true when the move is finished
func _perform_move(actor: Character, action: Dictionary) -> bool:
	# Calculate a path if there is none yet, or if the next tile has become blocked
	if not actor.has_path() or is_tile_blocked_for(actor, actor.path[0]):
		actor.set_path(_find_path(actor, action["destination"]))

	# No tiles left to walk: the actor has arrived, or is as close as it can get
	if not actor.has_path():
		return true

	# Consume energy and step one tile
	actor.consume_energy()
	actor.continue_path()
	
	# Show the step on every client
	_client_move_character.rpc(actor.entity_id, actor.grid_pos)
	
	# Players pick up whatever is on the tile they stepped onto, as part of the step
	if actor.is_player:
		_pick_up_items_at(actor, actor.grid_pos)

	# The move is finished once the whole path has been walked
	return not actor.has_path()


# Picks up everything on the actor's tile, using one action's worth of energy. Always finishes in one turn
func _perform_pick_up(actor: Character) -> bool:
	actor.consume_energy()
	_pick_up_items_at(actor, actor.grid_pos)
	return true


# Drops items from an inventory slot onto the actor's tile, using one action's worth of energy. Always finishes in one turn
func _perform_drop(actor: Character, action: Dictionary) -> bool:
	# Read the item before removing it, since an emptied slot forgets what it held
	var item_path: String = actor.inventory.get_slot_item(action["slot"])
	if not actor.inventory.remove_from_slot(action["slot"], action["count"]):
		return true

	actor.consume_energy()
	_drop_items_at(item_path, action["count"], actor.grid_pos)
	return true


# Returns true if the slot holds at least the number of items being dropped
func _can_drop(actor: Character, action: Dictionary) -> bool:
	return action["count"] > 0 and actor.inventory.get_slot_count(action["slot"]) >= action["count"]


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

# Returns the path from the actor towards the destination, ending as close as it can get
func _find_path(actor: Character, destination: Vector2i) -> Array[Vector2i]:
	_refresh_astar_obstacles(actor)
	# true = if the destination can't be reached, path to the closest reachable tile instead
	return astar.get_id_path(actor.grid_pos, _clamp_to_map(destination), true)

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
# Ground Items
# ==============================================================================

# Returns every ground item on a tile
func _get_ground_items_at(tile: Vector2i) -> Array[GroundItem]:
	var found: Array[GroundItem] = []
	for entity in entities.values():
		var ground_item := entity as GroundItem
		if ground_item and ground_item.grid_pos == tile:
			found.append(ground_item)
	return found


# Host: moves the items on a tile into the actor's inventory, leaving behind what doesn't fit
func _pick_up_items_at(actor: Character, tile: Vector2i) -> void:
	# found is a separate Array, so despawning inside the loop is safe
	for ground_item in _get_ground_items_at(tile):
		var left_over: int = actor.inventory.add_item(ground_item.item_path, ground_item.count)
		if left_over == 0:
			despawn_entity(ground_item.entity_id)
		elif left_over < ground_item.count:
			_set_ground_item_count(ground_item, left_over)


# Host: puts items on a tile, adding to a pile of the same item if there is one
func _drop_items_at(item_path: String, count: int, tile: Vector2i) -> void:
	for ground_item in _get_ground_items_at(tile):
		if ground_item.item_path == item_path:
			_set_ground_item_count(ground_item, ground_item.count + count)
			return

	spawn_entity({
		"kind": "ground_item",
		"item": item_path,
		"count": count,
		"grid_x": tile.x,
		"grid_y": tile.y,
	})


# Host: changes a pile's count here and on every client
func _set_ground_item_count(ground_item: GroundItem, new_count: int) -> void:
	ground_item.set_count(new_count)
	_client_set_ground_item_count.rpc(ground_item.entity_id, new_count)


# ==============================================================================
# Save & Load
# ==============================================================================

# Collects the whole game state into a Dictionary that can be written to a save file
func _build_save_data() -> Dictionary:
	# Save every entity under its entity ID
	var entity_data: Dictionary = {}
	for entity_id in entities:
		entity_data[str(entity_id)] = entities[entity_id].save()

	return {
		"version": SAVE_VERSION,
		"total_ticks": turn_manager.total_ticks,
		"next_entity_id": next_entity_id,
		"entities": entity_data,
		"away_players": away_players,
	}

# Rebuilds the world from a save Dictionary. Returns true on success
func _apply_save_data(save_data: Dictionary) -> bool:
	# Refuse saves written in an older format
	if int(save_data.get("version", 1)) < SAVE_VERSION:
		push_warning("[Save] Save file uses an old format and can't be loaded")
		return false

	# Remove the current world so it can be rebuilt from the save
	for entity_id in entities.keys():
		despawn_entity(entity_id)
	next_entity_id = 1

	# Recreate entities in ID order, since registration order decides turn order
	var entity_data: Dictionary = save_data.get("entities", {})
	var entity_ids: Array = entity_data.keys().map(func(id_text): return int(id_text))
	entity_ids.sort()
	for entity_id in entity_ids:
		spawn_entity(entity_data[str(entity_id)], entity_id)

	# Players who were away when the game was saved get their characters back when they join
	away_players.assign(save_data.get("away_players", {}) if multiplayer.is_server() else {})

	# Restore world counters
	turn_manager.total_ticks = int(save_data.get("total_ticks", 0))
	next_entity_id = max(next_entity_id, int(save_data.get("next_entity_id", 1)))
	return true


# ==============================================================================
# Network Sync
# ==============================================================================

# Client: shows a pile's new count after part of it was picked up
@rpc("authority", "call_remote", "reliable")
func _client_set_ground_item_count(entity_id: int, new_count: int) -> void:
	var ground_item := entities.get(entity_id) as GroundItem
	if ground_item:
		ground_item.set_count(new_count)


# Host: a client's Game Scene is ready, so send it the world and give it a character
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_join_request(player_name) -> void:
	if not multiplayer.is_server():
		return

	# The name is the player ID, so two connected players can't share one
	var peer_id: int = multiplayer.get_remote_sender_id()
	var player_id: String = Network.clean_player_name(player_name) if player_name is String else ""
	if player_id.is_empty() or player_id in joined_player_ids:
		push_warning("[Network] Refused a player: the name \"%s\" is already in the game" % player_id)
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)
		return

	Network.register_player(peer_id, player_id)
	joined_player_ids.append(player_id)

	# Send the world first, so the character spawned next lands on top of it.
	# Other players' away characters stay on the host
	var world_data: Dictionary = _build_save_data()
	world_data.erase("away_players")
	_client_receive_world.rpc_id(peer_id, world_data)
	_match_characters_to_joined_players()


# Host: a client wants its character to do something
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_action(action: Dictionary) -> void:
	if not multiplayer.is_server():
		return

	# The sender decides whose action it is, never the action itself
	submit_action(Network.get_player_id(multiplayer.get_remote_sender_id()), action)


# Client: replaces the whole world with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_world(world_data: Dictionary) -> void:
	_apply_save_data(world_data)


# Client: creates an entity the host spawned
@rpc("authority", "call_remote", "reliable")
func _client_spawn_entity(data: Dictionary, entity_id: int) -> void:
	spawn_entity(data, entity_id)


# Client: removes an entity the host despawned
@rpc("authority", "call_remote", "reliable")
func _client_despawn_entity(entity_id: int) -> void:
	despawn_entity(entity_id)


# Client: animates a character the host moved
@rpc("authority", "call_remote", "reliable")
func _client_move_character(entity_id: int, tile: Vector2i) -> void:
	var character := entities.get(entity_id) as Character
	if character:
		character.move_to_tile(tile)


# Client: replaces a character's inventory with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_inventory(entity_id: int, inventory_data: Array) -> void:
	var character := entities.get(entity_id) as Character
	if character:
		character.inventory.load_data(inventory_data)


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Triggered when PlayerController requests an action for this computer's player
func _on_player_controller_action_requested(action: Dictionary) -> void:
	_request_local_action(action)


# Triggered when the inventory window asks to drop items from a slot
func _on_inventory_window_drop_requested(slot_index: int, count: int) -> void:
	_request_local_action(Actions.drop(slot_index, count))


# Sends an action for this computer's player: the host handles it directly, a client sends it to the host
func _request_local_action(action: Dictionary) -> void:
	if multiplayer.is_server():
		submit_action(Network.local_player_id, action)
	else:
		_host_receive_action.rpc_id(1, action)


# Host: sends a player's changed inventory to that player
func _on_character_inventory_changed(character: Character) -> void:
	if not character.is_player:
		return
	# The host's own inventory is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.player_id)
	if peer_id == 0 or peer_id == multiplayer.get_unique_id():
		return
	_client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())


# Triggered when PauseMenu requests saving the current game state
func _on_pause_menu_save_requested() -> void:
	if not multiplayer.is_server():
		return
	
	var save_data: Dictionary = _build_save_data()

	var file_name = SaveManager.current_save_file
	if file_name.is_empty():
		file_name = SaveManager.get_next_save_file_name()
	SaveManager.save_game(file_name, save_data)
	print("Saved to ", file_name)


# Triggered when PauseMenu requests loading a specific save file
func _on_pause_menu_load_requested(file_name: String) -> void:
	if not multiplayer.is_server():
		return
	
	var previous_save_file: String = SaveManager.current_save_file
	var save_data = SaveManager.load_game(file_name)
	if save_data.is_empty():
		print("Failed to load save file: ", file_name)
		return

	if not _apply_save_data(save_data):
		# Keep saving to the file this world came from, not the refused one
		SaveManager.current_save_file = previous_save_file
		return
	_match_characters_to_joined_players()

	$PauseMenu.visible = false
	print("Loaded from: ", file_name)


# Triggered on a client once it has connected to the host
func _on_connected_to_server() -> void:
	_host_receive_join_request.rpc_id(1, Network.local_player_id)


# Triggered on the host when a client disconnects
func _on_peer_disconnected(peer_id: int) -> void:
	joined_player_ids.erase(Network.get_player_id(peer_id))
	Network.unregister_player(peer_id)
	_match_characters_to_joined_players()


# Leaves the game: from Return to Title, a failed connection, or the host leaving
func _return_to_title() -> void:
	# We're the one leaving, so stop reacting to other players disconnecting
	if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)

	Network.leave_game()
	get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


# Triggered when PauseMenu's Return to Title button is pressed
func _on_pause_menu_return_to_title_requested() -> void:
	_return_to_title()
