class_name InteractionsRequest
extends RefCounted
# Asks what each mouse button would do to the object in focus on a tile, for the tooltip (see
# Requirements/Controls.md, Mouse Buttons). As a click does, it names the object the client had in focus

const TYPE: String = "interactions"
const KEYS: Array[String] = ["focus", "number", "tile", "type"]


# Returns what is wrong with a request's shape
static func problems(request: Dictionary) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("An interactions request", request, KEYS)
	if not found.is_empty():
		return found
	if not request["tile"] is Vector2i:
		found.append("An interactions request's tile must be a Vector2i")
	if not request["focus"] is int:
		found.append("An interactions request's focus must be an object id")
	if not request["number"] is int:
		found.append("An interactions request's number must be a whole number")
	return found


# Returns the interactions each button has; an object gone from the tile has none
static func answer(world: GameWorld, asker: GameObject, request: Dictionary) -> Dictionary:
	var tile: Vector2i = request["tile"]
	var focus: int = request["focus"]
	var click: Click = Click.read(world, asker, Click.NO_BUTTON, tile, focus)
	var listed: Dictionary = {"left": [], "right": [], "middle": []}
	return listed if click == null else InteractionCatalog.listed(click)
