extends Node2D
class_name GameScene

# Save version. Increase when save format changes
const SAVE_VERSION: int = 7
# Seconds to pause after each step, so movement can be followed by eye
const STEP_DELAY: float = 0.1

# Scene used to give this computer's player their controls
const PLAYER_CONTROLLER_SCENE: PackedScene = preload("res://scenes/characters/controllers/player_controller.tscn")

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

# Saved characters of slots nobody is playing right now, by slot, until someone picks them (host only)
var away_characters: Dictionary[int, Dictionary] = {}
# Each player's current action, by slot
var pending_actions: Dictionary[int, Action] = {}

# Client: the empty slot whose new character is being made in Character Creation
var _creating_slot: int = 0

# Lock to keep only one turn cycle running at a time
var is_processing_turn: bool = false

# True when anything has changed since the last save or load (host only)
var has_unsaved_changes: bool = false
# What to do once the host confirms leaving in the Leave Dialog
var _pending_leave: Callable

@onready var world: World = $World
@onready var turn_manager: TurnManager = $TurnManager
@onready var world_clock: WorldClock = $WorldClock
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

	# Characters joining or leaving the world join or leave the turn order
	world.character_spawned.connect(_on_world_character_spawned)
	world.character_removed.connect(_on_world_character_removed)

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
		world.spawn_starting_entities()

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


# ==============================================================================
# Characters
# ==============================================================================

# A character joined the world: it joins the turn order and gets its controls or NPC AI
func _on_world_character_spawned(character: Character) -> void:
	turn_manager.register_character(character)

	# Decide who controls it from this computer: this person, the NPC AI (host only), or nobody
	if character.is_player and character.slot == Network.local_slot:
		_add_local_player_controls(character)
	elif not character.is_player and multiplayer.is_server():
		character.set_controller(NPCController.new())


# A character is leaving the world: forget its turn and its queued action
func _on_world_character_removed(character: Character) -> void:
	if character.is_player:
		pending_actions.erase(character.slot)
	turn_manager.unregister_character(character)


# Lets the person at this computer control the character, and follows it with the camera
func _add_local_player_controls(character: Character) -> void:
	# Input turns into actions for this character
	var controller: PlayerController = PLAYER_CONTROLLER_SCENE.instantiate()
	controller.tile_map = world.tile_map
	controller.action_requested.connect(_on_player_controller_action_requested)
	character.set_controller(controller)

	# The inventory window shows this character's inventory
	inventory_window.set_inventory(character.inventory)

	# The camera follows the character
	var camera := Camera2D.new()
	character.add_child(camera)
	camera.make_current()


# Spawns a slot's character from where it waited, or a default one if the slot is empty
func _spawn_player_character(slot: int) -> void:
	var data: Dictionary = away_characters.get(slot, {})
	away_characters.erase(slot)
	if data.is_empty():
		data = _build_new_character(slot, {})
	world.spawn_entity(data)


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
	for slot in world.players.keys():
		if slot not in joined_slots:
			away_characters[slot] = world.players[slot].save()
			world.despawn_entity(world.players[slot].entity_id)

	for slot in joined_slots:
		if not world.players.has(slot):
			_spawn_player_character(slot)

	# Players still picking see which slots just changed
	_send_slot_lists()


# ==============================================================================
# Action Pipeline
# ==============================================================================

# The single entry point for all player actions
func submit_action(slot: int, action: Action) -> void:
	# Get the character this player controls
	var actor: Character = world.players.get(slot)
	if actor == null:
		push_warning("[Actions] No player in slot %d" % slot)
		return

	# Check action validity
	if not action.is_valid(world, actor):
		return

	# Replace current actions with new actions
	actor.clear_path()
	pending_actions[slot] = action
	has_unsaved_changes = true

	# Start the synchronized turn cycle (if not already running)
	_start_turn_cycle()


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
		var actor: Character = world.players[slot]
		if not pending_actions[slot].can_progress(world, actor):
			pending_actions.erase(slot)
			actor.clear_path()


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
		# Perform one step of the action, then remove it once it's finished
		if pending_actions[actor.slot].perform(world, actor):
			pending_actions.erase(actor.slot)
		return true

	# 4. NPC Turn: the controller picks an action, which is checked like a player's
	actor.clear_path()
	var action: Action = actor.controller.choose_action() if actor.controller else null
	# An action that can't happen right now becomes a wait, so the NPC still decides how its turn is spent
	if action == null or not action.is_valid(world, actor):
		action = WaitAction.new()
	action.perform(world, actor)

	# An NPC's turn always ends, even if its action finished without using energy
	if actor.can_act():
		actor.consume_energy()
	return true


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
	for character in world.players.values():
		if character.has_path():
			return true

	return false


# ==============================================================================
# Save & Load
# ==============================================================================

# Collects the whole game state into a Dictionary that can be written to a save file
func _build_save_data() -> Dictionary:
	var save_data: Dictionary = {
		"version": SAVE_VERSION,
		"total_ticks": world_clock.total_ticks,
		"away_characters": away_characters,
	}
	# The world adds its entities and next entity ID
	save_data.merge(world.save())
	return save_data


# Rebuilds the world from a save Dictionary. Returns true on success
func _apply_save_data(save_data: Dictionary) -> bool:
	# Refuse saves written in an older format
	if int(save_data.get("version", 1)) < SAVE_VERSION:
		push_warning("[Save] Save file uses an old format and can't be loaded")
		return false

	world.load_data(save_data)

	# Characters nobody was playing wait in their slots. JSON turns the slot keys into text
	away_characters.clear()
	if multiplayer.is_server():
		var away_data: Dictionary = save_data.get("away_characters", {})
		for slot_text in away_data:
			away_characters[int(slot_text)] = away_data[slot_text]

	world_clock.set_total_ticks(int(save_data.get("total_ticks", 0)))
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
	if world.players.has(slot):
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
	if world.players.has(slot):
		return {"slot": slot, "state": "taken", "label": _describe_character(world.players[slot].save())}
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
func _host_receive_action(action_data: Dictionary) -> void:
	if not multiplayer.is_server():
		return

	# Unknown types and fields of the wrong type are refused
	var action: Action = Actions.from_dict(action_data)
	if action == null:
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


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Triggered when PlayerController requests an action for this computer's player
func _on_player_controller_action_requested(action: Action) -> void:
	_request_local_action(action)


# Triggered when the inventory window asks to drop items from a slot
func _on_inventory_window_drop_requested(slot_index: int, count: int) -> void:
	_request_local_action(DropAction.new(slot_index, count))


# Sends an action for this computer's player: the host handles it directly, a client sends it to the host
func _request_local_action(action: Action) -> void:
	if multiplayer.is_server():
		submit_action(Network.local_slot, action)
	else:
		_host_receive_action.rpc_id(1, action.to_dict())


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
