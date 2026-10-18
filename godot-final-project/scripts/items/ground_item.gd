extends Entity
class_name GroundItem

# Icons are shown at this size in pixels, whatever size the image is
const ICON_SIZE: float = 32.0
# Shown when an item has no icon yet
const MISSING_ICON: Texture2D = preload("res://icon.svg")

# The item lying here, and how many of it
var item_path: String = ""
var count: int = 1

@onready var sprite: Sprite2D = $Sprite2D


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	super()
	_update_sprite()


# Ground items are saved as this kind
func get_kind() -> String:
	return "ground_item"


# Shows the item's icon, scaled to ICON_SIZE
func _update_sprite() -> void:
	var item := ItemResource.from_path(item_path)
	var icon: Texture2D = item.icon if item and item.icon else MISSING_ICON

	sprite.texture = icon
	sprite.scale = Vector2.ONE * (ICON_SIZE / icon.get_width())


# Returns the ground item's state as a Dictionary for save files and network messages
func save() -> Dictionary:
	var data: Dictionary = super()
	data["item"] = item_path
	data["count"] = count
	return data


# Restores the ground item's state from saved data
func load_data(data: Dictionary) -> void:
	super(data)
	item_path = str(data.get("item", ""))
	count = int(data.get("count", 1))
