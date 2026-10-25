extends RefCounted
class_name MapGenerator

# Decides what new maps are made of: the tiles of generated maps, and the entities a map starts with.
# Every computer builds the same tiles from the same map type, so only the type needs sending

# Generated maps are this many tiles across
const GENERATED_MAP_SIZE: int = 50

# Maximum enemies that can spawn on a wild map (MAP-18)
const MAX_WILD_ENEMIES: int = 20
# Maximum variance in enemy levels from map danger rating (MAP-16)
const ENEMY_LEVEL_VARIANCE: int = 3
# Minimum level for any spawned enemy (MAP-17)
const MIN_ENEMY_LEVEL: int = 1

# Biome types (MAP-4)
const BIOME_FIELD: String = "field"
const BIOME_FOREST: String = "forest"
const BIOME_MOUNTAIN: String = "mountain"
const BIOME_CAVE: String = "cave"
const BIOME_BEACH: String = "beach"
const BIOME_OCEAN: String = "ocean"

# Plains is an alias for field
const BIOME_PLAINS: String = "plains"

# All recognized biome types (MAP-4)
const ALL_BIOMES: Array[String] = [
	BIOME_FIELD,
	BIOME_FOREST,
	BIOME_MOUNTAIN,
	BIOME_CAVE,
	BIOME_BEACH,
	BIOME_OCEAN,
]

# The tile each generated map type is filled with: its source ID in generated_map.tscn's TileSet (MAP-19)
const GENERATED_TILE_SOURCES: Dictionary[String, int] = {
	BIOME_FOREST: 4,
	BIOME_PLAINS: 5,
	BIOME_FIELD: 5,
	BIOME_MOUNTAIN: 6,
	BIOME_CAVE: 7,
	BIOME_BEACH: 8,
	BIOME_OCEAN: 9,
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


# Calculates the level of an enemy based on map danger and an offset (MAP-16, MAP-17)
static func calculate_enemy_level(danger_rating: int, level_offset: int) -> int:
	# Bounded by minimum level of 1 (MAP-17)
	return maxi(MIN_ENEMY_LEVEL, danger_rating + level_offset)


# Returns the entities a new map starts with: the home settlement's starting entities, or generated enemies
static func get_starting_entities(map_id: String, danger_rating: int = 0) -> Array[Dictionary]:
	# Home settlement gets its specific set of starting entities
	if map_id == Maps.HOME_MAP_ID:
		return HOME_STARTING_ENTITIES

	# World map does not spawn wild enemies or NPCs (WLM-28)
	if map_id == Maps.WORLD_MAP_ID:
		return []

	# Settlements do not spawn wild enemies
	if Maps.is_settlement(map_id):
		return []

	# Wild maps spawn up to MAX_WILD_ENEMIES enemies scaled by danger rating (MAP-16, MAP-17, MAP-18)
	return _generate_wild_enemies(danger_rating)


# Generates hostile enemy entities for a wild map
static func _generate_wild_enemies(danger_rating: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var occupied_positions: Dictionary = {}

	# Spawn up to MAX_WILD_ENEMIES
	for i in range(MAX_WILD_ENEMIES):
		# Find an unoccupied tile within map interior
		var attempts: int = 0
		var pos := Vector2i.ZERO
		while attempts < 100:
			pos = Vector2i(randi_range(2, GENERATED_MAP_SIZE - 3), randi_range(2, GENERATED_MAP_SIZE - 3))
			if not occupied_positions.has(pos):
				break
			attempts += 1
		occupied_positions[pos] = true

		# Determine enemy level with +-3 variance from danger rating (MAP-16, MAP-17)
		var offset: int = randi_range(-ENEMY_LEVEL_VARIANCE, ENEMY_LEVEL_VARIANCE)
		var enemy_level: int = calculate_enemy_level(danger_rating, offset)

		# Build enemy character dictionary
		result.append({
			"kind": Character.KIND,
			"species": "placeholder",
			"class": "placeholder",
			"team": Character.Team.HOSTILE,
			"grid_x": pos.x,
			"grid_y": pos.y,
			"progression": {
				"character_level": enemy_level,
			},
		})

	# Return the generated list of enemies
	return result
