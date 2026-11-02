class_name AttackAction
extends Action
# One attack on a target, as computer control chooses it. A player's attack comes from a click instead, and
# both end in AttackRules.strike. Clients cannot send this, as they name no actor

var _target: GameObject


# Makes an attack on a target
func _init(target: GameObject) -> void:
	_target = target


# Returns whether the target is still there to hit; it may have moved, left or been defeated since
func can_apply(world: GameWorld, actor: GameObject) -> bool:
	return AttackRules.in_reach(actor, _target) and AttackRules.is_opponent(world, actor, _target)


func step(context: ActionContext, actor: GameObject) -> bool:
	AttackRules.strike(context, actor, _target)
	return false
