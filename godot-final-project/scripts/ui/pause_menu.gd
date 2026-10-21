extends CanvasLayer
class_name PauseMenu

# The in-game menu: resume, save, load, return to title and quit. It only emits signals; the Session acts on them

signal save_requested
signal load_requested(file_name: String)
signal return_to_title_requested
signal quit_requested

@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu
@onready var save_button: Button = %SaveButton
@onready var load_button: Button = %LoadButton

# ==============================================================================
# Setup
# ==============================================================================

# Shows the buttons only the host may use
func set_host_mode(is_host: bool) -> void:
	save_button.visible = is_host
	load_button.visible = is_host


# Shows a message box over the menu, e.g. when a save can't be loaded
func show_message(text: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Notice"
	dialog.dialog_text = text
	# The box is only needed once, so it frees itself when closed
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()


# ==============================================================================
# Input
# ==============================================================================

# Toggles the pause menu, or closes the Save Load Menu if it's open
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# If Save Load Menu is visible, esc closes it
		if save_load_menu.visible:
			_close_save_load_menu()
		# Otherwise, change pause menu visibility
		else:
			visible = !visible


# ==============================================================================
# Save Load Menu
# ==============================================================================

# Hides the Save Load Menu and shows the pause buttons again
func _close_save_load_menu() -> void:
	save_load_menu.close()
	center_container.visible = true


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Closes the pause menu
func _on_resume_pressed() -> void:
	visible = false
	_close_save_load_menu()


# Opens the Save Load Menu so a save file can be picked
func _on_load_button_pressed() -> void:
	center_container.visible = false
	save_load_menu.open()


# Asks the Session to save the game
func _on_save_button_pressed() -> void:
	save_requested.emit()


# Asks the Session to return to the title screen
func _on_title_button_pressed() -> void:
	return_to_title_requested.emit()


# Asks the Session to quit, so it can check for unsaved changes first
func _on_quit_button_pressed() -> void:
	quit_requested.emit()


# Asks the Session to load the selected save file
func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	_close_save_load_menu()
	load_requested.emit(file_name)


# Returns to the pause buttons
func _on_save_load_menu_back_requested() -> void:
	_close_save_load_menu()
