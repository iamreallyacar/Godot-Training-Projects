class_name Controller
extends RefCounted
# Says what an Actor does next. Every Actor has one, on its ActorTag, so a player is only a different
# controller and players and NPCs follow one path through TurnCycle (see Design Principles in README.md)

# The action waiting or under way. It stays until it finishes, is cancelled or is replaced
var action: Action


# Returns the action for the Actor's turn, or null for none
func next_action(_world: GameWorld, _actor: GameObject) -> Action:
	assert(false, "This controller does not say what its Actor does")
	return null
