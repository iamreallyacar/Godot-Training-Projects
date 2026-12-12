extends GdUnitTestSuite


func test_dungeon_catalog_get_floor_one_returns_16_by_12_floor_with_entrance_and_stairs() -> void:
	var catalog := DungeonCatalog.new()
	var floor := catalog.get_floor_one()
	assert_object(floor).is_not_null()
	if floor == null:
		return
	assert_that(floor.number).is_equal(1)
	assert_that(floor.size).is_equal(Vector2i(16, 12))
	assert_that(floor.entrance).is_equal(Vector2i(2, 9))
	assert_that(floor.tiles.size()).is_equal(12)
	if floor.tiles.size() != 12:
		return
	assert_that(floor.tiles[10][14]).is_equal(">")
	assert_bool(floor.is_floor_tile(Vector2i(14, 10))).is_true()


func test_dungeon_catalog_get_floor_one_includes_every_floor_one_object_creature_health_and_tag() -> void:
	var catalog := DungeonCatalog.new()
	var floor := catalog.get_floor_one()
	assert_object(floor).is_not_null()
	if floor == null:
		return
	assert_int(floor.object_spawns.size()).is_equal(11)
	assert_int(floor.creature_spawns.size()).is_equal(2)

	var campfire := _spawn_at(floor.object_spawns, Vector2i(9, 4))
	assert_object(campfire).is_not_null()
	if campfire != null:
		assert_that(campfire.kind).is_equal(&"campfire")
		assert_int(campfire.max_health).is_equal(0)
		assert_array(campfire.tags).contains_exactly([&"Burning"])

	var torch := _spawn_at(floor.object_spawns, Vector2i(3, 9))
	assert_object(torch).is_not_null()
	if torch != null:
		assert_that(torch.kind).is_equal(&"torch")
		assert_array(torch.tags).contains_exactly([&"Burning"])

	var first_crate := _spawn_at(floor.object_spawns, Vector2i(6, 5))
	assert_object(first_crate).is_not_null()
	if first_crate != null:
		assert_that(first_crate.kind).is_equal(&"wooden_crate")
		assert_int(first_crate.max_health).is_equal(3)
		assert_array(first_crate.tags).contains_exactly([&"Solid", &"Flammable"])

	var second_crate := _spawn_at(floor.object_spawns, Vector2i(7, 5))
	assert_object(second_crate).is_not_null()
	if second_crate != null:
		assert_that(second_crate.kind).is_equal(&"wooden_crate")
		assert_int(second_crate.max_health).is_equal(3)
		assert_array(second_crate.tags).contains_exactly([&"Solid", &"Flammable"])

	var water_puddle := _spawn_at(floor.object_spawns, Vector2i(3, 6))
	assert_object(water_puddle).is_not_null()
	if water_puddle != null:
		assert_that(water_puddle.kind).is_equal(&"water_puddle")
		assert_array(water_puddle.tags).contains_exactly([&"Wet"])

	var water_flask := _spawn_at(floor.object_spawns, Vector2i(12, 9))
	assert_object(water_flask).is_not_null()
	if water_flask != null:
		assert_that(water_flask.kind).is_equal(&"water_flask")
		assert_array(water_flask.tags).contains_exactly([&"Wet"])

	var ration := _spawn_at(floor.object_spawns, Vector2i(4, 8))
	assert_object(ration).is_not_null()
	if ration != null:
		assert_that(ration.kind).is_equal(&"edible_ration")
		assert_array(ration.tags).contains_exactly([&"Edible"])

	var pot := _spawn_at(floor.object_spawns, Vector2i(11, 8))
	assert_object(pot).is_not_null()
	if pot != null:
		assert_that(pot.kind).is_equal(&"clay_pot")
		assert_array(pot.tags).contains_exactly([&"Fragile"])

	var stone := _spawn_at(floor.object_spawns, Vector2i(12, 7))
	assert_object(stone).is_not_null()
	if stone != null:
		assert_that(stone.kind).is_equal(&"heavy_stone")
		assert_array(stone.tags).contains_exactly([&"Solid", &"Heavy"])

	var first_moss := _spawn_at(floor.object_spawns, Vector2i(3, 2))
	assert_object(first_moss).is_not_null()
	if first_moss != null:
		assert_that(first_moss.kind).is_equal(&"moss_tuft")
		assert_array(first_moss.tags).is_empty()

	var second_moss := _spawn_at(floor.object_spawns, Vector2i(13, 5))
	assert_object(second_moss).is_not_null()
	if second_moss != null:
		assert_that(second_moss.kind).is_equal(&"moss_tuft")
		assert_array(second_moss.tags).is_empty()

	var first_slime := _spawn_at(floor.creature_spawns, Vector2i(8, 2))
	assert_object(first_slime).is_not_null()
	if first_slime != null:
		assert_that(first_slime.kind).is_equal(&"slime")
		assert_int(first_slime.max_health).is_equal(3)
		assert_array(first_slime.tags).is_empty()

	var second_slime := _spawn_at(floor.creature_spawns, Vector2i(11, 2))
	assert_object(second_slime).is_not_null()
	if second_slime != null:
		assert_that(second_slime.kind).is_equal(&"slime")
		assert_int(second_slime.max_health).is_equal(3)
		assert_array(second_slime.tags).is_empty()


func test_dungeon_catalog_get_floor_one_places_every_spawn_on_a_walkable_tile_inside_the_grid() -> void:
	var catalog := DungeonCatalog.new()
	var floor := catalog.get_floor_one()
	assert_object(floor).is_not_null()
	if floor == null:
		return
	for spawn: EntitySpawn in floor.object_spawns:
		assert_bool(floor.is_inside(spawn.position)).is_true()
		assert_bool(floor.is_floor_tile(spawn.position)).is_true()
	for spawn: EntitySpawn in floor.creature_spawns:
		assert_bool(floor.is_inside(spawn.position)).is_true()
		assert_bool(floor.is_floor_tile(spawn.position)).is_true()


func test_dungeon_catalog_get_floor_one_returns_independent_definitions_on_repeated_calls() -> void:
	var catalog := DungeonCatalog.new()
	var first := catalog.get_floor_one()
	var second := catalog.get_floor_one()
	assert_object(first).is_not_null()
	assert_object(second).is_not_null()
	if first == null or second == null:
		return
	assert_object(first).is_not_same(second)
	if first.object_spawns.is_empty() or second.object_spawns.is_empty():
		return
	if first.tiles.size() < 2 or second.tiles.size() < 2:
		return
	assert_object(first.object_spawns[0]).is_not_same(second.object_spawns[0])
	first.object_spawns[0].kind = &"changed"
	first.tiles[1] = "changed-row"
	assert_that(second.object_spawns[0].kind).is_equal(&"campfire")
	assert_that(second.tiles[1]).is_equal("#..............#")


func test_floor_definition_is_inside_rejects_negative_and_size_edge_coordinates() -> void:
	var floor := TestSupport.make_floor(PackedStringArray(["###", "#.#", "###"]), Vector2i(1, 1))
	assert_bool(floor.is_inside(Vector2i(0, 0))).is_true()
	assert_bool(floor.is_inside(Vector2i(2, 2))).is_true()
	assert_bool(floor.is_inside(Vector2i(-1, 0))).is_false()
	assert_bool(floor.is_inside(Vector2i(0, -1))).is_false()
	assert_bool(floor.is_inside(Vector2i(3, 0))).is_false()
	assert_bool(floor.is_inside(Vector2i(0, 3))).is_false()


func test_floor_definition_is_floor_tile_accepts_floor_and_stairs_and_rejects_walls_and_outside_positions() -> void:
	var floor := TestSupport.make_floor(PackedStringArray(["###", "#.>", "###"]), Vector2i(1, 1))
	assert_bool(floor.is_floor_tile(Vector2i(1, 1))).is_true()
	assert_bool(floor.is_floor_tile(Vector2i(2, 1))).is_true()
	assert_bool(floor.is_floor_tile(Vector2i(0, 0))).is_false()
	assert_bool(floor.is_floor_tile(Vector2i(3, 1))).is_false()
	assert_bool(floor.is_floor_tile(Vector2i(-1, 1))).is_false()


func _spawn_at(spawns: Array[EntitySpawn], position: Vector2i) -> EntitySpawn:
	for spawn: EntitySpawn in spawns:
		if spawn.position == position:
			return spawn
	return null


func test_dungeon_catalog_get_kind_name_returns_display_name_for_every_floor_one_object_kind() -> void:
	var catalog := DungeonCatalog.new()
	var floor := catalog.get_floor_one()
	assert_object(floor).is_not_null()
	if floor == null:
		return
	var expected: Dictionary[StringName, String] = {
		&"campfire": "Campfire",
		&"torch": "Torch",
		&"wooden_crate": "Wooden crate",
		&"water_puddle": "Water puddle",
		&"water_flask": "Water flask",
		&"edible_ration": "Edible ration",
		&"clay_pot": "Clay pot",
		&"heavy_stone": "Heavy stone",
		&"moss_tuft": "Moss tuft",
	}
	for spawn: EntitySpawn in floor.object_spawns:
		assert_bool(expected.has(spawn.kind)).is_true()
		if expected.has(spawn.kind):
			assert_str(catalog.get_kind_name(spawn.kind)).is_equal(expected[spawn.kind])


func test_dungeon_catalog_get_kind_name_returns_wooden_crate_and_water_puddle() -> void:
	var catalog := DungeonCatalog.new()
	assert_str(catalog.get_kind_name(&"wooden_crate")).is_equal("Wooden crate")
	assert_str(catalog.get_kind_name(&"water_puddle")).is_equal("Water puddle")


func test_dungeon_catalog_get_tag_explanation_returns_exact_line_for_solid() -> void:
	var catalog := DungeonCatalog.new()
	assert_str(catalog.get_tag_explanation(&"Solid")).is_equal(
		"Solid: blocks movement into its tile."
	)


func test_dungeon_catalog_get_tag_explanation_returns_exact_line_for_wet() -> void:
	var catalog := DungeonCatalog.new()
	assert_str(catalog.get_tag_explanation(&"Wet")).is_equal(
		"Wet: prevents ignition, conducts electricity, and freezes when Cold is applied."
	)


func test_dungeon_catalog_every_starter_tag_has_one_exact_explanation_line() -> void:
	var catalog := DungeonCatalog.new()
	var tags: Array[StringName] = [
		&"Solid",
		&"Fixed",
		&"Fragile",
		&"Heavy",
		&"Edible",
		&"Flammable",
		&"Burning",
		&"Wet",
		&"Cold",
		&"Frozen",
		&"Conductive",
		&"Acidic",
		&"Corroded",
		&"Explosive",
		&"Sticky",
		&"Sweet",
		&"Petrified",
	]
	var lines: Array[String] = [
		"Solid: blocks movement into its tile.",
		"Fixed: cannot be picked up, pushed, or thrown.",
		"Fragile: any one hit destroys it.",
		"Heavy: flies at most 2 tiles, crushes Fragile objects, and slows the character or creature carrying it.",
		"Edible: can be eaten to restore 5 health.",
		"Flammable: catches Burning from nearby fire.",
		"Burning: deals 1 damage each turn and ignites nearby Flammable objects.",
		"Wet: prevents ignition, conducts electricity, and freezes when Cold is applied.",
		"Cold: freezes nearby Wet objects.",
		"Frozen: cannot act, is destroyed by one hit, and thaws after 3 turns.",
		"Conductive: carries a shock to adjacent Conductive objects.",
		"Acidic: corrodes objects on the same or an adjacent tile.",
		"Corroded: strips Fixed and Solid, adds Fragile, and deals 1 damage to characters and creatures each turn.",
		"Explosive: detonates when burned or destroyed.",
		"Sticky: holds characters and creatures in place until washed with Wet.",
		"Sweet: hungry creatures chase and bite it first.",
		"Petrified: cannot act, blocks movement, and can be pushed for 3 turns.",
	]
	for index: int in tags.size():
		assert_str(catalog.get_tag_explanation(tags[index])).is_equal(lines[index])
