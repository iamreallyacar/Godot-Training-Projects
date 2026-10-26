extends TargetedAction
class_name PlaceStructureAction

# Places a carried boundary structure (wall or door) along an edge between two adjacent tiles (BLD-8).

const TYPE: String = "place_structure"

# The item ID of the carried furniture being placed
var item_id: String = ""
# First tile sharing the boundary edge
var tile_a: Vector2i = Vector2i.ZERO
# Second tile sharing the boundary edge
var tile_b: Vector2i = Vector2i.ZERO


# Initializes a place structure action with target edge and item id
func _init(new_item_id: String = "", new_tile_a: Vector2i = Vector2i.ZERO, new_tile_b: Vector2i = Vector2i.ZERO) -> void:
	item_id = new_item_id
	tile_a = new_tile_a
	tile_b = new_tile_b


# Place structure actions are sent as "place_structure"
func get_type() -> String:
	return TYPE


# Returns true if the actor is standing on either tile forming the boundary edge
func _is_at_target(_world: World, actor: Character) -> bool:
	return actor.grid_pos == tile_a or actor.grid_pos == tile_b


# Returns candidate target tiles for the edge
func _get_target_tiles(_world: World) -> Array[Vector2i]:
	return [tile_a, tile_b]


# Checks whether the actor can start or perform this placement action
func is_valid(world: World, actor: Character) -> bool:
	# Actor must not be defeated and must be carrying the matching furniture item (BLD-5, BLD-8)
	if actor.is_defeated() or not actor.has_carried_furniture() or actor.get_carried_furniture_id() != item_id:
		return false

	# Target edge must be valid for construction under world rules and permissions (BLD-1, BLD-2, BLD-3, BLD-4)
	if not world.can_construct_at(actor, tile_a, tile_b):
		return false

	# Must already be standing on one of the edge tiles or find a reachable path to one
	if _is_at_target(world, actor):
		return true
	return _has_path_to_target(world, actor)


# Performs structure placement on the target boundary edge (BLD-8)
func _perform_interaction(world: World, actor: Character) -> bool:
	# Verify construction permissions at the moment of placement
	if not world.can_construct_at(actor, tile_a, tile_b):
		return true

	# Determine structure type from item resource definition
	var item: ItemResource = GameData.get_item(item_id)
	var structure_type: String = item.structure_type if item and not item.structure_type.is_empty() else BoundaryStructure.TYPE_WALL

	# Canonicalize tiles so tile_a has smaller coordinates
	var norm_a: Vector2i = tile_a
	var norm_b: Vector2i = tile_b
	if norm_a.x > norm_b.x or (norm_a.x == norm_b.x and norm_a.y > norm_b.y):
		norm_a = tile_b
		norm_b = tile_a

	# Spawn the boundary structure entity in the world
	var entity_data: Dictionary = {
		"kind": BoundaryStructure.KIND,
		"tile_a_x": norm_a.x,
		"tile_a_y": norm_a.y,
		"tile_b_x": norm_b.x,
		"tile_b_y": norm_b.y,
		"structure_type": structure_type,
		"item_id": item_id,
		"is_player_built": true,
		"is_open": false,
	}
	world.spawn_entity(entity_data)

	# Consume the carried furniture item overhead
	actor.clear_carried_furniture()
	world.log_message("[World] Placed %s" % structure_type.capitalize())
	return true


# Returns the action data as a Dictionary for network serialization
func to_dict() -> Dictionary:
	var dict: Dictionary = super.to_dict()
	dict["item_id"] = item_id
	dict["tile_a_x"] = tile_a.x
	dict["tile_a_y"] = tile_a.y
	dict["tile_b_x"] = tile_b.x
	dict["tile_b_y"] = tile_b.y
	return dict


# Restores the action data from a network Dictionary
func load_data(data: Dictionary) -> bool:
	item_id = SaveReader.read_string(data, "item_id", "", "PlaceStructureAction")
	var a_x: int = SaveReader.read_int(data, "tile_a_x", 0, "PlaceStructureAction")
	var a_y: int = SaveReader.read_int(data, "tile_a_y", 0, "PlaceStructureAction")
	var b_x: int = SaveReader.read_int(data, "tile_b_x", 0, "PlaceStructureAction")
	var b_y: int = SaveReader.read_int(data, "tile_b_y", 0, "PlaceStructureAction")
	tile_a = Vector2i(a_x, a_y)
	tile_b = Vector2i(b_x, b_y)
	return not item_id.is_empty()
