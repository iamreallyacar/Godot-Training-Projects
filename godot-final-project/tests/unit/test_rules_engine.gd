extends GdUnitTestSuite


func test_rules_engine_admit_player_seeds_floor_one_and_spawns_host_at_entrance_with_20_health() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	var snapshot := outcome.snapshot
	assert_object(snapshot).is_not_null()
	if snapshot == null:
		return
	var character := TestSupport.character_for_slot(snapshot, 1)
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(2, 9))
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)
	var floor := TestSupport.floor_of(snapshot, 1)
	assert_object(floor).is_not_null()
	if floor != null:
		assert_int(floor.entities.size()).is_equal(14)
		assert_int(floor.turn_count).is_equal(0)


func test_rules_engine_admit_player_returns_accepted_outcome_with_authoritative_snapshot() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	assert_str(outcome.message).is_empty()
	assert_object(outcome.snapshot).is_not_null()
	if outcome.snapshot == null:
		return
	var snapshot := outcome.snapshot
	var floor := TestSupport.floor_of(snapshot, 1)
	assert_object(floor).is_not_null()
	if floor != null:
		assert_int(floor.entities.size()).is_equal(14)
	assert_object(TestSupport.character_for_slot(snapshot, 1)).is_not_null()


func test_rules_engine_admit_player_does_not_end_a_turn() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_first_admission_uses_floor_one_entrance_from_catalog() -> void:
	var definition := TestSupport.open_room(7, 7, Vector2i(4, 4))
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(4, 4))


func test_rules_engine_reachable_target_three_tiles_away_moves_one_tile_and_ends_turn() -> void:
	var harness := _admitted_open_room()
	var before := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(before).is_not_null()
	if before == null:
		return
	assert_that(before.position).is_equal(Vector2i(1, 1))
	var outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	assert_str(outcome.message).is_empty()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_target_due_east_moves_character_east() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_move(1, Vector2i(3, 1))
	assert_bool(outcome.accepted).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))


func test_rules_engine_click_on_adjacent_empty_tile_moves_one_tile() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_move(1, Vector2i(2, 1))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))


func test_rules_engine_target_on_wall_returns_no_reachable_path_and_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#.#.#", "#...#", "#####"]),
		Vector2i(1, 1)
	)
	var harness := _admitted(definition)
	var outcome := harness.rules.request_move(1, Vector2i(2, 2))
	_assert_move_refused(outcome, Vector2i(1, 1))


func test_rules_engine_target_outside_floor_returns_no_reachable_path_and_no_turn() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_move(1, Vector2i(-1, 1))
	_assert_move_refused(outcome, Vector2i(1, 1))


func test_rules_engine_target_holding_solid_crate_returns_no_reachable_path_and_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 1), 3, [&"Solid"])]
	)
	var harness := _admitted(definition)
	var outcome := harness.rules.request_move(1, Vector2i(3, 1))
	_assert_move_refused(outcome, Vector2i(1, 1))


func test_rules_engine_target_holding_creature_returns_no_reachable_path_and_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 1), 3)]
	)
	var harness := _admitted(definition)
	var outcome := harness.rules.request_move(1, Vector2i(3, 1))
	_assert_move_refused(outcome, Vector2i(1, 1))


func test_rules_engine_target_holding_only_non_solid_object_accepts_move() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1))]
	)
	var harness := _admitted(definition)
	var outcome := harness.rules.request_move(1, Vector2i(3, 1))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))
	var moss := TestSupport.entity_by_id(outcome.snapshot, &"object_1")
	assert_object(moss).is_not_null()
	if moss != null:
		assert_that(moss.position).is_equal(Vector2i(3, 1))


func test_rules_engine_equal_length_routes_choose_northern_first_step() -> void:
	var harness := _admitted(TestSupport.open_room(6, 6, Vector2i(2, 2)))
	var outcome := harness.rules.request_move(1, Vector2i(3, 1))
	assert_bool(outcome.accepted).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))


func test_rules_engine_character_own_tile_returns_no_reachable_path_and_no_turn() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_move(1, Vector2i(1, 1))
	_assert_move_refused(outcome, Vector2i(1, 1))


func test_rules_engine_target_enclosed_by_blocking_entities_returns_no_reachable_path_and_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 3), 3, [&"Solid"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 3), 3, [&"Solid"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 4), 3, [&"Solid"]),
		]
	)
	var harness := _admitted(definition)
	var outcome := harness.rules.request_move(1, Vector2i(3, 3))
	_assert_move_refused(outcome, Vector2i(1, 1))


func test_rules_engine_request_wait_keeps_character_on_tile_and_ends_turn() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	assert_str(outcome.message).is_empty()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(1, 1))


func test_rules_engine_request_wait_increments_floor_turn_count() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_request_wait_returns_accepted_outcome_with_authoritative_snapshot() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	assert_object(outcome.snapshot).is_not_null()
	if outcome.snapshot == null:
		return
	var floor := TestSupport.floor_of(outcome.snapshot, 1)
	assert_object(floor).is_not_null()
	if floor != null:
		assert_int(floor.turn_count).is_equal(1)
	assert_object(TestSupport.character_for_slot(outcome.snapshot, 1)).is_not_null()


func test_rules_engine_wait_request_for_slot_with_no_character_returns_refused_outcome_and_no_turn() -> void:
	var harness := _admitted_open_room()
	var outcome := harness.rules.request_wait(2)
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func _admitted_open_room() -> EngineHarness:
	return _admitted(TestSupport.open_room(7, 7, Vector2i(1, 1)))


func _admitted(definition: FloorDefinition) -> EngineHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	return harness


func _assert_move_refused(outcome: ActionOutcome, expected_position: Vector2i) -> void:
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_equal("No reachable path.")
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(expected_position)
