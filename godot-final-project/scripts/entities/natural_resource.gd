extends Entity
class_name NaturalResource

# A harvestable natural resource obstacle on a map tile (tree, rock, etc.)
# Requires the matching tool and 3 turns to collect (TLS-1, TLS-2, TLS-6, TLS-7, TLS-9).

const KIND: String = "natural_resource"

const TYPE_TREE: String = "tree"
const TYPE_ROCK: String = "rock"

const TREE_TEXTURE: Texture2D = preload("res://assets/resources/resource_tree_placeholder.png")
const ROCK_TEXTURE: Texture2D = preload("res://assets/resources/resource_rock_placeholder.png")

# Type of natural resource ("tree" or "rock")
@export var resource_type: String = TYPE_TREE
# Tool required to harvest this resource ("axe" or "pickaxe")
@export var required_tool: String = "axe"
# Item ID awarded when collected
@export var drop_item_id: String = "wood"
# Quantity of the item awarded
@export var drop_count: int = 2
# Maximum turns/hits required to complete harvest (TLS-9)
@export var max_hits: int = 3
# Current turns/hits completed so far
@export var current_hits: int = 0

@onready var sprite: Sprite2D = $Sprite2D


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	super._ready()
	_update_visuals()


# Updates the sprite texture and properties to match resource type
func _update_visuals() -> void:
	if not is_instance_valid(sprite):
		sprite = get_node_or_null("Sprite2D")
	if not is_instance_valid(sprite):
		return

	# Assign texture according to resource type
	if resource_type == TYPE_ROCK:
		sprite.texture = ROCK_TEXTURE
	else:
		sprite.texture = TREE_TEXTURE


# Returns what kind of entity this is for saving and scene instantiation
func get_kind() -> String:
	return KIND


# Returns container name where this entity sits in the scene tree
func get_container_name() -> String:
	return "GroundItems"


# Returns true if all required harvest turns have been performed
func is_exhausted() -> bool:
	return current_hits >= max_hits


# Performs one turn worth of harvesting; returns true if now fully collected
func hit() -> bool:
	current_hits += 1
	return is_exhausted()


# Returns the resource state as a Dictionary for saving and networking
func save() -> Dictionary:
	var data: Dictionary = super.save()
	data.merge({
		"resource_type": resource_type,
		"required_tool": required_tool,
		"drop_item_id": drop_item_id,
		"drop_count": drop_count,
		"max_hits": max_hits,
		"current_hits": current_hits,
	})
	return data


# Restores the resource state from saved data
func load_data(data: Dictionary) -> void:
	super.load_data(data)
	resource_type = SaveReader.read_string(data, "resource_type", TYPE_TREE, "NaturalResource")
	if resource_type == TYPE_ROCK:
		required_tool = SaveReader.read_string(data, "required_tool", "pickaxe", "NaturalResource")
		drop_item_id = SaveReader.read_string(data, "drop_item_id", "stone", "NaturalResource")
	else:
		required_tool = SaveReader.read_string(data, "required_tool", "axe", "NaturalResource")
		drop_item_id = SaveReader.read_string(data, "drop_item_id", "wood", "NaturalResource")
	drop_count = SaveReader.read_int(data, "drop_count", 2, "NaturalResource")
	max_hits = SaveReader.read_int(data, "max_hits", 3, "NaturalResource")
	current_hits = SaveReader.read_int(data, "current_hits", 0, "NaturalResource")
	_update_visuals()
