extends Node
class_name CharacterController

# Decides what a character does. Added as a child of the character it controls, which keeps a reference to it

@onready var character: Character = get_parent()
# The map the character is on, given by whoever adds the controller. A character that changes map is a new one, so it never goes stale
var world: World


# Returns the action the character wants to take on its turn, or null for none.
# Called by the turn cycle for NPCs; players' actions arrive through the action pipeline instead
func choose_action() -> Action:
	return null
