class_name AutoCombatAction
extends Action
# Chasing a target and attacking it, one step or one attack per turn, until it is over (see
# [[Requirements/Auto Combat]] and [[Requirements/Turn Rules#Player Actions Over Several Turns]]). Clients start it
# with a click. Until preferences exist every character fights as Adaptive and Chase do with no ranged weapon

var _target: GameObject

# Where the actor last saw the target, on which map
var _last_seen: Place

# Where the next step goes; can_apply finds it, so step does not search again. can_apply runs every frame while
# the player pays for a turn, so it searches with Pathfinding.step_towards, which has a limit
var _next_tile: Vector2i


# Makes Auto Combat against a target
func _init(target: GameObject) -> void:
	_target = target


# Returns whether there is still something to do. Each way of being over costs no turn, as nothing is done
func can_apply(world: GameWorld, actor: GameObject) -> bool:
	if not world.has_object(_target.id) or not AttackRules.is_opponent(world, actor, _target):
		return false
	if AttackRules.in_reach(actor, _target):
		return true
	if Sight.sees(actor, _target):
		_last_seen = _target.place
		return _finds_a_step(world, actor, _target.tile, EnemyBehavior.CHASE_STOPS_WITHIN)
	if _last_seen == null or _last_seen.map_id != actor.map_id or _last_seen.tile == actor.tile:
		return false
	return _finds_a_step(world, actor, _last_seen.tile, 0)


# Attacks a target beside the actor and otherwise takes the step can_apply found. It always continues, as only
# can_apply can tell it is over
func step(context: ActionContext, actor: GameObject) -> bool:
	if AttackRules.in_reach(actor, _target):
		AttackRules.strike(context, actor, _target)
	else:
		MoveAction.new(_next_tile - actor.tile).step(context, actor)
	return true


# Returns whether a step gets the actor nearer a tile, and keeps that step
func _finds_a_step(world: GameWorld, actor: GameObject, tile: Vector2i, stop_within: int) -> bool:
	_next_tile = Pathfinding.step_towards(world, actor, tile, stop_within)
	return _next_tile != actor.tile
