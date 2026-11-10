class_name Place
extends RefCounted
# Where one object is: on a map, inside a container object, or nowhere (see ARCHITECTURE.md,
# Maps). A Place never changes; GameWorld.move gives an object a new one

enum Kind { NOWHERE, MAP, CONTAINER }

# [Provisional] Each tile owns the edge along its top and the edge along its left, so every boundary
# between two tiles has one owner
enum Edge { NONE, HORIZONTAL, VERTICAL }

# The two floors of a building (see [[Requirements/Settlement]])
const GROUND_FLOOR: int = 0
const FIRST_FLOOR: int = 1

const KIND_NAMES: Dictionary[String, Kind] = {"nowhere": Kind.NOWHERE, "map": Kind.MAP, "container": Kind.CONTAINER}
const EDGE_NAMES: Dictionary[String, Edge] = {"none": Edge.NONE, "horizontal": Edge.HORIZONTAL, "vertical": Edge.VERTICAL}

var kind: Kind = Kind.NOWHERE

# How the object is here, which decides the tags that work (see [[Requirements/Objects#Location]])
var location: Location.Kind = Location.Kind.UNPLACED

# On a map
var map_id: int = GameObject.NO_MAP
var floor_number: int = GROUND_FLOOR
var tile: Vector2i = Vector2i.ZERO
var edge: Edge = Edge.NONE

# In a container
var container_id: int = 0
var slot: int = 0

# Nowhere: where the object comes back to, or null if nothing says
var returns_to: Place = null


# Returns a place on a tile of a map
static func on_map(
	new_map_id: int,
	new_tile: Vector2i,
	new_location: Location.Kind,
	new_floor: int = GROUND_FLOOR,
	new_edge: Edge = Edge.NONE
) -> Place:
	assert(Location.ON_A_TILE.has(new_location), "%s is not a way to be on a tile" % Location.name_of(new_location))
	var place: Place = Place.new()
	place.kind = Kind.MAP
	place.location = new_location
	place.map_id = new_map_id
	place.tile = new_tile
	place.floor_number = new_floor
	place.edge = new_edge
	return place


# Returns a place in a slot of a container object. Floors, edges and slots are data only so far: nothing
# decides what a slot number means or stops two objects sharing one, and an object on an edge is listed on its tile
static func in_container(new_container_id: int, new_slot: int, new_location: Location.Kind) -> Place:
	assert(Location.IN_A_CONTAINER.has(new_location), "%s is not a way to be in a container" % Location.name_of(new_location))
	var place: Place = Place.new()
	place.kind = Kind.CONTAINER
	place.location = new_location
	place.container_id = new_container_id
	place.slot = new_slot
	return place


# Returns the place of an object that exists in no location, and where it comes back to if anything says
static func nowhere(new_returns_to: Place = null) -> Place:
	assert(new_returns_to == null or not new_returns_to.is_nowhere(), "Nowhere cannot lead back to nowhere")
	var place: Place = Place.new()
	place.returns_to = new_returns_to
	return place


# Returns the place on a map a new object is generated in, by its tags; Placeable and Item come before
# fixed once they exist (see [[Requirements/Objects#Location]])
static func generated(object: GameObject, new_map_id: int, new_tile: Vector2i) -> Place:
	var is_character: bool = object.has_tag(CharacterTag.NAME)
	return on_map(new_map_id, new_tile, Location.Kind.STANDING if is_character else Location.Kind.FIXED)


# Returns a place from a save's plain data; JSON gives every number as a float
static func from_data(data: Dictionary) -> Place:
	var kind_name: String = data["kind"]
	match KIND_NAMES[kind_name]:
		Kind.MAP:
			return _map_place_from(data)
		Kind.CONTAINER:
			var container_location: String = data["location"]
			return in_container(SaveChecks.whole(data["container"]), SaveChecks.whole(data["slot"]), Location.NAMES[container_location])
	if data["returns_to"] == null:
		return nowhere()
	var back: Dictionary = data["returns_to"]
	return nowhere(from_data(back))


# Returns a place on a map from a save's plain data
static func _map_place_from(data: Dictionary) -> Place:
	var saved_tile: Array = data["tile"]
	var saved_location: String = data["location"]
	var saved_edge: String = data["edge"]
	return on_map(
		SaveChecks.whole(data["map"]),
		Vector2i(SaveChecks.whole(saved_tile[0]), SaveChecks.whole(saved_tile[1])),
		Location.NAMES[saved_location],
		SaveChecks.whole(data["floor"]),
		EDGE_NAMES[saved_edge]
	)


# Returns whether this place is on a map
func is_on_map() -> bool:
	return kind == Kind.MAP


# Returns whether this place is in a container
func is_in_container() -> bool:
	return kind == Kind.CONTAINER


# Returns whether this place is no location at all
func is_nowhere() -> bool:
	return kind == Kind.NOWHERE


# Returns this place on another tile of the same map
func at_tile(new_tile: Vector2i) -> Place:
	assert(is_on_map(), "Only a place on a map has a tile")
	return on_map(map_id, new_tile, location, floor_number, edge)


# Returns this place as plain data for a save
func to_data() -> Dictionary:
	match kind:
		Kind.MAP:
			return {
				"kind": "map",
				"map": map_id,
				"floor": floor_number,
				"tile": [tile.x, tile.y],
				"edge": EDGE_NAMES.find_key(edge),
				"location": Location.name_of(location),
			}
		Kind.CONTAINER:
			return {"kind": "container", "container": container_id, "slot": slot, "location": Location.name_of(location)}
	return {"kind": "nowhere", "returns_to": null if returns_to == null else returns_to.to_data()}
