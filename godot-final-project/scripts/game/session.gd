extends Node
class_name Session

# This computer's time in the Game Scene: starting it, saving, loading and leaving

@export var maps: Maps
@export var world_clock: WorldClock
@export var slots: Slots
@export var action_system: ActionSystem
@export var pause_menu: PauseMenu
@export var leave_dialog: LeaveDialog

# True when anything has changed since the last save or load (host only)
var has_unsaved_changes: bool = false
# What to do once the host confirms leaving in the Leave Dialog
var _pending_leave: Callable


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Closing the window asks first, like Quit does
	get_tree().set_auto_accept_quit(false)

	# Every step of the turn cycle and every new joining character changes the world.
	# Counted per step, not per action, since one move can keep walking after a save
	action_system.world_changed.connect(_mark_unsaved_changes)
	slots.new_character_added.connect(_mark_unsaved_changes)

	# The host leaving or entering a map autosaves (only the host has maps that report it).
	# Deferred until the turn step that moved the host has finished, or that step would mark the save as unsaved again
	maps.host_changed_map.connect(_save_game, CONNECT_DEFERRED)


# Called when the node leaves the scene tree
func _exit_tree() -> void:
	# The title screen closes straight away again
	get_tree().set_auto_accept_quit(true)


# Called for engine notifications, such as the window's close button
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_request_leave("Quit", _quit_game)


# Starts the session. Called by the Game Scene once everything that reacts to new characters is listening
func start() -> void:
	# Clients get the world from the host instead of building their own
	if multiplayer.is_server():
		_start_as_host()
	else:
		_start_as_client()


# Builds the world from a save or from scratch, then adds the host's player
func _start_as_host() -> void:
	pause_menu.set_host_mode(true)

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

	# A new world gets fresh maps instead of a save
	if not is_loaded:
		maps.start_new()

		# A new game's host character was made in Character Creation on the title screen
		if not SaveManager.pending_host_character.is_empty():
			slots.add_new_character(Network.HOST_SLOT, SaveManager.pending_host_character)
	SaveManager.pending_host_character = {}

	# A new world hasn't been saved yet
	has_unsaved_changes = not is_loaded

	# Put joined players in the world and the rest away in their slots
	slots.match_characters_to_joined_slots()


# Leaves if the connection to the host fails or ends. Slots asks to join once connected
func _start_as_client() -> void:
	pause_menu.set_host_mode(false)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


# Notes that the world has changed since the last save or load (host only)
func _mark_unsaved_changes() -> void:
	has_unsaved_changes = true


# ==============================================================================
# Save & Load
# ==============================================================================

# Collects the whole game state into a Dictionary that can be written to a save file
func _build_save_data() -> Dictionary:
	# Each part saves its own section
	var save_data: Dictionary = {"version": SaveManager.SAVE_VERSION}
	save_data.merge(maps.save())
	save_data.merge(world_clock.save())
	save_data.merge(slots.save())
	return save_data


# Rebuilds the world from a save Dictionary. Returns true on success
func _apply_save_data(loaded_data: Dictionary) -> bool:
	# Older saves are brought up to the current format; ones too old or too new are refused
	var save_data: Dictionary = SaveUpgrades.upgrade(loaded_data)
	if save_data.is_empty():
		return false

	# Hand each part of the game its share of the save
	maps.load_data(save_data)
	world_clock.load_data(save_data)
	slots.load_data(save_data)
	return true


# Host: writes the world to the current save file. Returns true on success
func _save_game() -> bool:
	var file_name: String = SaveManager.current_save_file
	if file_name.is_empty():
		file_name = SaveManager.get_next_save_file_name()
	if not SaveManager.save_game(file_name, _build_save_data()):
		return false

	# The world on disk now matches the one in play
	has_unsaved_changes = false
	print("Saved to ", file_name)
	return true


# Host: replaces the world with a save file, then sends every client back to the title screen
func _load_save_file(file_name: String) -> void:
	var previous_save_file: String = SaveManager.current_save_file
	var save_data: Dictionary = SaveManager.load_game(file_name)
	if save_data.is_empty():
		pause_menu.show_message("That save file couldn't be read.")
		return

	# Apply the save, keeping the old file name if the save is refused
	if not _apply_save_data(save_data):
		# Keep saving to the file this world came from, not the refused one
		SaveManager.current_save_file = previous_save_file
		pause_menu.show_message("That save can't be loaded by this version of the game, so the world is unchanged.")
		return

	# Clients' slots belong to the old world, so send them back to the title screen to rejoin this one
	Network.disconnect_all_clients()
	slots.match_characters_to_joined_slots()
	has_unsaved_changes = false

	# Go back to the game now that the new world is in place
	pause_menu.visible = false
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


# Leaves the game: from Return to Title, a failed connection, or the host leaving
func _return_to_title() -> void:
	# We're the one leaving, so stop reacting to other players disconnecting
	slots.stop_tracking_peers()

	# Disconnect and go back to the title screen. The scene changes once the current input event is done (BUG-5):
	# leaving from a Leave Dialog button would otherwise remove the dialog while it's still handling the click
	Network.leave_game()
	get_tree().change_scene_to_file.call_deferred("res://scenes/ui/title_screen.tscn")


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

	# Save to the current file, or a new one if this world has none yet
	_save_game()


# Triggered when PauseMenu requests loading a specific save file
func _on_pause_menu_load_requested(file_name: String) -> void:
	if not multiplayer.is_server():
		return

	# Ask the other players before replacing the world with the save
	_request_leave("Load", _load_save_file.bind(file_name))


# Triggered when PauseMenu's Return to Title button is pressed
func _on_pause_menu_return_to_title_requested() -> void:
	_request_leave("Return to Title", _return_to_title)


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


# Client: leaves instead of picking a slot
func _on_slot_picker_back_requested() -> void:
	_return_to_title()


# Client: the connection attempt gave up
func _on_connection_failed() -> void:
	Network.disconnect_message = "Couldn't connect to the host."
	_return_to_title()


# Client: the host returned to title, quit, loaded another save, or lost connection
func _on_server_disconnected() -> void:
	Network.disconnect_message = "The host has closed the current save."
	_return_to_title()
