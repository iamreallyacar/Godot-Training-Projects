extends GdUnitTestSuite


func test_CON_1_rules_engine_spawns_a_second_joiner_at_the_floor_one_entrance() -> void:
	var definition := TestSupport.open_room(8, 6, Vector2i(3, 2))
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	var host_result := harness.host.network.host_session()
	assert_bool(host_result.ok).is_true()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	var character := TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(definition.entrance)
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)


func test_CON_2_rules_engine_turn_and_hold_changes_persist_in_world_state() -> void:
	var definition := TestSupport.open_room(8, 6, Vector2i(3, 2))
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	harness.host.network.host_session()
	var first_client := harness.make_client()
	first_client.network.join_session("")
	harness.pump()
	var second_client := harness.make_client()
	second_client.network.join_session("")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	assert_int(harness.host_world.get_turn_slot(1)).is_equal(2)
	first_client.network.send_toggle_hold()
	harness.pump()
	assert_bool(harness.host_world.is_floor_held(1)).is_true()
	var snapshot := harness.host_world.get_snapshot()
	assert_array(TestSupport.held_slots(snapshot, 1)).contains_exactly([2])
	assert_int(TestSupport.turn_slot(snapshot, 1)).is_equal(2)


func test_CON_3_game_view_host_join_hold_and_leave_receive_network_session_results() -> void:
	var catalog: DungeonCatalog = FixtureCatalog.new(TestSupport.open_room(8, 6, Vector2i(3, 2)))
	var harness := MultiPeerHarness.new(catalog)
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	assert_that(client_view.get_screen()).is_equal(GameView.Screen.SESSION)
	client_view.handle_hold_pressed()
	harness.pump()
	assert_bool(harness.host_world.is_floor_held(1)).is_true()
	client_view.leave_session()
	harness.pump()
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)).is_null()


func test_CON_4_network_session_delivers_a_client_intent_to_rules_engine_and_returns_the_outcome() -> void:
	var catalog: DungeonCatalog = FixtureCatalog.new(TestSupport.open_room(8, 6, Vector2i(1, 1)))
	var harness := MultiPeerHarness.new(catalog)
	harness.host.network.host_session()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	harness.clear_records()
	var sent := client.network.send_move(Vector2i(4, 1))
	assert_bool(sent).is_true()
	harness.pump()
	var character := TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))
	assert_int(TestSupport.turn_count(harness.host_world.get_snapshot(), 1)).is_equal(2)
	assert_bool(client.outcomes.is_empty()).is_false()


func test_CON_5_game_view_reads_the_floor_layout_for_the_join_screen_and_session_map() -> void:
	var definition := TestSupport.open_room(9, 7, Vector2i(4, 3))
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	harness.host.network.host_session()
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	var render_state := view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_same(definition)
	assert_that(view.get_tile_at(GameView.MAP_ORIGIN)).is_equal(Vector2i(0, 0))
	view.join_session("")
	harness.pump()
	var session_state := view.get_render_state()
	assert_object(session_state).is_not_null()
	if session_state == null:
		return
	assert_object(session_state.floor).is_same(definition)
	assert_object(session_state.snapshot).is_not_null()
