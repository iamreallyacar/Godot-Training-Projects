extends Node
class_name NPCController

# Direction the NPC will try to step on its next turn
var moving_left: bool = true

@onready var character: Character = get_parent()

# Returns the action the NPC wants to perform this turn
func choose_action() -> Dictionary:
	# Alternate between stepping left and right
	var step_direction: Vector2i = Vector2i.LEFT if moving_left else Vector2i.RIGHT
	moving_left = not moving_left

	return Actions.move(character.grid_pos + step_direction)
