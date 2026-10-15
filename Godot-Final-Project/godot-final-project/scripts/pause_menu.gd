extends CanvasLayer

signal save_requested
signal load_requested

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		visible = !visible


func _on_resume_pressed() -> void:
	visible = false


func _on_save_button_pressed() -> void:
	save_requested.emit()


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_load_button_pressed() -> void:
	load_requested.emit()
