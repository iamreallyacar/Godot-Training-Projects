extends CharacterController
class_name WaitController

# A controller for tests that always chooses the same action, a wait by default

# The action chosen every turn, or null to wait
var _action: Action


# Makes a controller that always chooses action, or a wait when it is null
func _init(action: Action = null) -> void:
	_action = action


# Returns the set action, or a new wait
func choose_action() -> Action:
	return _action if _action else WaitAction.new()
