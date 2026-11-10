class_name AutoCombatInteraction
extends Interaction
# Right click on an Enemy (see [[Requirements/Auto Combat]]). Health contributes it

const NAME: StringName = &"Auto Combat"
const RANK: int = 5


# Makes the interaction
func _init() -> void:
	super(RIGHT, RANK)


# Returns whether the object in focus is an Enemy; only harvesting works on a fixed object
func is_active(click: Click) -> bool:
	return click.target != null and AttackRules.is_opponent(click.world, click.actor, click.target)


func continuing_action(click: Click) -> Action:
	return AutoCombatAction.new(click.target)
