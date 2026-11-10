class_name WaitAction
extends Action
# Doing nothing for a turn, which is not the same as an action that does nothing (see
# [[Requirements/Turn Rules#What a Turn Costs]]). Computer control makes these; a player waits by clicking their own
# tile


# Returns that an Actor can always wait
func can_apply(_world: GameWorld, _actor: GameObject) -> bool:
	return true


# Waits; TurnCycle has already paid the turn, and clients have nothing to hear
func step(_context: ActionContext, _actor: GameObject) -> bool:
	return false
