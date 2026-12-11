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


func test_game_view_title_screen_offers_host_session_join_session_and_address_keypad() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(TestSupport.find_button_containing(view, "Host Session")).is_not_null()
	assert_object(TestSupport.find_button_containing(view, "Join Session")).is_not_null()
	assert_object(TestSupport.find_button(view, "1")).is_not_null()
	assert_object(TestSupport.find_button(view, "0")).is_not_null()
	assert_object(TestSupport.find_button(view, ".")).is_not_null()


func test_game_view_join_session_with_blank_address_starts_localhost_join_and_stays_on_title_screen() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("")
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(client.transport.last_open_address).is_equal("127.0.0.1")
	assert_int(client.transport.open_client_count).is_equal(1)


func test_game_view_join_session_with_malformed_address_shows_enter_valid_address() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("999.1.1.1")
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(view.get_message()).is_equal("Enter a valid address.")
	assert_int(client.transport.open_client_count).is_equal(0)


func test_game_view_get_address_text_returns_current_join_address_text() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	assert_str(view.get_address_text()).is_empty()
	view.append_address_text("192.168.")
	assert_str(view.get_address_text()).is_equal("192.168.")


func test_game_view_append_address_text_accepts_digits_and_dots_and_ignores_other_characters() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.append_address_text("1a2.3-4")
	assert_str(view.get_address_text()).is_equal("12.34")


func test_game_view_append_address_text_stops_at_15_characters() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.append_address_text("1234567890123456789")
	assert_str(view.get_address_text()).is_equal("123456789012345")


func test_game_view_backspace_address_and_clear_address_edit_the_address_field() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.append_address_text("10.0.0.1")
	view.backspace_address()
	assert_str(view.get_address_text()).is_equal("10.0.0.")
	view.clear_address()
	assert_str(view.get_address_text()).is_empty()


func test_game_view_host_session_failure_shows_could_not_start_session_and_stays_on_title_screen() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	harness.host.transport.open_host_error = ERR_CANT_CREATE
	view.host_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(view.get_message()).is_equal("Could not start session.")
	assert_object(view.get_latest_snapshot()).is_null()


func test_game_view_joined_notice_switches_to_session_screen_and_applies_queued_snapshot() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("")
	harness.pump()
	assert_that(view.get_screen()).is_equal(GameView.Screen.SESSION)
	var snapshot := view.get_latest_snapshot()
	assert_object(snapshot).is_not_null()
	if snapshot == null:
		return
	assert_object(TestSupport.character_for_slot(snapshot, 1)).is_not_null()
	var local_character := TestSupport.character_for_slot(snapshot, 2)
	assert_object(local_character).is_not_null()
	if local_character != null:
		assert_that(local_character.position).is_equal(harness.catalog.get_floor_one().entrance)
		assert_int(local_character.health).is_equal(20)


func test_game_view_join_refused_notice_keeps_title_screen_and_shows_session_full() -> void:
	var harness := _m2_started_host()
	for _index: int in 4:
		var client := harness.make_client()
		var view := harness.attach_view(client)
		auto_free(view)
		view.join_session("")
	harness.pump()
	var fifth_player := harness.clients[3]
	assert_object(fifth_player.view).is_not_null()
	if fifth_player.view == null:
		return
	assert_that(fifth_player.view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(fifth_player.view.get_message()).is_equal("Session is full (4/4 players).")


func test_game_view_session_ended_notice_returns_to_title_with_message_and_clears_snapshot() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("")
	harness.pump()
	assert_that(view.get_screen()).is_equal(GameView.Screen.SESSION)
	harness.host.network.leave_session()
	harness.pump()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(view.get_message()).is_equal("Session ended by host.")
	assert_object(view.get_latest_snapshot()).is_null()


func test_game_view_leave_session_returns_to_title_and_clears_snapshot_and_health_text() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.SESSION)
	assert_object(view.get_local_character()).is_not_null()
	view.leave_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(view.get_latest_snapshot()).is_null()
	assert_object(view.get_local_character()).is_null()
	assert_str(view.get_message()).is_empty()


func test_game_view_get_render_state_exposes_every_joined_character_in_latest_snapshot() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	_add_joined_clients(harness, 3)
	harness.pump()
	var render_state := view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.snapshot).is_not_null()
	if render_state.snapshot == null:
		return
	var characters := TestSupport.entities_with_category(
		render_state.snapshot, EntityState.Category.CHARACTER
	)
	assert_int(characters.size()).is_equal(4)
	assert_int(TestSupport.turn_slot(render_state.snapshot, 1)).is_equal(1)


func test_game_view_poll_session_applies_queued_outcomes_and_notices_in_one_call() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("")
	view.poll_session()
	harness.host.network.poll_updates()
	harness.host.network.poll_notices()
	view.poll_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.SESSION)
	assert_object(view.get_latest_snapshot()).is_not_null()


func test_game_view_map_clicks_and_wait_before_joining_send_no_intent_and_keep_title_screen() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.handle_map_click(_tile_center(Vector2i(2, 9)))
	view.handle_wait_pressed()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(view.get_latest_snapshot()).is_null()
	assert_str(view.get_message()).is_empty()
	assert_object(TestSupport.find_button_containing(view, "Join Session")).is_not_null()


func test_game_view_main_scene_boots_on_title_screen_with_host_session_and_join_session_available() -> void:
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
	assert_object(TestSupport.find_button_containing(game_view, "Host Session")).is_not_null()
	assert_object(TestSupport.find_button_containing(game_view, "Join Session")).is_not_null()


func test_game_view_handle_hold_pressed_sends_hold_toggle_and_applies_outcome() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_hold_pressed()
	assert_bool(harness.host_world.is_floor_held(1)).is_true()
	assert_str(view.get_hold_button_text()).is_equal("Release Time")


func test_game_view_hold_button_text_changes_from_hold_time_to_release_time_while_local_player_holds() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	assert_str(view.get_hold_button_text()).is_equal("Hold Time")
	harness.host_world.toggle_hold(1, 1)
	view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(view.get_hold_button_text()).is_equal("Release Time")


func test_game_view_get_status_text_reports_your_turn_for_the_current_actor() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	harness.host_world.set_turn_slot(1, 1)
	view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(view.get_status_text()).is_equal("Your turn")


func test_game_view_get_status_text_reports_waiting_for_turn_for_a_player_outside_the_turn() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	harness.host_world.add_character(2, 1, &"player", harness.catalog.get_floor_one().entrance, 20)
	harness.host_world.set_turn_slot(1, 2)
	view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(view.get_status_text()).is_equal("Waiting for turn")


func test_game_view_get_status_text_appends_time_held_while_any_player_on_the_floor_holds() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	harness.host_world.add_character(2, 1, &"player", harness.catalog.get_floor_one().entrance, 20)
	harness.host_world.set_turn_slot(1, 1)
	harness.host_world.toggle_hold(1, 2)
	view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(view.get_status_text()).is_equal("Your turn - Time held")


func test_game_view_move_out_of_turn_shows_not_your_turn_and_leaves_character_in_place() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	harness.host_world.add_character(2, 1, &"player", harness.catalog.get_floor_one().entrance, 20)
	harness.host_world.set_turn_slot(1, 2)
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	view.handle_map_click(_tile_center(Vector2i(5, 9)))
	assert_str(view.get_message()).is_equal("Not your turn.")
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)


func test_game_view_move_on_held_floor_shows_time_is_held_and_leaves_character_in_place() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	harness.host_world.add_character(2, 1, &"player", harness.catalog.get_floor_one().entrance, 20)
	harness.host_world.set_turn_slot(1, 1)
	harness.host_world.toggle_hold(1, 2)
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	view.handle_map_click(_tile_center(Vector2i(5, 9)))
	assert_str(view.get_message()).is_equal("Time is held.")
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)


func _m2_started_host() -> MultiPeerHarness:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var result := harness.host.network.host_session()
	assert_bool(result.ok).is_true()
	return harness


func _add_joined_clients(harness: MultiPeerHarness, count: int) -> void:
	for _index: int in count:
		var client := harness.make_client()
		client.network.join_session("")
		harness.pump()
