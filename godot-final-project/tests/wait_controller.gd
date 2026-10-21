extends CharacterController
class_name WaitController

# A controller for tests that always chooses the same action, a wait by default

var _action: Action


func _init(action: Action = null) -> void:
	_action = action


# Returns the set action, or a new wait
func choose_action() -> Action:
	return _action if _action else WaitAction.new()
