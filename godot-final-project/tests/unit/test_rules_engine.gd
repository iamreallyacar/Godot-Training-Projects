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


func test_rules_engine_admit_player_for_slot_2_spawns_second_character_at_entrance_with_full_health_and_no_turn() -> void:
	var harness := _m2_harness()
	var outcome := harness.rules.admit_player(2)
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_false()
	var character := TestSupport.character_for_slot(outcome.snapshot, 2)
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(harness.catalog.get_floor_one().entrance)
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_admit_player_preserves_current_turn_slot_when_another_player_is_active() -> void:
	var harness := _m2_harness()
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.admit_player(2)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_admit_player_sets_turn_slot_to_first_player_slot_when_no_turn_is_active() -> void:
	var harness := TestSupport.make_engine_harness(
		FixtureCatalog.new(TestSupport.open_room(7, 7, Vector2i(1, 1)))
	)
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_admitting_same_slot_twice_keeps_one_character() -> void:
	var harness := _m2_harness()
	var second_admission := harness.rules.admit_player(1)
	assert_bool(second_admission.accepted).is_true()
	var characters := TestSupport.entities_with_category(
		second_admission.snapshot, EntityState.Category.CHARACTER
	)
	assert_int(characters.size()).is_equal(1)
	assert_int(TestSupport.turn_slot(second_admission.snapshot, 1)).is_equal(1)


func test_rules_engine_snapshot_after_second_admission_includes_both_characters() -> void:
	var harness := _m2_harness()
	var outcome := harness.rules.admit_player(2)
	var characters := TestSupport.entities_with_category(
		outcome.snapshot, EntityState.Category.CHARACTER
	)
	assert_int(characters.size()).is_equal(2)
	assert_object(TestSupport.character_for_slot(outcome.snapshot, 1)).is_not_null()
	assert_object(TestSupport.character_for_slot(outcome.snapshot, 2)).is_not_null()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_move_by_current_actor_moves_one_tile_and_passes_turn_to_next_slot() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(2)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_turn_order_wraps_from_highest_active_slot_to_lowest() -> void:
	var harness := _m2_harness_with_players(3)
	harness.world.set_turn_slot(1, 3)
	var outcome := harness.rules.request_move(3, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_move_by_out_of_turn_slot_returns_not_your_turn_without_move_or_turn() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 2)
	var before := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	var outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_equal("Not your turn.")
	assert_int(outcome.message_slot).is_equal(1)
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(before_position)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(2)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_wait_by_out_of_turn_slot_returns_not_your_turn_without_turn() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 2)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_equal("Not your turn.")
	assert_int(outcome.message_slot).is_equal(1)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(2)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_wait_by_current_actor_keeps_tile_and_passes_turn() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	var before := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(before_position)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(2)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_move_or_wait_by_only_player_leaves_turn_slot_on_same_slot() -> void:
	var harness := _m2_harness()
	harness.world.set_turn_slot(1, 1)
	var move_outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(move_outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(move_outcome.snapshot, 1)).is_equal(1)
	var wait_outcome := harness.rules.request_wait(1)
	assert_bool(wait_outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(wait_outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_toggle_hold_holds_time_returns_accepted_outcome_and_does_not_end_turn() -> void:
	var harness := _m2_harness()
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.request_toggle_hold(1)
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_empty()
	assert_bool(harness.world.is_floor_held(1)).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_second_toggle_releases_the_hold() -> void:
	var harness := _m2_harness()
	harness.world.set_turn_slot(1, 1)
	var first_outcome := harness.rules.request_toggle_hold(1)
	assert_bool(first_outcome.accepted).is_true()
	assert_bool(harness.world.is_floor_held(1)).is_true()
	var second_outcome := harness.rules.request_toggle_hold(1)
	assert_bool(second_outcome.accepted).is_true()
	assert_bool(harness.world.is_floor_held(1)).is_false()
	assert_array(TestSupport.held_slots(second_outcome.snapshot, 1)).is_empty()


func test_rules_engine_player_who_is_not_current_actor_can_toggle_hold() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.request_toggle_hold(2)
	assert_bool(outcome.accepted).is_true()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_bool(harness.world.is_floor_held(1)).is_true()
	assert_array(TestSupport.held_slots(outcome.snapshot, 1)).contains_exactly([2])


func test_rules_engine_two_players_can_hold_same_floor_and_releasing_one_leaves_floor_held() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	harness.rules.request_toggle_hold(1)
	harness.rules.request_toggle_hold(2)
	assert_array(TestSupport.held_slots(harness.world.get_snapshot(), 1)).contains_exactly([1, 2])
	var release_outcome := harness.rules.request_toggle_hold(1)
	assert_bool(release_outcome.accepted).is_true()
	assert_bool(harness.world.is_floor_held(1)).is_true()
	assert_array(TestSupport.held_slots(release_outcome.snapshot, 1)).contains_exactly([2])


func test_rules_engine_toggle_hold_for_slot_without_character_is_refused_without_turn() -> void:
	var harness := _m2_harness()
	var outcome := harness.rules.request_toggle_hold(2)
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_move_on_held_floor_returns_time_is_held_without_move_or_turn() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	harness.world.toggle_hold(1, 2)
	var before := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	var outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_equal("Time is held.")
	assert_int(outcome.message_slot).is_equal(1)
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(before_position)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_wait_on_held_floor_returns_time_is_held_without_turn() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	harness.world.toggle_hold(1, 2)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_false()
	assert_bool(outcome.turn_ended).is_false()
	assert_str(outcome.message).is_equal("Time is held.")
	assert_int(outcome.message_slot).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_hold_gating_is_checked_before_turn_order() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 2)
	harness.world.toggle_hold(1, 1)
	var outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("Time is held.")
	assert_int(outcome.message_slot).is_equal(1)


func test_rules_engine_refusal_outcome_addresses_its_message_to_the_acting_slot() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 2)
	var outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("Not your turn.")
	assert_int(outcome.message_slot).is_equal(1)


func test_rules_engine_accepted_outcome_has_no_message_and_no_addressee() -> void:
	var harness := _m2_harness()
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_request_from_slot_without_character_has_empty_message_and_no_addressee() -> void:
	var harness := _m2_harness()
	var outcome := harness.rules.request_wait(2)
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_remove_player_removes_character_and_does_not_end_a_turn() -> void:
	var harness := _m2_harness_with_players(2)
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.remove_player(2)
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_false()
	assert_object(TestSupport.character_for_slot(outcome.snapshot, 2)).is_null()
	assert_object(TestSupport.character_for_slot(outcome.snapshot, 1)).is_not_null()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_remove_player_of_current_actor_passes_turn_to_next_slot() -> void:
	var harness := _m2_harness_with_players(3)
	harness.world.set_turn_slot(1, 2)
	var outcome := harness.rules.remove_player(2)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(3)


func test_rules_engine_remove_player_of_non_current_actor_leaves_turn_slot_unchanged() -> void:
	var harness := _m2_harness_with_players(3)
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.remove_player(3)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_remove_player_clears_only_the_removed_players_hold_flag() -> void:
	var harness := _m2_harness_with_players(3)
	harness.world.set_turn_slot(1, 1)
	harness.world.toggle_hold(1, 2)
	harness.world.toggle_hold(1, 3)
	var outcome := harness.rules.remove_player(2)
	assert_bool(outcome.accepted).is_true()
	assert_array(TestSupport.held_slots(outcome.snapshot, 1)).contains_exactly([3])
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_remove_player_of_last_player_leaves_turn_slot_at_zero() -> void:
	var harness := _m2_harness()
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.remove_player(1)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(0)
	assert_array(
		TestSupport.entities_with_category(outcome.snapshot, EntityState.Category.CHARACTER)
	).is_empty()


func test_rules_engine_remove_player_repairs_cleared_turn_slot_to_lowest_remaining_slot() -> void:
	var harness := _m2_harness_with_players(3)
	harness.world.set_turn_slot(1, 0)
	var outcome := harness.rules.remove_player(2)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func _m2_harness() -> EngineHarness:
	return _m2_harness_with_players(1)


func _m2_harness_with_players(player_count: int) -> EngineHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(TestSupport.open_room(7, 7, Vector2i(1, 1)))
	var harness := TestSupport.make_engine_harness(catalog)
	for slot: int in range(1, player_count + 1):
		var outcome := harness.rules.admit_player(slot)
		assert_bool(outcome.accepted).is_true()
	return harness
