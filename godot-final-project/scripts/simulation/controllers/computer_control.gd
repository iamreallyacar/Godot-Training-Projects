class_name ComputerControl
extends Controller
# Decides for an NPC. Each turn it has an action, as an NPC's turn costs at least one turn (see
# [[Requirements/Turn Rules#What a Turn Costs]]). Only this differs from a player: what cannot happen becomes a wait,
# not a cancel

# Where this NPC last saw the Enemy it is chasing, or null when it is chasing no one. It is the only chase
# state: a chase is one MoveAction chosen afresh each turn, so it goes through the same rules as a player's step.
# A controller is not saved, so loading ends a chase as it clears a walk (see [[Requirements/Save and Load#Loading]])
var last_seen: Place


# Returns the action under way or a new one; one that cannot happen becomes a wait
func next_action(world: GameWorld, actor: GameObject) -> Action:
	if action == null:
		action = choose(world, actor)
	if not action.can_apply(world, actor):
		action = WaitAction.new()
	return action


# Returns what the NPC decides to do: it fights or chases if it can, and otherwise waits
func choose(world: GameWorld, actor: GameObject) -> Action:
	var fight: Action = EnemyBehavior.action_for(world, actor, self)
	return WaitAction.new() if fight == null else fight
