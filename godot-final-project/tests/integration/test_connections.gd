extends GdUnitTestSuite


func test_CON_1_rules_engine_seeds_floor_one_from_dungeon_catalog() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(4, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable"])]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	var outcome := harness.rules.admit_player(1)
	assert_bool(outcome.accepted).is_true()
	var snapshot := outcome.snapshot
	var floor := TestSupport.floor_of(snapshot, 1)
	assert_object(floor).is_not_null()
	if floor == null:
		return
	assert_int(floor.entities.size()).is_equal(2)
	var crate := TestSupport.entity_by_id(snapshot, &"object_1")
	assert_object(crate).is_not_null()
	if crate != null:
		assert_that(crate.kind).is_equal(&"wooden_crate")
		assert_that(crate.position).is_equal(Vector2i(2, 2))
		assert_array(crate.tags).contains_exactly([&"Solid", &"Flammable"])
	var character := TestSupport.character_for_slot(snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(definition.entrance)


func test_CON_2_rules_engine_move_and_wait_update_world_state_snapshot() -> void:
	var definition := TestSupport.open_room(7, 7, Vector2i(1, 1))
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	var move_outcome := harness.rules.request_move(1, Vector2i(4, 1))
	assert_bool(move_outcome.accepted).is_true()
	var stored_after_move := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(stored_after_move).is_not_null()
	if stored_after_move != null:
		assert_that(stored_after_move.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_count(harness.world.get_snapshot(), 1)).is_equal(1)
	var wait_outcome := harness.rules.request_wait(1)
	assert_bool(wait_outcome.accepted).is_true()
	var stored_after_wait := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(stored_after_wait).is_not_null()
	if stored_after_wait != null:
		assert_that(stored_after_wait.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_count(harness.world.get_snapshot(), 1)).is_equal(2)


func test_CON_3_game_view_host_and_move_receive_network_session_outcomes() -> void:
	var catalog: DungeonCatalog = FixtureCatalog.new(TestSupport.open_room(7, 7, Vector2i(1, 1)))
	var harness := TestSupport.make_session_harness(catalog)
	auto_free(harness.view)
	harness.view.host_session()
	assert_that(harness.network.get_role()).is_equal(NetworkSession.SessionRole.HOST)
	assert_that(harness.view.get_screen()).is_equal(GameView.Screen.SESSION)
	harness.view.handle_map_click(_tile_center(Vector2i(4, 1)))
	var character := harness.view.get_local_character()
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(1)


func test_CON_4_network_session_delivers_intents_to_rules_engine_and_queues_outcomes() -> void:
	var catalog: DungeonCatalog = FixtureCatalog.new(TestSupport.open_room(7, 7, Vector2i(1, 1)))
	var harness := TestSupport.make_engine_harness(catalog)
	var host_result := harness.network.host_session()
	assert_bool(host_result.ok).is_true()
	harness.network.poll_updates()
	var sent := harness.network.send_move(Vector2i(4, 1))
	assert_bool(sent).is_true()
	var updates := harness.network.poll_updates()
	assert_int(updates.size()).is_equal(1)
	if updates.is_empty():
		return
	var outcome := updates[0]
	assert_bool(outcome.accepted).is_true()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)
	var character := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))


func test_CON_5_game_view_reads_floor_layout_and_render_reference_from_catalog() -> void:
	var definition := TestSupport.open_room(9, 8, Vector2i(5, 4))
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_session_harness(catalog)
	auto_free(harness.view)
	var render_state := harness.view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_same(definition)
	assert_that(harness.view.get_tile_at(GameView.MAP_ORIGIN)).is_equal(Vector2i(0, 0))
	assert_that(
		harness.view.get_tile_at(GameView.MAP_ORIGIN + Vector2(9 * GameView.TILE_SIZE, 0))
	).is_equal(GameView.INVALID_TILE)


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
