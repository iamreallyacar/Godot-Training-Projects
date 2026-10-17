extends Control

@onready var center_container: CenterContainer = $CenterContainer
@onready var save_load_menu: SaveLoadMenu = $SaveLoadMenu
@onready var resume_button: Button = $CenterContainer/ButtonGroup/ResumeButton

func _ready() -> void:
	_update_resume_button()

func _update_resume_button() -> void:
	var latest_file = SaveManager.get_latest_save_file()
	resume_button.disabled = latest_file.is_empty()

func _on_new_game_button_pressed() -> void:
	SaveManager.pending_save_data = {}
	# Assign a brand new save file name for this playthrough
	SaveManager.current_save_file = SaveManager.get_next_save_file_name()
	# Changes scene to Game Scene
	get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_load_game_button_pressed() -> void:
	center_container.visible = false
	save_load_menu.open()

func _on_resume_button_pressed() -> void:
	var latest_file = SaveManager.get_latest_save_file()
	if latest_file.is_empty():
		return
	
	var save_data = SaveManager.load_game(latest_file)
	if not save_data.is_empty():
		SaveManager.pending_save_data = save_data
		get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_save_load_menu_save_file_selected(file_name: String) -> void:
	var save_data = SaveManager.load_game(file_name)
	if not save_data.is_empty():
		SaveManager.pending_save_data = save_data
		get_tree().change_scene_to_file("res://scenes/game_scene.tscn")
	
func _on_save_load_menu_back_requested() -> void:
	save_load_menu.close()
	center_container.visible = true
	_update_resume_button()
