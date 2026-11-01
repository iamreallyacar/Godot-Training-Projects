class_name ComputerControl
extends Controller
# Decides for an NPC. Each turn it has an action, as an NPC's turn costs at least one turn (see Requirements/Turn
# Rules.md, What a Turn Costs). Only this differs from a player: what cannot happen becomes a wait, not a cancel


# Returns the action under way or a new one; one that cannot happen becomes a wait
func next_action(world: GameWorld, actor: GameObject) -> Action:
	if action == null:
		action = choose(world, actor)
	if not action.can_apply(world, actor):
		action = WaitAction.new()
	return action


# Returns what the NPC decides to do; it only waits until NPC behaviour exists
func choose(_world: GameWorld, _actor: GameObject) -> Action:
	return WaitAction.new()
