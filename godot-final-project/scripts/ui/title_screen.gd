extends Control

@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu
@onready var resume_button: Button = $CenterContainer/ButtonGroup/ResumeButton
@onready var host_check_box: CheckBox = $CenterContainer/ButtonGroup/HostCheckBox
@onready var address_input: LineEdit = $CenterContainer/ButtonGroup/AddressInput
@onready var name_input: LineEdit = $CenterContainer/ButtonGroup/NameInput

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	name_input.max_length = Network.MAX_NAME_LENGTH
	name_input.text = Network.player_name
	_update_resume_button()


# Disables the Resume button when there are no saves to resume
func _update_resume_button() -> void:
	var latest_file = SaveManager.get_latest_save_file()
	resume_button.disabled = latest_file.is_empty()


# ==============================================================================
# Game Start
# ==============================================================================

# Starts a fresh playthrough
func _start_new_game() -> void:
	SaveManager.pending_save_data = {}
	# Assign a brand new save file name for this playthrough
	SaveManager.current_save_file = SaveManager.get_next_save_file_name()
	_enter_game()


# Remembers the typed name. Players are told apart by name, so it must be set before hosting or joining
func _apply_player_name() -> void:
	Network.player_name = name_input.text
	name_input.text = Network.player_name


# Enters the Game Scene, hosting first if "Let others join" is ticked
func _enter_game() -> void:
	_apply_player_name()
	if host_check_box.button_pressed and Network.host_game() != OK:
		push_warning("[Network] Couldn't host. Is another game already using the port?")
		return

	get_tree().change_scene_to_file("res://scenes/game/game_scene.tscn")


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Starts a fresh playthrough
func _on_new_game_button_pressed() -> void:
	_start_new_game()


# Opens the Save Load Menu so a save file can be picked
func _on_load_game_button_pressed() -> void:
	center_container.visible = false
	save_load_menu.open()


# Starts connecting to a host. The Game Scene finishes joining once connected
func _on_join_game_button_pressed() -> void:
	var address: String = address_input.text.strip_edges()
	if address.is_empty():
		address = Network.DEFAULT_ADDRESS

	_apply_player_name()
	if Network.join_game(address) != OK:
		push_warning("[Network] Couldn't start connecting to %s" % address)
		return

	SaveManager.pending_save_data = {}
	get_tree().change_scene_to_file("res://scenes/game/game_scene.tscn")


# Loads the most recent save and enters the Game Scene
func _on_resume_button_pressed() -> void:
	var latest_file = SaveManager.get_latest_save_file()
	if latest_file.is_empty():
		return

	var save_data = SaveManager.load_game(latest_file)
	if not save_data.is_empty():
		SaveManager.pending_save_data = save_data
		_enter_game()


# Quits the game
func _on_quit_button_pressed() -> void:
	get_tree().quit()


# Loads the selected save and enters the Game Scene
func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	var save_data = SaveManager.load_game(file_name)
	if not save_data.is_empty():
		SaveManager.pending_save_data = save_data
		_enter_game()


# Returns to the title buttons
func _on_save_load_menu_back_requested() -> void:
	save_load_menu.close()
	center_container.visible = true
	_update_resume_button()
