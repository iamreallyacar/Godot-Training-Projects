class_name AttackInteraction
extends Interaction
# Left click on an Enemy (see Requirements/Auto Combat.md, Single Attacks). Health contributes it

const NAME: StringName = &"Attack"
const RANK: int = 6

# [Provisional] Attack preferences do not exist yet, so every attack reaches the 8 tiles around the attacker
const RANGE_TILES: int = 1


# Makes the interaction
func _init() -> void:
	super(LEFT, RANK)


# Returns whether the object in focus is an Enemy; only harvesting works on a fixed object
func is_active(click: Click) -> bool:
	if click.target == null or click.target.location == Location.Kind.FIXED:
		return false
	return click.world.relations.is_enemy(click.actor, click.target)


# Returns whether the middle-click menu offers an attack: on anything with Health, Enemy or not (see
# Requirements/Auto Combat.md, Single Attacks), except what only harvesting works on
func in_menu(click: Click) -> bool:
	return click.target != null and click.target.location != Location.Kind.FIXED


# A target out of reach is walked towards, and not chased (see Requirements/Auto Combat.md, Single Attacks)
func continuing_action(click: Click) -> Action:
	if Pathfinding.tiles_apart(click.target.tile, click.actor.tile) <= RANGE_TILES:
		return null
	return WalkAction.new(click.tile)


# Attacks once; clients hear about the attack before what it does to the target
func perform(click: Click, context: ActionContext) -> void:
	var attack: Dictionary = AttackRules.attack(click.actor, click.target, click.world.rng)
	var damage: int = attack["damage"]
	var result: Dictionary = {
		"type": "attacked",
		"id": click.actor.id,
		"target": click.target.id,
		"hit": attack["hit"],
		"damage": damage,
	}
	context.tell(result, Audience.on_map(click.world, click.target.map_id))
	if damage > 0:
		context.raise(click.target, HealthTag.DAMAGED, {"amount": damage}, click.actor)
