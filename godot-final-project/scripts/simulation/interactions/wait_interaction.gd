class_name WaitInteraction
extends Interaction
# Left click on the player's own tile; it does nothing but cost its turn (see [[Requirements/Turn Rules]])

const NAME: StringName = &"Wait"
const RANK: int = 5


# Makes the interaction
func _init() -> void:
	super(LEFT, RANK)


# Returns whether the player clicked their own tile
func is_active(click: Click) -> bool:
	return click.tile == click.actor.tile


# Waits; TurnCycle has already paid the turn, and clients have nothing to hear
func perform(_click: Click, _context: ActionContext) -> void:
	pass
