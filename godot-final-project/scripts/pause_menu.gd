extends CanvasLayer

signal save_requested
signal load_requested(file_name: String)

@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# If Save Load Menu is visible, esc closes it
		if save_load_menu.visible:
			_close_save_load_menu()
		# Otherwise, change pause menu visibility
		else:
			visible = !visible


func _on_resume_pressed() -> void:
	visible = false
	_close_save_load_menu()


# Requests save from Game Scene
func _on_save_button_pressed() -> void:
	save_requested.emit()


func _on_quit_button_pressed() -> void:
	get_tree().quit()


# Requests load from Game Scene
func _on_load_button_pressed() -> void:
	center_container.visible = false
	save_load_menu.open()
	
func _close_save_load_menu() -> void:
	save_load_menu.close()
	center_container.visible = true
	
func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	_close_save_load_menu()
	load_requested.emit(file_name)

func _on_save_load_menu_back_requested() -> void:
	_close_save_load_menu()
