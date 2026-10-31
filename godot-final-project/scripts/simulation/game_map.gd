class_name GameMap
extends RefCounted
# A square map of tiles and the objects on it (see Requirements/World.md). The world gives objects
# their ids, so an id stays the same on every map

var id: int
var size: int
var biome: String
var objects: Array[GameObject] = []


# Makes an empty map of size x size tiles
func _init(new_id: int, map_size: int, map_biome: String) -> void:
	assert(map_size > 0, "A map needs a size above 0, got %d" % map_size)
	id = new_id
	size = map_size
	biome = map_biome


# Returns whether a tile is on this map
func is_inside(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < size and tile.y < size


# Puts an object on a tile
func place(object: GameObject, tile: Vector2i) -> void:
	restore(object, tile, _generated_location(object))


# Puts an object on a tile in a location it already has, which a save decides and generation does not
func restore(object: GameObject, tile: Vector2i, location: Location.Kind) -> void:
	assert(object.id != 0, "Only the world gives objects their ids")
	assert(is_inside(tile), "Tile %s is outside a %d x %d map" % [tile, size, size])
	object.map_id = id
	object.tile = tile
	object.location = location
	objects.append(object)


# Takes an object off this map
func remove(object: GameObject) -> void:
	assert(objects.has(object), "Object %d is not on this map" % object.id)
	objects.erase(object)
	object.map_id = GameObject.NO_MAP
	object.location = Location.Kind.UNPLACED


# Returns the objects on a tile
func objects_at(tile: Vector2i) -> Array[GameObject]:
	var here: Array[GameObject] = []
	for object: GameObject in objects:
		if object.tile == tile:
			here.append(object)
	return here


# Returns how a generated object is on its tile; Placeable and Item come before fixed once they exist
func _generated_location(object: GameObject) -> Location.Kind:
	return Location.Kind.STANDING if object.has_tag(CharacterTag.NAME) else Location.Kind.FIXED
