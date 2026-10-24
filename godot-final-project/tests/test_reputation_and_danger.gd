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
