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


func test_game_view_handle_attack_pressed_opens_attack_mode_and_click_sends_attack() -> void:
	var harness := _m3_harness(_attack_floor())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	view.handle_attack_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.ATTACK)
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)


func test_game_view_attack_that_removes_a_slime_shows_the_updated_snapshot_with_the_slime_gone() -> void:
	var harness := _m3_harness(_attack_floor())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")).is_null()


func test_game_view_attack_click_returns_the_target_mode_to_none() -> void:
	var harness := _m3_harness(_attack_floor())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)


func test_game_view_map_click_outside_the_map_keeps_the_open_attack_mode() -> void:
	var harness := _m3_harness(_attack_floor())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_attack_pressed()
	view.handle_map_click(GameView.MAP_ORIGIN - Vector2(10, 10))
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.ATTACK)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	assert_str(view.get_message()).is_empty()


func test_game_view_pick_up_mode_click_sends_first_non_fixed_object_on_the_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"metal_door", Vector2i(3, 2), 6, [&"Solid", &"Fixed"]),
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
		]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.PICK_UP)
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	var carried := view.get_carried_objects()
	assert_int(carried.size()).is_equal(1)
	if carried.size() == 1:
		assert_that(carried[0].id).is_equal(&"object_2")


func test_game_view_picked_up_object_appears_in_the_carried_bar_under_its_display_name() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"])]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_carried_labels()).contains_exactly(["Torch"])


func test_game_view_selecting_a_carried_object_and_pressing_drop_clears_the_bar_entry() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"])]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_drop_pressed()
	assert_array(view.get_carried_objects()).is_empty()
	var dropped := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")
	assert_object(dropped).is_not_null()
	if dropped != null:
		assert_that(dropped.position).is_equal(Vector2i(2, 2))
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(2)


func test_game_view_drop_with_no_selected_object_sends_no_intent_and_no_turn() -> void:
	var harness := _m3_harness(TestSupport.open_room(8, 8, Vector2i(2, 2)))
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_drop_pressed()
	assert_str(view.get_message()).is_empty()
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	assert_array(view.get_carried_objects()).is_empty()


func test_game_view_pressing_pick_up_while_attack_mode_is_open_switches_to_pick_up_mode() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"])]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_attack_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.ATTACK)
	view.handle_pick_up_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.PICK_UP)
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_int(view.get_carried_objects().size()).is_equal(1)


func test_game_view_throw_mode_click_sends_selected_carried_object_and_target_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.THROW)
	view.handle_map_click(_tile_center(Vector2i(6, 2)))
	var thrown := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(6, 2))
	assert_array(view.get_carried_objects()).is_empty()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)


func test_game_view_throw_with_no_selected_object_opens_no_mode_and_sends_no_intent() -> void:
	var harness := _m3_harness(TestSupport.open_room(10, 10, Vector2i(2, 2)))
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_throw_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	assert_str(view.get_message()).is_empty()


func test_game_view_cancel_closes_pick_up_mode_with_no_intent_and_no_turn() -> void:
	var harness := _m3_harness(TestSupport.open_room(8, 8, Vector2i(2, 2)))
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.PICK_UP)
	view.handle_cancel_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	assert_str(view.get_message()).is_empty()


func test_game_view_cancel_closes_throw_mode_and_leaves_the_object_carried_with_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.THROW)
	view.handle_cancel_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	assert_int(view.get_carried_objects().size()).is_equal(1)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)


func test_game_view_throw_lands_and_moves_the_object_from_the_carried_bar_to_the_landing_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(6, 2)))
	assert_array(view.get_carried_labels()).is_empty()
	var thrown := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(6, 2))
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(2)


func test_game_view_after_a_carried_object_leaves_the_carry_selection_moves_to_first_remaining() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(1, 2)),
		]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(1, 2)))
	assert_int(view.get_carried_objects().size()).is_equal(2)
	view.select_carried_object(&"object_2")
	assert_that(view.get_selected_object_id()).is_equal(&"object_2")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(6, 2)))
	assert_that(view.get_selected_object_id()).is_equal(&"object_1")


func test_game_view_right_click_closes_throw_mode_and_leaves_the_object_carried_with_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_right_click(_tile_center(Vector2i(6, 2)))
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	assert_int(view.get_carried_objects().size()).is_equal(1)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)


func test_game_view_throw_beyond_range_shows_target_out_of_range_and_keeps_object_carried() -> void:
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
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(9, 2)))
	assert_str(view.get_message()).is_equal("Target out of range.")
	assert_int(view.get_carried_objects().size()).is_equal(1)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)


func test_game_view_handle_right_click_lists_wooden_crate_name_health_and_tag_lines() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(6, 5)))
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Wooden crate",
		"3/3",
		"Solid: blocks movement into its tile.",
		"Flammable: catches Burning from nearby fire.",
	])


func test_game_view_handle_right_click_lists_moss_tuft_name_with_no_tag_lines() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_inspector_lines()).contains_exactly(["Moss tuft"])


func test_game_view_handle_right_click_lists_two_objects_on_one_tile_separately() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2)),
		]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Torch",
		"Burning: deals 1 damage each turn and ignites nearby Flammable objects.",
		"",
		"Moss tuft",
	])


func test_game_view_handle_right_click_sends_no_intent_and_passes_no_turn() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(6, 5)))
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)
	assert_str(view.get_message()).is_empty()


func test_game_view_handle_right_click_on_tile_with_no_objects_leaves_inspector_empty() -> void:
	var harness := _m3_harness(TestSupport.open_room(8, 8, Vector2i(2, 2)))
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(5, 5)))
	assert_array(view.get_inspector_lines()).is_empty()


func test_game_view_selecting_a_carried_object_lists_its_name_health_and_tag_lines() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"])]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Wooden crate",
		"3/3",
		"Solid: blocks movement into its tile.",
		"Flammable: catches Burning from nearby fire.",
	])


func test_game_view_after_a_throw_adds_a_tag_the_inspector_lists_the_new_tag_line() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(5, 2)),
		]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(5, 2)))
	view.handle_right_click(_tile_center(Vector2i(5, 2)))
	var lines := view.get_inspector_lines()
	assert_bool(lines.has("Moss tuft")).is_true()
	assert_int(_count_line(lines, "Burning: deals 1 damage each turn and ignites nearby Flammable objects.")).is_equal(2)


func test_game_view_get_entity_visual_gives_a_slime_and_a_wooden_crate_different_shapes_and_colors() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	var slime := view.get_entity_visual(&"slime")
	var crate := view.get_entity_visual(&"wooden_crate")
	assert_object(slime).is_not_null()
	assert_object(crate).is_not_null()
	if slime == null or crate == null:
		return
	assert_bool(slime.shape != crate.shape).is_true()
	assert_bool(slime.color != crate.color).is_true()


func test_game_view_get_entity_visual_covers_every_floor_one_kind_plus_the_armored_brute() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	var neutral := view.get_entity_visual(&"unmapped_kind")
	assert_object(neutral).is_not_null()
	if neutral == null:
		return
	var expected: Dictionary[StringName, EntityVisual.Shape] = {
		&"player": EntityVisual.Shape.ROUNDED_SQUARE,
		&"slime": EntityVisual.Shape.CIRCLE,
		&"armored_brute": EntityVisual.Shape.WIDE_RECTANGLE,
		&"campfire": EntityVisual.Shape.TRIANGLE,
		&"torch": EntityVisual.Shape.VERTICAL_BAR,
		&"wooden_crate": EntityVisual.Shape.SQUARE,
		&"water_puddle": EntityVisual.Shape.OVAL,
		&"water_flask": EntityVisual.Shape.ROUNDED_SQUARE,
		&"edible_ration": EntityVisual.Shape.DIAMOND,
		&"clay_pot": EntityVisual.Shape.TRAPEZOID,
		&"heavy_stone": EntityVisual.Shape.HEXAGON,
		&"moss_tuft": EntityVisual.Shape.CLUSTER,
	}
	for kind: StringName in expected:
		var visual := view.get_entity_visual(kind)
		assert_object(visual).is_not_null()
		if visual == null:
			continue
		assert_that(visual.shape).is_equal(expected[kind])
		assert_bool(visual.color != neutral.color).is_true()


func test_game_view_get_entity_visual_gives_documented_neutral_visual_to_unknown_kind() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	var visual := view.get_entity_visual(&"unmapped_kind")
	assert_object(visual).is_not_null()
	if visual != null:
		assert_that(visual.shape).is_equal(EntityVisual.Shape.NEUTRAL)


func test_game_view_get_entity_health_text_returns_damaged_brute_health_and_empty_for_torch() -> void:
	var harness := _m3_harness(DungeonCatalog.new().get_floor_one())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	var brute := EntityState.new()
	brute.kind = &"armored_brute"
	brute.health = 5
	brute.max_health = 8
	var torch := EntityState.new()
	torch.kind = &"torch"
	torch.health = 0
	torch.max_health = 0
	assert_str(view.get_entity_health_text(brute)).is_equal("5/8")
	assert_str(view.get_entity_health_text(torch)).is_empty()


func test_game_view_get_entity_visual_covers_every_kind_across_all_five_floors() -> void:
	var catalog := DungeonCatalog.new()
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	for floor: FloorDefinition in catalog.get_all_floors():
		for spawn: EntitySpawn in floor.object_spawns:
			var visual := view.get_entity_visual(spawn.kind)
			assert_object(visual).is_not_null()
			if visual != null:
				assert_bool(visual.shape != EntityVisual.Shape.NEUTRAL).is_true()
		for spawn: EntitySpawn in floor.creature_spawns:
			var visual := view.get_entity_visual(spawn.kind)
			assert_object(visual).is_not_null()
			if visual != null:
				assert_bool(visual.shape != EntityVisual.Shape.NEUTRAL).is_true()


func test_game_view_updates_floor_layout_and_floor_status_text_on_floor_change() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	assert_str(view.get_floor_status_text()).is_empty()
	view.host_session()
	assert_str(view.get_floor_status_text()).is_equal("Floor 1/5")
	assert_int(view.get_render_state().floor.number).is_equal(1)
	harness.host_world.move_character_to_floor(1, 3, Vector2i(1, 1))
	harness.host_world.set_turn_slot(1, 0)
	harness.host_world.set_turn_slot(3, 1)
	view.handle_wait_pressed()
	assert_str(view.get_floor_status_text()).is_equal("Floor 3/5")
	assert_int(view.get_render_state().floor.number).is_equal(3)
	assert_that(view.get_render_state().floor.size).is_equal(Vector2i(18, 14))


func test_game_view_shows_persistent_victory_banner_when_goal_is_reached() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	assert_str(view.get_victory_message()).is_empty()
	harness.host_world.move_character_to_floor(1, 5, Vector2i(17, 12))
	harness.host_world.set_turn_slot(1, 0)
	harness.host_world.set_turn_slot(5, 1)
	view.handle_wait_pressed()
	view.handle_map_click(_tile_center(Vector2i(18, 12)))
	assert_str(view.get_victory_message()).is_equal(
		"Victory! The goal was reached, and the dungeon stays open."
	)
	# After a later action, the victory banner remains visible while play continues.
	view.handle_map_click(_tile_center(Vector2i(17, 12)))
	assert_str(view.get_victory_message()).is_equal(
		"Victory! The goal was reached, and the dungeon stays open."
	)
	assert_that(view.get_local_character().position).is_equal(Vector2i(17, 12))


func test_game_view_reset_control_is_host_only_with_local_confirmation_and_fits_viewport() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	# Host sees Reset Dungeon; client does not.
	assert_bool(host_view.is_reset_available()).is_true()
	assert_object(TestSupport.find_button_containing(host_view, "Reset Dungeon")).is_not_null()
	assert_bool(client_view.is_reset_available()).is_false()
	assert_object(TestSupport.find_button_containing(client_view, "Reset")).is_null()
	# Opening reset confirmation is local and Cancel closes it without resetting.
	harness.host_world.set_victory_reached(true)
	host_view.handle_reset_pressed()
	assert_bool(host_view.is_reset_confirmation_open()).is_true()
	assert_object(TestSupport.find_button_containing(host_view, "Confirm Reset")).is_not_null()
	assert_bool(harness.host_world.is_victory_reached()).is_true()
	host_view.handle_cancel_pressed()
	assert_bool(host_view.is_reset_confirmation_open()).is_false()
	assert_bool(harness.host_world.is_victory_reached()).is_true()
	# Confirming sends reset and clears victory.
	host_view.handle_reset_pressed()
	host_view.handle_confirm_reset_pressed()
	harness.pump()
	assert_bool(host_view.is_reset_confirmation_open()).is_false()
	assert_bool(harness.host_world.is_victory_reached()).is_false()
	assert_str(host_view.get_victory_message()).is_empty()
	assert_str(client_view.get_victory_message()).is_empty()
	# Every visible control on the 1280x720 session screen fits inside the viewport, along with Floor 5 (20x14).
	var viewport_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
	var floor_five_rect := Rect2(
		GameView.MAP_ORIGIN,
		Vector2(20 * GameView.TILE_SIZE, 14 * GameView.TILE_SIZE)
	)
	assert_bool(viewport_rect.encloses(floor_five_rect)).is_true()


func test_game_view_reset_confirm_and_hud_controls_fit_inside_1280x720_viewport() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	add_child(host_view)
	auto_free(host_view)
	host_view.size = Vector2(1280, 720)
	host_view.host_session()
	host_view.handle_reset_pressed()
	await get_tree().process_frame
	await get_tree().process_frame
	var viewport_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
	var reset_btn := TestSupport.find_button_containing(host_view, "Reset Dungeon")
	var confirm_btn := TestSupport.find_button_containing(host_view, "Confirm Reset")
	assert_object(reset_btn).is_not_null()
	assert_object(confirm_btn).is_not_null()
	if reset_btn != null and confirm_btn != null:
		assert_bool(reset_btn.is_visible_in_tree()).is_true()
		assert_bool(confirm_btn.is_visible_in_tree()).is_true()
		assert_bool(viewport_rect.encloses(reset_btn.get_global_rect())).is_true()
		assert_bool(viewport_rect.encloses(confirm_btn.get_global_rect())).is_true()
		assert_bool(reset_btn.get_global_rect().intersects(confirm_btn.get_global_rect())).is_false()
	var checked_buttons := 0
	for node: Node in host_view.find_children("*", "Button", true, false):
		var button := node as Button
		if button.is_visible_in_tree():
			checked_buttons += 1
			assert_bool(viewport_rect.encloses(button.get_global_rect())).is_true()
	assert_int(checked_buttons).is_greater(5)


func test_game_view_victory_message_does_not_overlap_floor_status_label() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	add_child(host_view)
	auto_free(host_view)
	host_view.size = Vector2(1280, 720)
	host_view.host_session()
	harness.host_world.move_character_to_floor(1, 5, Vector2i(17, 12))
	harness.host_world.set_turn_slot(1, 0)
	harness.host_world.set_turn_slot(5, 1)
	host_view.handle_wait_pressed()
	host_view.handle_map_click(_tile_center(Vector2i(18, 12)))
	await get_tree().process_frame
	await get_tree().process_frame
	var viewport_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
	var visible_labels: Array[Label] = []
	for node: Node in host_view.find_children("*", "Label", true, false):
		var label := node as Label
		if label.is_visible_in_tree() and label.get_global_rect().size != Vector2.ZERO:
			assert_bool(viewport_rect.encloses(label.get_global_rect())).is_true()
			visible_labels.append(label)
	assert_int(visible_labels.size()).is_greater(2)
	for i: int in visible_labels.size():
		for j: int in range(i + 1, visible_labels.size()):
			assert_bool(
				visible_labels[i].get_global_rect().intersects(visible_labels[j].get_global_rect())
			).is_false()


func test_game_view_clears_target_mode_when_host_reset_removes_carried_objects_or_changes_floor() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.host_world.attach_object(&"object_2", 2)
	host_view.handle_wait_pressed()
	harness.pump()
	client_view.select_carried_object(&"object_2")
	client_view.handle_throw_pressed()
	assert_that(client_view.get_target_mode()).is_equal(GameView.TargetMode.THROW)
	host_view.handle_reset_pressed()
	host_view.handle_confirm_reset_pressed()
	harness.pump()
	assert_that(client_view.get_target_mode()).is_equal(GameView.TargetMode.NONE)


func test_game_view_eat_button_heals_damaged_player_and_refuses_at_full_health() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"edible_ration", Vector2i(2, 2), 0, [&"Edible"])]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	var eat_button := TestSupport.find_button(view, "Eat")
	assert_object(eat_button).is_not_null()
	if eat_button == null:
		return
	eat_button.pressed.emit()
	assert_str(view.get_message()).is_equal("Already at full health.")
	assert_int(view.get_local_character().health).is_equal(20)
	harness.host_world.damage_entity(&"player_1", 8)
	eat_button.pressed.emit()
	assert_str(view.get_message()).is_empty()
	assert_int(view.get_local_character().health).is_equal(17)
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")).is_null()


func test_game_view_burning_wet_and_frozen_cues_are_distinct_and_omitted_for_untagged_entities() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 1), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1), 0, []),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 1), 3, [&"Solid", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(5, 1), 3, [&"Solid", &"Frozen"]),
		]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	add_child(view)
	auto_free(view)
	view.size = Vector2(1280, 720)
	view.host_session()
	await get_tree().process_frame
	var snapshot := view.get_latest_snapshot()
	var burning_cues := view.get_entity_tag_cues(TestSupport.entity_by_id(snapshot, &"object_1"))
	var plain_cues := view.get_entity_tag_cues(TestSupport.entity_by_id(snapshot, &"object_2"))
	var wet_cues := view.get_entity_tag_cues(TestSupport.entity_by_id(snapshot, &"object_3"))
	var frozen_cues := view.get_entity_tag_cues(TestSupport.entity_by_id(snapshot, &"object_4"))
	assert_int(burning_cues.size()).is_equal(1)
	assert_array(plain_cues).is_empty()
	assert_int(wet_cues.size()).is_equal(1)
	assert_int(frozen_cues.size()).is_equal(1)
	if burning_cues.is_empty() or wet_cues.is_empty() or frozen_cues.is_empty():
		return
	assert_that(burning_cues[0].kind).is_equal(TagCueVisual.CueKind.FLAME_FLICKER)
	assert_str(burning_cues[0].label).is_equal("orange flame flicker")
	assert_that(wet_cues[0].kind).is_equal(TagCueVisual.CueKind.DROPLETS)
	assert_str(wet_cues[0].label).is_equal("blue droplets")
	assert_that(frozen_cues[0].kind).is_equal(TagCueVisual.CueKind.ICE_BORDER)
	assert_str(frozen_cues[0].label).is_equal("cyan ice border")
	assert_bool(burning_cues[0].color != wet_cues[0].color).is_true()
	assert_bool(burning_cues[0].color != frozen_cues[0].color).is_true()
	assert_bool(wet_cues[0].color != frozen_cues[0].color).is_true()


func test_game_view_inspector_with_three_tag_burning_crate_stays_within_1280x720_viewport() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(
				&"wooden_crate", Vector2i(2, 1), 3, [&"Solid", &"Flammable", &"Burning"]
			),
		]
	)
	var harness := _m3_harness(definition)
	var view := harness.attach_view(harness.host)
	add_child(view)
	auto_free(view)
	view.size = Vector2(1280, 720)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(2, 1)))
	await get_tree().process_frame
	await get_tree().process_frame
	var viewport_rect := Rect2(Vector2.ZERO, Vector2(1280, 720))
	var scrolls := view.find_children("*", "ScrollContainer", true, false)
	assert_int(scrolls.size()).is_equal(1)
	if not scrolls.is_empty():
		var scroll := scrolls[0] as ScrollContainer
		assert_bool(viewport_rect.encloses(scroll.get_global_rect())).is_true()
	assert_bool(view.get_inspector_lines().size() == 5).is_true()


func _m3_harness(definition: FloorDefinition) -> MultiPeerHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	return MultiPeerHarness.new(catalog)


func _attack_floor() -> FloorDefinition:
	return TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)


func _count_line(lines: Array[String], expected: String) -> int:
	var count := 0
	for line: String in lines:
		if line == expected:
			count += 1
	return count