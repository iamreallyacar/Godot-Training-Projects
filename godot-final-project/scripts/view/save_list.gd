class_name SaveList
extends PanelContainer
# Lists the saves and says which the player picked (see Requirements/User Interface.md, Save List)

signal back_pressed
signal save_picked(save_name: String)

const UNREADABLE_TEXT: String = "cannot be read"

@onready var problem: Label = $Items/Problem
@onready var _entries: ItemList = $Items/Entries
@onready var _load_button: Button = $Items/Buttons/Load
@onready var _back_button: Button = $Items/Buttons/Back


# Connects the list and the buttons
func _ready() -> void:
	_entries.item_selected.connect(_on_selected)
	_entries.item_activated.connect(_pick)
	_load_button.pressed.connect(func() -> void: _pick(_entries.get_selected_items()[0]))
	_back_button.pressed.connect(func() -> void: back_pressed.emit())


# Replaces the list with the given saves, most recently saved first; nothing is selected
func show_entries(entries: Array[Dictionary]) -> void:
	_entries.clear()
	problem.text = ""
	_load_button.disabled = true
	for entry: Dictionary in entries:
		var save_name: String = entry["name"]
		var saved_at: String = entry["saved_at"]
		var index: int = _entries.add_item("%s    %s" % [save_name, UNREADABLE_TEXT if saved_at.is_empty() else saved_at])
		_entries.set_item_metadata(index, save_name)


# Shows why the picked save cannot be loaded
func show_problem(text: String) -> void:
	problem.text = text


# Lets the Load button work once a save is selected
func _on_selected(_index: int) -> void:
	_load_button.disabled = false


# Says which save the player picked
func _pick(index: int) -> void:
	var save_name: String = _entries.get_item_metadata(index)
	save_picked.emit(save_name)
