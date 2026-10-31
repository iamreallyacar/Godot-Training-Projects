class_name MapExitTag
extends ObjectTag
# Takes whoever steps onto its object to a tile of another map (see Requirements/World.md, Entering and
# Leaving Maps). MapExits carries that out

const NAME: StringName = &"Map Exit"

static var DEFINITION: TagDefinition = TagDefinition.from_data({
	"name": NAME,
	"description": "Stepping here leads to another map.",
	"requires": [],
	"exclusive_group": "",
	"lifetime": "permanent",
	"added_again": "nothing",
	"works_in": ["fixed"],
	"properties": {},
	"reacts_to": [],
})

# Where this exit leads
var map_id: int
var tile: Vector2i


# Makes the tag of an exit leading to a tile of a map
func _init(new_map_id: int, new_tile: Vector2i) -> void:
	super(DEFINITION)
	map_id = new_map_id
	tile = new_tile


# Makes the tag from plain data; JSON gives every number as a float
static func from_values(values: Dictionary) -> ObjectTag:
	var read_map: float = values["map"]
	var read_tile: Array = values["tile"]
	var x: float = read_tile[0]
	var y: float = read_tile[1]
	return MapExitTag.new(int(read_map), Vector2i(int(x), int(y)))


# Returns what is wrong with this tag's values in a content entry
static func value_problems(values: Dictionary) -> Array[String]:
	if values.size() != 2 or not values.has_all(["map", "tile"]):
		return ["an exit needs a map and a tile and nothing else"]
	var found: Array[String] = []
	if not _is_map(values["map"]):
		found.append("an exit needs a map a new game has, got %s" % values["map"])
	if not _is_wild_map_tile(values["tile"]):
		found.append("an exit needs a tile on a wild map")
	return found


# Returns whether a value is a map a new game has
static func _is_map(value: Variant) -> bool:
	if not PropertyCatalog.is_whole(value):
		return false
	var number: float = value
	return NewGame.has_map(int(number))


# Returns whether a value is two whole numbers inside a wild map
static func _is_wild_map_tile(value: Variant) -> bool:
	if not value is Array:
		return false
	var numbers: Array = value
	if numbers.size() != 2:
		return false

	# Each number must be a tile's whole coordinate
	for coordinate: Variant in numbers:
		if not PropertyCatalog.is_whole(coordinate):
			return false
		var number: float = coordinate
		if number < 0 or number >= GameWorld.WILD_MAP_SIZE:
			return false
	return true


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"map": float(map_id), "tile": [float(tile.x), float(tile.y)]}
