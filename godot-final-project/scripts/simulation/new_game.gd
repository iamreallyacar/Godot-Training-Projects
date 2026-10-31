class_name NewGame
extends RefCounted
# Builds the world a new game starts in

const PLAYER_ENTRY: String = "player_character"
const PLAYER_SPACING: Vector2i = Vector2i(1, 0)

# [Provisional] The biome of each map, in map id order, until the world map generates them
const MAP_BIOMES: Array[String] = ["Field", "Forest"]


# Returns whether a map id is one a new game has
static func has_map(map_id: int) -> bool:
	return map_id >= 1 and map_id <= MAP_BIOMES.size()


# Returns a world from the game's content data
static func start() -> GameWorld:
	return from_content(ContentFile.load_folder(ContentFile.FOLDER))


# Returns a world holding the slot 1 character and everything content data places in a new game
static func from_content(content: Dictionary) -> GameWorld:
	var world: GameWorld = GameWorld.new()
	world.rng.randomize()
	world.builder = ObjectBuilder.new(world.catalog, content)
	for biome: String in MAP_BIOMES:
		world.add_map(biome)
	add_player(world, 1)

	# JSON gives every number as a float
	var placements: Array = content["new_game"]
	for placement: Dictionary in placements:
		var offset: Array = placement["offset"]
		var x: float = offset[0]
		var y: float = offset[1]
		var map_number: float = placement["map"]
		var map: GameMap = world.map_with_id(int(map_number))
		var entry: String = placement["entry"]
		world.place(world.builder.build(entry), map.id, _center(map) + Vector2i(int(x), int(y)))
	return world


# Makes a new character for an empty slot. [Provisional] It stands beside the start map's center, one tile
# further along for each slot, until character creation exists
static func add_player(world: GameWorld, slot: int) -> GameObject:
	var character: GameObject = world.builder.build(PLAYER_ENTRY)
	world.assign_slot(slot, character)
	var map: GameMap = world.start_map()
	world.place(character, map.id, _center(map) + PLAYER_SPACING * (slot - 1))
	return character


# Returns the tile in the middle of the map
static func _center(map: GameMap) -> Vector2i:
	return Vector2i(map.size / 2, map.size / 2)
