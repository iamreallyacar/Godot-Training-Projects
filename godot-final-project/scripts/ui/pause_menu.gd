extends CanvasLayer
class_name PauseMenu

# The in-game menu: resume, save, load, return to title and quit. It only emits signals; the Session acts on them

signal save_requested
signal load_requested(file_name: String)
signal return_to_title_requested
signal quit_requested

@onready var pause_button: Button = %PauseButton
@onready var overlay: ColorRect = %Overlay
@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu
@onready var save_button: Button = %SaveButton
@onready var load_button: Button = %LoadButton


# ==============================================================================
# Setup & Lifecycle
# ==============================================================================

# Starts with the modal hidden and connects visibility change listener
func _ready() -> void:
	# Ensure the pause menu starts closed with the HUD button available
	visibility_changed.connect(_on_visibility_changed)
	close()


# Keeps the pause layer active for the HUD button if something sets visible to false
func _on_visibility_changed() -> void:
	# Re-enable the layer and close the modal dialogs
	if not visible:
		visible = true
		close()


# Shows the buttons only the host may use
func set_host_mode(is_host: bool) -> void:
	# Toggle host-only save and load buttons
	save_button.visible = is_host
	load_button.visible = is_host


# Shows a message box over the menu, e.g. when a save can't be loaded
func show_message(text: String) -> void:
	# Create and display notification dialog
	var dialog := AcceptDialog.new()
	dialog.title = "Notice"
	dialog.dialog_text = text

	# The box is only needed once, so it frees itself when closed
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()


# ==============================================================================
# Modal Control
# ==============================================================================

# Opens the pause menu modal
func open() -> void:
	# Show the modal overlay and options while hiding the on-screen button
	overlay.visible = true
	center_container.visible = true
	save_load_menu.visible = false
	pause_button.visible = false


# Closes the pause menu modal and restores the HUD button
func close() -> void:
	# Hide the modal overlay and options, and show the on-screen button
	overlay.visible = false
	center_container.visible = false
	_close_save_load_menu()
	pause_button.visible = true


# Toggles the pause menu open or closed
func toggle() -> void:
	# Switch between open and closed state
	if is_open():
		close()
	else:
		open()


# Returns true if the pause menu or save load sub-menu is currently open
func is_open() -> bool:
	# Check if the blocking overlay is active
	return overlay.visible


# ==============================================================================
# Input
# ==============================================================================

# Toggles the pause menu, or closes the Save Load Menu if it's open
func _unhandled_input(event: InputEvent) -> void:
	# Handle escape or cancel input action
	if event.is_action_pressed("ui_cancel"):
		# If Save Load Menu is visible, esc closes it
		if save_load_menu.visible:
			_close_save_load_menu()
		# Otherwise, toggle pause menu
		else:
			toggle()


# ==============================================================================
# Save Load Menu
# ==============================================================================

# Hides the Save Load Menu and shows the pause buttons again
func _close_save_load_menu() -> void:
	# Close save load menu and return to center container if still open
	save_load_menu.close()
	if is_open():
		center_container.visible = true


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Opens the pause menu when the on-screen HUD button is clicked (GSC-10, WMS-3)
func _on_pause_button_pressed() -> void:
	# Open the pause menu modal
	open()


# Closes the pause menu
func _on_resume_pressed() -> void:
	# Close the pause menu modal
	close()


# Opens the Save Load Menu so a save file can be picked
func _on_load_button_pressed() -> void:
	# Switch view from center container to save load menu
	center_container.visible = false
	save_load_menu.open()


# Asks the Session to save the game
func _on_save_button_pressed() -> void:
	# Request game save
	save_requested.emit()


# Asks the Session to return to the title screen
func _on_title_button_pressed() -> void:
	# Request return to title
	return_to_title_requested.emit()


# Asks the Session to quit, so it can check for unsaved changes first
func _on_quit_button_pressed() -> void:
	# Request game quit
	quit_requested.emit()


# Asks the Session to load the selected save file
func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	# Close the menu and emit load request
	close()
	load_requested.emit(file_name)


# Returns to the pause buttons
func _on_save_load_menu_back_requested() -> void:
	# Return back to the pause options
	_close_save_load_menu()
