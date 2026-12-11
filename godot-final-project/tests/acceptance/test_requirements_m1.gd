extends GdUnitTestSuite


func test_REQ_1_1_host_start_spawns_character_at_floor_one_entrance_full_health() -> void:
	var harness := _start_host(DungeonCatalog.new())
	assert_that(harness.view.get_screen()).is_equal(GameView.Screen.SESSION)
	var character := harness.view.get_local_character()
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(2, 9))
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)


func test_REQ_2_1_reachable_click_moves_one_tile_and_ends_turn() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var start_position := before.position
	harness.view.handle_map_click(_tile_center(Vector2i(5, 9)))
	var after := harness.view.get_local_character()
	assert_object(after).is_not_null()
	if after == null:
		return
	assert_that(after.position).is_equal(start_position + Vector2i(1, 0))
	assert_int(abs(after.position.x - start_position.x) + abs(after.position.y - start_position.y)).is_equal(1)
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(1)


func test_REQ_2_2_blocked_or_unreachable_click_leaves_character_in_place() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var start_position := before.position
	harness.view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(harness.view.get_message()).is_equal("No reachable path.")
	var after_wall := harness.view.get_local_character()
	assert_object(after_wall).is_not_null()
	if after_wall != null:
		assert_that(after_wall.position).is_equal(start_position)
	harness.view.handle_map_click(_tile_center(Vector2i(6, 5)))
	assert_str(harness.view.get_message()).is_equal("No reachable path.")
	var after_crate := harness.view.get_local_character()
	assert_object(after_crate).is_not_null()
	if after_crate != null:
		assert_that(after_crate.position).is_equal(start_position)
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(0)


func test_REQ_2_6_wait_passes_one_turn_keeps_tile_and_allows_next_action() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var start_position := before.position
	harness.view.handle_wait_pressed()
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(1)
	var after_wait := harness.view.get_local_character()
	assert_object(after_wait).is_not_null()
	if after_wait != null:
		assert_that(after_wait.position).is_equal(start_position)
	harness.view.handle_map_click(_tile_center(Vector2i(5, 9)))
	var after_move := harness.view.get_local_character()
	assert_object(after_move).is_not_null()
	if after_move != null:
		assert_that(after_move.position).is_equal(Vector2i(3, 9))


func test_REQ_22_2_floor_one_contains_required_starting_contents() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var render_state := harness.view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_not_null()
	assert_object(render_state.snapshot).is_not_null()
	if render_state.floor == null or render_state.snapshot == null:
		return
	var snapshot := render_state.snapshot
	var campfires := TestSupport.entities_of_kind(snapshot, &"campfire")
	var torches := TestSupport.entities_of_kind(snapshot, &"torch")
	assert_bool(campfires.is_empty() and torches.is_empty()).is_false()
	var fire_source_found := false
	for campfire: EntityState in campfires:
		if TestSupport.has_tag(campfire, &"Burning"):
			fire_source_found = true
	for torch: EntityState in torches:
		if TestSupport.has_tag(torch, &"Burning"):
			fire_source_found = true
	assert_bool(fire_source_found).is_true()
	assert_bool(TestSupport.entities_of_kind(snapshot, &"wooden_crate").is_empty()).is_false()
	assert_bool(TestSupport.entities_of_kind(snapshot, &"water_puddle").is_empty()).is_false()
	assert_bool(TestSupport.entities_of_kind(snapshot, &"edible_ration").is_empty()).is_false()
	assert_bool(TestSupport.entities_of_kind(snapshot, &"slime").is_empty()).is_false()
	assert_that(render_state.floor.tiles[10][14]).is_equal(">")
	assert_bool(render_state.floor.is_floor_tile(Vector2i(14, 10))).is_true()


func _start_host(catalog: DungeonCatalog) -> SessionHarness:
	var harness := TestSupport.make_session_harness(catalog)
	auto_free(harness.view)
	harness.view.host_session()
	return harness


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
