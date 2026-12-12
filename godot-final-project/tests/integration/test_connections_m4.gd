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


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
