extends CharacterController
class_name StandController

# The "stand" behaviour: stays in place and waits every turn (used for training dummies, obstacles, and stationary NPCs)


# Returns the action the NPC wants to perform this turn
func choose_action() -> Action:
	# Stands still and waits
	return WaitAction.new()
