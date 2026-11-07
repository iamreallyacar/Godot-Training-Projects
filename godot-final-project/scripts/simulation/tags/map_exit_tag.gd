class_name MapExitTag
extends ObjectTag
# Takes whoever steps onto its object to a tile of another map (see
# [[Requirements/World#Entering and Leaving Maps]]). MapExits carries that out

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

static var VALUES: ValueShape = ValueShape.new({
	"map": ValueShape.whole().accepting(MapExitTag._is_map, "a map a new game has"),
	"tile": ValueShape.tile().at_least(0).at_most(GameWorld.WILD_MAP_SIZE - 1),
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
	var read: Dictionary = VALUES.read(values)
	var read_map: int = read["map"]
	var read_tile: Vector2i = read["tile"]
	return MapExitTag.new(read_map, read_tile)


# Returns whether a value is a map a new game has
static func _is_map(value: Variant) -> bool:
	var number: float = value
	return NewGame.has_map(int(number))


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"map": float(map_id), "tile": [float(tile.x), float(tile.y)]}
