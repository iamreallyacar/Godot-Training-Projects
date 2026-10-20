extends Node2D
class_name GameScene

# Save version. Increase when save format changes
const SAVE_VERSION: int = 7

# Scene used to give this computer's player their controls
const PLAYER_CONTROLLER_SCENE: PackedScene = preload("res://scenes/characters/controllers/player_controller.tscn")

# True when anything has changed since the last save or load (host only)
var has_unsaved_changes: bool = false
# What to do once the host confirms leaving in the Leave Dialog
var _pending_leave: Callable

@onready var world: World = $World
@onready var action_system: ActionSystem = $ActionSystem
@onready var slots: Slots = $Slots
@onready var turn_manager: TurnManager = $TurnManager
@onready var world_clock: WorldClock = $WorldClock
@onready var inventory_window: InventoryWindow = $InventoryWindow
@onready var leave_dialog: LeaveDialog = $LeaveDialog

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Closing the window asks first, like Quit does
	get_tree().set_auto_accept_quit(false)

	# Characters joining the world get their controls or NPC AI
	world.character_spawned.connect(_on_world_character_spawned)

	# Every accepted action and every new joining character changes the world
	action_system.action_accepted.connect(_mark_unsaved_changes)
	slots.new_character_added.connect(_mark_unsaved_changes)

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

	# The host always plays the host's slot, and is always in the game. Set before loading,
	# so the host's saved character gets this computer's controls and camera as it spawns
	Network.local_slot = Network.HOST_SLOT
	Network.register_player(multiplayer.get_unique_id(), Network.HOST_SLOT)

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
			slots.add_new_character(Network.HOST_SLOT, SaveManager.pending_host_character)
	SaveManager.pending_host_character = {}

	# A new world hasn't been saved yet
	has_unsaved_changes = not is_loaded

	slots.match_characters_to_joined_slots()


# Leaves if the connection to the host fails or ends. Slots asks to join once connected
func _start_as_client() -> void:
	$PauseMenu.set_host_mode(false)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


# Called when the node leaves the scene tree
func _exit_tree() -> void:
	# The title screen closes straight away again
	get_tree().set_auto_accept_quit(true)


# Called for engine notifications, such as the window's close button
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_request_leave("Quit", _quit_game)


# Notes that the world has changed since the last save or load (host only)
func _mark_unsaved_changes() -> void:
	has_unsaved_changes = true


# ==============================================================================
# Characters
# ==============================================================================

# A character joined the world: it gets its controls or NPC AI
func _on_world_character_spawned(character: Character) -> void:
	# Decide who controls it from this computer: this person, the NPC AI (host only), or nobody
	if character.is_player and character.slot == Network.local_slot:
		_add_local_player_controls(character)
	elif not character.is_player and multiplayer.is_server():
		character.set_controller(NPCController.new())


# Lets the person at this computer control the character, and follows it with the camera
func _add_local_player_controls(character: Character) -> void:
	# Input turns into actions for this character
	var controller: PlayerController = PLAYER_CONTROLLER_SCENE.instantiate()
	controller.tile_map = world.tile_map
	controller.action_requested.connect(action_system.request_local_action)
	character.set_controller(controller)

	# The inventory window shows this character's inventory
	inventory_window.set_inventory(character.inventory)

	# The camera follows the character
	var camera := Camera2D.new()
	character.add_child(camera)
	camera.make_current()


# ==============================================================================
# Save & Load
# ==============================================================================

# Collects the whole game state into a Dictionary that can be written to a save file
func _build_save_data() -> Dictionary:
	# Each part saves its own section
	var save_data: Dictionary = {"version": SAVE_VERSION}
	save_data.merge(world.save())
	save_data.merge(world_clock.save())
	save_data.merge(slots.save())
	return save_data


# Rebuilds the world from a save Dictionary. Returns true on success
func _apply_save_data(save_data: Dictionary) -> bool:
	# Refuse saves written in an older format
	if int(save_data.get("version", 1)) < SAVE_VERSION:
		push_warning("[Save] Save file uses an old format and can't be loaded")
		return false

	world.load_data(save_data)
	world_clock.load_data(save_data)
	slots.load_data(save_data)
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
	slots.match_characters_to_joined_slots()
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
# Signal Callbacks
# ==============================================================================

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


# Leaves the game: from Return to Title, a failed connection, or the host leaving
func _return_to_title() -> void:
	# We're the one leaving, so stop reacting to other players disconnecting
	slots.stop_tracking_peers()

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


# Client: leaves instead of picking a slot
func _on_slot_picker_back_requested() -> void:
	_return_to_title()
