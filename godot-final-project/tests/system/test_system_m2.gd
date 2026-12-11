extends GdUnitTestSuite

const MAIN_SCENE: PackedScene = preload("res://main.tscn")


func test_SYS_1_host_and_three_joiners_share_one_dungeon_and_all_see_every_character() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client_views: Array[GameView] = []
	for _index: int in 3:
		var client := harness.make_client()
		var view := harness.attach_view(client)
		auto_free(view)
		client_views.append(view)
		view.join_session("")
	harness.pump()
	var views: Array[GameView] = [host_view]
	views.append_array(client_views)
	for view: GameView in views:
		assert_that(view.get_screen()).is_equal(GameView.Screen.SESSION)
		var snapshot := view.get_latest_snapshot()
		assert_object(snapshot).is_not_null()
		if snapshot == null:
			continue
		var characters := TestSupport.entities_with_category(
			snapshot, EntityState.Category.CHARACTER
		)
		assert_int(characters.size()).is_equal(4)


func test_SYS_1_fifth_player_sees_session_full_and_the_four_characters_stay_unchanged() -> void:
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


func test_SYS_1_join_with_no_host_shows_could_not_reach_host_within_5_seconds() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("")
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	harness.clock.advance_msec(5000)
	view.poll_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(view.get_message()).is_equal("Could not reach host.")


func test_SYS_12_completed_action_passes_the_turn_in_slot_order() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client_views: Array[GameView] = []
	for _index: int in 3:
		var client := harness.make_client()
		var view := harness.attach_view(client)
		auto_free(view)
		client_views.append(view)
		view.join_session("")
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(1)
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(2)
	client_views[0].handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(3)
	client_views[1].handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(4)
	client_views[2].handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(1)


func test_SYS_12_hold_toggle_does_not_end_a_turn() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var before := host_view.get_latest_snapshot()
	assert_int(TestSupport.turn_count(before, 1)).is_equal(0)
	host_view.handle_hold_pressed()
	var after := host_view.get_latest_snapshot()
	assert_bool(harness.host_world.is_floor_held(1)).is_true()
	assert_int(TestSupport.turn_count(after, 1)).is_equal(0)
	assert_int(TestSupport.turn_slot(after, 1)).is_equal(1)
	assert_str(host_view.get_hold_button_text()).is_equal("Release Time")
	host_view.handle_hold_pressed()
	assert_bool(harness.host_world.is_floor_held(1)).is_false()


func test_SYS_12_action_while_held_shows_time_is_held() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	host_view.handle_hold_pressed()
	harness.pump()
	var before := TestSupport.character_for_slot(client_view.get_latest_snapshot(), 2)
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	client_view.handle_map_click(_tile_center(Vector2i(5, 9)))
	harness.pump()
	assert_str(client_view.get_message()).is_equal("Time is held.")
	var after := TestSupport.character_for_slot(client_view.get_latest_snapshot(), 2)
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)
	assert_int(TestSupport.turn_count(harness.host_world.get_snapshot(), 1)).is_equal(0)


func test_SYS_12_action_out_of_turn_shows_not_your_turn() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	var before := TestSupport.character_for_slot(client_view.get_latest_snapshot(), 2)
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	client_view.handle_map_click(_tile_center(Vector2i(5, 9)))
	harness.pump()
	assert_str(client_view.get_message()).is_equal("Not your turn.")
	var after := TestSupport.character_for_slot(client_view.get_latest_snapshot(), 2)
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)
	assert_int(TestSupport.turn_count(harness.host_world.get_snapshot(), 1)).is_equal(0)


func test_SYS_13_leaving_client_is_removed_and_remaining_players_continue_taking_turns() -> void:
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
	first_view.leave_session()
	harness.pump()
	var snapshot := host_view.get_latest_snapshot()
	assert_object(TestSupport.character_for_slot(snapshot, 2)).is_null()
	assert_object(TestSupport.character_for_slot(snapshot, 1)).is_not_null()
	assert_object(TestSupport.character_for_slot(snapshot, 3)).is_not_null()
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(3)
	second_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_slot(host_view.get_latest_snapshot(), 1)).is_equal(1)


func test_SYS_13_dropped_client_is_removed_within_2_seconds_and_remaining_players_continue() -> void:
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
	var after := host_view.get_latest_snapshot()
	assert_int(TestSupport.turn_count(after, 1)).is_equal(1)


func test_SYS_13_host_leaving_ends_the_session_for_everyone_else() -> void:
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


func test_SYS_26_malformed_address_is_rejected_without_attempting_a_connection() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var client := harness.make_client()
	var view := harness.attach_view(client)
	auto_free(view)
	view.join_session("300.1.1.1")
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(view.get_message()).is_equal("Enter a valid address.")
	assert_int(client.transport.open_client_count).is_equal(0)


func test_SYS_26_unopenable_port_reports_could_not_start_session() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	harness.host.transport.open_host_error = ERR_CANT_CREATE
	view.host_session()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_str(view.get_message()).is_equal("Could not start session.")


func test_SYS_26_peer_silent_for_two_seconds_is_judged_dropped() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	harness.host.network.host_session()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)).is_not_null()
	harness.clock.advance_msec(NetworkSession.DROP_TIMEOUT_MSEC)
	harness.host.network.poll_updates()
	harness.host.network.poll_notices()
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)).is_null()


func test_SYS_27_main_scene_exposes_mouse_host_join_and_keypad_controls() -> void:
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
	assert_object(TestSupport.find_button_containing(game_view, "Host Session")).is_not_null()
	assert_object(TestSupport.find_button_containing(game_view, "Join Session")).is_not_null()
	assert_object(TestSupport.find_button(game_view, "1")).is_not_null()
	assert_object(TestSupport.find_button(game_view, ".")).is_not_null()


func test_SYS_27_mouse_host_join_and_keypad_controls_start_a_session_without_keyboard() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	var host_button := TestSupport.find_button_containing(host_view, "Host Session")
	assert_object(host_button).is_not_null()
	if host_button == null:
		return
	host_button.pressed.emit()
	assert_that(host_view.get_screen()).is_equal(GameView.Screen.SESSION)
	assert_that(harness.host.network.get_role()).is_equal(NetworkSession.SessionRole.HOST)
	var keypad_client := harness.make_client()
	var keypad_view := harness.attach_view(keypad_client)
	auto_free(keypad_view)
	var digit_one := TestSupport.find_button(keypad_view, "1")
	var digit_two := TestSupport.find_button(keypad_view, "2")
	var digit_three := TestSupport.find_button(keypad_view, "3")
	var dot := TestSupport.find_button(keypad_view, ".")
	var digit_four := TestSupport.find_button(keypad_view, "4")
	assert_object(digit_one).is_not_null()
	assert_object(digit_two).is_not_null()
	assert_object(digit_three).is_not_null()
	assert_object(dot).is_not_null()
	assert_object(digit_four).is_not_null()
	if digit_one == null or digit_two == null or digit_three == null or dot == null or digit_four == null:
		return
	digit_one.pressed.emit()
	digit_two.pressed.emit()
	digit_three.pressed.emit()
	dot.pressed.emit()
	digit_four.pressed.emit()
	assert_str(keypad_view.get_address_text()).is_equal("123.4")
	var join_client := harness.make_client()
	var join_view := harness.attach_view(join_client)
	auto_free(join_view)
	var join_button := TestSupport.find_button_containing(join_view, "Join Session")
	assert_object(join_button).is_not_null()
	if join_button == null:
		return
	join_button.pressed.emit()
	assert_that(join_view.get_screen()).is_equal(GameView.Screen.TITLE)
	harness.pump()
	assert_that(join_view.get_screen()).is_equal(GameView.Screen.SESSION)
	assert_that(join_client.network.get_role()).is_equal(NetworkSession.SessionRole.CLIENT)


func test_SYS_27_mouse_hold_and_leave_controls_complete_without_keyboard() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var view := harness.attach_view(harness.host)
	auto_free(view)
	var host_button := TestSupport.find_button_containing(view, "Host Session")
	assert_object(host_button).is_not_null()
	if host_button == null:
		return
	host_button.pressed.emit()
	var hold_button := TestSupport.find_button_containing(view, "Hold Time")
	assert_object(hold_button).is_not_null()
	if hold_button == null:
		return
	hold_button.pressed.emit()
	assert_bool(harness.host_world.is_floor_held(1)).is_true()
	var release_button := TestSupport.find_button_containing(view, "Release Time")
	assert_object(release_button).is_not_null()
	if release_button == null:
		return
	release_button.pressed.emit()
	assert_bool(harness.host_world.is_floor_held(1)).is_false()
	var leave_button := TestSupport.find_button_containing(view, "Leave Session")
	assert_object(leave_button).is_not_null()
	if leave_button == null:
		return
	leave_button.pressed.emit()
	assert_that(view.get_screen()).is_equal(GameView.Screen.TITLE)
	assert_object(view.get_latest_snapshot()).is_null()


func test_SYS_29_every_peer_shows_the_same_authoritative_outcome_after_an_action() -> void:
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
	host_view.handle_wait_pressed()
	harness.pump()
	var host_snapshot := host_view.get_latest_snapshot()
	assert_object(host_snapshot).is_not_null()
	if host_snapshot == null:
		return
	for view: GameView in client_views:
		var client_snapshot := view.get_latest_snapshot()
		assert_object(client_snapshot).is_not_null()
		if client_snapshot == null:
			continue
		assert_int(TestSupport.turn_count(client_snapshot, 1)).is_equal(
			TestSupport.turn_count(host_snapshot, 1)
		)
		assert_int(TestSupport.turn_slot(client_snapshot, 1)).is_equal(
			TestSupport.turn_slot(host_snapshot, 1)
		)
		for slot: int in [1, 2, 3]:
			var host_character := TestSupport.character_for_slot(host_snapshot, slot)
			var client_character := TestSupport.character_for_slot(client_snapshot, slot)
			assert_object(host_character).is_not_null()
			assert_object(client_character).is_not_null()
			if host_character != null and client_character != null:
				assert_that(client_character.position).is_equal(host_character.position)


func test_SYS_29_refused_move_through_solid_crate_leaves_every_peer_showing_the_same_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#....#...#",
			"#........#",
			"#....#...#",
			"##########",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(5, 2), 3, [&"Solid", &"Flammable"])]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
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
	client_view.handle_map_click(_tile_center(Vector2i(8, 2)))
	harness.pump()
	assert_str(client_view.get_message()).is_equal("No reachable path.")
	assert_str(host_view.get_message()).is_empty()
	var host_snapshot := host_view.get_latest_snapshot()
	var client_snapshot := client_view.get_latest_snapshot()
	assert_object(host_snapshot).is_not_null()
	assert_object(client_snapshot).is_not_null()
	if host_snapshot == null or client_snapshot == null:
		return
	assert_str(_snapshot_signature(host_snapshot)).is_equal(_snapshot_signature(client_snapshot))
	var host_character := TestSupport.character_for_slot(host_snapshot, 1)
	assert_object(host_character).is_not_null()
	if host_character != null:
		assert_that(host_character.position).is_equal(Vector2i(2, 2))
	var crate := TestSupport.entity_by_id(host_snapshot, &"object_1")
	assert_object(crate).is_not_null()
	if crate != null:
		assert_that(crate.position).is_equal(Vector2i(5, 2))


func _snapshot_signature(snapshot: WorldSnapshot) -> String:
	if snapshot == null:
		return ""
	var parts := PackedStringArray()
	for floor: FloorSnapshot in snapshot.floors:
		parts.append(
			"%d:%d:%d:%s" % [floor.number, floor.turn_count, floor.turn_slot, str(floor.held_slots)]
		)
		for entity: EntityState in floor.entities:
			parts.append(
				"%s@%d,%d:%d:%d" % [
					entity.id,
					entity.position.x,
					entity.position.y,
					entity.health,
					entity.max_health,
				]
			)
	return "|".join(parts)


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
