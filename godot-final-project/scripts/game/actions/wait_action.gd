extends Action
class_name WaitAction

# Does nothing for one turn. NPCs wait when the action their controller chose can't happen

const TYPE: String = "wait"


# Waiting is sent as "wait"
func get_type() -> String:
	return TYPE


# Does nothing, and is finished straight away
func perform(_world: World, _actor: Character) -> bool:
	return true
