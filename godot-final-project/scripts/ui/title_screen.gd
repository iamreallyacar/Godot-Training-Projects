extends Control

@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu
@onready var resume_button: Button = $CenterContainer/ButtonGroup/ResumeButton
@onready var address_input: LineEdit = $CenterContainer/ButtonGroup/AddressInput

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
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
	# Changes scene to Game Scene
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


# Starts a fresh playthrough that other players can join
func _on_host_game_button_pressed() -> void:
	if Network.host_game() != OK:
		push_warning("[Network] Couldn't host. Is another game already using the port?")
		return

	_start_new_game()


# Starts connecting to a host. The Game Scene finishes joining once connected
func _on_join_game_button_pressed() -> void:
	var address: String = address_input.text.strip_edges()
	if address.is_empty():
		address = Network.DEFAULT_ADDRESS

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
		get_tree().change_scene_to_file("res://scenes/game/game_scene.tscn")


# Quits the game
func _on_quit_button_pressed() -> void:
	get_tree().quit()


# Loads the selected save and enters the Game Scene
func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	var save_data = SaveManager.load_game(file_name)
	if not save_data.is_empty():
		SaveManager.pending_save_data = save_data
		get_tree().change_scene_to_file("res://scenes/game/game_scene.tscn")


# Returns to the title buttons
func _on_save_load_menu_back_requested() -> void:
	save_load_menu.close()
	center_container.visible = true
	_update_resume_button()
