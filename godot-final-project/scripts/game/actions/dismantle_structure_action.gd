extends TargetedAction
class_name DismantleStructureAction

# Picks up or mines a placed boundary structure, removing it from the map (BLD-11, BLD-12).

const TYPE: String = "dismantle_structure"

# Retrieval modes
const MODE_PICKUP: String = "pickup"
const MODE_MINE: String = "mine"

# Entity id of the target boundary structure
var target_id: int = -1
# Dismantle mode: "pickup" (empty hands) or "mine" (pickaxe)
var mode: String = MODE_PICKUP


# Initializes a dismantle structure action
func _init(new_target_id: int = -1, new_mode: String = MODE_PICKUP) -> void:
	target_id = new_target_id
	mode = new_mode


# Dismantle structure actions are sent as "dismantle_structure"
func get_type() -> String:
	return TYPE


# Returns the target boundary structure entity from the world
func _get_structure(world: World) -> BoundaryStructure:
	return world.boundary_structures.get(target_id)


# Returns true if the actor is standing on either tile forming the boundary structure edge
func _is_at_target(world: World, actor: Character) -> bool:
	var structure: BoundaryStructure = _get_structure(world)
	return structure != null and (actor.grid_pos == structure.tile_a or actor.grid_pos == structure.tile_b)


# Returns candidate target tiles for the boundary structure edge
func _get_target_tiles(world: World) -> Array[Vector2i]:
	var structure: BoundaryStructure = _get_structure(world)
	return [structure.tile_a, structure.tile_b] if structure != null else []


# Checks whether the actor can start or perform this action
func is_valid(world: World, actor: Character) -> bool:
	# Actor must not be defeated
	if actor.is_defeated():
		return false

	# Target structure must exist in world
	var structure: BoundaryStructure = _get_structure(world)
	if structure == null:
		return false

	# Pickup mode requires empty hands (no carried furniture, no active tool) (BLD-11)
	if mode == MODE_PICKUP:
		if actor.has_carried_furniture() or actor.is_holding_tool():
			return false

	# Mine mode requires an active pickaxe in hand (BLD-12)
	elif mode == MODE_MINE:
		if not actor.is_holding_tool() or actor.get_active_tool() == null or actor.get_active_tool().tool_type != "pickaxe":
			return false
	else:
		return false

	# Must already be on one of the edge tiles or find a reachable path to one
	if _is_at_target(world, actor):
		return true
	return _has_path_to_target(world, actor)


# Performs boundary structure retrieval when standing adjacent (BLD-11, BLD-12)
func _perform_interaction(world: World, actor: Character) -> bool:
	var structure: BoundaryStructure = _get_structure(world)
	if structure == null:
		return true

	# Determine item ID to return
	var item_id: String = structure.item_id
	if item_id.is_empty():
		item_id = structure.structure_type

	# Remove the boundary structure from the map
	world.despawn_entity(structure.entity_id)

	# In pickup mode, grab as carried furniture overhead (BLD-11)
	if mode == MODE_PICKUP:
		actor.carry_furniture(item_id)
		world.log_message("[World] Picked up %s" % item_id.capitalize())

	# In mine mode, return whole item directly to inventory or ground (BLD-12)
	elif mode == MODE_MINE:
		var excess: int = actor.inventory.add_item(item_id, 1)
		if excess > 0:
			world.spawn_entity({
				"kind": GroundItem.KIND,
				"item": item_id,
				"count": excess,
				"grid_x": actor.grid_pos.x,
				"grid_y": actor.grid_pos.y,
			})
		world.log_message("[World] Mined %s" % item_id.capitalize())
	return true


# Returns the action data as a Dictionary for network serialization
func to_dict() -> Dictionary:
	var dict: Dictionary = super.to_dict()
	dict["target_id"] = target_id
	dict["mode"] = mode
	return dict


# Restores the action data from a network Dictionary
func load_data(data: Dictionary) -> bool:
	target_id = SaveReader.read_int(data, "target_id", -1, "DismantleStructureAction")
	mode = SaveReader.read_string(data, "mode", MODE_PICKUP, "DismantleStructureAction")
	return target_id != -1
