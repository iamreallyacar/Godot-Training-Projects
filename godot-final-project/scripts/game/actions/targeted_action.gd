extends Action
class_name TargetedAction

# Base class for actions that navigate towards one or more target tiles before performing an interaction.

# Cached path of tiles left to walk towards the target
var _path: Array[Vector2i] = []


# ==============================================================================
# Virtual Methods to Override
# ==============================================================================

# Returns true if the actor is positioned at or adjacent to the target to perform the interaction
func _is_at_target(_world: World, _actor: Character) -> bool:
	return false


# Returns the candidate destination tiles that the actor can pathfind towards
func _get_target_tiles(_world: World) -> Array[Vector2i]:
	return []


# Performs the specific interaction once the actor has arrived at or adjacent to the target
func _perform_interaction(_world: World, _actor: Character) -> bool:
	return true


# Returns true if the action can continue making progress while standing at the target
func _can_progress_at_target(_world: World, _actor: Character) -> bool:
	return true


# ==============================================================================
# Rules & Navigation
# ==============================================================================

# Returns true if the action can continue: either performing at the target or taking another step towards it
func can_progress(world: World, actor: Character) -> bool:
	# Ensure basic validity rules remain satisfied
	if not is_valid(world, actor):
		return false

	# If standing at target, check interaction progress
	if _is_at_target(world, actor):
		return _can_progress_at_target(world, actor)

	# If not at target, verify that cached path or a new path remains open
	return _can_reach_target(world, actor)


# Returns the energy cost for this step (1 turn when at target, world.turns_per_step when walking)
func get_step_cost(world: World, actor: Character) -> int:
	# Interaction at target costs 1 turn; walking step costs standard map turn rate
	if _is_at_target(world, actor):
		return 1
	return world.turns_per_step


# Performs one turn: walking towards the target or executing the interaction
func perform(world: World, actor: Character) -> bool:
	# 1. If not yet at the target, take one step along the path towards it
	if not _is_at_target(world, actor):
		return _step_towards_target(world, actor)

	# 2. When at the target, perform the subclass-specific interaction
	return _perform_interaction(world, actor)


# Returns true if the actor has a valid cached path or can find a path to at least one target tile
func _can_reach_target(world: World, actor: Character) -> bool:
	# Cached path is still usable
	if not _path.is_empty():
		return true

	# Check if any candidate target tile can be reached
	return _has_path_to_target(world, actor)


# Checks whether there is a reachable path with at least 2 tiles to any candidate destination tile
func _has_path_to_target(world: World, actor: Character) -> bool:
	# Test path to each target tile
	for tile: Vector2i in _get_target_tiles(world):
		if world.find_path(actor, tile).size() >= 2:
			return true
	return false


# Finds the shortest reachable path among all candidate target tiles
func _find_best_path(world: World, actor: Character) -> Array[Vector2i]:
	# Collect shortest path among candidate target tiles
	var best_path: Array[Vector2i] = []
	for tile: Vector2i in _get_target_tiles(world):
		var path: Array[Vector2i] = world.find_path(actor, tile)
		if path.is_empty():
			continue
		if best_path.is_empty() or path.size() < best_path.size():
			best_path = path
	return best_path


# Takes one step along the path towards the target tiles. Returns true if unable to find any path (action terminates)
func _step_towards_target(world: World, actor: Character) -> bool:
	# Recalculate path if empty or next tile became blocked
	if _path.is_empty() or world.is_tile_blocked_for(actor, _path[0]):
		_path = _find_best_path(world, actor)
		if not _path.is_empty():
			_path.remove_at(0)

	# No path found towards any candidate tile
	if _path.is_empty():
		return true

	# Step one tile towards the target
	var next_tile: Vector2i = _path[0]
	_path.remove_at(0)
	world.step_to(actor, next_tile)
	return false
