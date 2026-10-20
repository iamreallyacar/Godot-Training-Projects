extends Node
class_name CharacterController

# Decides what a character does. Added as a child of the character it controls, which keeps a reference to it

@onready var character: Character = get_parent()


# Returns the action the character wants to take on its turn, or null for none.
# Called by the turn cycle for NPCs; players' actions arrive through the action pipeline instead
func choose_action() -> Action:
	return null
