extends RefCounted
class_name MapGenerator

# Decides what new maps are made of: the tiles of generated maps, and the entities a map starts with.
# Every computer builds the same tiles from the same map type, so only the type needs sending

# Generated maps are this many tiles across
const GENERATED_MAP_SIZE: int = 50

# The tile each generated map type is filled with: its source ID in generated_map.tscn's TileSet
const GENERATED_TILE_SOURCES: Dictionary[String, int] = {
	"forest": 4,
	"plains": 5,
}

# The entities the home settlement starts with in a new world, written like saved entity data
const HOME_STARTING_ENTITIES: Array[Dictionary] = [
	{
		"kind": Character.KIND,
		"species": "placeholder",
		"class": "placeholder",
		"team": Character.Team.HOSTILE,
		"grid_x": 5,
		"grid_y": 5,
	},
	{
		"kind": GroundItem.KIND,
		"item": "wood",
		"count": 5,
		"grid_x": 3,
		"grid_y": 2,
	},
	{
		"kind": GroundItem.KIND,
		"item": "sword",
		"count": 1,
		"grid_x": 2,
		"grid_y": 4,
	},
]


# Returns true if maps of this type are generated here
static func has_type(map_type: String) -> bool:
	return GENERATED_TILE_SOURCES.has(map_type)


# Fills a generated map with its type's tile. The same type always gives the same tiles, so every computer builds the same map
static func fill_tiles(tile_map: TileMapLayer, map_type: String) -> void:
	for x in GENERATED_MAP_SIZE:
		for y in GENERATED_MAP_SIZE:
			tile_map.set_cell(Vector2i(x, y), GENERATED_TILE_SOURCES[map_type], Vector2i.ZERO)


# Returns the entities a new map starts with: the home settlement's starting entities, or none
static func get_starting_entities(map_id: String) -> Array[Dictionary]:
	if map_id == Maps.HOME_MAP_ID:
		return HOME_STARTING_ENTITIES
	return []
