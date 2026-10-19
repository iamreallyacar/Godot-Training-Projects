extends RefCounted
class_name Actions

# Action Types
const MOVE: String = "move"
const PICK_UP: String = "pick_up"
const DROP: String = "drop"

# Returns a move action towards the destination
# Static, so it can be called on the class without an instance
static func move(destination: Vector2i) -> Dictionary:
	return {
		"type": MOVE,
		"destination": destination,
	}


# Returns an action that picks up everything on the actor's own tile, or waits if there's nothing
static func pick_up() -> Dictionary:
	return {
		"type": PICK_UP,
	}


# Returns an action that drops some of an inventory slot onto the actor's own tile
static func drop(slot_index: int, count: int) -> Dictionary:
	return {
		"type": DROP,
		"slot": slot_index,
		"count": count,
	}
