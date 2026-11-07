class_name PauseMenu
extends Control
# The Pause Menu and the Save List it opens (see [[Requirements/User Interface]]). It only says what the
# player chose; scripts/main.gd carries that out. The game does not pause behind it

signal save_pressed
signal load_pressed
signal save_picked(save_name: String)

@onready var menu: Control = $Menu
@onready var status: Label = $Menu/Items/Status
@onready var save_list: SaveList = $SaveList
@onready var _resume_button: Button = $Menu/Items/Resume
@onready var _save_button: Button = $Menu/Items/Save
@onready var _load_button: Button = $Menu/Items/Load


# Connects the buttons
func _ready() -> void:
	_resume_button.pressed.connect(close)
	_save_button.pressed.connect(func() -> void: save_pressed.emit())
	_load_button.pressed.connect(func() -> void: load_pressed.emit())
	save_list.back_pressed.connect(_show_menu)
	save_list.save_picked.connect(func(save_name: String) -> void: save_picked.emit(save_name))


# Shows Save Game and Load Game in the host's window only (see [[Requirements/Multiplayer#Host Controls]])
func offer_saving(can_save: bool) -> void:
	_save_button.visible = can_save
	_load_button.visible = can_save


# Opens or closes on Esc; the interface takes a click first, but a key reaches this only if unused
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause_menu"):
		return
	if visible:
		close()
	else:
		status.text = ""
		_show_menu()
		show()


# Closes the menu and anything open from it
func close() -> void:
	hide()


# Shows the outcome of what the player chose
func show_status(text: String) -> void:
	status.text = text


# Opens the Save List on the given saves
func show_saves(entries: Array[Dictionary]) -> void:
	menu.hide()
	save_list.show_entries(entries)
	save_list.show()


# Shows why a save cannot be loaded, over the Save List
func show_load_problems(save_name: String, problems: Array[String]) -> void:
	save_list.show_problem("%s cannot be loaded:\n%s" % [save_name, "\n".join(problems)])


# Goes back from the Save List to the menu
func _show_menu() -> void:
	save_list.hide()
	menu.show()
