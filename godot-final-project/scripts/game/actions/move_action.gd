extends Action
class_name MoveAction

# Walks towards a tile, one step per turn, until it arrives or gets as close as it can.
# A player already on the edge of a map, heading past it, steps off onto the world map

const TYPE: String = "move"

# The tile being walked to
var destination: Vector2i
# Tiles left to walk, in order, not counting the tile the actor stands on. Found again when the next tile becomes blocked
var _path: Array[Vector2i] = []


# Makes a move towards a tile
func _init(new_destination: Vector2i = Vector2i.ZERO) -> void:
	destination = new_destination


# Moves are sent as "move"
func get_type() -> String:
	return TYPE


# Rejects moves that can't take a single step right now (own tile, blocked, world map edge)
func is_valid(world: World, actor: Character) -> bool:
	if actor.is_player and world.get_exit_side(actor, destination) != Vector2i.ZERO:
		return true
	return world.find_path(actor, destination).size() >= 2


# Returns true if the actor can take another step: along its path, or along a new one
func can_progress(world: World, actor: Character) -> bool:
	# The current path is still usable
	if not _path.is_empty() and not world.is_tile_blocked_for(actor, _path[0]) and not world.has_boundary_barrier(actor.grid_pos, _path[0]):
		return true

	# Otherwise, check whether a new path could take at least one step
	return is_valid(world, actor)


# Every step, including stepping off the edge, takes a step's worth of turns (several on the world map)
func get_step_cost(world: World, _actor: Character) -> int:
	return world.turns_per_step


# Takes one step along the path, or off the edge of the map. Returns true once there is nowhere left to walk
func perform(world: World, actor: Character) -> bool:
	# Stepping off the edge leaves for the world map
	var exit_side: Vector2i = world.get_exit_side(actor, destination)
	if actor.is_player and exit_side != Vector2i.ZERO:
		world.exit_by_edge(actor, exit_side)
		return true

	# Calculate a path if there is none yet, or if the next tile or edge barrier has become blocked
	if _path.is_empty() or world.is_tile_blocked_for(actor, _path[0]) or world.has_boundary_barrier(actor.grid_pos, _path[0]):
		_path = world.find_path(actor, destination)
		# The path starts with the tile the actor already stands on
		if not _path.is_empty():
			_path.remove_at(0)

	# No tiles left to walk: the actor has arrived, or is as close as it can get
	if _path.is_empty():
		return true

	# Step one tile, on every computer
	var next_tile: Vector2i = _path.pop_front()
	world.step_to(actor, next_tile)

	# Players pick up whatever is on the tile they stepped onto, as part of the step
	if actor.is_player:
		world.pick_up_items_at(actor, actor.grid_pos)

	# The move is finished once the whole path has been walked
	return _path.is_empty()


# Adds the destination to the network Dictionary
func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["destination"] = destination
	return data


# Reads the destination from the network. Returns false if it isn't a tile position
func load_data(data: Dictionary) -> bool:
	# The destination must be a tile position
	if not (data.get("destination") is Vector2i):
		return false
	destination = data["destination"]
	return true
