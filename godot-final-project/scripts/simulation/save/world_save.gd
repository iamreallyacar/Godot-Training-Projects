class_name WorldSave
extends RefCounted
# Turns a world into a save's plain data and back (see Documentation/Architecture.md, Saving)

# [Provisional] Raised whenever the save's shape changes; only this exact version loads
const VERSION: int = 1


# Returns a world as plain data. Only source values go in: totals are calculated again after loading
static func to_data(world: GameWorld, saved_at: String) -> Dictionary:
	var maps: Array[Dictionary] = []
	for map_id: int in world.map_ids():
		maps.append(_map_data(world, world.map_with_id(map_id)))
	return {
		"version": VERSION,
		"saved_at": saved_at,
		"rng": {"seed": str(world.rng.seed), "state": str(world.rng.state)},
		"next_object_id": world.next_object_id,
		"maps": maps,
		"slots": _slots_data(world),
	}


# Returns what is wrong with save data; content is what its tags are read against
static func problems(data: Variant, content: Dictionary) -> Array[String]:
	var catalog: TagCatalog = TagCatalog.new()
	ObjectBuilder.new(catalog, content)
	return SaveChecks.problems(data, catalog)


# Returns the world a save holds, or stops if it cannot be loaded. Nothing goes through ObjectBuilder.build,
# as creating an object fills new values such as HP
static func from_data(data: Variant, content: Dictionary) -> GameWorld:
	var world: GameWorld = GameWorld.new()
	world.builder = ObjectBuilder.new(world.catalog, content)
	var found: Array[String] = SaveChecks.problems(data, world.catalog)
	assert(found.is_empty(), "This save cannot be loaded:\n%s" % "\n".join(found))

	# The seed goes first, as setting it resets the state
	var save: Dictionary = data
	var rng: Dictionary = save["rng"]
	var saved_seed: String = rng["seed"]
	var saved_state: String = rng["state"]
	world.rng.seed = saved_seed.to_int()
	world.rng.state = saved_state.to_int()
	world.next_object_id = SaveChecks.whole(save["next_object_id"])
	var maps: Array = save["maps"]
	for map_data: Dictionary in maps:
		world.add_loaded_map(_map_from(map_data, world.catalog))

	# Every object is on its map by now, so a slot can find its character
	var slots: Array = save["slots"]
	for slot_data: Dictionary in slots:
		world.assign_slot(SaveChecks.whole(slot_data["slot"]), _object_with_id(world, SaveChecks.whole(slot_data["object"])))
	return world


# Returns one map and its objects as plain data; objects stay in arrival order. A character whose player
# left is saved where it stood, as nothing else in a save says where it comes back
static func _map_data(world: GameWorld, map: GameMap) -> Dictionary:
	var objects: Array[Dictionary] = []
	for object: GameObject in map.objects:
		objects.append(_object_data(object, object.location))
	for character: GameObject in world.left_from(map.id):
		objects.append(_object_data(character, world.location_left(character)))
	return {"id": map.id, "size": map.size, "biome": map.biome, "objects": objects}


# Returns one object as plain data. Its tags are an array, as add order decides event order
static func _object_data(object: GameObject, location: Location.Kind) -> Dictionary:
	var saved_tags: Array[Dictionary] = []
	for held: ObjectTag in object.tags():
		saved_tags.append({"tag": held.tag_name, "properties": held.own_properties, "values": held.to_values()})
	return {
		"id": object.id,
		"tile": [object.tile.x, object.tile.y],
		"location": Location.name_of(location),
		"tags": saved_tags,
	}


# Returns the slots as plain data
static func _slots_data(world: GameWorld) -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	for player: GameObject in world.players():
		slots.append({"slot": world.slot_of(player), "object": player.id})
	return slots


# Returns a map and its objects from plain data
static func _map_from(data: Dictionary, catalog: TagCatalog) -> GameMap:
	var biome: String = data["biome"]
	var map: GameMap = GameMap.new(SaveChecks.whole(data["id"]), SaveChecks.whole(data["size"]), biome)
	var objects: Array = data["objects"]
	for object_data: Dictionary in objects:
		_restore_object(object_data, map, catalog)
	return map


# Puts an object back on its map as it was
static func _restore_object(data: Dictionary, map: GameMap, catalog: TagCatalog) -> void:
	var object: GameObject = GameObject.new()
	object.id = SaveChecks.whole(data["id"])
	var tag_entries: Array[Dictionary] = []
	var saved_tags: Array = data["tags"]
	tag_entries.assign(saved_tags)
	catalog.restore(object, tag_entries)
	var tile: Array = data["tile"]
	var location: String = data["location"]
	map.restore(object, Vector2i(SaveChecks.whole(tile[0]), SaveChecks.whole(tile[1])), Location.NAMES[location])


# Returns the object on the world's maps with an id
static func _object_with_id(world: GameWorld, id: int) -> GameObject:
	for map_id: int in world.map_ids():
		for object: GameObject in world.map_with_id(map_id).objects:
			if object.id == id:
				return object
	assert(false, "No object has id %d" % id)
	return null
