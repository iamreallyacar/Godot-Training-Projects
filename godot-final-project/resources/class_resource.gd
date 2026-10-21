extends Resource
class_name ClassResource

# Unique name stored in saves and network messages instead of the file path. Never change it once saves use it
@export var id: String = ""
@export var display_name: String = "Unknown Class"
# Added on top of the species' base stats
@export var stat_modifiers: Dictionary = {
	Stats.MAX_HP: 10,
}
