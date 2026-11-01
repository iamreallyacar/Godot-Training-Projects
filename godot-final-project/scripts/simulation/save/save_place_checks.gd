class_name SavePlaceChecks
extends RefCounted
# Checks where a saved object is. A place's shape depends on its kind, and what it names must exist

const MAP_KEYS: Array[String] = ["edge", "floor", "kind", "location", "map", "tile"]
const CONTAINER_KEYS: Array[String] = ["container", "kind", "location", "slot"]
const NOWHERE_KEYS: Array[String] = ["kind", "returns_to"]


# Returns what is wrong with a saved place; map_sizes holds each map's size by id
static func problems(id: String, value: Variant, map_sizes: Dictionary[int, int]) -> Array[String]:
	if not value is Dictionary:
		return ["Object %s: its place has no kind this game knows" % id]
	var place: Dictionary = value
	if not place.get("kind") is String or not Place.KIND_NAMES.has(place["kind"]):
		return ["Object %s: its place has no kind this game knows" % id]
	match Place.KIND_NAMES[place["kind"]]:
		Place.Kind.MAP:
			return _map_place_problems(id, place, map_sizes)
		Place.Kind.CONTAINER:
			return _container_place_problems(id, place)
	return _nowhere_problems(id, place, map_sizes)


# Returns what is wrong with what the checked objects' places name: each container must be in the save
# and no object may end up inside itself
static func container_problems(objects: Dictionary[int, Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for id: int in objects:
		found.append_array(_chain_problems(id, objects))
	return found


# Returns whether a checked place is on a map, or nowhere and coming back to a map. A character in a slot
# must be, as joining puts it there
static func can_come_to_a_map(place: Dictionary) -> bool:
	if place["kind"] == "map":
		return true
	return place["kind"] == "nowhere" and place["returns_to"] != null and place["returns_to"]["kind"] == "map"


# Returns what is wrong with a place on a map
static func _map_place_problems(id: String, place: Dictionary, map_sizes: Dictionary[int, int]) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("The place of object %s" % id, place, MAP_KEYS)
	if not found.is_empty():
		return found
	if not PropertyCatalog.is_whole(place["map"]) or not map_sizes.has(SaveChecks.whole(place["map"])):
		return ["Object %s: its map %s is not in the save" % [id, place["map"]]]
	if not _is_tile(place["tile"], map_sizes[SaveChecks.whole(place["map"])]):
		found.append("Object %s: its tile is not on its map" % id)
	if not SaveChecks.is_whole_from(place["floor"], Place.GROUND_FLOOR) or SaveChecks.whole(place["floor"]) > Place.FIRST_FLOOR:
		found.append("Object %s: there is no floor %s" % [id, place["floor"]])
	if not place["edge"] is String or not Place.EDGE_NAMES.has(place["edge"]):
		found.append("Object %s: there is no edge %s" % [id, place["edge"]])
	found.append_array(_location_problems(id, place["location"], Location.ON_A_TILE))
	return found


# Returns what is wrong with a place in a container
static func _container_place_problems(id: String, place: Dictionary) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("The place of object %s" % id, place, CONTAINER_KEYS)
	if not found.is_empty():
		return found
	if not SaveChecks.is_whole_from(place["container"], 1):
		found.append("Object %s: its container must be an object id" % id)
	if not SaveChecks.is_whole_from(place["slot"], 0):
		found.append("Object %s: its slot must be a whole number" % id)
	found.append_array(_location_problems(id, place["location"], Location.IN_A_CONTAINER))
	return found


# Returns what is wrong with a place that is nowhere; what it leads back to must be a place of its own
static func _nowhere_problems(id: String, place: Dictionary, map_sizes: Dictionary[int, int]) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("The place of object %s" % id, place, NOWHERE_KEYS)
	if not found.is_empty() or place["returns_to"] == null:
		return found
	found = problems(id, place["returns_to"], map_sizes)
	if found.is_empty() and place["returns_to"]["kind"] == "nowhere":
		found.append("Object %s: nowhere cannot lead back to nowhere" % id)
	return found


# Returns a problem unless a value names one of some locations
static func _location_problems(id: String, value: Variant, kinds: Array[Location.Kind]) -> Array[String]:
	if not value is String or not Location.NAMES.has(value) or not kinds.has(Location.NAMES[value]):
		return ["Object %s: it cannot be here as %s" % [id, value]]
	return []


# Returns whether a value is two whole numbers inside a map
static func _is_tile(value: Variant, map_size: int) -> bool:
	if not value is Array:
		return false
	var numbers: Array = value
	return numbers.size() == 2 and numbers.all(func(number: Variant) -> bool:
		return SaveChecks.is_whole_from(number, 0) and SaveChecks.whole(number) < map_size
	)


# Returns what is wrong with the containers around one object, walking outwards from it
static func _chain_problems(id: int, objects: Dictionary[int, Dictionary]) -> Array[String]:
	var place: Dictionary = objects[id]["place"]
	var seen: Array[int] = [id]
	while place["kind"] == "container":
		var container: int = SaveChecks.whole(place["container"])
		if not objects.has(container):
			return ["Object %d: its container %d is not in the save" % [id, container]]
		if seen.has(container):
			return ["Object %d: its containers go round in a loop" % id]
		seen.append(container)
		place = objects[container]["place"]
	return []
