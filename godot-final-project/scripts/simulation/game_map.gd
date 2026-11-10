class_name GameMap
extends RefCounted
# A square map of tiles and the objects on it (see [[Requirements/World]]). GameWorld.move alone calls
# arrive, depart and shift, so the tile index and the Actor list stay true (refresh_actor too, after a tag change)

var id: int
var size: int
var biome: String

# The Terrain.Ground of every tile, row by row. Bytes, so a map's terrain is small in snapshots and saves
var terrain: PackedByteArray = PackedByteArray()

# Every object on this map, in arrival order
var objects: Array[GameObject] = []

# The objects on each tile and floor that has any, by _tile_key
var _on_tile: Dictionary[Vector3i, Array] = {}

# The objects here whose Actor tag works, in id order
var _actors: Array[GameObject] = []


# Makes an empty map of size x size tiles, all of them grass until something generates it
func _init(new_id: int, map_size: int, map_biome: String) -> void:
	assert(map_size > 0, "A map needs a size above 0, got %d" % map_size)
	id = new_id
	size = map_size
	biome = map_biome
	terrain.resize(size * size)
	terrain.fill(Terrain.Ground.GRASS)


# Returns whether a tile is on this map
func is_inside(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < size and tile.y < size


# Returns the ground of a tile on this map
func ground_at(tile: Vector2i) -> int:
	assert(is_inside(tile), "Tile %s is outside a %d x %d map" % [tile, size, size])
	return terrain[tile.y * size + tile.x]


# Gives a tile on this map a ground
func set_ground(tile: Vector2i, ground: int) -> void:
	assert(is_inside(tile), "Tile %s is outside a %d x %d map" % [tile, size, size])
	assert(Terrain.is_ground(ground), "There is no ground %d" % ground)
	terrain[tile.y * size + tile.x] = ground


# Takes in an object whose place is already on this map
func arrive(object: GameObject) -> void:
	objects.append(object)
	_add_to_tile(object)
	_add_if_actor(object)


# Lets go of an object leaving this map, before its place changes
func depart(object: GameObject) -> void:
	assert(objects.has(object), "Object %d is not on this map" % object.id)
	objects.erase(object)
	_drop_from_tile(object, object.place)
	_actors.erase(object)


# Follows an object that stayed on this map, after its place changed; it keeps its arrival
func shift(object: GameObject, from: Place) -> void:
	_drop_from_tile(object, from)
	_add_to_tile(object)
	if object.location != from.location:
		refresh_actor(object)


# Sets whether an object is on the Actor list to whether its Actor tag works, after its tags or location changed
func refresh_actor(object: GameObject) -> void:
	assert(objects.has(object), "Object %d is not on this map" % object.id)
	_actors.erase(object)
	_add_if_actor(object)


# Returns the objects on a tile of a floor, in the order they came to it. It is a copy, so a caller can
# move what it walks over
func objects_at(tile: Vector2i, floor_number: int = Place.GROUND_FLOOR) -> Array[GameObject]:
	var key: Vector3i = _tile_key(tile, floor_number)
	if not _on_tile.has(key):
		return []
	var here: Array[GameObject] = _on_tile[key]
	return here.duplicate()


# Returns whether a tile of a floor has any object. It costs less than objects_at, which searches ask too often
# to pay for a copy of nothing
func has_objects_at(tile: Vector2i, floor_number: int = Place.GROUND_FLOOR) -> bool:
	return _on_tile.has(_tile_key(tile, floor_number))


# Returns the objects here whose Actor tag works, in id order. Callers only read it
func actors() -> Array[GameObject]:
	return _actors


# Returns the key of a tile of a floor in the tile index
func _tile_key(tile: Vector2i, floor_number: int) -> Vector3i:
	return Vector3i(tile.x, tile.y, floor_number)


# Puts an object in the tile index, under its place
func _add_to_tile(object: GameObject) -> void:
	var key: Vector3i = _tile_key(object.tile, object.place.floor_number)
	if not _on_tile.has(key):
		var empty: Array[GameObject] = []
		_on_tile[key] = empty
	_on_tile[key].append(object)


# Takes an object out of the tile index, from under a place it had; an empty tile leaves the index
func _drop_from_tile(object: GameObject, from: Place) -> void:
	var key: Vector3i = _tile_key(from.tile, from.floor_number)
	_on_tile[key].erase(object)
	if _on_tile[key].is_empty():
		_on_tile.erase(key)


# Adds an object to the Actor list in id order, if its Actor tag works here
func _add_if_actor(object: GameObject) -> void:
	if object.works(ActorTag.NAME):
		_actors.insert(_actors.bsearch_custom(object, _has_lower_id), object)


# Returns whether one object has a lower id than another
func _has_lower_id(first: GameObject, second: GameObject) -> bool:
	return first.id < second.id
