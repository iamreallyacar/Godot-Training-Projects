extends Resource
class_name ItemResource

# Shown when an item has no icon yet
const MISSING_ICON: Texture2D = preload("res://icon.svg")

@export var display_name: String = "Unknown Item"
@export var icon: Texture2D
# How many fit in one slot. 1 means the item doesn't stack
@export_range(1, 999) var max_stack: int = 1


# Loads the item at a path, or returns null if there's no such item
static func from_path(item_path: String) -> ItemResource:
	if not ResourceLoader.exists(item_path):
		return null
	return load(item_path) as ItemResource


# Returns the item's icon, or MISSING_ICON if it has none yet
func get_display_icon() -> Texture2D:
	return icon if icon else MISSING_ICON
