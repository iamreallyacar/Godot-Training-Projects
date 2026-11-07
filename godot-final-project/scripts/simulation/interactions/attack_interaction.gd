class_name AttackInteraction
extends Interaction
# Left click on an Enemy (see [[Requirements/Auto Combat#Single Attacks]]). Health contributes it

const NAME: StringName = &"Attack"
const RANK: int = 6


# Makes the interaction
func _init() -> void:
	super(LEFT, RANK)


# Returns whether the object in focus is an Enemy; only harvesting works on a fixed object
func is_active(click: Click) -> bool:
	return click.target != null and AttackRules.is_opponent(click.world, click.actor, click.target)


# Returns whether the middle-click menu offers an attack: on anything with Health, Enemy or not (see
# [[Requirements/Auto Combat#Single Attacks]]), except what only harvesting works on
func in_menu(click: Click) -> bool:
	return click.target != null and click.target.location != Location.Kind.FIXED


# A target out of reach is walked towards, and not chased (see [[Requirements/Auto Combat#Single Attacks]])
func continuing_action(click: Click) -> Action:
	if AttackRules.in_reach(click.actor, click.target):
		return null
	return WalkAction.new(click.tile)


# Attacks once
func perform(click: Click, context: ActionContext) -> void:
	AttackRules.strike(context, click.actor, click.target)
