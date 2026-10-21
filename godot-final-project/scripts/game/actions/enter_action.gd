extends Action
class_name EnterAction

# Enters the map of the world-map tile the actor stands on. Takes one turn.
# It takes no tile, so a client can't enter a map somewhere else

const TYPE: String = "enter"


# Entering is sent as "enter"
func get_type() -> String:
	return TYPE


# Only the world map has maps to enter
func is_valid(world: World, actor: Character) -> bool:
	return actor.is_player and world.is_world_map


# Moves the actor into the map of its world-map tile
func perform(world: World, actor: Character) -> bool:
	world.enter_map(actor)
	return true
