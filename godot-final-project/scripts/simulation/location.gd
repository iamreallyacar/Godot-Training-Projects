class_name Location
extends RefCounted
# The kinds of place an object can be (see Requirements/Objects.md, Location)

# UNPLACED is an object that is not in the world: not placed yet, or gone
enum Kind { UNPLACED, STANDING, ITEM, FURNITURE, FIXED, INVENTORY, EQUIPPED, HELD, CONTAINER }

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


# Returns the kinds a list of location names means
static func parse(names: Array) -> Array[Kind]:
	var kinds: Array[Kind] = []
	if names.has(EVERYWHERE):
		assert(names.size() == 1, "Everywhere already covers %s" % [names])
		kinds.assign(Kind.values())
		return kinds

	# Each name must be one a requirement knows
	for location_name: String in names:
		assert(NAMES.has(location_name), "There is no location %s" % location_name)
		kinds.append(NAMES[location_name])
	return kinds
