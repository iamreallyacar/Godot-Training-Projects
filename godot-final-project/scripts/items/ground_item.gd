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
@onready var count_label: Label = $CountLabel

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	super()
	_update_sprite()
	_update_count_label()


# Ground items are saved as this kind
func get_kind() -> String:
	return "ground_item"


# Set the count of the item
func set_count(new_count: int) -> void:
	count = new_count
	# Update count label
	if is_node_ready():
		_update_count_label()


# Shows the item's icon, scaled to ICON_SIZE
func _update_sprite() -> void:
	var item := ItemResource.from_path(item_path)
	var icon: Texture2D = item.icon if item and item.icon else MISSING_ICON

	sprite.texture = icon
	sprite.scale = Vector2.ONE * (ICON_SIZE / icon.get_width())


# Shows the count, or nothing for a single item
func _update_count_label() -> void:
	count_label.text = str(count) if count > 1 else ""
	count_label.visible = count > 1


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
