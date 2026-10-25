extends GdUnitTestSuite

# Tests for player reputation tracking, town quest rewards, and world danger calculation (SQS-17, SQS-18, MAP-12)


# Player characters default to zero reputation (SQS-18)
func test_player_default_reputation() -> void:
	# Create a character and verify initial reputation
	var character: Character = auto_free(Character.new())
	assert_int(character.reputation).is_equal(0)


# Completing a town quest awards 10 reputation (SQS-17, SQS-18)
func test_complete_town_quest_awards_reputation() -> void:
	# Create a character and complete town quests
	var character: Character = auto_free(Character.new())
	character.complete_town_quest()
	assert_int(character.reputation).is_equal(10)

	# Complete a second town quest
	character.complete_town_quest()
	assert_int(character.reputation).is_equal(20)


# Adding reputation emits the reputation_changed signal and ignores non-positive values (SQS-18)
func test_add_reputation() -> void:
	# Create character and track signal emissions via array container
	var character: Character = auto_free(Character.new())
	var received_reputation: Array[int] = [-1]
	character.reputation_changed.connect(func(rep: int) -> void:
		received_reputation[0] = rep
	)

	# Adding positive reputation increases value and emits signal
	character.add_reputation(15)
	assert_int(character.reputation).is_equal(15)
	assert_int(received_reputation[0]).is_equal(15)

	# Adding 0 or negative does nothing
	character.add_reputation(0)
	character.add_reputation(-5)
	assert_int(character.reputation).is_equal(15)


# Saving and loading a character preserves their reputation (SQS-18)
func test_save_and_load_reputation() -> void:
	# Set up tile map for position loading
	var tile_map: TileMapLayer = auto_free(TileMapLayer.new())
	tile_map.tile_set = TileSet.new()

	# Create and populate original character
	var original: Character = auto_free(Character.new())
	original.tile_map = tile_map
	original.add_reputation(75)

	# Save state and reload into fresh character
	var saved_data: Dictionary = original.save()
	var loaded: Character = auto_free(Character.new())
	loaded.tile_map = tile_map
	loaded.load_data(saved_data)

	# Verify reputation matches
	assert_int(loaded.reputation).is_equal(75)


# Calculating danger level from reputation scales 1 level per 100 reputation (MAP-12)
func test_calculate_danger_level_from_reputation() -> void:
	# 0 to 99 reputation should be danger level 1
	assert_int(Maps.calculate_danger_level_from_reputation(0)).is_equal(1)
	assert_int(Maps.calculate_danger_level_from_reputation(50)).is_equal(1)
	assert_int(Maps.calculate_danger_level_from_reputation(99)).is_equal(1)

	# 100 to 199 reputation should be danger level 2
	assert_int(Maps.calculate_danger_level_from_reputation(100)).is_equal(2)
	assert_int(Maps.calculate_danger_level_from_reputation(150)).is_equal(2)
	assert_int(Maps.calculate_danger_level_from_reputation(199)).is_equal(2)

	# 200 reputation should be danger level 3
	assert_int(Maps.calculate_danger_level_from_reputation(200)).is_equal(3)
	assert_int(Maps.calculate_danger_level_from_reputation(550)).is_equal(6)


# World danger level is determined by the lowest player reputation in multiplayer (MAP-12)
func test_world_danger_level_multiplayer() -> void:
	# Instantiate Maps manager
	var maps: Maps = auto_free(Maps.new())
	var world: World = auto_free(World.new())
	world.map_id = "test_map"
	maps.add_child(world)

	# Without players, danger level defaults to 1
	assert_int(maps.get_overall_danger_level()).is_equal(1)

	# Add Player 1 with 250 reputation
	var p1: Character = auto_free(TestHelpers.make_character(100, 1, 10))
	p1.reputation = 250
	world.players[1] = p1

	# With only Player 1 (250 rep), danger level should be 3 (1 + 250/100)
	assert_int(maps.get_overall_danger_level()).is_equal(3)

	# Add Player 2 with 80 reputation
	var p2: Character = auto_free(TestHelpers.make_character(100, 2, 11))
	p2.reputation = 80
	world.players[2] = p2

	# The lowest player reputation (80) sets danger level to 1
	assert_int(maps.get_overall_danger_level()).is_equal(1)

	# Increase Player 2 reputation to 110
	p2.reputation = 110

	# Now lowest is 110, so danger level should be 2
	assert_int(maps.get_overall_danger_level()).is_equal(2)


# Settlements always have a danger rating of 0 (MAP-15)
func test_settlement_danger_is_zero() -> void:
	var maps: Maps = auto_free(Maps.new())

	# Home settlement map type has danger 0
	assert_int(maps.get_tile_danger_rating(Vector2i(5, 5), Maps.HOME_MAP_ID)).is_equal(0)
	assert_int(maps.get_tile_danger_rating(Vector2i(10, 20), "settlement")).is_equal(0)
	assert_int(maps.get_tile_danger_rating(Vector2i(0, 0), "settlement_town")).is_equal(0)


# Wild map danger rating fluctuates between -5 and +5 and cannot fall below 1 (MAP-13, MAP-14)
func test_wild_map_danger_rating_bounds() -> void:
	var maps: Maps = auto_free(Maps.new())
	var world: World = auto_free(World.new())
	world.map_id = "test_map"
	maps.add_child(world)

	# Base danger level is 1 when player has 0 reputation
	var p: Character = auto_free(TestHelpers.make_character(100, 1, 10))
	p.reputation = 0
	world.players[1] = p
	var overall: int = maps.get_overall_danger_level()
	assert_int(overall).is_equal(1)

	# Over a grid of coordinates, danger rating must never fall below 1 (MAP-14)
	for x in range(10):
		for y in range(10):
			var danger: int = maps.get_tile_danger_rating(Vector2i(x, y), "forest")
			assert_int(danger).is_greater_equal(1)
			assert_int(danger).is_less_equal(overall + 5)

	# When player has 800 reputation, overall danger level is 9
	p.reputation = 800
	overall = maps.get_overall_danger_level()
	assert_int(overall).is_equal(9)

	# Danger ratings must be within [overall - 5, overall + 5], i.e., [4, 14]
	for x in range(10):
		for y in range(10):
			var danger: int = maps.get_tile_danger_rating(Vector2i(x, y), "plains")
			assert_int(danger).is_greater_equal(overall - 5)
			assert_int(danger).is_less_equal(overall + 5)


# Wild map danger ratings reset each week (WKC-4)
func test_wild_map_danger_resets_weekly() -> void:
	var maps: Maps = auto_free(Maps.new())
	var tile := Vector2i(17, 23)

	# Get danger rating for week 0
	maps.current_week = 0
	var danger_week_0: int = maps.get_tile_danger_rating(tile, "forest")

	# Find a week where the danger rating differs to verify weekly variation
	var changed: bool = false
	for week in range(1, 10):
		maps.current_week = week
		var danger_next: int = maps.get_tile_danger_rating(tile, "forest")
		if danger_next != danger_week_0:
			changed = true
			break
	assert_bool(changed).is_true()


# A generated world has its danger rating set and saved/loaded (MAP-3)
func test_world_danger_rating_save_and_load() -> void:
	var world: World = auto_free(World.new())
	world.setup("test_forest", Maps.GENERATED_MAP_SCENE, "forest", Vector2i(5, 5), 4)

	# Verify setup sets danger rating
	assert_int(world.danger_rating).is_equal(4)

	# Save world and load into a new world instance
	var saved_data: Dictionary = world.save()
	assert_int(saved_data.get("danger_rating", -1)).is_equal(4)

	var loaded: World = auto_free(World.new())
	loaded.setup("test_forest", Maps.GENERATED_MAP_SCENE, "forest", Vector2i(5, 5))
	loaded.load_data(saved_data)

	assert_int(loaded.danger_rating).is_equal(4)


# All 6 biomes are recognized and have generated tile sources (MAP-4, MAP-19)
func test_all_six_biomes_supported() -> void:
	# Verify all 6 biomes in MapGenerator.ALL_BIOMES
	var expected_biomes: Array[String] = ["field", "forest", "mountain", "cave", "beach", "ocean"]
	for biome: String in expected_biomes:
		assert_bool(MapGenerator.has_type(biome)).is_true()

	# Verify plains alias is also supported
	assert_bool(MapGenerator.has_type("plains")).is_true()


# MapGenerator fills tile map with the corresponding placeholder tile for all biomes (MAP-19)
func test_map_generator_fills_all_biomes() -> void:
	# Test filling each biome on a generated map instance
	var scene: PackedScene = load(Maps.GENERATED_MAP_SCENE)
	for biome: String in MapGenerator.ALL_BIOMES:
		var tile_map: TileMapLayer = auto_free(scene.instantiate())
		MapGenerator.fill_tiles(tile_map, biome)
		var expected_source: int = MapGenerator.GENERATED_TILE_SOURCES[biome]
		assert_int(tile_map.get_cell_source_id(Vector2i(0, 0))).is_equal(expected_source)
		assert_int(tile_map.get_cell_source_id(Vector2i(49, 49))).is_equal(expected_source)


# Spawned enemy level is bounded by +-3 of danger rating and never below 1 (MAP-16, MAP-17)
func test_calculate_enemy_level_bounds() -> void:
	# Danger 1: offsets -3, -2, -1 should clamp to 1 (MAP-17)
	assert_int(MapGenerator.calculate_enemy_level(1, -3)).is_equal(1)
	assert_int(MapGenerator.calculate_enemy_level(1, -1)).is_equal(1)
	assert_int(MapGenerator.calculate_enemy_level(1, 0)).is_equal(1)
	assert_int(MapGenerator.calculate_enemy_level(1, 3)).is_equal(4)

	# Danger 5: level must be between 2 and 8 (MAP-16)
	assert_int(MapGenerator.calculate_enemy_level(5, -3)).is_equal(2)
	assert_int(MapGenerator.calculate_enemy_level(5, 0)).is_equal(5)
	assert_int(MapGenerator.calculate_enemy_level(5, 3)).is_equal(8)


# Wild map spawns at most 20 enemies with levels based on danger rating (MAP-16, MAP-17, MAP-18)
func test_wild_map_enemy_spawning() -> void:
	# Generate starting entities for a wild map with danger 4
	var entities: Array[Dictionary] = MapGenerator.get_starting_entities("forest_2_3", 4)

	# Must spawn at most 20 enemies (MAP-18)
	assert_int(entities.size()).is_less_equal(MapGenerator.MAX_WILD_ENEMIES)
	assert_int(entities.size()).is_greater(0)

	var positions: Dictionary = {}
	for ent in entities:
		# Check kind and team
		assert_str(ent.get("kind", "")).is_equal(Character.KIND)
		assert_int(ent.get("team", -1)).is_equal(Character.Team.HOSTILE)

		# Check coordinates are within map bounds
		var gx: int = ent.get("grid_x", -1)
		var gy: int = ent.get("grid_y", -1)
		assert_int(gx).is_greater_equal(0)
		assert_int(gx).is_less(MapGenerator.GENERATED_MAP_SIZE)
		assert_int(gy).is_greater_equal(0)
		assert_int(gy).is_less(MapGenerator.GENERATED_MAP_SIZE)

		# Ensure no overlapping enemy positions
		var pos := Vector2i(gx, gy)
		assert_bool(positions.has(pos)).is_false()
		positions[pos] = true

		# Check level bounds: danger 4 with +-3 variance means 1 to 7
		var prog: Dictionary = ent.get("progression", {})
		var lvl: int = prog.get("character_level", 0)
		assert_int(lvl).is_greater_equal(1)
		assert_int(lvl).is_less_equal(7)


# Enemies regenerate on weekly reset for wild maps (WKC-4)
func test_weekly_reset_regenerates_wild_map_enemies() -> void:
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)
	var map_id: String = "forest_10_10"
	var map_info: Dictionary = {
		"type": "forest",
		"world_tile_x": 10,
		"world_tile_y": 10,
		"danger_rating": 3,
	}

	# Load map first time
	var world: World = maps.load_map(map_id, map_info)
	var initial_entities_count: int = world.entities.size()
	assert_int(initial_entities_count).is_greater(0)

	# Despawn an entity
	var first_id: int = world.entities.keys()[0]
	world.despawn_entity(first_id)
	assert_int(world.entities.size()).is_equal(initial_entities_count - 1)

	# Unload map (no players on it)
	maps.unload_map(world)

	# Trigger weekly reset
	maps.reset_generated_maps(1)

	# Re-enter map: it should regenerate fresh entities (WKC-4)
	var regenerated_world: World = maps.load_map(map_id, map_info)
	assert_int(regenerated_world.entities.size()).is_equal(initial_entities_count)


# NPCs and wild enemies do not spawn on the world map (WLM-28)
func test_world_map_has_no_starting_npcs() -> void:
	# MapGenerator returns an empty entity array for the world map
	var starting_entities: Array[Dictionary] = MapGenerator.get_starting_entities(Maps.WORLD_MAP_ID, 5)
	assert_bool(starting_entities.is_empty()).is_true()

	# Loading the world map via Maps does not spawn any characters
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)
	var world_map: World = maps.load_map(Maps.WORLD_MAP_ID)
	assert_bool(world_map.is_world_map).is_true()
	assert_bool(world_map.get_characters().is_empty()).is_true()



