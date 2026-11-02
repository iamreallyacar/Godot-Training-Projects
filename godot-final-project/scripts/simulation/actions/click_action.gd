class_name ClickAction
extends Action
# A click on a tile. The client names the object it had in focus, 0 for none, and the host decides what
# the click does (see Requirements/Objects.md, Click Resolution)

const TYPE: String = "click"
const KEYS: Array[String] = ["button", "focus", "tile", "type"]
const BUTTONS: Array[String] = [Interaction.LEFT, Interaction.RIGHT]

var _button: String
var _tile: Vector2i
var _focus: int

# What the click started, once it turns out to be something that continues over turns; it keeps its own
# progress, so the click is not resolved again each turn
var _continuing: Action


# Makes a click on a tile, naming the object in focus
func _init(button: String, tile: Vector2i, focus: int) -> void:
	_button = button
	_tile = tile
	_focus = focus


# Returns what is wrong with an action's shape. Actions come from clients, who are not trusted
static func problems(message: Dictionary) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("A click", message, KEYS)
	if not found.is_empty():
		return found
	if not BUTTONS.has(message["button"]):
		found.append("A click's button must be one of %s" % [BUTTONS])
	if not message["tile"] is Vector2i:
		found.append("A click's tile must be a Vector2i")
	if not message["focus"] is int:
		found.append("A click's focus must be an object id")
	return found


# Makes the action of a checked message
static func from_message(message: Dictionary) -> Action:
	var button: String = message["button"]
	var tile: Vector2i = message["tile"]
	var focus: int = message["focus"]
	return ClickAction.new(button, tile, focus)


# Returns whether the click would do anything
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
