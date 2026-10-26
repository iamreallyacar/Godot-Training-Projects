extends Action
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
# Cached path for walking adjacent to the target structure
var _path: Array[Vector2i] = []


# Initializes a dismantle structure action
func _init(new_target_id: int = -1, new_mode: String = MODE_PICKUP) -> void:
	target_id = new_target_id
	mode = new_mode


# Dismantle structure actions are sent as "dismantle_structure"
func get_type() -> String:
	return TYPE


# Checks whether the actor can start or perform this action
func is_valid(world: World, actor: Character) -> bool:
	# Actor must not be defeated
	if actor.is_defeated():
		return false

	# Target structure must exist in world
	var structure: BoundaryStructure = world.boundary_structures.get(target_id)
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
	if actor.grid_pos == structure.tile_a or actor.grid_pos == structure.tile_b:
		return true

	var path_a: Array[Vector2i] = world.find_path(actor, structure.tile_a)
	var path_b: Array[Vector2i] = world.find_path(actor, structure.tile_b)
	return path_a.size() >= 2 or path_b.size() >= 2


# Checks whether the action can continue making progress on the next turn
func can_progress(world: World, actor: Character) -> bool:
	# Ensure basic validity rules remain satisfied
	if not is_valid(world, actor):
		return false

	var structure: BoundaryStructure = world.boundary_structures.get(target_id)
	if structure == null:
		return false

	# If standing on edge tiles, ready to dismantle
	if actor.grid_pos == structure.tile_a or actor.grid_pos == structure.tile_b:
		return true

	# If not adjacent, verify path remains open
	if not _path.is_empty():
		return true
	var path_a: Array[Vector2i] = world.find_path(actor, structure.tile_a)
	var path_b: Array[Vector2i] = world.find_path(actor, structure.tile_b)
	return path_a.size() >= 2 or path_b.size() >= 2


# Returns the energy cost for this step (1 turn per action step)
func get_step_cost(world: World, actor: Character) -> int:
	var structure: BoundaryStructure = world.boundary_structures.get(target_id)
	if structure and (actor.grid_pos == structure.tile_a or actor.grid_pos == structure.tile_b):
		return 1
	return world.turns_per_step


# Performs one turn of the dismantle action: walking towards the structure or removing it
func perform(world: World, actor: Character) -> bool:
	var structure: BoundaryStructure = world.boundary_structures.get(target_id)
	if structure == null:
		return true

	# 1. If not yet adjacent to the edge, take one step along the path towards tile_a or tile_b
	if actor.grid_pos != structure.tile_a and actor.grid_pos != structure.tile_b:
		# Recalculate path if empty or next tile became blocked
		if _path.is_empty() or world.is_tile_blocked_for(actor, _path[0]):
			var path_a: Array[Vector2i] = world.find_path(actor, structure.tile_a)
			var path_b: Array[Vector2i] = world.find_path(actor, structure.tile_b)
			if path_a.is_empty() and path_b.is_empty():
				return true
			if not path_a.is_empty() and not path_b.is_empty():
				_path = path_a if path_a.size() <= path_b.size() else path_b
			elif not path_a.is_empty():
				_path = path_a
			else:
				_path = path_b

			if not _path.is_empty():
				_path.remove_at(0)

		# No path found towards either tile
		if _path.is_empty():
			return true

		# Step one tile towards the edge
		var next_tile: Vector2i = _path[0]
		_path.remove_at(0)
		world.step_to(actor, next_tile)
		return false

	# 2. When standing adjacent to the structure, retrieve it (BLD-11, BLD-12)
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
