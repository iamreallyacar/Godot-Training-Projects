class_name Click
extends RefCounted
# One player's click, as interactions see it (see Requirements/Objects.md, Click Resolution)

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
