extends Entity
class_name GroundItem

# The kind ground items are saved and sent as
const KIND: String = "ground_item"

# Icons are shown at this size in pixels, whatever size the image is
const ICON_SIZE: float = 32.0

# The item lying here, and how many of it
var item_id: String = ""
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
	return KIND


# Sets how many items lie here
func set_count(new_count: int) -> void:
	count = new_count
	# The label only exists once the node is ready; _ready draws it otherwise
	if is_node_ready():
		_update_count_label()


# Shows the item's icon, scaled to ICON_SIZE
func _update_sprite() -> void:
	var item := GameData.get_item(item_id)
	var icon: Texture2D = item.get_display_icon() if item else ItemResource.MISSING_ICON

	# Scale it so every icon shows at the same size
	sprite.texture = icon
	sprite.scale = Vector2.ONE * (ICON_SIZE / icon.get_width())


# Shows the count, or nothing for a single item
func _update_count_label() -> void:
	count_label.text = str(count) if count > 1 else ""
	count_label.visible = count > 1


# Returns the ground item's state as a Dictionary for save files and network messages
func save() -> Dictionary:
	var data: Dictionary = super()
	data["item"] = item_id
	data["count"] = count
	return data


# Restores the ground item's state from saved data
func load_data(data: Dictionary) -> void:
	super(data)
	item_id = SaveReader.read_string(data, "item", "", "Ground item")
	count = SaveReader.read_int(data, "count", 1, "Ground item")
	# A pile always holds at least one item
	if count <= 0:
		push_warning("[Save] Ground item: count %d, using 1" % count)
		count = 1
