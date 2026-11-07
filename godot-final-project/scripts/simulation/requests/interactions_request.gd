class_name InteractionsRequest
extends RefCounted
# Asks what each mouse button would do to the object in focus on a tile, for the tooltip (see
# [[Requirements/Controls#Mouse Buttons]]). As a click does, it names the object the client had in focus

const TYPE: String = "interactions"
static var SHAPE: ValueShape = ValueShape.new({
	"type": ValueShape.text([TYPE]),
	"tile": ValueShape.vector2i(),
	"focus": ValueShape.integer(),
	"number": ValueShape.integer(),
})


# Returns what is wrong with a request's shape
static func problems(request: Dictionary) -> Array[String]:
	return SHAPE.problems("An interactions request", request, false)


# Returns the interactions each button has; an object gone from the tile has none
static func answer(world: GameWorld, asker: GameObject, request: Dictionary) -> Dictionary:
	var read: Dictionary = SHAPE.read(request)
	var tile: Vector2i = read["tile"]
	var focus: int = read["focus"]
	var click: Click = Click.read(world, asker, Click.NO_BUTTON, tile, focus)
	var listed: Dictionary = {"left": [], "right": [], "middle": []}
	return listed if click == null else InteractionCatalog.listed(click)
