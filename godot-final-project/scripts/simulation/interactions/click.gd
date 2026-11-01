class_name Click
extends RefCounted
# One player's click, as interactions see it (see Requirements/Objects.md, Click Resolution)

# What a question about a click holds as its button: it asks about every button
const NO_BUTTON: String = ""

var world: GameWorld
var actor: GameObject
var button: String
var tile: Vector2i

# The object in focus; null when none is
var target: GameObject


# Makes a click
func _init(new_world: GameWorld, new_actor: GameObject, new_button: String, new_tile: Vector2i, new_target: GameObject) -> void:
	world = new_world
	actor = new_actor
	button = new_button
	tile = new_tile
	target = new_target


# Returns the click a client described, or null if the object it named has left the tile since it saw it.
# The player's own character is never in focus
static func read(world: GameWorld, actor: GameObject, button: String, tile: Vector2i, focus: int) -> Click:
	var target: GameObject = null
	for object: GameObject in world.map_of(actor).objects_at(tile):
		if object.id == focus and object != actor:
			target = object
	if focus != 0 and target == null:
		return null
	return Click.new(world, actor, button, tile, target)
