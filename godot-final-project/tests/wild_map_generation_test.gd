extends GdUnitTestSuite
# Checks that a wild map is generated from the world seed, with everything a player needs in reach
# Covers: Requirements/World#Wild Map Generation
# Covers: Requirements/World#Terrain
# Covers: Requirements/World#Map Properties
# Covers: Requirements/Tools#Tools

const SEEDS_TO_TRY: int = 12
const SEED: int = 7

var _content: Dictionary = TestContent.content()


# Returns a world generated from a seed
func _world_from(world_seed: int) -> GameWorld:
	var world: GameWorld = NewGame.from_content(_content)
	world.world_seed = world_seed
	for map_id: int in world.map_ids():
		WildMapGeneration.fill(world, world.map_with_id(map_id))
	return world


# Returns each object's name and tile on a map, to compare two generated maps
func _layout(map: GameMap) -> Array[String]:
	var layout: Array[String] = []
	for object: GameObject in map.objects:
		layout.append("%s %s" % [Properties.string_value(object, PropertyCatalog.NAME), object.tile])
	return layout


# Returns how many tiles of a map have a ground
func _ground_count(map: GameMap, ground: int) -> int:
	return Array(map.terrain).count(ground)


# Returns the objects on a map with a name
func _named(map: GameMap, object_name: String) -> Array[GameObject]:
	var found: Array[GameObject] = []
	for object: GameObject in map.objects:
		if Properties.string_value(object, PropertyCatalog.NAME) == object_name:
			found.append(object)
	return found


# Returns whether a walker on the center of a map can get beside a tile, or onto it if it is open
func _can_reach(world: GameWorld, walker: GameObject, tile: Vector2i) -> bool:
	var path: Array[Vector2i] = Pathfinding.path_towards(world, walker, tile)
	var end: Vector2i = walker.tile if path.is_empty() else path[-1]
	return Pathfinding.tiles_apart(end, tile) <= 1


func test_a_seed_always_gives_the_same_maps() -> void:
	var first: GameWorld = _world_from(SEED)
	var second: GameWorld = _world_from(SEED)
	for map_id: int in first.map_ids():
		assert_array(first.map_with_id(map_id).terrain).is_equal(second.map_with_id(map_id).terrain)
		assert_array(_layout(first.map_with_id(map_id))).is_equal(_layout(second.map_with_id(map_id)))


func test_two_seeds_give_different_maps() -> void:
	assert_array(_world_from(SEED).start_map().terrain).is_not_equal(_world_from(SEED + 1).start_map().terrain)


func test_two_maps_of_one_biome_in_one_world_differ() -> void:
	var world: GameWorld = _world_from(SEED)
	var another: GameMap = world.add_map("Field")
	WildMapGeneration.fill(world, another)
	assert_array(another.terrain).is_not_equal(world.start_map().terrain)


func test_generating_leaves_the_gameplay_rng_alone() -> void:
	var world: GameWorld = NewGame.from_content(_content)
	var state: int = world.rng.state
	WildMapGeneration.fill(world, world.start_map())
	assert_int(world.rng.state).is_equal(state)


func test_a_forest_has_more_trees_than_a_field() -> void:
	var world: GameWorld = _world_from(SEED)
	assert_int(_named(world.map_with_id(2), "Tree").size()).is_greater(_named(world.map_with_id(1), "Tree").size())


func test_generated_maps_have_trees_rocks_and_water() -> void:
	var trees: int = 0
	var rocks: int = 0
	var water: int = 0
	for world_seed: int in SEEDS_TO_TRY:
		var map: GameMap = _world_from(world_seed).map_with_id(2)
		trees += _named(map, "Tree").size()
		rocks += _named(map, "Rock").size()
		water += _ground_count(map, Terrain.Ground.WATER)
	assert_int(trees).is_greater(0)
	assert_int(rocks).is_greater(0)
	assert_int(water).is_greater(0)


func test_a_field_mixes_grass_and_dirt() -> void:
	var map: GameMap = _world_from(SEED).start_map()
	assert_int(_ground_count(map, Terrain.Ground.GRASS)).is_greater(0)
	assert_int(_ground_count(map, Terrain.Ground.DIRT)).is_greater(0)
	assert_int(_ground_count(map, Terrain.Ground.FOREST_FLOOR)).is_equal(0)


func test_a_forest_mixes_forest_floor_and_grass() -> void:
	var map: GameMap = _world_from(SEED).map_with_id(2)
	assert_int(_ground_count(map, Terrain.Ground.FOREST_FLOOR)).is_greater(0)
	assert_int(_ground_count(map, Terrain.Ground.GRASS)).is_greater(0)


func test_what_is_generated_is_fixed_in_place() -> void:
	var tree: GameObject = _named(_world_from(SEED).map_with_id(2), "Tree")[0]
	assert_int(tree.location).is_equal(Location.Kind.FIXED)
	assert_bool(tree.works(ObstacleTag.NAME)).is_true()


func test_nothing_generated_stands_on_water() -> void:
	var map: GameMap = _world_from(SEED).map_with_id(2)
	for tree: GameObject in _named(map, "Tree"):
		assert_int(map.ground_at(tree.tile)).is_not_equal(Terrain.Ground.WATER)


func test_every_slots_start_tile_stays_open() -> void:
	for world_seed: int in SEEDS_TO_TRY:
		var world: GameWorld = _world_from(world_seed)
		var map: GameMap = world.start_map()
		for slot: int in range(1, GameWorld.MAX_PLAYERS + 1):
			var tile: Vector2i = NewGame.start_tile(map, slot)
			assert_bool(Terrain.is_walkable(map.ground_at(tile))).is_true()
			assert_bool(map.objects_at(tile).any(func(object: GameObject) -> bool: return object.works(ObstacleTag.NAME))).is_false()


func test_a_player_can_reach_what_content_places_on_every_map() -> void:
	for world_seed: int in SEEDS_TO_TRY:
		var world: GameWorld = _world_from(world_seed)
		var player: GameObject = world.player_in_slot(1)
		for map_id: int in world.map_ids():
			var map: GameMap = world.map_with_id(map_id)
			world.move(player, Place.on_map(map_id, NewGame.center_of(map), player.location))
			for object_name: String in ["Slime", "Troll", "Trail"]:
				for object: GameObject in _named(map, object_name):
					assert_bool(_can_reach(world, player, object.tile)).is_true()


func test_a_biome_with_no_generation_fails() -> void:
	var world: GameWorld = NewGame.from_content(_content)
	var map: GameMap = world.add_map("Ocean")
	await assert_error(func() -> void: WildMapGeneration.fill(world, map)) \
		.is_runtime_error("Assertion failed: No wild map is generated for biome Ocean")


func test_the_real_game_generates_its_maps() -> void:
	var world: GameWorld = NewGame.generated(_content)
	assert_int(_named(world.map_with_id(2), "Tree").size()).is_greater(0)
