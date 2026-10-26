extends TargetedAction
class_name HarvestAction

# Harvests a natural resource (tree, rock) over 3 turns when adjacent, or pathfinds adjacent first (MOV-16, TLS-9).

const TYPE: String = "harvest"

# Required turns of harvesting to collect a natural resource (TLS-9)
const TURNS_TO_HARVEST: int = 3
# Raw skill experience awarded per harvest hit (SKL-1, SKL-10, SKL-18, SKL-19)
const HARVEST_HIT_RAW_EXP: float = 10.0

# The entity ID of the natural resource being harvested
var target_id: int = -1
# How many turns this action has spent harvesting while adjacent
var turns_spent: int = 0


# Initializes a harvest action on a natural resource
func _init(new_target_id: int = -1) -> void:
	target_id = new_target_id


# Harvest actions are sent as "harvest"
func get_type() -> String:
	return TYPE


# Returns the target natural resource entity from the world
func _get_resource(world: World) -> NaturalResource:
	return world.get_natural_resource(target_id)


# Returns true if the actor is standing adjacent to the target natural resource
func _is_at_target(world: World, actor: Character) -> bool:
	var resource: NaturalResource = _get_resource(world)
	return resource != null and World.are_adjacent(actor.grid_pos, resource.grid_pos)


# Returns candidate target tiles (the natural resource's position)
func _get_target_tiles(world: World) -> Array[Vector2i]:
	var resource: NaturalResource = _get_resource(world)
	return [resource.grid_pos] if resource != null else []


# Returns true if the actor can continue harvesting while adjacent
func _can_progress_at_target(_world: World, _actor: Character) -> bool:
	return turns_spent < TURNS_TO_HARVEST


# Checks whether the actor can start or perform this harvest action
func is_valid(world: World, actor: Character) -> bool:
	# Actor must be standing and holding an active tool (TLS-4, TLS-6)
	if actor.is_defeated() or not actor.is_holding_tool():
		return false

	# The target resource must exist and still have harvest durability left
	var resource: NaturalResource = _get_resource(world)
	if resource == null or resource.is_exhausted():
		return false

	# Tool in hand must match the required tool (TLS-1, TLS-2)
	var active_tool: ItemResource = actor.get_active_tool()
	if active_tool == null or active_tool.tool_type != resource.required_tool:
		return false

	# Must already be adjacent or able to find a path towards the resource
	if _is_at_target(world, actor):
		return true
	return _has_path_to_target(world, actor)


# Performs one harvest turn against the adjacent resource (TLS-9)
func _perform_interaction(world: World, actor: Character) -> bool:
	# Target resource must still exist
	var resource: NaturalResource = _get_resource(world)
	if resource == null:
		return true

	# Perform one harvest turn
	turns_spent += 1
	resource.hit()

	# Award raw skill experience on each harvest hit (SKL-1, SKL-10, SKL-18, SKL-19)
	if actor.progression:
		var active_tool: ItemResource = actor.get_active_tool()
		if active_tool:
			var harvest_skill: String = active_tool.get_tool_skill()
			if not harvest_skill.is_empty():
				actor.progression.add_raw_skill_exp(harvest_skill, HARVEST_HIT_RAW_EXP)

	# Action finishes once 3 turns have elapsed
	if turns_spent < TURNS_TO_HARVEST:
		return false

	# Harvesting finished: deposit drops into inventory or ground (TLS-8, GRD-4)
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
