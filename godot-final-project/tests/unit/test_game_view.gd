extends GdUnitTestSuite

const MAIN_SCENE: PackedScene = preload("res://main.tscn")


func test_game_view_construction_reads_floor_one_layout_and_starts_on_title_with_no_snapshot() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	var render_state := view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_not_null()
	if render_state.floor != null:
		assert_that(render_state.floor.size).is_equal(Vector2i(16, 12))
		assert_that(render_state.floor.entrance).is_equal(Vector2i(2, 9))
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(view.get_latest_snapshot()).is_null()


func test_game_view_host_session_switches_to_session_screen_and_applies_spawn_outcome() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.SESSION)
	assert_object(view.get_latest_snapshot()).is_not_null()
	assert_object(view.get_local_character()).is_not_null()


func test_game_view_host_session_exposes_local_character_at_entrance_with_20_health() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	var character := view.get_local_character()
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(2, 9))
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)


func test_game_view_get_local_character_returns_host_character_after_hosting_and_null_before() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	assert_object(view.get_local_character()).is_null()
	view.host_session()
	var character := view.get_local_character()
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.id).is_equal(&"player_1")
		assert_int(character.owner_slot).is_equal(1)


func test_game_view_get_tile_at_maps_map_origin_to_wall_tile_zero_zero() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	assert_that(view.get_tile_at(GameView.MAP_ORIGIN)).is_equal(Vector2i(0, 0))


func test_game_view_get_tile_at_returns_invalid_tile_for_positions_outside_map() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	assert_that(view.get_tile_at(GameView.MAP_ORIGIN - Vector2(1, 0))).is_equal(GameView.INVALID_TILE)
	assert_that(view.get_tile_at(GameView.MAP_ORIGIN - Vector2(0, 1))).is_equal(GameView.INVALID_TILE)
	assert_that(
		view.get_tile_at(GameView.MAP_ORIGIN + Vector2(16 * GameView.TILE_SIZE, 0))
	).is_equal(GameView.INVALID_TILE)
	assert_that(
		view.get_tile_at(GameView.MAP_ORIGIN + Vector2(0, 12 * GameView.TILE_SIZE))
	).is_equal(GameView.INVALID_TILE)


func test_game_view_handle_map_click_on_reachable_tile_sends_move_applies_outcome_clears_message_and_leaves_other_entities() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(view.get_message()).is_equal("No reachable path.")
	view.handle_map_click(_tile_center(Vector2i(5, 9)))
	assert_str(view.get_message()).is_empty()
	var character := view.get_local_character()
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(3, 9))
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)
	var torch := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_2")
	var crate := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_3")
	assert_object(torch).is_not_null()
	assert_object(crate).is_not_null()
	if torch != null:
		assert_that(torch.position).is_equal(Vector2i(3, 9))
	if crate != null:
		assert_that(crate.position).is_equal(Vector2i(6, 5))
		assert_int(crate.health).is_equal(3)


func test_game_view_handle_map_click_outside_map_sends_no_intent_and_leaves_character_in_place() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	assert_array(harness.network.poll_updates()).is_empty()
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	view.handle_map_click(GameView.MAP_ORIGIN - Vector2(10, 10))
	assert_array(harness.network.poll_updates()).is_empty()
	assert_str(view.get_message()).is_empty()
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_game_view_map_click_before_hosting_sends_no_intent_and_keeps_title_screen() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.handle_map_click(_tile_center(Vector2i(2, 9)))
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(view.get_latest_snapshot()).is_null()
	assert_str(view.get_message()).is_empty()
	assert_array(harness.network.poll_updates()).is_empty()


func test_game_view_wait_before_hosting_sends_no_intent_and_keeps_title_screen() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.handle_wait_pressed()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(view.get_latest_snapshot()).is_null()
	assert_str(view.get_message()).is_empty()
	assert_array(harness.network.poll_updates()).is_empty()


func test_game_view_blocked_click_shows_no_reachable_path_and_does_not_end_turn() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(view.get_message()).is_equal("No reachable path.")
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_game_view_handle_wait_pressed_sends_wait_and_applies_outcome() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	view.handle_wait_pressed()
	assert_str(view.get_message()).is_empty()
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_game_view_get_render_state_exposes_floor_one_layout_and_every_entity_in_latest_snapshot() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	view.host_session()
	var render_state := view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_not_null()
	assert_object(render_state.snapshot).is_not_null()
	if render_state.floor == null or render_state.snapshot == null:
		return
	assert_that(render_state.floor.size).is_equal(Vector2i(16, 12))
	var floor := TestSupport.floor_of(render_state.snapshot, 1)
	assert_object(floor).is_not_null()
	if floor == null:
		return
	assert_int(floor.entities.size()).is_equal(14)
	for entity: EntityState in floor.entities:
		assert_bool(render_state.floor.is_inside(entity.position)).is_true()


func test_game_view_get_render_state_has_no_snapshot_before_hosting() -> void:
	var harness := _session_harness(DungeonCatalog.new())
	var view := _view(harness)
	var render_state := view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_not_null()
	assert_object(render_state.snapshot).is_null()


func test_game_view_main_scene_boots_on_title_screen_with_host_session_control() -> void:
	var root: Node = MAIN_SCENE.instantiate()
	auto_free(root)
	add_child(root)
	await get_tree().process_frame
	var game_view: GameView = null
	for node: Node in root.find_children("*", "", true, false):
		if node is GameView:
			game_view = node as GameView
			break
	assert_object(game_view).is_not_null()
	if game_view == null:
		return
	assert_that(game_view.get_screen()).is_equal(GameView.Screen.TITLE)
	var host_button: Button = null
	for node: Node in game_view.find_children("*", "Button", true, false):
		var button: Button = node as Button
		if button.text.contains("Host Session"):
			host_button = button
			break
	assert_object(host_button).is_not_null()


func _session_harness(catalog: DungeonCatalog) -> SessionHarness:
	var harness := TestSupport.make_session_harness(catalog)
	auto_free(harness.view)
	return harness


func _view(harness: SessionHarness) -> GameView:
	return harness.view


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
