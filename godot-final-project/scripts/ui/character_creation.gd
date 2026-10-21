extends Control
class_name CharacterCreation

# choices holds "name", "species" and "class" (resource ids)
signal character_created(choices: Dictionary)
signal back_requested


@onready var name_input: LineEdit = %NameInput
@onready var species_option: OptionButton = %SpeciesOption
@onready var class_option: OptionButton = %ClassOption
@onready var confirm_button: Button = %ConfirmButton

# Resource ids in the same order as the option button items
var _species_ids: Array[String] = []
var _class_ids: Array[String] = []

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	name_input.max_length = GameData.MAX_NAME_LENGTH
	_species_ids = GameData.get_species_ids()
	_class_ids = GameData.get_class_ids()
	_fill_option(species_option, _species_ids.map(func(id: String) -> String: return GameData.get_species(id).display_name))
	_fill_option(class_option, _class_ids.map(func(id: String) -> String: return GameData.get_class_resource(id).display_name))


# Fills an option button with one item per name
func _fill_option(option: OptionButton, names: Array) -> void:
	option.clear()
	for shown_name: String in names:
		option.add_item(shown_name)


# ==============================================================================
# Menu Control
# ==============================================================================

# Opens the screen with an empty form
func open() -> void:
	visible = true
	name_input.clear()
	_update_confirm_button()
	name_input.grab_focus()


# Closes the screen
func close() -> void:
	visible = false


# Create needs a name and something to pick in both lists
func _update_confirm_button() -> void:
	confirm_button.disabled = GameData.clean_name(name_input.text).is_empty() \
		or _species_ids.is_empty() or _class_ids.is_empty()


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Keeps Create disabled while the name is empty
func _on_name_input_text_changed(_new_text: String) -> void:
	_update_confirm_button()


# Pressing Enter in the name box is the same as pressing Create
func _on_name_input_text_submitted(_new_text: String) -> void:
	if not confirm_button.disabled:
		_on_confirm_button_pressed()


# Sends the choices to whoever opened the screen
func _on_confirm_button_pressed() -> void:
	character_created.emit({
		"name": GameData.clean_name(name_input.text),
		"species": _species_ids[species_option.selected],
		"class": _class_ids[class_option.selected],
	})


# Clicking Back informs the parent to return
func _on_back_button_pressed() -> void:
	back_requested.emit()
	close()
