extends Node2D

# Save version. Increase when save format changes
const SAVE_VERSION: int = 7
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

# A new player character, before Character Creation's choices are added
const NEW_PLAYER_CHARACTER: Dictionary = {
	"kind": "character",
	"name": "Player",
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
# Player characters in the world, by slot
var players: Dictionary[int, Character] = {}

# Saved characters of slots nobody is playing right now, by slot, until someone picks them (host only)
var away_characters: Dictionary[int, Dictionary] = {}
# ID for new entities
var next_entity_id: int = 1
# Store action + player character, by slot
var pending_actions: Dictionary[int, Dictionary] = {}

# Client: the empty slot whose new character is being made in Character Creation
var _creating_slot: int = 0

# Lock to keep only one turn cycle running at a time
var is_processing_turn: bool = false

# True when anything has changed since the last save or load (host only)
var has_unsaved_changes: bool = false
# What to do once the host confirms leaving in the Leave Dialog
var _pending_leave: Callable

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var turn_manager: TurnManager = $TurnManager
@onready var world_clock: WorldClock = $WorldClock
@onready var ground_items_root: Node2D = $GroundItems
@onready var characters_root: Node2D = $Characters
@onready var inventory_window: InventoryWindow = $InventoryWindow
@onready var slot_picker: SlotPicker = $JoinMenu/SlotPicker
@onready var character_creation: CharacterCreation = $JoinMenu/CharacterCreation
@onready var leave_dialog: LeaveDialog = $LeaveDialog

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Closing the window asks first, like Quit does
	get_tree().set_auto_accept_quit(false)

	# Set up pathfinding grid
	_setup_astar()

	# The world clock follows every tick the turn system advances
	turn_manager.tick_advanced.connect(world_clock.advance_tick)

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

		# A new game's host character was made in Character Creation on the title screen
		if not SaveManager.pending_host_character.is_empty():
			away_characters[Network.HOST_SLOT] = _build_new_character(Network.HOST_SLOT, SaveManager.pending_host_character)
	SaveManager.pending_host_character = {}

	# A new world hasn't been saved yet
	has_unsaved_changes = not is_loaded

	# The host always plays the host's slot, and is always in the game
	Network.local_slot = Network.HOST_SLOT
	Network.register_player(multiplayer.get_unique_id(), Network.HOST_SLOT)
	_match_characters_to_joined_slots()


# Waits for the connection to the host, then asks to join
func _start_as_client() -> void:
	$PauseMenu.set_host_mode(false)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	slot_picker.show_waiting()


# Called when the node leaves the scene tree
func _exit_tree() -> void:
	# The title screen closes straight away again
	get_tree().set_auto_accept_quit(true)


# Called for engine notifications, such as the window's close button
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_request_leave("Quit", _quit_game)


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
	if character.is_player and character.slot == Network.local_slot:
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
			players.erase(character.slot)
			pending_actions.erase(character.slot)
		turn_manager.unregister_character(character)

	entity.queue_free()

	# Tell every client to remove it too
	if multiplayer.is_server():
		_client_despawn_entity.rpc(entity_id)


# Spawns a slot's character from where it waited, or a default one if the slot is empty
func _spawn_player_character(slot: int) -> void:
	var data: Dictionary = away_characters.get(slot, {})
	away_characters.erase(slot)
	if data.is_empty():
		data = _build_new_character(slot, {})
	spawn_entity(data)


# Builds a new player character from Character Creation's choices. Anything not chosen uses the defaults
func _build_new_character(slot: int, choices: Dictionary) -> Dictionary:
	var data: Dictionary = NEW_PLAYER_CHARACTER.duplicate(true)
	data.merge(choices, true)
	data["slot"] = slot
	return data


# Host: puts the characters of joined slots in the world, and the rest away in their slots
func _match_characters_to_joined_slots() -> void:
	var joined_slots: Array[int] = Network.get_joined_slots()

	# keys() returns a copy, so despawning inside the loop is safe
	for slot in players.keys():
		if slot not in joined_slots:
			away_characters[slot] = players[slot].save()
			despawn_entity(players[slot].entity_id)

	for slot in joined_slots:
		if not players.has(slot):
			_spawn_player_character(slot)

	# Players still picking see which slots just changed
	_send_slot_lists()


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
			players[character.slot] = character
		turn_manager.register_character(character)


# ==============================================================================
# Action Pipeline
# ==============================================================================

# The single entry point for all player actions
func submit_action(slot: int, action: Dictionary) -> void:
	# Get the character this player controls
	var actor: Character = players.get(slot)
	if actor == null:
		push_warning("[Actions] No player in slot %d" % slot)
		return

	# Check action validity
	if not _is_action_valid(actor, action):
		return

	# Replace current actions with new actions
	actor.clear_path()
	pending_actions[slot] = action
	has_unsaved_changes = true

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
	for slot in pending_actions.keys():
		var actor: Character = players[slot]
		if not _can_progress(actor, pending_actions[slot]):
			pending_actions.erase(slot)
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

	# 2. Pick the first ready character with something to do. Idle players are skipped, so a ready NPC
	# can never make them lose their turn
	var actor: Character = null
	for character in ready_characters:
		if not character.is_player or pending_actions.has(character.slot):
			actor = character
			break

	# Only idle players are ready, so time has to pass for another player's action; they wait a full turn
	if actor == null:
		for character in ready_characters:
			character.consume_energy()
		return false

	# 3. Player Turn
	if actor.is_player:
		var action: Dictionary = pending_actions[actor.slot]

		# Perform one step of the action, then remove it once it's finished
		if _perform_action(actor, action):
			pending_actions.erase(actor.slot)
		return true

	# 4. NPC Turn: the controller picks an action, which runs like a player's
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
		"total_ticks": world_clock.total_ticks,
		"next_entity_id": next_entity_id,
		"entities": entity_data,
		"away_characters": away_characters,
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

	# Characters nobody was playing wait in their slots. JSON turns the slot keys into text
	away_characters.clear()
	if multiplayer.is_server():
		var away_data: Dictionary = save_data.get("away_characters", {})
		for slot_text in away_data:
			away_characters[int(slot_text)] = away_data[slot_text]

	# Restore world counters
	world_clock.set_total_ticks(int(save_data.get("total_ticks", 0)))
	next_entity_id = max(next_entity_id, int(save_data.get("next_entity_id", 1)))
	return true


# Host: writes the world to the current save file. Returns true on success
func _save_game() -> bool:
	var file_name = SaveManager.current_save_file
	if file_name.is_empty():
		file_name = SaveManager.get_next_save_file_name()
	if not SaveManager.save_game(file_name, _build_save_data()):
		return false

	has_unsaved_changes = false
	print("Saved to ", file_name)
	return true


# Host: replaces the world with a save file, then sends every client back to the title screen
func _load_save_file(file_name: String) -> void:
	var previous_save_file: String = SaveManager.current_save_file
	var save_data = SaveManager.load_game(file_name)
	if save_data.is_empty():
		print("Failed to load save file: ", file_name)
		return

	if not _apply_save_data(save_data):
		# Keep saving to the file this world came from, not the refused one
		SaveManager.current_save_file = previous_save_file
		return

	# Clients' slots belong to the old world, so send them back to the title screen to rejoin this one
	Network.disconnect_all_clients()
	_match_characters_to_joined_slots()
	has_unsaved_changes = false

	$PauseMenu.visible = false
	print("Loaded from: ", file_name)


# ==============================================================================
# Leaving the Game
# ==============================================================================

# Leaves by calling leave, after asking the host if there are unsaved changes or other players would be disconnected
func _request_leave(action_name: String, leave: Callable) -> void:
	# Clients can't save, and nobody else depends on them staying
	if not multiplayer.is_server():
		leave.call()
		return

	# Nothing to warn about, so leave straight away
	var asks_about_unsaved: bool = has_unsaved_changes and Settings.confirm_unsaved_leave
	var other_player_count: int = multiplayer.get_peers().size()
	if not asks_about_unsaved and other_player_count == 0:
		leave.call()
		return

	# The Leave Dialog calls back with the host's choice
	_pending_leave = leave
	leave_dialog.ask(action_name, asks_about_unsaved, other_player_count)


# Closes the game, telling every other player first
func _quit_game() -> void:
	Network.leave_game()
	get_tree().quit()


# ==============================================================================
# Network Sync
# ==============================================================================

# Client: shows a pile's new count after part of it was picked up
@rpc("authority", "call_remote", "reliable")
func _client_set_ground_item_count(entity_id: int, new_count: int) -> void:
	var ground_item := entities.get(entity_id) as GroundItem
	if ground_item:
		ground_item.set_count(new_count)


# Host: a client's Game Scene is ready, so send it the slots to pick from
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_join_request() -> void:
	if not multiplayer.is_server():
		return

	_send_slot_list(multiplayer.get_remote_sender_id())


# Host: a client picked a slot. choices is empty for an existing character, or Character Creation's choices for an empty slot
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_slot_pick(slot, choices) -> void:
	if not multiplayer.is_server():
		return

	var peer_id: int = multiplayer.get_remote_sender_id()
	if Network.has_joined(peer_id):
		return

	# Someone else may have got there first, so send a fresh list with the reason
	var refusal: String = _check_slot_pick(slot, choices)
	if not refusal.is_empty():
		_send_slot_list(peer_id, refusal)
		return

	# A new character waits in its slot like any other, so it spawns the same way
	if not choices.is_empty():
		away_characters[slot] = _build_new_character(slot, {
			"name": CharacterCreation.clean_name(choices["name"]),
			"species": choices["species"],
			"class": choices["class"],
		})
		has_unsaved_changes = true
	Network.register_player(peer_id, slot)

	# Send the world first, so the character spawned next lands on top of it.
	# Characters waiting in their slots stay on the host
	var world_data: Dictionary = _build_save_data()
	world_data.erase("away_characters")
	_client_receive_world.rpc_id(peer_id, world_data, slot)
	_match_characters_to_joined_slots()


# Host: returns why a slot pick is refused, or "" if it's allowed. Both values come from the network
func _check_slot_pick(slot, choices) -> String:
	if not (slot is int and choices is Dictionary) or slot <= Network.HOST_SLOT or slot > Network.SLOT_COUNT:
		return "That slot doesn't exist."
	if players.has(slot):
		return "Someone else just picked that character."

	var has_character: bool = away_characters.has(slot)
	if choices.is_empty() and not has_character:
		return "That slot is empty."
	if not choices.is_empty() and has_character:
		return "Someone else just made a character in that slot."
	if not choices.is_empty() and not CharacterCreation.is_valid_choice(choices):
		return "That character can't be made."
	return ""


# Host: sends one peer the joining players' slots, with an optional message shown under them
func _send_slot_list(peer_id: int, message: String = "") -> void:
	var slots: Array[Dictionary] = []
	for slot in range(Network.HOST_SLOT + 1, Network.SLOT_COUNT + 1):
		slots.append(_describe_slot(slot))
	_client_receive_slots.rpc_id(peer_id, slots, message)


# Host: sends a fresh slot list to everyone who is connected but hasn't picked yet
func _send_slot_lists() -> void:
	for peer_id in multiplayer.get_peers():
		if not Network.has_joined(peer_id):
			_send_slot_list(peer_id)


# Host: describes a slot for the slot picker
func _describe_slot(slot: int) -> Dictionary:
	if players.has(slot):
		return {"slot": slot, "state": "taken", "label": _describe_character(players[slot].save())}
	if away_characters.has(slot):
		return {"slot": slot, "state": "free", "label": _describe_character(away_characters[slot])}
	return {"slot": slot, "state": "empty", "label": ""}


# Returns a character's name, species and class as one line, e.g. "Mei, Human Warrior"
func _describe_character(data: Dictionary) -> String:
	var species: SpeciesResource = load(data.get("species", ""))
	var character_class: ClassResource = load(data.get("class", ""))
	return "%s, %s %s" % [
		data.get("name", ""),
		species.display_name if species else "",
		character_class.display_name if character_class else "",
	]


# Host: a client wants its character to do something
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_action(action: Dictionary) -> void:
	if not multiplayer.is_server():
		return

	# The sender decides whose action it is, never the action itself
	submit_action(Network.get_slot(multiplayer.get_remote_sender_id()), action)


# Client: shows the slots to pick from, or why the last pick was refused
@rpc("authority", "call_remote", "reliable")
func _client_receive_slots(slots: Array, message: String) -> void:
	# Already in the world, so there's nothing to pick
	if Network.local_slot != 0:
		return

	slot_picker.show_slots(slots, message)
	# A plain update while making a character keeps Character Creation open; a refusal goes back to the slots
	if character_creation.visible:
		if message.is_empty():
			slot_picker.close()
		else:
			character_creation.close()


# Client: the host accepted the pick, so replace the whole world with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_world(world_data: Dictionary, slot: int) -> void:
	# Set before the character arrives, so it gets this computer's controls
	Network.local_slot = slot
	slot_picker.close()
	character_creation.close()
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
		submit_action(Network.local_slot, action)
	else:
		_host_receive_action.rpc_id(1, action)


# Host: sends a player's changed inventory to that player
func _on_character_inventory_changed(character: Character) -> void:
	if not character.is_player:
		return
	# The host's own inventory is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id == 0 or peer_id == multiplayer.get_unique_id():
		return
	_client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())


# Triggered when PauseMenu requests saving the current game state
func _on_pause_menu_save_requested() -> void:
	if not multiplayer.is_server():
		return

	_save_game()


# Triggered when PauseMenu requests loading a specific save file
func _on_pause_menu_load_requested(file_name: String) -> void:
	if not multiplayer.is_server():
		return

	_request_leave("Load", _load_save_file.bind(file_name))


# Triggered when PauseMenu's Quit button is pressed
func _on_pause_menu_quit_requested() -> void:
	_request_leave("Quit", _quit_game)


# Triggered when the host chooses Save and Leave in the Leave Dialog
func _on_leave_dialog_save_and_leave_chosen() -> void:
	# Stay if the save failed, so nothing is lost
	if _save_game():
		_pending_leave.call()


# Triggered when the host chooses to leave without saving in the Leave Dialog
func _on_leave_dialog_leave_chosen() -> void:
	_pending_leave.call()


# Triggered on a client once it has connected to the host
func _on_connected_to_server() -> void:
	_host_receive_join_request.rpc_id(1)


# Triggered on the host when a client disconnects
func _on_peer_disconnected(peer_id: int) -> void:
	Network.unregister_player(peer_id)
	_match_characters_to_joined_slots()


# Leaves the game: from Return to Title, a failed connection, or the host leaving
func _return_to_title() -> void:
	# We're the one leaving, so stop reacting to other players disconnecting
	if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)

	Network.leave_game()
	get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


# Triggered when PauseMenu's Return to Title button is pressed
func _on_pause_menu_return_to_title_requested() -> void:
	_request_leave("Return to Title", _return_to_title)


# Client: the connection attempt gave up
func _on_connection_failed() -> void:
	Network.disconnect_message = "Couldn't connect to the host."
	_return_to_title()


# Client: the host returned to title, quit, loaded another save, or lost connection
func _on_server_disconnected() -> void:
	Network.disconnect_message = "The host has closed the current save."
	_return_to_title()


# Client: asks the host for an existing character
func _on_slot_picker_existing_character_picked(slot: int) -> void:
	_host_receive_slot_pick.rpc_id(1, slot, {})


# Client: an empty slot was picked, so make its character first
func _on_slot_picker_new_character_picked(slot: int) -> void:
	_creating_slot = slot
	slot_picker.close()
	character_creation.open()


# Client: asks the host for the empty slot with the new character's choices
func _on_character_creation_character_created(choices: Dictionary) -> void:
	character_creation.close()
	slot_picker.show_waiting("Joining...")
	_host_receive_slot_pick.rpc_id(1, _creating_slot, choices)


# Client: back from Character Creation to the slots
func _on_character_creation_back_requested() -> void:
	slot_picker.visible = true


# Client: leaves instead of picking a slot
func _on_slot_picker_back_requested() -> void:
	_return_to_title()
