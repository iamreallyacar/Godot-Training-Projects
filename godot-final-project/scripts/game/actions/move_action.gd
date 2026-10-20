extends Action
class_name MoveAction

# Walks towards a tile, one step per turn, until it arrives or gets as close as it can.
# A player already on the edge of a map, heading past it, steps off onto the world map

const TYPE: String = "move"

var destination: Vector2i


func _init(new_destination: Vector2i = Vector2i.ZERO) -> void:
	destination = new_destination


func get_type() -> String:
	return TYPE


# Rejects moves that can't take a single step right now (own tile, blocked, world map edge)
func is_valid(world: World, actor: Character) -> bool:
	if actor.is_player and world.get_exit_side(actor, destination) != Vector2i.ZERO:
		return true
	return world.find_path(actor, destination).size() >= 2


func can_progress(world: World, actor: Character) -> bool:
	# The current path is still usable
	if actor.has_path() and not world.is_tile_blocked_for(actor, actor.path[0]):
		return true

	# Otherwise, check whether a new path could take at least one step
	return is_valid(world, actor)


func perform(world: World, actor: Character) -> bool:
	# Stepping off the edge takes a step's worth of time, then leaves for the world map
	var exit_side: Vector2i = world.get_exit_side(actor, destination)
	if actor.is_player and exit_side != Vector2i.ZERO:
		actor.consume_energy(Character.ACTION_ENERGY_THRESHOLD * world.turns_per_step)
		world.exit_by_edge(actor, exit_side)
		return true

	# Calculate a path if there is none yet, or if the next tile has become blocked
	if not actor.has_path() or world.is_tile_blocked_for(actor, actor.path[0]):
		actor.set_path(world.find_path(actor, destination))

	# No tiles left to walk: the actor has arrived, or is as close as it can get
	if not actor.has_path():
		return true

	# Consume energy and step one tile, on every computer. A world-map step is worth several turns
	actor.consume_energy(Character.ACTION_ENERGY_THRESHOLD * world.turns_per_step)
	world.step_along_path(actor)

	# Players pick up whatever is on the tile they stepped onto, as part of the step
	if actor.is_player:
		world.pick_up_items_at(actor, actor.grid_pos)

	# The move is finished once the whole path has been walked
	return not actor.has_path()


func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["destination"] = destination
	return data


func load_data(data: Dictionary) -> bool:
	# The destination must be a tile position
	if not (data.get("destination") is Vector2i):
		return false
	destination = data["destination"]
	return true
