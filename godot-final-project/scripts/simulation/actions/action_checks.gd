class_name ActionChecks
extends RefCounted
# Checks the shape of an action before anything acts on it, as actions come from clients. Rules assert on
# their arguments, and an assert stops nothing in a release build, so a client must never reach one


# Returns what is wrong with an action's shape; each action class knows its own
static func problems(action: Dictionary) -> Array[String]:
	if not action.has("type") or not action["type"] is String:
		return ["An action needs a type"]
	var action_type: String = action["type"]
	match action_type:
		"move":
			return MoveAction.problems(action)
		"click":
			return ClickAction.problems(action)
	return ["Unknown action type %s" % action_type]
