extends Control
class_name SaveLoadMenu

signal save_file_selected(file_name: String)
signal back_requested

@onready var save_item_list: ItemList = %SaveItemList
@onready var no_saves_label: Label = %NoSavesLabel
@onready var confirm_load_button: Button = %ConfirmLoadButton
@onready var back_button: Button = %BackButton


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	refresh_save_list()


# ==============================================================================
# Menu Control
# ==============================================================================

# Opens the menu and refreshes the file list
func open() -> void:
	visible = true
	refresh_save_list()


# Closes the menu
func close() -> void:
	visible = false


# Queries SaveManager for files and populates the ItemList
func refresh_save_list() -> void:
	save_item_list.clear()
	confirm_load_button.disabled = true

	# List the files, or show a notice when there are none
	var files: Array[String] = SaveManager.get_save_files_sorted_by_date()
	if files.is_empty():
		save_item_list.visible = false
		no_saves_label.visible = true
	else:
		save_item_list.visible = true
		no_saves_label.visible = false
		for file_name: String in files:
			# Format display text with timestamp if available (SLS-6)
			var display_text: String = file_name
			var time_str: String = SaveManager.get_save_datetime_string(file_name)
			if not time_str.is_empty():
				display_text = "%s (%s)" % [file_name, time_str]

			# Add item and associate raw file name in metadata
			var item_index: int = save_item_list.add_item(display_text)
			save_item_list.set_item_metadata(item_index, file_name)


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Enables the Load button once a file is highlighted
func _on_save_item_list_item_selected(_index: int) -> void:
	confirm_load_button.disabled = false


# Double clicking or pressing Enter on an item immediately loads it
func _on_save_item_list_item_activated(index: int) -> void:
	# Retrieve the actual filename from item metadata
	var selected_file: String = str(save_item_list.get_item_metadata(index))
	save_file_selected.emit(selected_file)


# Clicking the Load button loads the currently highlighted item
func _on_confirm_load_button_pressed() -> void:
	# Retrieve the selected item's filename from metadata
	var selected_items: PackedInt32Array = save_item_list.get_selected_items()
	if selected_items.size() > 0:
		var selected_file: String = str(save_item_list.get_item_metadata(selected_items[0]))
		save_file_selected.emit(selected_file)


# Clicking Back informs the parent menu to return
func _on_back_button_pressed() -> void:
	back_requested.emit()
	close()
