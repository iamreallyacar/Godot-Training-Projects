class_name WildMapGeneration
extends RefCounted
# Fills a wild map from the world seed (see [[Requirements/World#Wild Map Generation]]). Its random numbers
# come from that seed alone, so generating a map does not touch GameWorld.rng

# [Provisional] How far from the center nothing is generated, so every slot's start tile is free
const OPEN_RADIUS: int = 4

# [Provisional] Noise goes from about -0.7 to 0.7. A higher line means less of the map
const NOISE_FREQUENCY: float = 0.07
const PATCH_ABOVE: float = 0.15
const WATER_ABOVE: float = 0.4

const TREE_ENTRY: String = "tree"
const ROCK_ENTRY: String = "rock"

# Each kind of noise a map has; part of what seeds it
enum Layer { PATCHES, WATER, GROVES, SCATTER }

# [Provisional] What each biome is made of: its ground, the ground of its patches, where its groves begin on
# the noise, the share of grove tiles with a tree, and the share of other open tiles with a rock
const BIOMES: Dictionary[String, Dictionary] = {
	"Field": {
		"ground": Terrain.Ground.GRASS,
		"patches": Terrain.Ground.FOREST_FLOOR,
		"groves_above": 0.3,
		"tree_share": 0.5,
		"rock_share": 0.015,
	},
	"Forest": {
		"ground": Terrain.Ground.FOREST_FLOOR,
		"patches": Terrain.Ground.GRASS,
		"groves_above": -0.1,
		"tree_share": 0.5,
		"rock_share": 0.03,
	},
}


# Lays a map's ground and places what grows on it. What is already on the map stays reachable. Trees and rocks
# are ordinary objects from content data, and water is ground
static func fill(world: GameWorld, map: GameMap) -> void:
	assert(BIOMES.has(map.biome), "No wild map is generated for biome %s" % map.biome)
	var biome: Dictionary = BIOMES[map.biome]
	var kept_open: Dictionary[Vector2i, bool] = _tiles_kept_open(map)
	var patch_noise: FastNoiseLite = _noise(world, map, Layer.PATCHES)
	var water_noise: FastNoiseLite = _noise(world, map, Layer.WATER)
	var grove_noise: FastNoiseLite = _noise(world, map, Layer.GROVES)
	var scatter: RandomNumberGenerator = RandomNumberGenerator.new()
	scatter.seed = _layer_seed(world, map, Layer.SCATTER)
	for y: int in map.size:
		for x: int in map.size:
			var tile: Vector2i = Vector2i(x, y)
			var ground: int = biome["patches"] if patch_noise.get_noise_2dv(tile) > PATCH_ABOVE else biome["ground"]
			map.set_ground(tile, ground)
			if kept_open.has(tile):
				continue
			if water_noise.get_noise_2dv(tile) > WATER_ABOVE:
				map.set_ground(tile, Terrain.Ground.WATER)
				continue
			var in_grove: bool = grove_noise.get_noise_2dv(tile) > biome["groves_above"]
			var entry: String = _entry_for(biome, in_grove, scatter)
			if not entry.is_empty():
				world.place(world.builder.build(entry), map.id, tile)


# Returns the tiles nothing is generated on: the area around the center, and a straight line from it to each
# object already here. A line of open tiles always gets through, so no check of the finished map is needed
static func _tiles_kept_open(map: GameMap) -> Dictionary[Vector2i, bool]:
	var center: Vector2i = NewGame.center_of(map)
	var kept_open: Dictionary[Vector2i, bool] = {}
	for y: int in range(-OPEN_RADIUS, OPEN_RADIUS + 1):
		for x: int in range(-OPEN_RADIUS, OPEN_RADIUS + 1):
			kept_open[center + Vector2i(x, y)] = true
	for object: GameObject in map.objects:
		for tile: Vector2i in Geometry2D.bresenham_line(center, object.tile):
			kept_open[tile] = true
	return kept_open


# Returns the content entry a tile grows, or nothing
static func _entry_for(biome: Dictionary, in_grove: bool, scatter: RandomNumberGenerator) -> String:
	var tree_share: float = biome["tree_share"]
	if in_grove and scatter.randf() < tree_share:
		return TREE_ENTRY
	var rock_share: float = biome["rock_share"]
	return ROCK_ENTRY if scatter.randf() < rock_share else ""


# Returns one map's noise of one kind
static func _noise(world: GameWorld, map: GameMap, layer: Layer) -> FastNoiseLite:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = _layer_seed(world, map, layer)
	noise.frequency = NOISE_FREQUENCY
	return noise


# Returns a seed that differs by map and by kind of noise, so maps and layers do not repeat each other
static func _layer_seed(world: GameWorld, map: GameMap, layer: Layer) -> int:
	return hash([world.world_seed, map.id, layer])
