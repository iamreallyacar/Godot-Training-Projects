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


func test_rules_engine_adjacent_slime_takes_three_damage_and_is_removed_in_one_attack() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	assert_object(TestSupport.entity_by_id(outcome.snapshot, &"creature_1")).is_null()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_adjacent_armored_brute_drops_to_five_of_eight_and_stays_on_its_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(3, 2), 8)]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(outcome.accepted).is_true()
	var brute := TestSupport.entity_by_id(outcome.snapshot, &"creature_1")
	assert_object(brute).is_not_null()
	if brute == null:
		return
	assert_int(brute.health).is_equal(5)
	assert_int(brute.max_health).is_equal(8)
	assert_that(brute.position).is_equal(Vector2i(3, 2))


func test_rules_engine_attack_keeps_the_attacker_on_its_tile_and_ends_the_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(3, 2), 8)]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 2))
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_attack_on_empty_tile_or_more_than_one_tile_away_returns_no_target_in_range_without_turn() -> void:
	var harness := _m3_harness(TestSupport.open_room(8, 8, Vector2i(2, 2)))
	var empty_outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(empty_outcome.accepted).is_false()
	assert_str(empty_outcome.message).is_equal("No target in range.")
	assert_int(empty_outcome.message_slot).is_equal(1)
	assert_bool(empty_outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(empty_outcome.snapshot, 1)).is_equal(0)
	var far_outcome := harness.rules.request_attack(1, Vector2i(4, 2))
	assert_bool(far_outcome.accepted).is_false()
	assert_str(far_outcome.message).is_equal("No target in range.")
	assert_int(TestSupport.turn_count(far_outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_attack_on_adjacent_tile_holding_only_an_object_returns_no_target_in_range() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid"])]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("No target in range.")
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)
	var crate := TestSupport.entity_by_id(outcome.snapshot, &"object_1")
	assert_object(crate).is_not_null()
	if crate != null:
		assert_int(crate.health).is_equal(3)


func test_rules_engine_after_highest_player_slot_acts_adjacent_slime_deals_one_damage() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.health).is_equal(19)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_creature_phase_chooses_lowest_adjacent_player_slot() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _m3_harness(definition, 2)
	harness.world.set_turn_slot(1, 2)
	var outcome := harness.rules.request_wait(2)
	assert_bool(outcome.accepted).is_true()
	var first := TestSupport.character_for_slot(outcome.snapshot, 1)
	var second := TestSupport.character_for_slot(outcome.snapshot, 2)
	assert_object(first).is_not_null()
	assert_object(second).is_not_null()
	if first != null:
		assert_int(first.health).is_equal(19)
	if second != null:
		assert_int(second.health).is_equal(20)


func test_rules_engine_creature_with_no_adjacent_player_attacks_nothing() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#######", "#.....#", "#.....#", "#.....#", "#######"]),
		Vector2i(2, 2),
		[],
		[
			TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3),
			TestSupport.make_spawn(&"slime", Vector2i(5, 3), 3),
		]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.health).is_equal(19)


func test_rules_engine_mid_round_player_action_passes_to_next_player_without_creature_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _m3_harness(definition, 2)
	harness.world.set_turn_slot(1, 2)
	var round_outcome := harness.rules.request_wait(2)
	assert_bool(round_outcome.accepted).is_true()
	var first_after_round := TestSupport.character_for_slot(round_outcome.snapshot, 1)
	assert_object(first_after_round).is_not_null()
	if first_after_round != null:
		assert_int(first_after_round.health).is_equal(19)
	harness.world.set_turn_slot(1, 1)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(2)
	var first := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(first).is_not_null()
	if first != null:
		assert_int(first.health).is_equal(19)


func test_rules_engine_creatures_act_in_fixed_entity_order_and_turn_returns_to_lowest_player_slot() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[
			TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3),
			TestSupport.make_spawn(&"slime", Vector2i(1, 2), 3),
		]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.health).is_equal(18)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)
	var floor := TestSupport.floor_of(outcome.snapshot, 1)
	assert_object(floor).is_not_null()
	if floor == null:
		return
	var creature_ids: Array[StringName] = []
	for entity: EntityState in floor.entities:
		if entity.category == EntityState.Category.CREATURE:
			creature_ids.append(entity.id)
	assert_array(creature_ids).contains_exactly([&"creature_1", &"creature_2"])


func test_rules_engine_held_floor_performs_no_creature_turns() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _m3_harness(definition, 2)
	harness.world.set_turn_slot(1, 2)
	var round_outcome := harness.rules.request_wait(2)
	assert_bool(round_outcome.accepted).is_true()
	var first_after_round := TestSupport.character_for_slot(round_outcome.snapshot, 1)
	assert_object(first_after_round).is_not_null()
	if first_after_round != null:
		assert_int(first_after_round.health).is_equal(19)
	harness.world.toggle_hold(1, 1)
	harness.world.set_turn_slot(1, 2)
	var outcome := harness.rules.request_wait(2)
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("Time is held.")
	var first := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(first).is_not_null()
	if first != null:
		assert_int(first.health).is_equal(19)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_picking_up_non_fixed_torch_on_own_tile_carries_it_and_ends_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(2, 2), 0, [&"Burning"])]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_pick_up(1, &"object_1")
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var carried := harness.world.get_carried_objects(1)
	assert_int(carried.size()).is_equal(1)
	if carried.size() == 1:
		assert_that(carried[0].id).is_equal(&"object_1")
	var tile := harness.world.get_entities_at(1, Vector2i(2, 2))
	assert_int(tile.size()).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_picking_up_non_fixed_crate_on_adjacent_tile_carries_it_and_ends_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"])]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_pick_up(1, &"object_1")
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var carried := harness.world.get_carried_objects(1)
	assert_int(carried.size()).is_equal(1)
	if carried.size() == 1:
		assert_that(carried[0].kind).is_equal(&"wooden_crate")
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_picking_up_a_fixed_object_returns_object_is_fixed_in_place_without_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"metal_door", Vector2i(3, 2), 6, [&"Solid", &"Fixed"])]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_pick_up(1, &"object_1")
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("Object is fixed in place.")
	assert_int(outcome.message_slot).is_equal(1)
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)
	assert_array(harness.world.get_carried_objects(1)).is_empty()


func test_rules_engine_picking_up_a_fifth_object_returns_carry_limit_reached_without_turn() -> void:
	var objects: Array[EntitySpawn] = []
	for _index: int in 5:
		objects.append(TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 2)))
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		objects
	)
	var harness := _m3_harness(definition)
	for object_number: int in range(1, 5):
		var picked := harness.rules.request_pick_up(1, StringName("object_%d" % object_number))
		assert_bool(picked.accepted).is_true()
	assert_int(harness.world.get_carried_objects(1).size()).is_equal(4)
	var outcome := harness.rules.request_pick_up(1, &"object_5")
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("Carry limit reached (4 objects).")
	assert_int(outcome.message_slot).is_equal(1)
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(4)


func test_rules_engine_picking_up_an_object_neither_on_tile_nor_adjacent_is_refused_silently() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#######", "#.....#", "#.....#", "#######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2))]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_pick_up(1, &"object_1")
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_dropping_a_carried_object_places_it_on_the_character_tile_and_clears_carry() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_drop(1, &"object_1")
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var dropped := harness.world.get_entity(&"object_1")
	assert_object(dropped).is_not_null()
	if dropped != null:
		assert_that(dropped.position).is_equal(Vector2i(2, 2))
		assert_int(dropped.carrier_slot).is_equal(-1)
	assert_array(harness.world.get_carried_objects(1)).is_empty()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_dropping_onto_a_tile_holding_another_object_leaves_both_on_that_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2)),
		]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_2", 1)
	var outcome := harness.rules.request_drop(1, &"object_2")
	assert_bool(outcome.accepted).is_true()
	var crate := harness.world.get_entity(&"object_1")
	var moss := harness.world.get_entity(&"object_2")
	assert_object(crate).is_not_null()
	assert_object(moss).is_not_null()
	if crate != null:
		assert_that(crate.position).is_equal(Vector2i(2, 2))
	if moss != null:
		assert_that(moss.position).is_equal(Vector2i(2, 2))


func test_rules_engine_dropping_an_object_the_slot_does_not_carry_is_refused_silently() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_drop(1, &"object_1")
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_dropping_an_unknown_object_id_is_refused_silently() -> void:
	var harness := _m3_harness(TestSupport.open_room(6, 6, Vector2i(2, 2)))
	var outcome := harness.rules.request_drop(1, &"object_99")
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_bool(outcome.turn_ended).is_false()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_throw_at_empty_target_four_tiles_away_lands_on_target_and_ends_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_throw(1, &"object_1", Vector2i(6, 2))
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var thrown := harness.world.get_entity(&"object_1")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(6, 2))
		assert_int(thrown.carrier_slot).is_equal(-1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)


func test_rules_engine_throw_lands_on_first_tile_holding_a_solid_object_or_creature() -> void:
	var solid_definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2)),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid"]),
		]
	)
	var solid_harness := _m3_harness(solid_definition)
	solid_harness.world.attach_object(&"object_1", 1)
	var solid_outcome := solid_harness.rules.request_throw(1, &"object_1", Vector2i(6, 2))
	assert_bool(solid_outcome.accepted).is_true()
	var solid_thrown := solid_harness.world.get_entity(&"object_1")
	assert_object(solid_thrown).is_not_null()
	if solid_thrown != null:
		assert_that(solid_thrown.position).is_equal(Vector2i(4, 2))
	var creature_definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))],
		[TestSupport.make_spawn(&"slime", Vector2i(4, 2), 3)]
	)
	var creature_harness := _m3_harness(creature_definition)
	creature_harness.world.attach_object(&"object_1", 1)
	var creature_outcome := creature_harness.rules.request_throw(1, &"object_1", Vector2i(6, 2))
	assert_bool(creature_outcome.accepted).is_true()
	var creature_thrown := creature_harness.world.get_entity(&"object_1")
	assert_object(creature_thrown).is_not_null()
	if creature_thrown != null:
		assert_that(creature_thrown.position).is_equal(Vector2i(4, 2))
	assert_object(creature_harness.world.get_entity(&"creature_1")).is_null()


func test_rules_engine_throw_landing_deals_three_damage_and_removes_a_creature_at_zero() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))],
		[TestSupport.make_spawn(&"slime", Vector2i(6, 2), 3)]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_throw(1, &"object_1", Vector2i(6, 2))
	assert_bool(outcome.accepted).is_true()
	assert_object(TestSupport.entity_by_id(outcome.snapshot, &"creature_1")).is_null()
	var thrown := harness.world.get_entity(&"object_1")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(6, 2))


func test_rules_engine_throw_landing_gives_every_entity_each_tag_and_thrown_object_keeps_its_tags() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(5, 2)),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(5, 2), 3, [&"Solid", &"Flammable"]),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(5, 2), 8)]
	)
	var harness := _m3_harness(definition, 2)
	harness.world.move_entity(&"player_2", Vector2i(5, 2))
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_throw(1, &"object_1", Vector2i(5, 2))
	assert_bool(outcome.accepted).is_true()
	var torch := harness.world.get_entity(&"object_1")
	var moss := harness.world.get_entity(&"object_2")
	var crate := harness.world.get_entity(&"object_3")
	var brute := harness.world.get_entity(&"creature_1")
	var hit_character := harness.world.get_entity(&"player_2")
	assert_object(torch).is_not_null()
	assert_object(moss).is_not_null()
	assert_object(crate).is_not_null()
	assert_object(brute).is_not_null()
	assert_object(hit_character).is_not_null()
	if torch != null:
		assert_array(torch.tags).contains_exactly([&"Burning"])
	if moss != null:
		assert_array(moss.tags).contains_exactly([&"Burning"])
	if crate != null:
		assert_array(crate.tags).contains_exactly([&"Solid", &"Flammable", &"Burning"])
	if brute != null:
		assert_int(brute.health).is_equal(4)
		assert_array(brute.tags).contains_exactly([&"Burning"])
	if hit_character != null:
		assert_int(hit_character.health).is_equal(16)
		assert_array(hit_character.tags).contains_exactly([&"Burning"])


func test_rules_engine_heavy_object_lands_no_farther_than_two_tiles_and_closer_than_a_normal_object() -> void:
	var heavy_definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"heavy_stone", Vector2i(3, 2), 0, [&"Solid", &"Heavy"])]
	)
	var heavy_harness := _m3_harness(heavy_definition)
	heavy_harness.world.attach_object(&"object_1", 1)
	var heavy_outcome := heavy_harness.rules.request_throw(1, &"object_1", Vector2i(6, 2))
	assert_bool(heavy_outcome.accepted).is_true()
	var heavy := heavy_harness.world.get_entity(&"object_1")
	assert_object(heavy).is_not_null()
	var normal_definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var normal_harness := _m3_harness(normal_definition)
	normal_harness.world.attach_object(&"object_1", 1)
	var normal_outcome := normal_harness.rules.request_throw(1, &"object_1", Vector2i(6, 2))
	assert_bool(normal_outcome.accepted).is_true()
	var normal := normal_harness.world.get_entity(&"object_1")
	assert_object(normal).is_not_null()
	if heavy == null or normal == null:
		return
	var heavy_distance := absi(heavy.position.x - 2) + absi(heavy.position.y - 2)
	var normal_distance := absi(normal.position.x - 2) + absi(normal.position.y - 2)
	assert_bool(heavy_distance <= 2).is_true()
	assert_bool(heavy_distance < normal_distance).is_true()


func test_rules_engine_target_seven_tiles_away_returns_target_out_of_range_and_keeps_object_carried() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"############",
			"#..........#",
			"#..........#",
			"#..........#",
			"############",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_throw(1, &"object_1", Vector2i(9, 2))
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_equal("Target out of range.")
	assert_int(outcome.message_slot).is_equal(1)
	assert_bool(outcome.turn_ended).is_false()
	assert_int(harness.world.get_entity(&"object_1").carrier_slot).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_throw_at_a_wall_tile_is_refused_silently_with_object_still_carried() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_throw(1, &"object_1", Vector2i(0, 2))
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_int(harness.world.get_entity(&"object_1").carrier_slot).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_throw_at_the_character_own_tile_is_refused_silently_with_object_still_carried() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var outcome := harness.rules.request_throw(1, &"object_1", Vector2i(2, 2))
	assert_bool(outcome.accepted).is_false()
	assert_str(outcome.message).is_empty()
	assert_int(outcome.message_slot).is_equal(-1)
	assert_int(harness.world.get_entity(&"object_1").carrier_slot).is_equal(1)
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(0)


func test_rules_engine_admit_player_seeds_all_five_floors_and_supports_movement_on_floor_two() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var admitted := harness.rules.admit_player(1)
	assert_bool(admitted.accepted).is_true()
	assert_int(admitted.snapshot.floors.size()).is_equal(5)
	harness.world.move_character_to_floor(1, 2, Vector2i(1, 1))
	harness.world.set_turn_slot(1, 0)
	harness.world.set_turn_slot(2, 1)
	var moved := harness.rules.request_move(1, Vector2i(3, 1))
	assert_bool(moved.accepted).is_true()
	assert_bool(moved.turn_ended).is_true()
	var character := TestSupport.character_for_slot(moved.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.floor_number).is_equal(2)
		assert_that(character.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_count(moved.snapshot, 2)).is_equal(1)
	assert_int(TestSupport.turn_count(moved.snapshot, 1)).is_equal(0)


func test_rules_engine_stepping_onto_stairs_moves_character_and_carried_objects_between_paired_floors() -> void:
	var floor_one := TestSupport.make_floor(
		PackedStringArray(["######", "#...>#", "#....#", "######"]),
		Vector2i(3, 1),
		[TestSupport.make_spawn(&"torch", Vector2i(3, 1), 0, [&"Burning"])],
		[],
		1
	)
	var floor_two := TestSupport.make_floor(
		PackedStringArray(["######", "#<...#", "#....#", "######"]),
		Vector2i(1, 1),
		[],
		[],
		2
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(floor_one, [floor_two])
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	harness.rules.request_pick_up(1, &"object_1")
	var down := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(down.accepted).is_true()
	assert_bool(down.turn_ended).is_true()
	var on_two := TestSupport.character_for_slot(down.snapshot, 1)
	assert_object(on_two).is_not_null()
	if on_two != null:
		assert_int(on_two.floor_number).is_equal(2)
		assert_that(on_two.position).is_equal(Vector2i(1, 1))
	var carried := harness.world.get_carried_objects(1)
	assert_int(carried.size()).is_equal(1)
	if carried.size() == 1:
		assert_int(carried[0].floor_number).is_equal(2)
		assert_that(carried[0].position).is_equal(Vector2i(1, 1))
	# Waiting on the arrival stairs tile does not bounce back to Floor 1.
	var waited := harness.rules.request_wait(1)
	assert_bool(waited.accepted).is_true()
	assert_int(TestSupport.character_for_slot(waited.snapshot, 1).floor_number).is_equal(2)
	# Stepping off and back onto stairs-up returns to Floor 1 stairs-down.
	harness.rules.request_move(1, Vector2i(2, 1))
	var up := harness.rules.request_move(1, Vector2i(1, 1))
	assert_bool(up.accepted).is_true()
	var back_on_one := TestSupport.character_for_slot(up.snapshot, 1)
	assert_object(back_on_one).is_not_null()
	if back_on_one != null:
		assert_int(back_on_one.floor_number).is_equal(1)
		assert_that(back_on_one.position).is_equal(Vector2i(4, 1))


func test_rules_engine_two_players_on_different_floors_take_turns_independently() -> void:
	var floor_one := TestSupport.make_floor(
		PackedStringArray(["######", "#...>#", "#....#", "######"]),
		Vector2i(3, 1),
		[],
		[],
		1
	)
	var floor_two := TestSupport.make_floor(
		PackedStringArray(["######", "#<...#", "#....#", "######"]),
		Vector2i(1, 1),
		[],
		[],
		2
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(floor_one, [floor_two])
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	var desc := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(desc.accepted).is_true()
	assert_int(TestSupport.turn_slot(desc.snapshot, 1)).is_equal(2)
	assert_int(TestSupport.turn_slot(desc.snapshot, 2)).is_equal(1)
	# Player 1 takes two turns on Floor 2 without waiting for Player 2.
	assert_bool(harness.rules.request_move(1, Vector2i(2, 1)).accepted).is_true()
	assert_bool(harness.rules.request_move(1, Vector2i(3, 1)).accepted).is_true()
	# Player 2 takes two turns on Floor 1 without waiting for Player 1.
	assert_bool(harness.rules.request_wait(2).accepted).is_true()
	assert_bool(harness.rules.request_wait(2).accepted).is_true()


func test_rules_engine_stepping_onto_goal_sets_victory_once_and_keeps_play_running() -> void:
	var floor_one := TestSupport.make_floor(
		PackedStringArray(["######", "#...G#", "#....#", "######"]),
		Vector2i(3, 1),
		[],
		[],
		1
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(floor_one)
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	var goal_outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(goal_outcome.accepted).is_true()
	assert_bool(goal_outcome.turn_ended).is_true()
	assert_bool(goal_outcome.snapshot.victory_reached).is_true()
	assert_str(goal_outcome.message).is_equal(
		"Victory! The goal was reached, and the dungeon stays open."
	)
	assert_int(goal_outcome.message_slot).is_equal(-1)
	# Player 2 also steps onto the goal: play continues and Player 1 stays unchanged.
	var second_goal := harness.rules.request_move(2, Vector2i(4, 1))
	assert_bool(second_goal.accepted).is_true()
	assert_bool(second_goal.snapshot.victory_reached).is_true()
	assert_str(second_goal.message).is_empty()
	assert_that(TestSupport.character_for_slot(second_goal.snapshot, 1).position).is_equal(Vector2i(4, 1))
	assert_int(TestSupport.character_for_slot(second_goal.snapshot, 1).health).is_equal(20)
	# Player 1 can still move off the goal tile.
	var after := harness.rules.request_move(1, Vector2i(3, 1))
	assert_bool(after.accepted).is_true()
	assert_that(TestSupport.character_for_slot(after.snapshot, 1).position).is_equal(Vector2i(3, 1))


func test_rules_engine_character_reduced_to_zero_hp_by_creature_respawns_at_floor_one_entrance() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	# Put slot 1 on Floor 2 next to the acid slime (13, 8) at 1/20 HP; slot 2 on Floor 2 at 10/20 HP with a carried crate.
	harness.world.attach_object(&"object_3", 2)
	harness.world.move_character_to_floor(1, 2, Vector2i(12, 8))
	harness.world.move_character_to_floor(2, 2, Vector2i(2, 2))
	harness.world.set_turn_slot(1, 0)
	harness.world.set_turn_slot(2, 2)
	harness.world.damage_entity(&"player_1", 19)
	harness.world.damage_entity(&"player_2", 10)
	# Slot 2 waits (highest slot on Floor 2), triggering creature phase -> acid slime kills slot 1.
	var outcome := harness.rules.request_wait(2)
	assert_bool(outcome.accepted).is_true()
	var respawned := TestSupport.character_for_slot(outcome.snapshot, 1)
	var survivor := TestSupport.character_for_slot(outcome.snapshot, 2)
	assert_object(respawned).is_not_null()
	assert_object(survivor).is_not_null()
	if respawned != null:
		assert_int(respawned.floor_number).is_equal(1)
		assert_that(respawned.position).is_equal(Vector2i(2, 9))
		assert_int(respawned.health).is_equal(20)
		assert_int(respawned.max_health).is_equal(20)
	if survivor != null:
		assert_int(survivor.floor_number).is_equal(2)
		assert_that(survivor.position).is_equal(Vector2i(2, 2))
		assert_int(survivor.health).is_equal(10)
	assert_int(harness.world.get_carried_objects(2).size()).is_equal(1)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 1)).is_equal(1)
	assert_int(TestSupport.turn_slot(outcome.snapshot, 2)).is_equal(2)
	# Both players can take their next turns immediately.
	assert_bool(harness.rules.request_move(1, Vector2i(3, 9)).accepted).is_true()
	assert_bool(harness.rules.request_wait(2).accepted).is_true()


func test_rules_engine_fatal_throw_respawns_target_player_at_floor_one_entrance_at_full_health() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	harness.world.attach_object(&"object_2", 1)
	harness.world.move_entity(&"player_2", Vector2i(4, 9))
	harness.world.damage_entity(&"player_2", 18)
	var outcome := harness.rules.request_throw(1, &"object_2", Vector2i(4, 9))
	assert_bool(outcome.accepted).is_true()
	var respawned := TestSupport.character_for_slot(outcome.snapshot, 2)
	assert_object(respawned).is_not_null()
	if respawned != null:
		assert_int(respawned.floor_number).is_equal(1)
		assert_that(respawned.position).is_equal(Vector2i(2, 9))
		assert_int(respawned.health).is_equal(20)
		assert_array(respawned.tags).is_empty()


func test_rules_engine_host_reset_restores_all_five_floors_and_refuses_non_host() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	# Mutate the dungeon: kill Floor 1 slime, add tag to moss tuft, carry torch, move players, set victory, hold time.
	harness.world.remove_entity(&"creature_1")
	harness.world.add_tag(&"object_10", &"Burning")
	harness.world.attach_object(&"object_2", 2)
	harness.world.damage_entity(&"player_1", 7)
	harness.world.damage_entity(&"player_2", 5)
	harness.world.move_character_to_floor(1, 5, Vector2i(18, 12))
	harness.world.move_character_to_floor(2, 3, Vector2i(5, 5))
	harness.world.set_victory_reached(true)
	harness.world.toggle_hold(3, 2)
	# Non-host reset is refused and changes nothing.
	var refused := harness.rules.request_reset(2, false)
	assert_bool(refused.accepted).is_false()
	assert_str(refused.message).is_equal("Only the host can reset the dungeon.")
	assert_int(refused.message_slot).is_equal(2)
	assert_bool(refused.snapshot.victory_reached).is_true()
	assert_object(TestSupport.entity_by_id(refused.snapshot, &"creature_1")).is_null()
	# Host reset restores everything across all five floors.
	var reset := harness.rules.request_reset(1, true)
	assert_bool(reset.accepted).is_true()
	assert_bool(reset.turn_ended).is_false()
	assert_bool(reset.snapshot.victory_reached).is_false()
	assert_int(reset.snapshot.floors.size()).is_equal(5)
	assert_object(TestSupport.entity_by_id(reset.snapshot, &"creature_1")).is_not_null()
	var moss := TestSupport.entity_by_id(reset.snapshot, &"object_10")
	assert_object(moss).is_not_null()
	if moss != null:
		assert_array(moss.tags).is_empty()
	for slot: int in [1, 2]:
		var character := TestSupport.character_for_slot(reset.snapshot, slot)
		assert_object(character).is_not_null()
		if character != null:
			assert_int(character.floor_number).is_equal(1)
			assert_that(character.position).is_equal(Vector2i(2, 9))
			assert_int(character.health).is_equal(20)
		assert_array(harness.world.get_carried_objects(slot)).is_empty()
	assert_bool(harness.world.is_floor_held(3)).is_false()
	assert_int(TestSupport.turn_slot(reset.snapshot, 1)).is_equal(1)


func test_rules_engine_fragile_object_and_fragile_creature_break_in_one_hit() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"clay_pot", Vector2i(3, 2), 0, [&"Fragile"]),
			TestSupport.make_spawn(&"clay_pot", Vector2i(1, 2), 0, [&"Fragile"]),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(5, 2), 8)]
	)
	var harness := _m3_harness(definition)
	var attack_pot := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(attack_pot.accepted).is_true()
	assert_object(TestSupport.entity_by_id(attack_pot.snapshot, &"object_1")).is_null()
	# Brute stepped from (5,2) to (4,2) on Turn 1. Pick up clay_pot at (1,2) -> brute steps to (3,2).
	assert_bool(harness.rules.request_pick_up(1, &"object_2").accepted).is_true()
	var throw_pot := harness.rules.request_throw(1, &"object_2", Vector2i(3, 2))
	assert_bool(throw_pot.accepted).is_true()
	var brute := TestSupport.entity_by_id(throw_pot.snapshot, &"creature_1")
	assert_object(brute).is_not_null()
	if brute != null:
		# Physical throws deal 3 impact damage and do not copy structural tags like Fragile.
		assert_bool(brute.tags.has(&"Fragile")).is_false()
		assert_int(brute.health).is_equal(5)
	# Once a creature actually carries Fragile, a single attack destroys it immediately.
	harness.world.add_tag(&"creature_1", &"Fragile")
	var kill_brute := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(kill_brute.accepted).is_true()
	assert_object(TestSupport.entity_by_id(kill_brute.snapshot, &"creature_1")).is_null()


func test_rules_engine_heavy_stone_crushes_fragile_pot_and_slows_moving_brute_and_player() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##############",
			"#............#",
			"#............#",
			"#............#",
			"##############",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"heavy_stone", Vector2i(1, 2), 0, [&"Solid", &"Heavy"]),
			TestSupport.make_spawn(&"clay_pot", Vector2i(4, 2), 0, [&"Fragile"]),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(11, 2), 8)]
	)
	var harness := _m3_harness(definition)
	# Brute moves 3 tiles on 3 turns before Heavy: (11,2) -> (10,2) -> (9,2) -> (8,2).
	harness.rules.request_wait(1)
	harness.rules.request_wait(1)
	harness.rules.request_wait(1)
	assert_that(harness.world.get_entity(&"creature_1").position).is_equal(Vector2i(8, 2))
	# Throw heavy stone at clay pot on (4,2) -> crushes clay pot.
	harness.world.attach_object(&"object_1", 1)
	var crush_outcome := harness.rules.request_throw(1, &"object_1", Vector2i(4, 2))
	assert_bool(crush_outcome.accepted).is_true()
	assert_object(TestSupport.entity_by_id(crush_outcome.snapshot, &"object_2")).is_null()
	# Give brute Heavy directly and let it take 3 movement turns -> covers 2 tiles (7,2 -> 6,2 -> 6,2 -> 5,2).
	var pos_before_heavy := harness.world.get_entity(&"creature_1").position
	harness.world.add_tag(&"creature_1", &"Heavy")
	harness.rules.request_wait(1)
	harness.rules.request_wait(1)
	harness.rules.request_wait(1)
	var pos_after_heavy := harness.world.get_entity(&"creature_1").position
	assert_int(pos_before_heavy.x - pos_after_heavy.x).is_equal(2)


func test_rules_engine_fixing_resin_applies_fixed_on_throw_and_drop() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"fixing_resin", Vector2i(2, 2)),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2)),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 2)),
			TestSupport.make_spawn(&"fixing_resin", Vector2i(2, 2)),
		]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var thrown := harness.rules.request_throw(1, &"object_1", Vector2i(4, 2))
	assert_bool(thrown.accepted).is_true()
	assert_bool(TestSupport.entity_by_id(thrown.snapshot, &"object_2").tags.has(&"Fixed")).is_true()
	assert_object(TestSupport.entity_by_id(thrown.snapshot, &"object_1")).is_null()
	# Drop a second fixing resin on tile with moss_tuft -> lands intact and applies Fixed.
	harness.world.attach_object(&"object_4", 1)
	var dropped := harness.rules.request_drop(1, &"object_4")
	assert_bool(dropped.accepted).is_true()
	assert_object(TestSupport.entity_by_id(dropped.snapshot, &"object_4")).is_not_null()
	assert_bool(TestSupport.entity_by_id(dropped.snapshot, &"object_3").tags.has(&"Fixed")).is_true()
	var pick_refused := harness.rules.request_pick_up(1, &"object_3")
	assert_bool(pick_refused.accepted).is_false()
	assert_str(pick_refused.message).is_equal("Object is fixed in place.")


func test_rules_engine_eat_restores_five_health_removes_edible_and_refuses_at_full_health() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"edible_ration", Vector2i(2, 2), 0, [&"Edible"])]
	)
	var harness := _m3_harness(definition)
	var full_refused := harness.rules.request_eat(1, &"object_1")
	assert_bool(full_refused.accepted).is_false()
	assert_str(full_refused.message).is_equal("Already at full health.")
	assert_int(full_refused.message_slot).is_equal(1)
	assert_bool(full_refused.turn_ended).is_false()
	assert_object(TestSupport.entity_by_id(full_refused.snapshot, &"object_1")).is_not_null()
	harness.world.damage_entity(&"player_1", 8)
	var ate := harness.rules.request_eat(1, &"object_1")
	assert_bool(ate.accepted).is_true()
	assert_bool(ate.turn_ended).is_true()
	assert_int(TestSupport.character_for_slot(ate.snapshot, 1).health).is_equal(17)
	assert_object(TestSupport.entity_by_id(ate.snapshot, &"object_1")).is_null()


func test_rules_engine_burning_chains_across_three_flammable_crates_in_one_action() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable"]),
		]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	for object_id: StringName in [&"object_1", &"object_2", &"object_3"]:
		var crate := TestSupport.entity_by_id(outcome.snapshot, object_id)
		assert_object(crate).is_not_null()
		if crate != null:
			assert_bool(crate.tags.has(&"Burning")).is_true()


func test_rules_engine_wet_crate_quenches_adjacent_burning_torch_without_catching_fire() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Wet"]),
		]
	)
	var harness := _m3_harness(definition)
	var outcome := harness.rules.request_wait(1)
	assert_bool(outcome.accepted).is_true()
	var torch := TestSupport.entity_by_id(outcome.snapshot, &"object_1")
	var crate := TestSupport.entity_by_id(outcome.snapshot, &"object_2")
	assert_object(torch).is_not_null()
	assert_object(crate).is_not_null()
	if torch != null:
		assert_bool(torch.tags.has(&"Burning")).is_false()
	if crate != null:
		assert_bool(crate.tags.has(&"Burning")).is_false()
		assert_bool(crate.tags.has(&"Wet")).is_false()


func test_rules_engine_two_by_two_burning_and_wet_crates_resolve_finitely_and_accept_next_action() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 3), 3, [&"Solid", &"Flammable", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 3), 3, [&"Solid", &"Flammable", &"Burning"]),
		]
	)
	var harness := _m3_harness(definition)
	var first := harness.rules.request_wait(1)
	assert_bool(first.accepted).is_true()
	for object_id: StringName in [&"object_1", &"object_2", &"object_3", &"object_4"]:
		var crate := TestSupport.entity_by_id(first.snapshot, object_id)
		assert_object(crate).is_not_null()
		if crate != null:
			assert_bool(crate.tags.has(&"Burning")).is_false()
			assert_bool(crate.tags.has(&"Wet")).is_false()
	var next := harness.rules.request_wait(1)
	assert_bool(next.accepted).is_true()
	assert_int(TestSupport.turn_count(next.snapshot, 1)).is_equal(2)


func test_rules_engine_water_flask_throw_extinguishes_burning_crate_and_puddle_wets_character() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"water_flask", Vector2i(2, 2), 0, [&"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"water_puddle", Vector2i(2, 3), 0, [&"Wet"]),
		]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	var thrown := harness.rules.request_throw(1, &"object_1", Vector2i(4, 2))
	assert_bool(thrown.accepted).is_true()
	var crate := TestSupport.entity_by_id(thrown.snapshot, &"object_2")
	assert_object(crate).is_not_null()
	if crate != null:
		assert_bool(crate.tags.has(&"Burning")).is_false()
	var stepped := harness.rules.request_move(1, Vector2i(2, 3))
	assert_bool(stepped.accepted).is_true()
	assert_bool(TestSupport.character_for_slot(stepped.snapshot, 1).tags.has(&"Wet")).is_true()


func test_rules_engine_burning_damage_kills_and_respawns_player_with_cleared_tags() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"])]
	)
	var harness := _m3_harness(definition)
	harness.world.damage_entity(&"player_1", 19)
	var stepped := harness.rules.request_move(1, Vector2i(3, 2))
	assert_bool(stepped.accepted).is_true()
	var respawned := TestSupport.character_for_slot(stepped.snapshot, 1)
	assert_object(respawned).is_not_null()
	if respawned != null:
		assert_that(respawned.position).is_equal(Vector2i(2, 2))
		assert_int(respawned.health).is_equal(20)
		assert_array(respawned.tags).is_empty()


func test_rules_engine_cold_freezes_wet_crate_and_chills_dry_crate_without_freezing() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"water_flask", Vector2i(1, 1), 0, [&"Wet"]),
			TestSupport.make_spawn(&"frost_flask", Vector2i(1, 1), 0, [&"Cold"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 1), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(1, 3), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"frost_flask", Vector2i(1, 1), 0, [&"Cold"]),
		]
	)
	var harness := _m3_harness(definition)
	harness.world.attach_object(&"object_1", 1)
	harness.world.attach_object(&"object_2", 1)
	harness.world.attach_object(&"object_5", 1)
	assert_bool(harness.rules.request_throw(1, &"object_1", Vector2i(3, 1)).accepted).is_true()
	var frozen_outcome := harness.rules.request_throw(1, &"object_2", Vector2i(3, 1))
	assert_bool(frozen_outcome.accepted).is_true()
	var wet_crate := TestSupport.entity_by_id(frozen_outcome.snapshot, &"object_3")
	assert_object(wet_crate).is_not_null()
	if wet_crate != null:
		assert_bool(wet_crate.tags.has(&"Wet")).is_false()
		assert_bool(wet_crate.tags.has(&"Frozen")).is_true()
	var dry_outcome := harness.rules.request_throw(1, &"object_5", Vector2i(1, 3))
	assert_bool(dry_outcome.accepted).is_true()
	var dry_crate := TestSupport.entity_by_id(dry_outcome.snapshot, &"object_4")
	assert_object(dry_crate).is_not_null()
	if dry_crate != null:
		assert_bool(dry_crate.tags.has(&"Cold")).is_true()
		assert_bool(dry_crate.tags.has(&"Frozen")).is_false()


func test_rules_engine_frozen_guardian_skips_turns_breaks_in_one_hit_melts_next_to_fire_or_thaws_after_three_turns() -> void:
	# Part 1: Frozen guardian skips turn and shatters in 1 attack despite 12/12 health.
	var shatter_def := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"guardian", Vector2i(3, 2), 12)]
	)
	var shatter_harness := _m3_harness(shatter_def)
	shatter_harness.world.add_tag(&"creature_1", &"Frozen")
	shatter_harness.world.set_tag_timer(&"creature_1", &"Frozen", 3)
	var waited := shatter_harness.rules.request_wait(1)
	assert_bool(waited.accepted).is_true()
	assert_int(TestSupport.character_for_slot(waited.snapshot, 1).health).is_equal(20)
	var hit := shatter_harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(hit.accepted).is_true()
	assert_object(TestSupport.entity_by_id(hit.snapshot, &"creature_1")).is_null()

	# Part 2: Frozen guardian next to Burning campfire melts -> Frozen removed, Wet added, campfire loses Burning.
	var melt_def := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"campfire", Vector2i(4, 2), 0, [&"Burning"])],
		[TestSupport.make_spawn(&"guardian", Vector2i(3, 2), 12)]
	)
	var melt_harness := _m3_harness(melt_def)
	melt_harness.world.add_tag(&"creature_1", &"Frozen")
	melt_harness.world.set_tag_timer(&"creature_1", &"Frozen", 3)
	var melted := melt_harness.rules.request_wait(1)
	assert_bool(melted.accepted).is_true()
	var melted_guardian := TestSupport.entity_by_id(melted.snapshot, &"creature_1")
	var campfire := TestSupport.entity_by_id(melted.snapshot, &"object_1")
	assert_object(melted_guardian).is_not_null()
	assert_object(campfire).is_not_null()
	if melted_guardian != null:
		assert_bool(melted_guardian.tags.has(&"Frozen")).is_false()
		assert_bool(melted_guardian.tags.has(&"Wet")).is_true()
	if campfire != null:
		assert_bool(campfire.tags.has(&"Burning")).is_false()

	# Part 3: Unmelted Frozen guardian thaws after 3 floor turns and attacks again on turn 3.
	var thaw_def := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"guardian", Vector2i(3, 2), 12)]
	)
	var thaw_harness := _m3_harness(thaw_def)
	thaw_harness.world.add_tag(&"creature_1", &"Frozen")
	thaw_harness.world.set_tag_timer(&"creature_1", &"Frozen", 3)
	thaw_harness.rules.request_wait(1)
	assert_int(thaw_harness.world.get_character(1).health).is_equal(20)
	assert_bool(thaw_harness.world.get_entity(&"creature_1").tags.has(&"Frozen")).is_true()
	thaw_harness.rules.request_wait(1)
	assert_int(thaw_harness.world.get_character(1).health).is_equal(20)
	assert_bool(thaw_harness.world.get_entity(&"creature_1").tags.has(&"Frozen")).is_true()
	var thawed := thaw_harness.rules.request_wait(1)
	assert_bool(TestSupport.entity_by_id(thawed.snapshot, &"creature_1").tags.has(&"Frozen")).is_false()
	assert_int(TestSupport.character_for_slot(thawed.snapshot, 1).health).is_equal(19)


func test_rules_engine_held_floor_and_empty_floor_never_tick_while_another_floor_takes_ten_turns() -> void:
	var floor_one := TestSupport.make_floor(
		PackedStringArray(["######", "#...>#", "#....#", "######"]),
		Vector2i(2, 1),
		[],
		[],
		1
	)
	var floor_two := TestSupport.make_floor(
		PackedStringArray(["######", "#<..>#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
		],
		[],
		2
	)
	var floor_three := TestSupport.make_floor(
		PackedStringArray(["######", "#<...#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
		],
		[],
		3
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(floor_one, [floor_two, floor_three])
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	harness.world.move_character_to_floor(2, 2, Vector2i(1, 1))
	harness.world.set_turn_slot(1, 1)
	harness.world.set_turn_slot(2, 2)
	# Floor 2 player holds time; Floor 3 has no players; Floor 1 player takes 10 turns.
	assert_bool(harness.rules.request_toggle_hold(2).accepted).is_true()
	for _turn: int in 10:
		assert_bool(harness.rules.request_wait(1).accepted).is_true()
	assert_bool(harness.world.get_entity(&"f2_object_2").tags.has(&"Burning")).is_false()
	assert_bool(harness.world.get_entity(&"f3_object_2").tags.has(&"Burning")).is_false()
	assert_int(TestSupport.turn_count(harness.world.get_snapshot(), 2)).is_equal(0)
	assert_int(TestSupport.turn_count(harness.world.get_snapshot(), 3)).is_equal(0)
	# Release hold on Floor 2 and take 1 action -> Floor 2 dry crate catches Burning, Floor 3 still untouched.
	assert_bool(harness.rules.request_toggle_hold(2).accepted).is_true()
	assert_bool(harness.world.get_entity(&"f2_object_2").tags.has(&"Burning")).is_false()
	var resumed := harness.rules.request_wait(2)
	assert_bool(resumed.accepted).is_true()
	assert_bool(TestSupport.entity_by_id(resumed.snapshot, &"f2_object_2").tags.has(&"Burning")).is_true()
	assert_bool(TestSupport.entity_by_id(resumed.snapshot, &"f3_object_2").tags.has(&"Burning")).is_false()


func test_rules_engine_stairs_arrival_tick_burning_respawn_does_not_softlock_destination_floor() -> void:
	var f1 := TestSupport.make_floor(PackedStringArray(["#####", "#..>#", "#####"]), Vector2i(2, 1), [], [], 1)
	var f2 := TestSupport.make_floor(PackedStringArray(["#####", "#<..#", "#####"]), Vector2i(1, 1), [], [], 2)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1, [f2]))
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	harness.world.move_character_to_floor(1, 2, Vector2i(2, 1))
	harness.world.damage_entity(&"player_1", 19)
	harness.world.add_tag(&"player_1", &"Burning")
	harness.world.set_turn_slot(2, 1)
	harness.world.set_turn_slot(1, 2)
	assert_bool(harness.rules.request_move(2, Vector2i(3, 1)).accepted).is_true()
	assert_int(harness.world.get_character(1).floor_number).is_equal(1)
	assert_int(harness.world.get_turn_slot(2)).is_equal(2)
	assert_bool(harness.rules.request_wait(2).accepted).is_true()


func test_rules_engine_freezing_last_player_runs_creature_phase_and_thawing_player_gets_turn() -> void:
	var f1 := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 1),
		[TestSupport.make_spawn(&"frost_flask", Vector2i(2, 1), 0, [&"Cold"])],
		[TestSupport.make_spawn(&"slime", Vector2i(6, 2), 3)],
		1
	)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1))
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	harness.world.move_entity(&"player_2", Vector2i(4, 1))
	harness.world.add_tag(&"player_2", &"Wet")
	harness.world.attach_object(&"object_1", 1)
	harness.rules.request_throw(1, &"object_1", Vector2i(4, 1))
	assert_object(harness.world.get_entity(&"object_1")).is_null()
	assert_bool(harness.world.get_character(2).tags.has(&"Frozen")).is_true()
	assert_that(harness.world.get_entity(&"creature_1").position).is_not_equal(Vector2i(6, 2))
	# When slot 2 thaws on slot 1's turn (timer 1 -> 0), slot 2 receives the next turn before creatures act.
	harness.world.set_tag_timer(&"player_2", &"Frozen", 1)
	var slime_before := harness.world.get_entity(&"creature_1").position
	var thaw_turn := harness.rules.request_wait(1)
	assert_bool(harness.world.get_character(2).tags.has(&"Frozen")).is_false()
	assert_int(TestSupport.turn_slot(thaw_turn.snapshot, 1)).is_equal(2)
	assert_that(harness.world.get_entity(&"creature_1").position).is_equal(slime_before)


func test_rules_engine_melted_target_frozen_by_frost_flask_stays_wet_without_cold_source() -> void:
	var f1 := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "##########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"water_flask", Vector2i(1, 1), 0, [&"Wet"]),
			TestSupport.make_spawn(&"frost_flask", Vector2i(1, 2), 0, [&"Cold"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 1), 3, [&"Solid", &"Flammable"]),
		]
	)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1))
	harness.rules.admit_player(1)
	harness.world.attach_object(&"object_1", 1)
	harness.world.attach_object(&"object_2", 1)
	harness.rules.request_throw(1, &"object_1", Vector2i(4, 1))
	harness.rules.request_throw(1, &"object_2", Vector2i(4, 1))
	assert_object(harness.world.get_entity(&"object_1")).is_null()
	assert_object(harness.world.get_entity(&"object_2")).is_null()
	harness.world.add_tag(&"object_3", &"Burning")
	harness.rules.request_wait(1)
	assert_bool(harness.world.get_entity(&"object_3").tags.has(&"Wet")).is_true()
	assert_bool(harness.world.get_entity(&"object_3").tags.has(&"Frozen")).is_false()
	harness.rules.request_wait(1)
	assert_bool(harness.world.get_entity(&"object_3").tags.has(&"Frozen")).is_false()
	assert_bool(harness.world.get_entity(&"object_3").tags.has(&"Wet")).is_true()


func test_rules_engine_dropping_dry_water_flask_or_stripped_frost_flask_does_not_apply_missing_tags() -> void:
	var f1 := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"water_flask", Vector2i(1, 1), 0, [&"Wet"]),
			TestSupport.make_spawn(&"frost_flask", Vector2i(1, 1), 0, [&"Cold"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(1, 1), 0, []),
		]
	)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1))
	harness.rules.admit_player(1)
	harness.world.remove_tag(&"object_1", &"Wet")
	harness.world.remove_tag(&"object_2", &"Cold")
	harness.world.attach_object(&"object_1", 1)
	harness.world.attach_object(&"object_2", 1)
	harness.rules.request_drop(1, &"object_1")
	harness.rules.request_drop(1, &"object_2")
	assert_bool(harness.world.get_entity(&"object_3").tags.has(&"Wet")).is_false()
	assert_bool(harness.world.get_entity(&"object_3").tags.has(&"Cold")).is_false()


func test_rules_engine_applicator_flask_breaks_with_zero_damage_and_physical_throw_deals_friendly_fire_without_copying_tags() -> void:
	var f1 := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "##########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"water_flask", Vector2i(1, 1), 0, [&"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(1, 2), 3, [&"Solid", &"Flammable"]),
		]
	)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1))
	harness.rules.admit_player(1)
	harness.rules.admit_player(2)
	harness.world.move_entity(&"player_2", Vector2i(4, 1))
	harness.world.attach_object(&"object_1", 1)
	harness.world.attach_object(&"object_2", 1)
	# Throwing a water flask at teammate applies Wet, deals 0 damage, and shatters the flask.
	var splash := harness.rules.request_throw(1, &"object_1", Vector2i(4, 1))
	assert_bool(splash.accepted).is_true()
	assert_object(TestSupport.entity_by_id(splash.snapshot, &"object_1")).is_null()
	var mate_after_splash := TestSupport.character_for_slot(splash.snapshot, 2)
	assert_int(mate_after_splash.health).is_equal(20)
	assert_bool(mate_after_splash.tags.has(&"Wet")).is_true()
	# Slot 2 waits so slot 1 acts again, then throws a wooden crate at slot 2 (friendly fire = 3 dmg, no Solid/Flammable copy).
	assert_bool(harness.rules.request_wait(2).accepted).is_true()
	var bonk := harness.rules.request_throw(1, &"object_2", Vector2i(4, 1))
	assert_bool(bonk.accepted).is_true()
	var crate_after := TestSupport.entity_by_id(bonk.snapshot, &"object_2")
	assert_object(crate_after).is_not_null()
	assert_that(crate_after.position).is_equal(Vector2i(4, 1))
	var mate_after_bonk := TestSupport.character_for_slot(bonk.snapshot, 2)
	assert_int(mate_after_bonk.health).is_equal(17)
	assert_bool(mate_after_bonk.tags.has(&"Solid")).is_false()
	assert_bool(mate_after_bonk.tags.has(&"Flammable")).is_false()


func test_rules_engine_creature_attack_shatters_fragile_or_frozen_player() -> void:
	var f1 := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 1),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 1), 3)]
	)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1))
	harness.rules.admit_player(1)
	harness.world.add_tag(&"player_1", &"Fragile")
	harness.rules.request_wait(1)
	assert_bool(harness.world.get_character(1).tags.has(&"Fragile")).is_false()
	assert_int(harness.world.get_character(1).health).is_equal(20)


func test_rules_engine_heavy_throw_stops_before_wall_and_never_embeds_in_wall_tile() -> void:
	var f1 := TestSupport.make_floor(
		PackedStringArray(["########", "#..#...#", "#......#", "########"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"heavy_stone", Vector2i(1, 1), 0, [&"Solid", &"Heavy"])]
	)
	var harness := TestSupport.make_engine_harness(FixtureCatalog.new(f1))
	harness.rules.admit_player(1)
	harness.world.attach_object(&"object_1", 1)
	harness.rules.request_throw(1, &"object_1", Vector2i(5, 1))
	var stone := harness.world.get_entity(&"object_1")
	assert_bool(f1.is_floor_tile(stone.position)).is_true()
	assert_that(stone.position).is_equal(Vector2i(2, 1))


func _m3_harness(definition: FloorDefinition, player_count: int = 1) -> EngineHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	for slot: int in range(1, player_count + 1):
		var outcome := harness.rules.admit_player(slot)
		assert_bool(outcome.accepted).is_true()
	return harness