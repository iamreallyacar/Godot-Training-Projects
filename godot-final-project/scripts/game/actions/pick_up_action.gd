extends Action
class_name PickUpAction

# Picks up everything on the actor's own tile, or waits if there's nothing. Always takes one turn.
# It takes no tile, so a client can't pick up from somewhere else

const TYPE: String = "pick_up"


func get_type() -> String:
	return TYPE


func perform(game: GameScene, actor: Character) -> bool:
	actor.consume_energy()
	game.pick_up_items_at(actor, actor.grid_pos)
	return true
