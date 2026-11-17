class_name WorldSave
extends RefCounted
# Turns a world into a save's plain data and back (see ARCHITECTURE.md, Systems: Saving)

# [Provisional] Raised whenever the save's shape changes, or a tag's to_values does; only this exact version
# loads, and nothing upgrades an old save yet. It is checked first, as another version's save can have any shape
const VERSION: int = 5


# Returns a world as plain data. Only source values go in: totals are calculated again after loading
static func to_data(world: GameWorld, saved_at: String) -> Dictionary:
	var maps: Array[Dictionary] = []
	for map_id: int in world.map_ids():
		maps.append(_map_data(world.map_with_id(map_id)))
	return {
		"version": VERSION,
		"saved_at": saved_at,
		"rng": {"seed": str(world.rng.seed), "state": str(world.rng.state)},
		"world_seed": str(world.world_seed),
		"next_map_id": world.next_map_id,
		"next_object_id": world.next_object_id,
		"maps": maps,
		"objects": _objects_data(world),
		"slots": _slots_data(world),
		"systems": _systems_data(world),
	}


# Returns what is wrong with save data; content is what its tags are read against. A slot's character must be on
# a map, or nowhere and coming back to one, as join puts it there
static func problems(data: Variant, content: Dictionary) -> Array[String]:
	var catalog: TagCatalog = TagCatalog.new()
	ObjectBuilder.new(catalog, content)
	return SaveChecks.problems(data, catalog, GameWorld.new().systems())


# Returns the world a save holds, or stops if it cannot be loaded. Nothing goes through ObjectBuilder.build,
# as creating an object fills new values such as HP
static func from_data(data: Variant, content: Dictionary) -> GameWorld:
	var world: GameWorld = GameWorld.new()
	world.builder = ObjectBuilder.new(world.catalog, content)
	var found: Array[String] = SaveChecks.problems(data, world.catalog, world.systems())
	assert(found.is_empty(), "This save cannot be loaded:\n%s" % "\n".join(found))

	# rng and world_seed are text, as they are 64-bit and a JSON number is not exact that high. The seed goes
	# first, as setting it resets the state
	var save: Dictionary = data
	var rng: Dictionary = save["rng"]
	var saved_seed: String = rng["seed"]
	var saved_state: String = rng["state"]
	world.rng.seed = saved_seed.to_int()
	world.rng.state = saved_state.to_int()
	var world_seed: String = save["world_seed"]
	world.world_seed = world_seed.to_int()
	world.next_map_id = SaveChecks.whole(save["next_map_id"])
	world.next_object_id = SaveChecks.whole(save["next_object_id"])
	var maps: Array = save["maps"]
	for map_data: Dictionary in maps:
		world.add_loaded_map(_map_from(map_data))

	# Every object exists before any goes to its place, as a place can name a container
	var objects: Array = save["objects"]
	for object_data: Dictionary in objects:
		world.add_loaded(_object_from(object_data, world.catalog))
	for object_data: Dictionary in objects:
		var place: Dictionary = object_data["place"]
		world.move(world.object_with_id(SaveChecks.whole(object_data["id"])), Place.from_data(place))

	# Every object is in the world by now, so a slot can find its character
	var slots: Array = save["slots"]
	for slot_data: Dictionary in slots:
		world.assign_slot(SaveChecks.whole(slot_data["slot"]), world.object_with_id(SaveChecks.whole(slot_data["object"])))
	var systems_data: Dictionary = save["systems"]
	for system: WorldSystem in world.systems():
		var system_data: Dictionary = systems_data[system.save_key()]
		system.load_data(system_data)
	return world


# Returns one map as plain data; its objects are in the object list
static func _map_data(map: GameMap) -> Dictionary:
	return {"id": map.id, "size": map.size, "biome": map.biome, "terrain": map.terrain.hex_encode()}


# Returns every object as plain data. Each map's objects come in arrival order, which the load keeps, and
# those on no map follow
static func _objects_data(world: GameWorld) -> Array[Dictionary]:
	var saved: Array[Dictionary] = []
	for map_id: int in world.map_ids():
		for object: GameObject in world.map_with_id(map_id).objects:
			saved.append(_object_data(object))
	for object: GameObject in world.objects():
		if object.map_id == GameObject.NO_MAP:
			saved.append(_object_data(object))
	return saved


# Returns one object as plain data. Its tags are an array, as add order decides event order
static func _object_data(object: GameObject) -> Dictionary:
	var saved_tags: Array[Dictionary] = []
	for held: ObjectTag in object.tags():
		saved_tags.append({"tag": held.tag_name, "properties": held.own_properties, "values": held.to_values()})
	return {"id": object.id, "place": object.place.to_data(), "tags": saved_tags}


# Returns the slots as plain data
static func _slots_data(world: GameWorld) -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	for player: GameObject in world.players():
		slots.append({"slot": world.slot_of(player), "object": player.id})
	return slots


static func _systems_data(world: GameWorld) -> Dictionary:
	var saved: Dictionary = {}
	for system: WorldSystem in world.systems():
		saved[system.save_key()] = system.to_data()
	return saved


# Returns a map from plain data
static func _map_from(data: Dictionary) -> GameMap:
	var biome: String = data["biome"]
	var terrain: String = data["terrain"]
	var map: GameMap = GameMap.new(SaveChecks.whole(data["id"]), SaveChecks.whole(data["size"]), biome)
	map.terrain = terrain.hex_decode()
	return map


# Returns an object as it was, not in any place yet
static func _object_from(data: Dictionary, catalog: TagCatalog) -> GameObject:
	var object: GameObject = GameObject.new()
	object.id = SaveChecks.whole(data["id"])
	var tag_entries: Array[Dictionary] = []
	var saved_tags: Array = data["tags"]
	tag_entries.assign(saved_tags)
	catalog.restore(object, tag_entries)
	return object
