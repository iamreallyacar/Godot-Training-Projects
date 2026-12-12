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
		assert_array(campfire.tags).contains_exactly([&"Burning", &"Fixed"])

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
		assert_array(water_puddle.tags).contains_exactly([&"Wet", &"Fixed"])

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


func test_dungeon_catalog_get_all_floors_returns_five_floors_with_fixed_sizes_stairs_and_goal() -> void:
	var catalog := DungeonCatalog.new()
	assert_int(catalog.get_floor_count()).is_equal(5)
	var floors := catalog.get_all_floors()
	assert_int(floors.size()).is_equal(5)
	if floors.size() != 5:
		return
	var expected_sizes: Array[Vector2i] = [
		Vector2i(16, 12),
		Vector2i(18, 12),
		Vector2i(18, 14),
		Vector2i(20, 14),
		Vector2i(20, 14),
	]
	for index: int in 5:
		var floor := floors[index]
		assert_int(floor.number).is_equal(index + 1)
		assert_that(floor.size).is_equal(expected_sizes[index])
		assert_int(floor.tiles.size()).is_equal(expected_sizes[index].y)
		for row: String in floor.tiles:
			assert_int(row.length()).is_equal(expected_sizes[index].x)
		if index == 0:
			assert_that(floor.stairs_up).is_equal(FloorDefinition.INVALID_TILE)
		else:
			assert_bool(floor.is_stairs_up(floor.stairs_up)).is_true()
			assert_that(floor.tiles[floor.stairs_up.y][floor.stairs_up.x]).is_equal("<")
		if index == 4:
			assert_that(floor.stairs_down).is_equal(FloorDefinition.INVALID_TILE)
			assert_bool(floor.is_goal(floor.goal)).is_true()
			assert_that(floor.tiles[floor.goal.y][floor.goal.x]).is_equal("G")
		else:
			assert_bool(floor.is_stairs_down(floor.stairs_down)).is_true()
			assert_that(floor.tiles[floor.stairs_down.y][floor.stairs_down.x]).is_equal(">")
			assert_that(floor.goal).is_equal(FloorDefinition.INVALID_TILE)


func test_dungeon_catalog_floors_two_through_five_match_starting_contents_and_walkable_spawns() -> void:
	var catalog := DungeonCatalog.new()
	var floor_two := catalog.get_floor(2)
	assert_int(_count_spawns(floor_two.object_spawns, &"metal_door")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"acid_pool")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"acid_vial")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"water_puddle")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"water_flask")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"fixing_resin")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"spark_crystal")).is_equal(1)
	assert_int(_count_spawns(floor_two.object_spawns, &"metal_grate")).is_equal(4)
	assert_int(_count_spawns(floor_two.creature_spawns, &"acid_slime")).is_equal(1)
	var door := _first_spawn(floor_two.object_spawns, &"metal_door")
	assert_object(door).is_not_null()
	if door != null:
		assert_int(door.max_health).is_equal(6)
		assert_array(door.tags).contains_exactly([&"Solid", &"Fixed", &"Conductive"])
	var acid_slime := _first_spawn(floor_two.creature_spawns, &"acid_slime")
	assert_object(acid_slime).is_not_null()
	if acid_slime != null:
		assert_int(acid_slime.max_health).is_equal(4)

	var floor_three := catalog.get_floor(3)
	assert_int(_count_spawns(floor_three.object_spawns, &"frost_vent")).is_equal(1)
	assert_int(_count_spawns(floor_three.object_spawns, &"frost_flask")).is_equal(1)
	assert_int(_count_spawns(floor_three.object_spawns, &"water_puddle")).is_equal(1)
	assert_int(_count_spawns(floor_three.object_spawns, &"water_flask")).is_equal(1)
	assert_int(_count_spawns(floor_three.object_spawns, &"explosive_keg")).is_equal(2)
	assert_int(_count_spawns(floor_three.object_spawns, &"heavy_stone")).is_equal(1)
	assert_int(_count_spawns(floor_three.object_spawns, &"clay_pot")).is_equal(1)
	assert_int(_count_spawns(floor_three.creature_spawns, &"armored_brute")).is_equal(1)
	assert_int(_count_spawns(floor_three.creature_spawns, &"slime")).is_equal(2)
	var keg := _first_spawn(floor_three.object_spawns, &"explosive_keg")
	assert_object(keg).is_not_null()
	if keg != null:
		assert_int(keg.max_health).is_equal(3)
		assert_array(keg.tags).contains_exactly([&"Explosive", &"Flammable"])
	var brute := _first_spawn(floor_three.creature_spawns, &"armored_brute")
	assert_object(brute).is_not_null()
	if brute != null:
		assert_int(brute.max_health).is_equal(8)

	var floor_four := catalog.get_floor(4)
	assert_int(_count_spawns(floor_four.object_spawns, &"honey_jar")).is_equal(1)
	assert_int(_count_spawns(floor_four.object_spawns, &"honey_spill")).is_equal(1)
	assert_int(_count_spawns(floor_four.object_spawns, &"sweetcake")).is_equal(1)
	assert_int(_count_spawns(floor_four.object_spawns, &"water_flask")).is_equal(1)
	assert_int(_count_spawns(floor_four.object_spawns, &"petrify_flask")).is_equal(1)
	assert_int(_count_spawns(floor_four.creature_spawns, &"hungry_beast")).is_equal(2)
	assert_int(_count_spawns(floor_four.creature_spawns, &"knight")).is_equal(1)
	var beast := _first_spawn(floor_four.creature_spawns, &"hungry_beast")
	var knight := _first_spawn(floor_four.creature_spawns, &"knight")
	if beast != null:
		assert_int(beast.max_health).is_equal(5)
	if knight != null:
		assert_int(knight.max_health).is_equal(8)

	var floor_five := catalog.get_floor(5)
	assert_int(_count_spawns(floor_five.object_spawns, &"campfire")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"water_puddle")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"water_flask")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"frost_vent")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"acid_pool")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"acid_vial")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"spark_crystal")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"honey_jar")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"sweetcake")).is_equal(1)
	assert_int(_count_spawns(floor_five.object_spawns, &"petrify_flask")).is_equal(1)
	assert_int(_count_spawns(floor_five.creature_spawns, &"guardian")).is_equal(1)
	var guardian := _first_spawn(floor_five.creature_spawns, &"guardian")
	if guardian != null:
		assert_int(guardian.max_health).is_equal(12)

	for floor: FloorDefinition in catalog.get_all_floors():
		for spawn: EntitySpawn in floor.object_spawns:
			assert_bool(floor.is_floor_tile(spawn.position)).is_true()
			assert_bool(floor.is_stairs_up(spawn.position)).is_false()
			assert_bool(floor.is_stairs_down(spawn.position)).is_false()
			assert_bool(floor.is_goal(spawn.position)).is_false()
			assert_str(catalog.get_kind_name(spawn.kind)).is_not_empty()
		for spawn: EntitySpawn in floor.creature_spawns:
			assert_bool(floor.is_floor_tile(spawn.position)).is_true()
			assert_bool(floor.is_stairs_up(spawn.position)).is_false()
			assert_bool(floor.is_stairs_down(spawn.position)).is_false()
			assert_bool(floor.is_goal(spawn.position)).is_false()
			assert_str(catalog.get_kind_name(spawn.kind)).is_not_empty()


func test_dungeon_catalog_terrain_fixtures_are_fixed_and_floor_two_and_four_layouts_are_sane() -> void:
	var catalog := DungeonCatalog.new()
	var fixture_kinds: Array[StringName] = [
		&"campfire",
		&"water_puddle",
		&"acid_pool",
		&"frost_vent",
		&"honey_spill",
		&"spark_crystal",
	]
	for floor: FloorDefinition in catalog.get_all_floors():
		for spawn: EntitySpawn in floor.object_spawns:
			if fixture_kinds.has(spawn.kind):
				assert_bool(spawn.tags.has(&"Fixed")).is_true()

	var floor_two := catalog.get_floor(2)
	for y: int in range(1, floor_two.size.y - 1):
		if y == 5:
			assert_bool(floor_two.is_floor_tile(Vector2i(6, y))).is_true()
		else:
			assert_bool(floor_two.is_floor_tile(Vector2i(6, y))).is_false()
	var spark := _first_spawn(floor_two.object_spawns, &"spark_crystal")
	assert_object(spark).is_not_null()
	if spark != null:
		for spawn: EntitySpawn in floor_two.object_spawns:
			if spawn.kind == &"metal_grate":
				var manhattan := absi(spark.position.x - spawn.position.x) + absi(spark.position.y - spawn.position.y)
				assert_int(manhattan).is_greater_equal(2)

	var floor_four := catalog.get_floor(4)
	var sweetcake := _first_spawn(floor_four.object_spawns, &"sweetcake")
	var first_beast := _first_spawn(floor_four.creature_spawns, &"hungry_beast")
	assert_object(sweetcake).is_not_null()
	assert_object(first_beast).is_not_null()
	if sweetcake != null and first_beast != null:
		var player_dist := absi(sweetcake.position.x - floor_four.stairs_up.x) + absi(sweetcake.position.y - floor_four.stairs_up.y)
		var beast_dist := absi(sweetcake.position.x - first_beast.position.x) + absi(sweetcake.position.y - first_beast.position.y)
		assert_int(player_dist).is_less(beast_dist)


func _count_spawns(spawns: Array[EntitySpawn], kind: StringName) -> int:
	var count := 0
	for spawn: EntitySpawn in spawns:
		if spawn.kind == kind:
			count += 1
	return count


func _first_spawn(spawns: Array[EntitySpawn], kind: StringName) -> EntitySpawn:
	for spawn: EntitySpawn in spawns:
		if spawn.kind == kind:
			return spawn
	return null
