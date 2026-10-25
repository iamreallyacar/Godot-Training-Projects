extends Control

# The first screen: new game, resume, load, join a host, quit. Hands saves and the host character to the Game Scene

const GAME_SCENE_PATH: String = "res://scenes/game/game_scene.tscn"

@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu
@onready var resume_button: Button = %ResumeButton
@onready var host_check_box: CheckBox = %HostCheckBox
@onready var address_input: LineEdit = %AddressInput
@onready var character_creation: CharacterCreation = $CharacterCreation
@onready var message_dialog: AcceptDialog = $MessageDialog
@onready var test_maps_button: Button = %TestMapsButton
@onready var test_map_menu: TestMapMenu = %TestMapMenu

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_update_resume_button()
	_update_test_maps_button()
	_show_disconnect_message()


# Shows or hides the Test Maps button depending on whether this is a debug build
func _update_test_maps_button() -> void:
	test_maps_button.visible = OS.is_debug_build()


# Disables the Resume button when there are no saves to resume
func _update_resume_button() -> void:
	var latest_file: String = SaveManager.get_latest_save_file()
	resume_button.disabled = latest_file.is_empty()


# Tells a player sent back here why they left the game, once
func _show_disconnect_message() -> void:
	if Network.disconnect_message.is_empty():
		return

	# Clear it, so it only shows once
	_show_message(Network.disconnect_message)
	Network.disconnect_message = ""


# Shows the player a message in a box they close with OK
func _show_message(text: String) -> void:
	message_dialog.dialog_text = text
	message_dialog.popup_centered()


# ==============================================================================
# Game Start
# ==============================================================================

# Starts a fresh playthrough with the host character made in Character Creation
func _start_new_game(host_character: Dictionary) -> void:
	SaveManager.pending_save_data = {}
	SaveManager.pending_host_character = host_character
	# Assign a brand new save file name for this playthrough
	SaveManager.current_save_file = SaveManager.get_next_save_file_name()
	_enter_game()


# Enters the Game Scene, hosting first if "Let others join" is ticked
func _enter_game() -> void:
	if host_check_box.button_pressed and Network.host_game() != OK:
		push_warning("[Network] Couldn't host on port %d" % Network.DEFAULT_PORT)
		_show_message("Couldn't host the game. Another game may already be using the port.\nUntick \"Let others join\" to play alone.")
		# Back to the title buttons, since Character Creation or the Save Load Menu may have hidden them
		center_container.visible = true
		return

	# Hosting worked or wasn't wanted, so go in
	get_tree().change_scene_to_file(GAME_SCENE_PATH)


# Reads a save and enters the Game Scene with it. A save that can't be read or loaded is refused here with a message,
# rather than the game quietly starting a new world in its place
func _load_and_enter(file_name: String) -> void:
	var save_data: Dictionary = SaveManager.load_game(file_name)
	if save_data.is_empty():
		_show_message("Couldn't read %s. The file may be damaged." % file_name)
		return
	if SaveUpgrades.upgrade(save_data).is_empty():
		_show_message("%s was made by a different version of the game and can't be loaded." % file_name)
		return

	# The save is usable, so hand it to the Game Scene
	SaveManager.pending_save_data = save_data
	_enter_game()


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Opens Character Creation for the host's character
func _on_new_game_button_pressed() -> void:
	center_container.visible = false
	character_creation.open()


# Starts the new game once the host's character is made
func _on_character_creation_character_created(choices: Dictionary) -> void:
	_start_new_game(choices)


# Returns to the title buttons
func _on_character_creation_back_requested() -> void:
	center_container.visible = true


# Opens the Save Load Menu so a save file can be picked
func _on_load_game_button_pressed() -> void:
	center_container.visible = false
	save_load_menu.open()


# Starts connecting to a host. The Game Scene finishes joining once connected
func _on_join_game_button_pressed() -> void:
	var address: String = address_input.text.strip_edges()
	if address.is_empty():
		address = Network.DEFAULT_ADDRESS

	# Give up with a message if connecting can't even start
	if Network.join_game(address) != OK:
		push_warning("[Network] Couldn't start connecting to %s" % address)
		_show_message("Couldn't connect to \"%s\". Check the address and try again." % address)
		return

	# A joining player gets the world from the host, not from a save
	SaveManager.pending_save_data = {}
	get_tree().change_scene_to_file(GAME_SCENE_PATH)


# Loads the most recent save and enters the Game Scene
func _on_resume_button_pressed() -> void:
	var latest_file: String = SaveManager.get_latest_save_file()
	if latest_file.is_empty():
		return
	_load_and_enter(latest_file)


# Quits the game
func _on_quit_button_pressed() -> void:
	get_tree().quit()


# Loads the selected save and enters the Game Scene
func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	_load_and_enter(file_name)


# Returns to the title buttons
func _on_save_load_menu_back_requested() -> void:
	save_load_menu.close()
	center_container.visible = true
	_update_resume_button()


# Opens the Test Maps Menu to pick a test scenario
func _on_test_maps_button_pressed() -> void:
	center_container.visible = false
	test_map_menu.open()


# Returns to the title buttons from the Test Maps Menu
func _on_test_map_menu_back_requested() -> void:
	test_map_menu.close()
	center_container.visible = true
