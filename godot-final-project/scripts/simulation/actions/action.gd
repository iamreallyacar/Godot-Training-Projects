class_name Action
extends RefCounted
# One thing an Actor is doing, from the moment it is chosen until it finishes or is cancelled. Each kind is
# a class in this folder, and TurnCycle runs them all alike (see [[Requirements/Turn Rules]]). A kind a client
# can send also has a static problems and from_message, named in ActionCatalog. It is an object, so one that
# continues can hold where it has got to; it is not saved. Only TurnCycle runs one, through
# ActionContext.perform, and step is only ever called after can_apply

# What an action that does something costs (see [[Requirements/Turn Rules#What a Turn Costs]])
const ONE_TURN: int = 1


# Returns whether the action would do anything now; if not, it runs nothing and costs nothing
func can_apply(_world: GameWorld, _actor: GameObject) -> bool:
	assert(false, "This action does not say when it can happen")
	return false


# Returns how many turns the next step costs, read just before it is paid
func cost(_world: GameWorld, _actor: GameObject) -> int:
	return ONE_TURN


# Does one step, telling clients through the context, and returns whether the action continues
func step(_context: ActionContext, _actor: GameObject) -> bool:
	assert(false, "This action does not say what it does")
	return false
