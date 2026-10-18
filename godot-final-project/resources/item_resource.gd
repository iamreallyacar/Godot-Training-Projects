extends Resource
class_name ItemResource

@export var display_name: String = "Unknown Item"
@export var icon: Texture2D
# How many fit in one slot. 1 means the item doesn't stack
@export_range(1, 999) var max_stack: int = 1


# Loads the item at a path, or returns null if there's no such item
static func from_path(item_path: String) -> ItemResource:
	if not ResourceLoader.exists(item_path):
		return null
	return load(item_path) as ItemResource
