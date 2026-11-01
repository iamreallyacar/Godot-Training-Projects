class_name Location
extends RefCounted
# The kinds of place an object can be (see Requirements/Objects.md, Location)

# UNPLACED is an object in no location: not placed yet, gone, or nowhere (see Place)
enum Kind { UNPLACED, STANDING, ITEM, FURNITURE, FIXED, INVENTORY, EQUIPPED, HELD, CONTAINER }

# How an object can be on a tile, and how it can be in a container
const ON_A_TILE: Array[Kind] = [Kind.STANDING, Kind.ITEM, Kind.FURNITURE, Kind.FIXED]
const IN_A_CONTAINER: Array[Kind] = [Kind.INVENTORY, Kind.EQUIPPED, Kind.HELD, Kind.CONTAINER]

const EVERYWHERE: String = "everywhere"
const NAMES: Dictionary[String, Kind] = {
	"standing": Kind.STANDING,
	"item": Kind.ITEM,
	"furniture": Kind.FURNITURE,
	"fixed": Kind.FIXED,
	"inventory": Kind.INVENTORY,
	"equipped": Kind.EQUIPPED,
	"held": Kind.HELD,
	"container": Kind.CONTAINER,
}


# Returns what is wrong with a list of location names
static func problems(names: Array) -> Array[String]:
	var found: Array[String] = []
	if names.has(EVERYWHERE):
		if names.size() > 1:
			found.append("Everywhere already covers %s" % [names])
		return found

	# Each name must be one a requirement knows
	for location_name: String in names:
		if not NAMES.has(location_name):
			found.append("There is no location %s" % location_name)
	return found


# Returns the name of a place an object can be in the world
static func name_of(kind: Kind) -> String:
	assert(NAMES.values().has(kind), "Location %s has no name" % Kind.find_key(kind))
	var found: String = NAMES.find_key(kind)
	return found


# Returns the kinds a list of location names means
static func parse(names: Array) -> Array[Kind]:
	var found: Array[String] = problems(names)
	assert(found.is_empty(), "\n".join(found))
	var kinds: Array[Kind] = []
	if names.has(EVERYWHERE):
		kinds.assign(Kind.values())
		return kinds

	# The names are all known here
	for location_name: String in names:
		kinds.append(NAMES[location_name])
	return kinds
