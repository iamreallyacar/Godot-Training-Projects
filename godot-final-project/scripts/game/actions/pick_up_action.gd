extends Action
class_name PickUpAction

# Picks up everything on the actor's own tile, or waits if there's nothing. Always takes one turn.
# It takes no tile, so a client can't pick up from somewhere else

const TYPE: String = "pick_up"


func get_type() -> String:
	return TYPE


# The world map only allows moving and entering maps
func is_valid(world: World, _actor: Character) -> bool:
	return not world.is_world_map


func perform(world: World, actor: Character) -> bool:
	actor.consume_energy()
	world.pick_up_items_at(actor, actor.grid_pos)
	return true
