class_name ClickAction
extends RefCounted
# A click on a tile. The client names the object it had in focus, 0 for none, and the host decides what
# the click does (see Requirements/Objects.md, Click Resolution)

const KEYS: Array[String] = ["button", "focus", "tile", "type"]
const BUTTONS: Array[String] = [Interaction.LEFT, Interaction.RIGHT]


# Returns what is wrong with an action's shape. Actions come from clients, who are not trusted
static func problems(action: Dictionary) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("A click", action, KEYS)
	if not found.is_empty():
		return found
	if not BUTTONS.has(action["button"]):
		found.append("A click's button must be one of %s" % [BUTTONS])
	if not action["tile"] is Vector2i:
		found.append("A click's tile must be a Vector2i")
	if not action["focus"] is int:
		found.append("A click's focus must be an object id")
	return found


# Returns whether the click would do anything
static func can_apply(world: GameWorld, actor: GameObject, action: Dictionary) -> bool:
	var click: Click = _read(world, actor, action)
	if click == null:
		return false
	var interaction: Interaction = InteractionCatalog.chosen(click)
	return interaction != null and interaction.can_perform(click)


# Performs what the click chose
static func apply(context: ActionContext, actor: GameObject, action: Dictionary) -> void:
	var click: Click = _read(context.world, actor, action)
	InteractionCatalog.chosen(click).perform(click, context)


# Returns the click an action describes, or null if its object has left the tile since the client saw it
static func _read(world: GameWorld, actor: GameObject, action: Dictionary) -> Click:
	var button: String = action["button"]
	var tile: Vector2i = action["tile"]
	var focus: int = action["focus"]
	var target: GameObject = _in_focus(world, actor, tile, focus)
	if focus != 0 and target == null:
		return null
	return Click.new(world, actor, button, tile, target)


# Returns the named object on a tile; the player's own character is never in focus
static func _in_focus(world: GameWorld, actor: GameObject, tile: Vector2i, focus: int) -> GameObject:
	for object: GameObject in world.map_of(actor).objects_at(tile):
		if object.id == focus and object != actor:
			return object
	return null
