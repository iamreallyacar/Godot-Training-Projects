extends Control
class_name CharacterCreation

# choices holds "name", "species" and "class" (resource paths)
signal character_created(choices: Dictionary)
signal back_requested

# Character names are trimmed and cut to this many characters
const MAX_NAME_LENGTH: int = 16
# Where the species and classes to pick from are kept
const SPECIES_DIR: String = "res://data/species/"
const CLASS_DIR: String = "res://data/classes/"

@onready var name_input: LineEdit = %NameInput
@onready var species_option: OptionButton = %SpeciesOption
@onready var class_option: OptionButton = %ClassOption
@onready var confirm_button: Button = %ConfirmButton

# Resource paths in the same order as the option button items
var _species_paths: Array[String] = []
var _class_paths: Array[String] = []

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	name_input.max_length = MAX_NAME_LENGTH
	_species_paths = get_species_paths()
	_class_paths = get_class_paths()
	_fill_option(species_option, _species_paths)
	_fill_option(class_option, _class_paths)


# Adds one item per resource, showing its display name
func _fill_option(option: OptionButton, paths: Array[String]) -> void:
	option.clear()
	for path in paths:
		option.add_item(load(path).display_name)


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
	confirm_button.disabled = clean_name(name_input.text).is_empty() \
		or _species_paths.is_empty() or _class_paths.is_empty()


# ==============================================================================
# Choices
# ==============================================================================

# Every species a new character can be. The host also uses this to check a joining player's choice
static func get_species_paths() -> Array[String]:
	return _list_resources(SPECIES_DIR)


# Every class a new character can have
static func get_class_paths() -> Array[String]:
	return _list_resources(CLASS_DIR)


# Trims a name and cuts it to the length limit
static func clean_name(raw_name: String) -> String:
	return raw_name.strip_edges().left(MAX_NAME_LENGTH).strip_edges()


# Returns true if the choices are ones this screen could have produced. Choices from the network go through this
static func is_valid_choice(choices: Dictionary) -> bool:
	var character_name = choices.get("name")
	return character_name is String and not clean_name(character_name).is_empty() \
		and choices.get("species") in get_species_paths() \
		and choices.get("class") in get_class_paths()


# Lists the resources in a folder, sorted. ResourceLoader also finds them in exported builds
static func _list_resources(dir: String) -> Array[String]:
	var paths: Array[String] = []
	for file in ResourceLoader.list_directory(dir):
		if file.ends_with(".tres"):
			paths.append(dir + file)
	paths.sort()
	return paths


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
		"name": clean_name(name_input.text),
		"species": _species_paths[species_option.selected],
		"class": _class_paths[class_option.selected],
	})


# Clicking Back informs the parent to return
func _on_back_button_pressed() -> void:
	back_requested.emit()
	close()
