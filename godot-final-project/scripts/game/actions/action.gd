extends RefCounted
class_name Action

# Something a character does on its turn. Each type of action is a subclass that keeps all of its own rules.
# Actions travel over the network as Dictionaries (see to_dict and Actions.from_dict)


# Returns the name this type of action is sent under. Every subclass overrides it
func get_type() -> String:
	return ""


# ==============================================================================
# Rules
# ==============================================================================

# Returns true if the actor may start this action now. Checked when a player submits it and before an NPC performs it
func is_valid(_world: World, _actor: Character) -> bool:
	return true


# Returns true if the action can still do something on the actor's next turn. Checked before time passes
func can_progress(world: World, actor: Character) -> bool:
	return is_valid(world, actor)


# Returns how many turns the next step of the action takes. The turn cycle spends them before calling perform,
# since a character that changes map during perform becomes a new object
func get_step_cost(_world: World, _actor: Character) -> int:
	return 1


# Performs one turn of the action, without spending energy (the turn cycle already has). Returns true when the action is finished
func perform(_world: World, _actor: Character) -> bool:
	return true


# ==============================================================================
# Network
# ==============================================================================

# Returns the action as a Dictionary that can be sent over the network
func to_dict() -> Dictionary:
	return {"type": get_type()}


# Reads the action's fields from a Dictionary that came from the network. Returns false if any field is the wrong type
func load_data(_data: Dictionary) -> bool:
	return true
