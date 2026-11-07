class_name PlayerControl
extends Controller
# A player's queue, which holds one action: a new one replaces it (see
# [[Requirements/Turn Rules#Player Actions Over Several Turns]]). Queued actions are not saved, so this holds nothing
# a save needs


# Returns what the player queued, or null if they have nothing to do
func next_action(_world: GameWorld, _actor: GameObject) -> Action:
	return action
