extends Node2D
class_name Entity

# Default tile dimensions in pixels (48 x 48)
const TILE_SIZE: int = 48

@export var tile_map: TileMapLayer
@export var grid_pos: Vector2i = Vector2i(0, 0)

# Unique number for this entity in the current world, assigned by the World
var entity_id: int = -1


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	snap_to_tile(grid_pos)


# Returns what kind of entity this is, so a save can recreate the right scene. Every subclass returns its KIND,
# which World.ENTITY_SCENES links to its scene
func get_kind() -> String:
	return ""


# Returns the name of the World's child node this entity is added under. The order of those nodes decides
# what draws on top, so items lie under characters
func get_container_name() -> String:
	return "GroundItems"


# Places the entity exactly on a tile
func snap_to_tile(new_pos: Vector2i) -> void:
	# Update grid coordinate and snap world position
	grid_pos = new_pos
	position = tile_map.map_to_local(grid_pos) if tile_map else Vector2(grid_pos * TILE_SIZE)


# Returns the entity's state as a Dictionary for save files and network messages
func save() -> Dictionary:
	return {
		"kind": get_kind(),
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
	}


# Restores the entity's state from saved data
func load_data(data: Dictionary) -> void:
	snap_to_tile(Vector2i(SaveReader.read_int(data, "grid_x", 0, "Entity"), SaveReader.read_int(data, "grid_y", 0, "Entity")))
