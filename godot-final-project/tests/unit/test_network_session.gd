extends GdUnitTestSuite


func test_network_session_host_session_starts_host_session_in_slot_1() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var result := harness.network.host_session()
	assert_bool(result.ok).is_true()
	assert_that(harness.network.get_role()).is_equal(NetworkSession.SessionRole.HOST)
	assert_int(harness.network.get_local_slot()).is_equal(1)
	var character := TestSupport.character_for_slot(harness.world.get_snapshot(), 1)
	assert_object(character).is_not_null()


func test_network_session_host_session_queues_host_spawn_outcome() -> void:
	var harness := _hosted()
	var updates := harness.network.poll_updates()
	assert_int(updates.size()).is_equal(1)
	if updates.is_empty():
		return
	var outcome := updates[0]
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_false()
	assert_object(outcome.snapshot).is_not_null()
	if outcome.snapshot == null:
		return
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(1, 1))


func test_network_session_host_session_returns_ok_result() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var result := harness.network.host_session()
	assert_bool(result.ok).is_true()
	assert_str(result.message).is_empty()


func test_network_session_hosting_twice_does_not_spawn_second_character() -> void:
	var harness := _hosted()
	var first_result := harness.network.host_session()
	assert_bool(first_result.ok).is_true()
	var snapshot := harness.world.get_snapshot()
	var characters := TestSupport.entities_with_category(snapshot, EntityState.Category.CHARACTER)
	assert_int(characters.size()).is_equal(1)
	if characters.is_empty():
		return
	assert_that(characters[0].id).is_equal(&"player_1")


func test_network_session_get_role_none_before_hosting_and_host_after() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	assert_that(harness.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	var result := harness.network.host_session()
	assert_bool(result.ok).is_true()
	assert_that(harness.network.get_role()).is_equal(NetworkSession.SessionRole.HOST)


func test_network_session_send_move_delivers_move_and_queues_outcome() -> void:
	var harness := _hosted()
	harness.network.poll_updates()
	var sent := harness.network.send_move(Vector2i(4, 1))
	assert_bool(sent).is_true()
	var updates := harness.network.poll_updates()
	assert_int(updates.size()).is_equal(1)
	if updates.is_empty():
		return
	var outcome := updates[0]
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))


func test_network_session_send_move_returns_false_and_delivers_nothing_without_host_session() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	var sent := harness.network.send_move(Vector2i(4, 1))
	assert_bool(sent).is_false()
	assert_array(harness.network.poll_updates()).is_empty()
	assert_array(harness.world.get_snapshot().floors).is_empty()


func test_network_session_send_wait_delivers_wait_and_queues_outcome() -> void:
	var harness := _hosted()
	harness.network.poll_updates()
	var sent := harness.network.send_wait()
	assert_bool(sent).is_true()
	var updates := harness.network.poll_updates()
	assert_int(updates.size()).is_equal(1)
	if updates.is_empty():
		return
	var outcome := updates[0]
	assert_bool(outcome.accepted).is_true()
	assert_bool(outcome.turn_ended).is_true()
	assert_int(TestSupport.turn_count(outcome.snapshot, 1)).is_equal(1)
	var character := TestSupport.character_for_slot(outcome.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(1, 1))


func test_network_session_poll_updates_returns_queued_outcomes_in_order_and_clears() -> void:
	var harness := _hosted()
	var sent_move := harness.network.send_move(Vector2i(4, 1))
	var sent_wait := harness.network.send_wait()
	assert_bool(sent_move).is_true()
	assert_bool(sent_wait).is_true()
	var updates := harness.network.poll_updates()
	assert_int(updates.size()).is_equal(3)
	if updates.size() != 3:
		return
	assert_bool(updates[0].accepted).is_true()
	assert_bool(updates[0].turn_ended).is_false()
	assert_bool(updates[1].accepted).is_true()
	assert_bool(updates[1].turn_ended).is_true()
	assert_bool(updates[2].accepted).is_true()
	assert_bool(updates[2].turn_ended).is_true()
	assert_int(TestSupport.turn_count(updates[2].snapshot, 1)).is_equal(2)
	assert_array(harness.network.poll_updates()).is_empty()


func test_network_session_poll_updates_returns_empty_array_when_nothing_queued() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	assert_array(harness.network.poll_updates()).is_empty()


func test_network_session_get_local_slot_zero_before_hosting_and_one_after() -> void:
	var harness := TestSupport.make_engine_harness(DungeonCatalog.new())
	assert_int(harness.network.get_local_slot()).is_equal(0)
	var result := harness.network.host_session()
	assert_bool(result.ok).is_true()
	assert_int(harness.network.get_local_slot()).is_equal(1)


func _hosted() -> EngineHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(TestSupport.open_room(7, 7, Vector2i(1, 1)))
	var harness := TestSupport.make_engine_harness(catalog)
	var result := harness.network.host_session()
	assert_bool(result.ok).is_true()
	return harness
