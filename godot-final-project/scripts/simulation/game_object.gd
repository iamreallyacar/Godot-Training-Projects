class_name GameObject
extends RefCounted
# A thing in the game world (see Requirements/Objects.md). Tags are added when the slice needs them

var id: int = 0
var tile: Vector2i = Vector2i.ZERO
var sprite: String


# Makes an object that is not on a map yet
func _init(sprite_path: String) -> void:
	sprite = sprite_path


# Returns what clients are told about this object
func snapshot() -> Dictionary:
	return {"id": id, "tile": tile, "sprite": sprite}
