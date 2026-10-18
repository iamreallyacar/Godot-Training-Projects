extends RefCounted
class_name Actions

# Action Types
const MOVE: String = "move"


# Returns a move action towards the destination
# Static, so it can be called on the class without an instance
static func move(destination: Vector2i) -> Dictionary:
	return {
		"type": MOVE,
		"destination": destination,
	}
