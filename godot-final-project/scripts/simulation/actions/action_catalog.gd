class_name ActionCatalog
extends RefCounted
# Knows every kind of action a client can send, by the type in its message. A message is a plain Dictionary,
# so it can cross a real connection; the host checks it and then makes it into its Action here

# Says what is wrong with a message of each type
static var _checks: Dictionary[String, Callable] = {
	MoveAction.TYPE: MoveAction.problems,
	ClickAction.TYPE: ClickAction.problems,
}

# Makes the action of a checked message of each type
static var _factories: Dictionary[String, Callable] = {
	MoveAction.TYPE: MoveAction.from_message,
	ClickAction.TYPE: ClickAction.from_message,
}


# Returns whether a client can send a type
static func exists(action_type: String) -> bool:
	return _checks.has(action_type)


# Returns what is wrong with a message whose type is known
static func problems(message: Dictionary) -> Array[String]:
	var action_type: String = message["type"]
	assert(exists(action_type), "Unknown action type %s" % action_type)
	var found: Array[String] = _checks[action_type].call(message)
	return found


# Returns the action of a message that passed ActionChecks
static func make(message: Dictionary) -> Action:
	var action_type: String = message["type"]
	assert(exists(action_type), "Unknown action type %s" % action_type)
	var action: Action = _factories[action_type].call(message)
	return action
