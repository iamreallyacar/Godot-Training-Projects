class_name WalkInteraction
extends Interaction
# Left click on any tile nothing else claims (see [[Requirements/Objects#Click Resolution]])

const NAME: StringName = &"Walk"
const RANK: int = 7


func _init() -> void:
	super(LEFT, RANK)


func is_active(_click: Click) -> bool:
	return true


# Walking to the tile the player is on would do nothing, so the menu does not offer it
func in_menu(click: Click) -> bool:
	return click.tile != click.actor.tile


func continuing_action(click: Click) -> Action:
	return WalkAction.new(click.tile)
