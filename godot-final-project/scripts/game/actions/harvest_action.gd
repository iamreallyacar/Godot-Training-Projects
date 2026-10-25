extends Action
class_name HarvestAction

# Harvests a natural resource (tree, rock) over 3 turns when adjacent, or pathfinds adjacent first (MOV-16, TLS-9).

const TYPE: String = "harvest"

# Required turns of harvesting to collect a natural resource (TLS-9)
const TURNS_TO_HARVEST: int = 3

# The entity ID of the natural resource being harvested
var target_id: int = -1
# How many turns this action has spent harvesting while adjacent
var turns_spent: int = 0
# Cached path for walking adjacent to the target
var _path: Array[Vector2i] = []


# Initializes a harvest action on a natural resource
func _init(new_target_id: int = -1) -> void:
	target_id = new_target_id


# Harvest actions are sent as "harvest"
func get_type() -> String:
	return TYPE


# Checks whether the actor can start or perform this harvest action
func is_valid(world: World, actor: Character) -> bool:
	# Actor must be standing and holding an active tool (TLS-4, TLS-6)
	if actor.is_defeated() or not actor.is_holding_tool():
		return false

	# The target resource must exist and still have harvest durability left
	var resource: NaturalResource = world.get_natural_resource(target_id)
	if resource == null or resource.is_exhausted():
		return false

	# Tool in hand must match the required tool (TLS-1, TLS-2)
	var active_tool: ItemResource = actor.get_active_tool()
	if active_tool == null or active_tool.tool_type != resource.required_tool:
		return false

	# Must already be adjacent or able to find a path towards the resource
	if World.are_adjacent(actor.grid_pos, resource.grid_pos):
		return true
	return world.find_path(actor, resource.grid_pos).size() >= 2


# Checks whether the action can continue making progress on the next turn
func can_progress(world: World, actor: Character) -> bool:
	if not is_valid(world, actor):
		return false

	var resource: NaturalResource = world.get_natural_resource(target_id)
	if resource == null:
		return false

	# If adjacent, can continue as long as required turns remain
	if World.are_adjacent(actor.grid_pos, resource.grid_pos):
		return turns_spent < TURNS_TO_HARVEST

	# If not adjacent, can progress if path is still open
	return not _path.is_empty() or world.find_path(actor, resource.grid_pos).size() >= 2


# Returns the energy cost for this step (1 turn per action step)
func get_step_cost(world: World, actor: Character) -> int:
	var resource: NaturalResource = world.get_natural_resource(target_id)
	if resource and World.are_adjacent(actor.grid_pos, resource.grid_pos):
		return 1
	return world.turns_per_step


# Performs one turn of the harvest action: walking towards resource or hitting it
func perform(world: World, actor: Character) -> bool:
	var resource: NaturalResource = world.get_natural_resource(target_id)
	if resource == null:
		return true

	# 1. If not yet adjacent, take one step along path towards the resource
	if not World.are_adjacent(actor.grid_pos, resource.grid_pos):
		# Recalculate path if empty or next tile became blocked
		if _path.is_empty() or world.is_tile_blocked_for(actor, _path[0]):
			_path = world.find_path(actor, resource.grid_pos)
			if not _path.is_empty():
				_path.remove_at(0)

		# No path found
		if _path.is_empty():
			return true

		# Step one tile towards resource
		var next_tile: Vector2i = _path[0]
		_path.remove_at(0)
		world.step_to(actor, next_tile)
		return false

	# 2. When adjacent, perform one harvest turn (TLS-9)
	turns_spent += 1
	resource.hit()

	# Action finishes once 3 turns have elapsed
	if turns_spent < TURNS_TO_HARVEST:
		return false

	# 3. Harvesting finished: deposit drops into inventory or ground (TLS-8, GRD-4)
	var drop_item: String = resource.drop_item_id
	var drop_amount: int = resource.drop_count
	var excess: int = actor.inventory.add_item(drop_item, drop_amount)
	if excess > 0:
		world.spawn_entity({
			"kind": GroundItem.KIND,
			"item": drop_item,
			"count": excess,
			"grid_x": actor.grid_pos.x,
			"grid_y": actor.grid_pos.y,
		})

	# Remove the resource entity, converting the tile into an empty walkable tile (TLS-7)
	world.despawn_entity(resource.entity_id)
	world.log_message("[World] Collected %s" % resource.resource_type.capitalize())
	return true


# Returns the action data as a Dictionary for network serialization
func to_dict() -> Dictionary:
	var dict: Dictionary = super.to_dict()
	dict["target_id"] = target_id
	dict["turns_spent"] = turns_spent
	return dict


# Restores the action data from a network Dictionary
func load_data(data: Dictionary) -> bool:
	target_id = SaveReader.read_int(data, "target_id", -1, "HarvestAction")
	turns_spent = SaveReader.read_int(data, "turns_spent", 0, "HarvestAction")
	return target_id != -1
