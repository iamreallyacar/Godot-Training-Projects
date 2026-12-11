extends GdUnitTestSuite


func test_REQ_1_2_second_player_joins_sees_both_characters_and_both_take_turns() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	assert_that(client_view.get_screen()).is_equal(GameView.Screen.SESSION)
	var host_snapshot := host_view.get_latest_snapshot()
	var client_snapshot := client_view.get_latest_snapshot()
	assert_object(host_snapshot).is_not_null()
	assert_object(client_snapshot).is_not_null()
	if host_snapshot == null or client_snapshot == null:
		return
	assert_int(
		TestSupport.entities_with_category(host_snapshot, EntityState.Category.CHARACTER).size()
	).is_equal(2)
	assert_int(
		TestSupport.entities_with_category(client_snapshot, EntityState.Category.CHARACTER).size()
	).is_equal(2)
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(2)
	client_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(1)


func test_REQ_1_3_fifth_player_is_told_the_session_is_full_and_the_four_players_are_unchanged() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client_views: Array[GameView] = []
	for _index: int in 4:
		var client := harness.make_client()
		var view := harness.attach_view(client)
		auto_free(view)
		client_views.append(view)
		view.join_session("")
	harness.pump()
	var fifth_view := client_views[3]
	assert_that(fifth_view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(fifth_view.get_message()).is_equal("Session is full (4/4 players).")
	var snapshot := host_view.get_latest_snapshot()
	assert_object(snapshot).is_not_null()
	if snapshot == null:
		return
	var characters := TestSupport.entities_with_category(snapshot, EntityState.Category.CHARACTER)
	assert_int(characters.size()).is_equal(4)
	for character: EntityState in characters:
		assert_that(character.position).is_equal(Vector2i(2, 9))
		assert_int(character.health).is_equal(20)


func test_REQ_9_1_completed_action_prevents_another_action_until_the_next_turn() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(2)
	host_view.handle_wait_pressed()
	harness.pump()
	assert_str(host_view.get_message()).is_equal("Not your turn.")
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(2)
	client_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(1)
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_count(host_view.get_latest_snapshot(), 1)).is_equal(3)


func test_REQ_11_1_leaving_player_is_removed_and_remaining_players_keep_state_and_turns() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var first_client := harness.make_client()
	var first_view := harness.attach_view(first_client)
	auto_free(first_view)
	first_view.join_session("")
	var second_client := harness.make_client()
	var second_view := harness.attach_view(second_client)
	auto_free(second_view)
	second_view.join_session("")
	harness.pump()
	host_view.handle_wait_pressed()
	harness.pump()
	first_view.handle_wait_pressed()
	harness.pump()
	second_view.handle_map_click(_tile_center(Vector2i(5, 9)))
	harness.pump()
	var moved_character := TestSupport.character_for_slot(host_view.get_latest_snapshot(), 3)
	assert_object(moved_character).is_not_null()
	if moved_character != null:
		assert_that(moved_character.position).is_equal(Vector2i(3, 9))
	first_view.leave_session()
	harness.pump()
	var snapshot := host_view.get_latest_snapshot()
	assert_object(TestSupport.character_for_slot(snapshot, 2)).is_null()
	var remaining := TestSupport.character_for_slot(snapshot, 3)
	assert_object(remaining).is_not_null()
	if remaining != null:
		assert_that(remaining.position).is_equal(Vector2i(3, 9))
		assert_int(remaining.health).is_equal(20)
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(3)
	second_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(1)


func test_REQ_11_2_dropped_player_is_removed_and_remaining_players_keep_taking_turns() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.clock.advance_msec(2000)
	host_view.poll_session()
	var snapshot := host_view.get_latest_snapshot()
	assert_object(TestSupport.character_for_slot(snapshot, 2)).is_null()
	assert_object(TestSupport.character_for_slot(snapshot, 1)).is_not_null()
	host_view.handle_wait_pressed()
	assert_int(TestSupport.turn_count(host_view.get_latest_snapshot(), 1)).is_equal(1)


func test_REQ_11_3_host_leaving_returns_every_remaining_player_to_the_start_and_tells_them() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client_views: Array[GameView] = []
	for _index: int in 2:
		var client := harness.make_client()
		var view := harness.attach_view(client)
		auto_free(view)
		client_views.append(view)
		view.join_session("")
	harness.pump()
	host_view.leave_session()
	harness.pump()
	for view: GameView in client_views:
		assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
		assert_str(view.get_message()).is_equal("Session ended by host.")
		assert_object(view.get_latest_snapshot()).is_null()


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
