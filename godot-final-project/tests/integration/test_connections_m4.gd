extends GdUnitTestSuite


func test_CON_1_and_CON_5_rules_engine_and_game_view_share_five_floor_catalog_pairings() -> void:
	var catalog := DungeonCatalog.new()
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	harness.host_world.move_entity(&"player_1", Vector2i(13, 10))
	view.handle_map_click(_tile_center(Vector2i(14, 10)))
	assert_int(view.get_render_state().floor.number).is_equal(2)
	assert_that(view.get_render_state().floor.size).is_equal(Vector2i(18, 12))
	assert_str(view.get_floor_status_text()).is_equal("Floor 2/5")


func test_CON_2_and_CON_3_victory_flag_persists_in_world_state_and_replicates_to_clients() -> void:
	var catalog := DungeonCatalog.new()
	var harness := MultiPeerHarness.new(catalog)
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.host_world.move_character_to_floor(1, 5, Vector2i(17, 12))
	harness.host_world.set_turn_slot(1, 2)
	harness.host_world.set_turn_slot(5, 1)
	host_view.handle_wait_pressed()
	harness.pump()
	host_view.handle_map_click(_tile_center(Vector2i(18, 12)))
	harness.pump()
	assert_bool(harness.host_world.is_victory_reached()).is_true()
	assert_bool(client_view.get_latest_snapshot().victory_reached).is_true()


func test_CON_4_network_session_stamps_host_status_for_reset_and_replicates_clean_dungeon() -> void:
	var catalog := DungeonCatalog.new()
	var harness := MultiPeerHarness.new(catalog)
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.host_world.move_character_to_floor(2, 4, Vector2i(5, 5))
	harness.host_world.set_victory_reached(true)
	client.network.send_reset()
	harness.pump()
	assert_str(client_view.get_message()).is_equal("Only the host can reset the dungeon.")
	assert_bool(harness.host_world.is_victory_reached()).is_true()
	host_view.handle_reset_pressed()
	host_view.handle_confirm_reset_pressed()
	harness.pump()
	assert_bool(harness.host_world.is_victory_reached()).is_false()
	assert_int(client_view.get_local_character().floor_number).is_equal(1)
	assert_that(client_view.get_local_character().position).is_equal(Vector2i(2, 9))
	assert_str(client_view.get_floor_status_text()).is_equal("Floor 1/5")


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
