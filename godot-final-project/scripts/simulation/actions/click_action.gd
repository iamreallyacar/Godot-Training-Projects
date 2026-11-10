class_name ClickAction
extends Action
# A click on a tile. The client names the object it had in focus, 0 for none, and the host decides what
# the click does (see [[Requirements/Objects#Click Resolution]])

const TYPE: String = "click"
const BUTTONS: Array[String] = [Interaction.LEFT, Interaction.RIGHT]
static var SHAPE: ValueShape = ValueShape.new({
	"type": ValueShape.text([TYPE]),
	"button": ValueShape.text(BUTTONS),
	"tile": ValueShape.vector2i(),
	"focus": ValueShape.integer(),
})

var _button: String
var _tile: Vector2i
var _focus: int

# What the click started, once it turns out to be something that continues over turns; it keeps its own
# progress, so the click is not resolved again each turn. The click hands over to it for good
var _continuing: Action


# Makes a click on a tile, naming the object in focus
func _init(button: String, tile: Vector2i, focus: int) -> void:
	_button = button
	_tile = tile
	_focus = focus


# Returns what is wrong with an action's shape. Actions come from clients, who are not trusted
static func problems(message: Dictionary) -> Array[String]:
	return SHAPE.problems("A click", message, false)


# Makes the action of a checked message
static func from_message(message: Dictionary) -> Action:
	var read: Dictionary = SHAPE.read(message)
	var button: String = read["button"]
	var tile: Vector2i = read["tile"]
	var focus: int = read["focus"]
	return ClickAction.new(button, tile, focus)


# Returns whether the click would do anything; an object no longer on the tile means it does nothing and
# costs nothing
func can_apply(world: GameWorld, actor: GameObject) -> bool:
	if _continuing == null:
		var click: Click = Click.read(world, actor, _button, _tile, _focus)
		if click == null:
			return false
		var interaction: Interaction = InteractionCatalog.chosen(click)
		if interaction == null:
			return false
		_continuing = interaction.continuing_action(click)
		if _continuing == null:
			return true
	return _continuing.can_apply(world, actor)


# Performs what the click chose
func step(context: ActionContext, actor: GameObject) -> bool:
	if _continuing != null:
		return _continuing.step(context, actor)
	var click: Click = Click.read(context.world, actor, _button, _tile, _focus)
	InteractionCatalog.chosen(click).perform(click, context)
	return false
