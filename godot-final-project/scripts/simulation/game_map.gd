class_name GameMap
extends RefCounted
# A square map of tiles and the objects on it (see Requirements/World.md)

var size: int
var objects: Array[GameObject] = []

var _next_id: int = 1


# Makes an empty map of size x size tiles
func _init(map_size: int) -> void:
	assert(map_size > 0, "A map needs a size above 0, got %d" % map_size)
	size = map_size


# Returns whether a tile is on this map
func is_inside(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < size and tile.y < size


# Puts a new object on a tile and gives it its id
func place(object: GameObject, tile: Vector2i) -> void:
	assert(is_inside(tile), "Tile %s is outside a %d x %d map" % [tile, size, size])
	object.id = _next_id
	_next_id += 1
	object.tile = tile
	objects.append(object)


# Returns what clients are told about this map
func snapshot() -> Dictionary:
	var object_snapshots: Array[Dictionary] = []
	for object: GameObject in objects:
		object_snapshots.append(object.snapshot())
	return {"size": size, "objects": object_snapshots}
