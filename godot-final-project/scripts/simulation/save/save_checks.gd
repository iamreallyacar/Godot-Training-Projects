class_name SaveChecks
extends RefCounted
# Checks a save before it becomes a world. Like content checks, these return every problem and do not stop

const KEYS: Array[String] = [
	"maps", "next_map_id", "next_object_id", "objects", "rng", "saved_at", "slots", "systems", "version", "world_seed",
]
const MAP_KEYS: Array[String] = ["biome", "id", "size", "terrain"]
const SLOT_KEYS: Array[String] = ["object", "slot"]


# Returns what is wrong with a save. A save of another version is not looked at further, as its shape can differ
static func problems(data: Variant, catalog: TagCatalog, systems: Array[WorldSystem]) -> Array[String]:
	if not data is Dictionary:
		return ["This file is not a save"]
	var save: Dictionary = data
	if not save.has("version") or not PropertyCatalog.is_whole(save["version"]):
		return ["This save has no version"]
	if whole(save["version"]) != WorldSave.VERSION:
		return ["This save has version %d, and this game loads version %d" % [whole(save["version"]), WorldSave.VERSION]]

	# Each stage relies on the one before it
	var found: Array[String] = key_problems("The save", save, KEYS)
	if found.is_empty():
		found = _header_problems(save)
	var map_sizes: Dictionary[int, int] = {}
	if found.is_empty():
		found = _map_list_problems(save, map_sizes)
	if found.is_empty():
		found = _object_list_problems(save, map_sizes, catalog)
	if found.is_empty():
		found = _system_problems(save["systems"], systems)
	return found


# Returns a problem unless a value is a Dictionary with exactly the given keys
static func key_problems(owner: String, value: Variant, keys: Array[String]) -> Array[String]:
	if not value is Dictionary:
		return ["%s must have exactly the keys %s" % [owner, keys]]
	var held: Dictionary = value
	if held.size() != keys.size() or not held.has_all(keys):
		return ["%s must have exactly the keys %s" % [owner, keys]]
	return []


# Returns a whole number from plain data, where JSON gives every number as a float
static func whole(value: Variant) -> int:
	var number: float = value
	return int(number)


# Returns whether a value is a whole number of at least some minimum
static func is_whole_from(value: Variant, minimum: int) -> bool:
	return PropertyCatalog.is_whole(value) and whole(value) >= minimum


# Each system knows the shape of its own data
static func _system_problems(saved: Variant, systems: Array[WorldSystem]) -> Array[String]:
	var keys: Array[String] = []
	for system: WorldSystem in systems:
		keys.append(system.save_key())
	var found: Array[String] = key_problems("The save's systems", saved, keys)
	if not found.is_empty():
		return found
	var data: Dictionary = saved
	for system: WorldSystem in systems:
		found.append_array(system.data_problems(data[system.save_key()]))
	return found


# Returns what is wrong with everything but the maps, objects, slots and systems
static func _header_problems(save: Dictionary) -> Array[String]:
	var found: Array[String] = []
	if not save["saved_at"] is String:
		found.append("The save's saved_at must be text")
	if not _is_random_state(save["rng"]):
		found.append("The save's random state must be two whole numbers in text")
	if not save["world_seed"] is String or not str(save["world_seed"]).is_valid_int():
		found.append("The save's world_seed must be a whole number in text")
	if not is_whole_from(save["next_map_id"], 1):
		found.append("The save's next_map_id must be a whole number of at least 1")
	if not is_whole_from(save["next_object_id"], 1):
		found.append("The save's next_object_id must be a whole number of at least 1")
	if not save["maps"] is Array or save["maps"] == []:
		found.append("The save must list its maps")
	if not save["objects"] is Array:
		found.append("The save must list its objects")
	if not save["slots"] is Array:
		found.append("The save must list its slots")
	return found


# Returns whether a value is a seed and a state, in text because JSON numbers cannot hold them exactly
static func _is_random_state(value: Variant) -> bool:
	if not key_problems("", value, ["seed", "state"]).is_empty():
		return false
	var rng: Dictionary = value
	return rng.values().all(func(part: Variant) -> bool: return part is String and str(part).is_valid_int())


# Returns what is wrong with the maps; each map's size is added to map_sizes by id
static func _map_list_problems(save: Dictionary, map_sizes: Dictionary[int, int]) -> Array[String]:
	var found: Array[String] = []
	var maps: Array = save["maps"]
	for index: int in maps.size():
		var map_problems: Array[String] = _map_problems(index + 1, maps[index])
		found.append_array(map_problems)
		if not map_problems.is_empty():
			continue
		var map: Dictionary = maps[index]
		var id: int = whole(map["id"])
		if map_sizes.has(id):
			found.append("Two maps have id %d" % id)

		# The world gives out ids from this number, so a map at or above it would share one
		if id >= whole(save["next_map_id"]):
			found.append("Map %d has an id the world would give out again" % id)
		map_sizes[id] = whole(map["size"])
	return found


# Returns what is wrong with one map
static func _map_problems(position: int, value: Variant) -> Array[String]:
	var found: Array[String] = key_problems("Map %d in the list" % position, value, MAP_KEYS)
	if not found.is_empty():
		return found
	var map: Dictionary = value
	if not is_whole_from(map["id"], 1):
		found.append("Map %d in the list has id %s" % [position, map["id"]])
	if not map["biome"] is String:
		found.append("Map %d must name its biome" % position)
	if not is_whole_from(map["size"], 1):
		found.append("Map %d must have a size of at least 1" % position)
	elif not _is_terrain(map["terrain"], whole(map["size"])):
		found.append("Map %d must have a known ground for each tile, in hexadecimal text" % position)
	return found


# Returns whether a value is the ground of every tile of a map of a size
static func _is_terrain(value: Variant, map_size: int) -> bool:
	if not value is String:
		return false
	var text: String = value
	if text.length() != map_size * map_size * 2 or not text.is_valid_hex_number(false):
		return false
	return Array(text.hex_decode()).all(Terrain.is_ground)


# Returns what is wrong with the objects, then with what names them
static func _object_list_problems(
	save: Dictionary, map_sizes: Dictionary[int, int], catalog: TagCatalog
) -> Array[String]:
	var found: Array[String] = []
	var objects: Dictionary[int, Dictionary] = {}

	# Each object is checked on its own, then against those before it
	var listed: Array = save["objects"]
	for value: Variant in listed:
		var object_problems: Array[String] = SaveObjectChecks.problems(value, map_sizes, catalog)
		found.append_array(object_problems)
		if object_problems.is_empty():
			found.append_array(_note_object(value, objects))
	if not found.is_empty():
		return found

	# The world gives out ids from this number, so an object at or above it would share one
	var next_id: int = whole(save["next_object_id"])
	for id: int in objects:
		if id >= next_id:
			found.append("Object %d has an id the world would give out again" % id)
	found.append_array(SavePlaceChecks.container_problems(objects))
	var slots: Array = save["slots"]
	found.append_array(_slot_list_problems(slots, objects))
	return found


# Adds a checked object to those seen so far, unless its id is taken
static func _note_object(value: Variant, objects: Dictionary[int, Dictionary]) -> Array[String]:
	var object: Dictionary = value
	var id: int = whole(object["id"])
	if objects.has(id):
		return ["Two objects have id %d" % id]
	objects[id] = object
	return []


# Returns what is wrong with the slots
static func _slot_list_problems(slots: Array, objects: Dictionary[int, Dictionary]) -> Array[String]:
	var found: Array[String] = []
	var seen_slots: Array[int] = []
	var seen_objects: Array[int] = []
	for value: Variant in slots:
		var shape: Array[String] = key_problems("A slot", value, SLOT_KEYS)
		if not shape.is_empty():
			found.append_array(shape)
			continue
		var entry: Dictionary = value
		if not is_whole_from(entry["slot"], 1) or not is_whole_from(entry["object"], 1):
			found.append("A slot needs a whole slot number and object id")
			continue
		var slot: int = whole(entry["slot"])
		var id: int = whole(entry["object"])
		if seen_slots.has(slot):
			found.append("Slot %d is listed twice" % slot)
		if seen_objects.has(id):
			found.append("Object %d is in two slots" % id)
		seen_slots.append(slot)
		seen_objects.append(id)
		found.append_array(_slot_problems(slot, id, objects))
	return found


# Returns what is wrong with one slot's number and the character it holds
static func _slot_problems(slot: int, id: int, objects: Dictionary[int, Dictionary]) -> Array[String]:
	if slot > GameWorld.MAX_PLAYERS:
		return ["There is no character slot %d" % slot]
	if not objects.has(id):
		return ["Slot %d names object %d, which is not in the save" % [slot, id]]
	var place: Dictionary = objects[id]["place"]
	if not SavePlaceChecks.can_come_to_a_map(place):
		return ["Slot %d holds object %d, which cannot come to a map" % [slot, id]]

	# Only the Actor tag holds a group
	var group: StringName = Relations.player_group(slot)
	var saved_tags: Array = objects[id]["tags"]
	for saved_tag: Dictionary in saved_tags:
		if saved_tag["tag"] == ActorTag.NAME and saved_tag["values"]["group"] == group:
			return []
	return ["Slot %d holds object %d, which is not in group %s" % [slot, id, group]]
