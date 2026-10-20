extends CharacterController
class_name NPCController

# Direction the NPC will try to step on its next turn
var moving_left: bool = true


# Returns the action the NPC wants to perform this turn
func choose_action() -> Action:
	# Alternate between stepping left and right
	var step_direction: Vector2i = Vector2i.LEFT if moving_left else Vector2i.RIGHT
	moving_left = not moving_left

	return MoveAction.new(character.grid_pos + step_direction)
