extends CanvasLayer
class_name HealthBar

# Shows the HP of this computer's player character on the HUD

@onready var bar: ProgressBar = $Bar
@onready var label: Label = $Label

# The character whose HP is shown
var character: Character


# Shows a character's HP, and follows it as it changes
func set_character(new_character: Character) -> void:
	# Stop following the previous character, if it still exists
	if is_instance_valid(character) and character.hp_changed.is_connected(_on_hp_changed):
		character.hp_changed.disconnect(_on_hp_changed)

	# Follow the new character's HP
	character = new_character
	character.hp_changed.connect(_on_hp_changed)

	# The character's stats are ready once it is in the tree, so draw it then
	if character.is_node_ready():
		_on_hp_changed(character.hp, character.get_max_hp())
	else:
		await character.ready
		_on_hp_changed(character.hp, character.get_max_hp())


# Redraws the bar and the number text
func _on_hp_changed(hp: int, max_hp: int) -> void:
	bar.max_value = max_hp
	bar.value = hp
	label.text = "HP %d / %d" % [hp, max_hp]
