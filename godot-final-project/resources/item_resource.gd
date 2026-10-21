extends Resource
class_name ItemResource

# Shown when an item has no icon yet
const MISSING_ICON: Texture2D = preload("res://icon.svg")

# Unique name stored in saves and network messages instead of the file path. Never change it once saves use it
@export var id: String = ""
@export var display_name: String = "Unknown Item"
@export var icon: Texture2D
# How many fit in one slot. 1 means the item doesn't stack
@export_range(1, 999) var max_stack: int = 1


# Returns the item's icon, or MISSING_ICON if it has none yet
func get_display_icon() -> Texture2D:
	return icon if icon else MISSING_ICON
