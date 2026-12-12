extends GdUnitTestSuite

var _enet_host: EnetTransport = null
var _enet_client: EnetTransport = null
var _enet_host_opened: bool = false
var _enet_client_opened: bool = false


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


func test_network_session_host_session_opens_session_in_slot_1_and_admits_host() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var result := harness.host.network.host_session()
	assert_bool(result.ok).is_true()
	assert_int(harness.host.transport.host_open_count).is_equal(1)
	assert_that(harness.host.network.get_role()).is_equal(NetworkSession.SessionRole.HOST)
	assert_int(harness.host.network.get_local_slot()).is_equal(1)
	assert_that(harness.host.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTED
	)
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 1)).is_not_null()


func test_network_session_host_session_with_unopenable_transport_returns_could_not_start_session_and_keeps_role_none() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	harness.host.transport.open_host_error = ERR_CANT_CREATE
	var result := harness.host.network.host_session()
	assert_bool(result.ok).is_false()
	assert_str(result.message).is_equal("Could not start session.")
	assert_that(harness.host.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	assert_int(harness.host.transport.host_open_count).is_equal(1)


func test_network_session_hosting_twice_does_not_admit_a_second_character() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var first_result := harness.host.network.host_session()
	var second_result := harness.host.network.host_session()
	assert_bool(first_result.ok).is_true()
	assert_bool(second_result.ok).is_true()
	assert_int(harness.host.transport.host_open_count).is_equal(1)
	var characters := TestSupport.entities_with_category(
		harness.host_world.get_snapshot(), EntityState.Category.CHARACTER
	)
	assert_int(characters.size()).is_equal(1)


func test_network_session_join_session_with_blank_address_uses_localhost() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var result := client.network.join_session("")
	assert_bool(result.ok).is_true()
	assert_str(client.transport.last_open_address).is_equal("127.0.0.1")
	assert_int(client.transport.open_client_count).is_equal(1)
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTING
	)


func test_network_session_join_session_with_malformed_address_returns_enter_valid_address_and_opens_no_connection() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var result := client.network.join_session("not.an.address")
	assert_bool(result.ok).is_false()
	assert_str(result.message).is_equal("Enter a valid address.")
	assert_int(client.transport.open_client_count).is_equal(0)
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.IDLE
	)


func test_network_session_join_session_with_valid_ipv4_address_starts_connection_attempt() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	var result := client.network.join_session("192.168.0.10")
	assert_bool(result.ok).is_true()
	assert_str(client.transport.last_open_address).is_equal("192.168.0.10")
	assert_int(client.transport.open_client_count).is_equal(1)
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTING
	)


func test_network_session_welcome_assigns_client_slot_and_changes_role_to_client() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	assert_that(client.network.get_role()).is_equal(NetworkSession.SessionRole.CLIENT)
	assert_int(client.network.get_local_slot()).is_equal(2)
	assert_bool(_has_joined_notice(client.notices, 2)).is_true()


func test_network_session_fifth_player_receives_session_full_and_four_characters_stay_unchanged() -> void:
	var harness := _m2_started_host()
	for _index: int in 4:
		var client := harness.make_client()
		client.network.join_session("")
		harness.pump()
	var fifth_player := harness.clients[3]
	assert_bool(_has_refused_notice(fifth_player.notices, "Session is full (4/4 players).")).is_true()
	assert_that(fifth_player.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	var characters := TestSupport.entities_with_category(
		harness.host_world.get_snapshot(), EntityState.Category.CHARACTER
	)
	assert_int(characters.size()).is_equal(4)
	var entrance := harness.catalog.get_floor_one().entrance
	for character: EntityState in characters:
		assert_that(character.position).is_equal(entrance)
		assert_int(character.health).is_equal(20)


func test_network_session_join_with_no_host_answer_produces_could_not_reach_host_after_5000_milliseconds() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var client := harness.make_client()
	var result := client.network.join_session("")
	assert_bool(result.ok).is_true()
	harness.clock.advance_msec(5000)
	var notices := client.network.poll_notices()
	assert_bool(_has_refused_notice(notices, "Could not reach host.")).is_true()
	assert_that(client.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)


func test_network_session_host_admits_joiner_at_entrance_and_broadcasts_the_admission_outcome() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	var host_outcome := _last_outcome(harness.host.outcomes)
	var client_outcome := _last_outcome(client.outcomes)
	assert_object(host_outcome).is_not_null()
	assert_object(client_outcome).is_not_null()
	if host_outcome == null or client_outcome == null:
		return
	var host_character := TestSupport.character_for_slot(host_outcome.snapshot, 2)
	var client_character := TestSupport.character_for_slot(client_outcome.snapshot, 2)
	assert_object(host_character).is_not_null()
	assert_object(client_character).is_not_null()
	if host_character != null:
		assert_that(host_character.position).is_equal(harness.catalog.get_floor_one().entrance)
		assert_int(host_character.health).is_equal(20)
	if client_character != null:
		assert_that(client_character.position).is_equal(harness.catalog.get_floor_one().entrance)


func test_network_session_get_connection_status_reports_idle_connecting_and_connected_over_a_join() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.IDLE
	)
	client.network.join_session("")
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTING
	)
	harness.pump()
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTED
	)


func test_network_session_client_move_intent_reaches_host_and_resolves_for_the_sender_slot() -> void:
	var harness := _m2_started_host()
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
		assert_that(character.position).is_equal(Vector2i(2, 8))


func test_network_session_host_toggles_hold_and_broadcasts_the_outcome() -> void:
	var harness := _m2_started_host()
	_add_joined_clients(harness, 2)
	harness.clear_records()
	var sent := harness.host.network.send_toggle_hold()
	assert_bool(sent).is_true()
	harness.pump()
	var host_outcome := _last_outcome(harness.host.outcomes)
	assert_object(host_outcome).is_not_null()
	if host_outcome != null:
		assert_bool(host_outcome.accepted).is_true()
		assert_bool(host_outcome.turn_ended).is_false()
	assert_bool(harness.host_world.is_floor_held(1)).is_true()
	for client: MultiPeerHarness.PeerRecord in harness.clients:
		assert_object(_last_outcome(client.outcomes)).is_not_null()


func test_network_session_client_hold_intent_reaches_host_and_resolves_for_the_sender_slot() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.clear_records()
	var sent := client.network.send_toggle_hold()
	assert_bool(sent).is_true()
	harness.pump()
	assert_array(TestSupport.held_slots(harness.host_world.get_snapshot(), 1)).contains_exactly([2])


func test_network_session_host_broadcasts_one_authoritative_outcome_to_every_peer() -> void:
	var harness := _m2_started_host()
	_add_joined_clients(harness, 2)
	harness.clear_records()
	harness.host.network.send_wait()
	harness.pump()
	var host_outcome := _last_outcome(harness.host.outcomes)
	assert_object(host_outcome).is_not_null()
	if host_outcome == null:
		return
	for client: MultiPeerHarness.PeerRecord in harness.clients:
		var client_outcome := _last_outcome(client.outcomes)
		assert_object(client_outcome).is_not_null()
		if client_outcome == null:
			continue
		assert_int(TestSupport.turn_slot(client_outcome.snapshot, 1)).is_equal(
			TestSupport.turn_slot(host_outcome.snapshot, 1)
		)
		for slot: int in [1, 2, 3]:
			var host_character := TestSupport.character_for_slot(host_outcome.snapshot, slot)
			var client_character := TestSupport.character_for_slot(client_outcome.snapshot, slot)
			assert_object(host_character).is_not_null()
			assert_object(client_character).is_not_null()
			if host_character != null and client_character != null:
				assert_that(client_character.position).is_equal(host_character.position)
				assert_int(client_character.health).is_equal(host_character.health)


func test_network_session_client_receives_outcomes_queued_for_its_local_slot() -> void:
	var harness := _m2_started_host()
	_add_joined_clients(harness, 1)
	var client := harness.clients[0]
	harness.clear_records()
	harness.host.network.send_wait()
	harness.pump()
	assert_bool(client.outcomes.is_empty()).is_false()


func test_network_session_refusal_message_is_blanked_for_peers_other_than_the_addressed_slot() -> void:
	var harness := _m2_started_host()
	_add_joined_clients(harness, 2)
	var acting_client := harness.clients[0]
	var other_client := harness.clients[1]
	harness.clear_records()
	acting_client.network.send_move(Vector2i(4, 1))
	harness.pump()
	var acting_outcome := _last_outcome(acting_client.outcomes)
	var other_outcome := _last_outcome(other_client.outcomes)
	assert_object(acting_outcome).is_not_null()
	assert_object(other_outcome).is_not_null()
	if acting_outcome == null or other_outcome == null:
		return
	assert_str(acting_outcome.message).is_equal("Not your turn.")
	assert_int(acting_outcome.message_slot).is_equal(2)
	assert_str(other_outcome.message).is_empty()
	assert_int(TestSupport.turn_count(other_outcome.snapshot, 1)).is_equal(
		TestSupport.turn_count(acting_outcome.snapshot, 1)
	)


func test_network_session_intent_from_peer_with_no_assigned_slot_is_ignored() -> void:
	var harness := _m2_started_host()
	assert_that(harness.host.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTED
	)
	var unassigned_transport := FakeTransport.new(harness.host.transport)
	unassigned_transport.open_client("127.0.0.1", NetworkSession.PORT)
	harness.host.network.poll_updates()
	harness.clear_records()
	unassigned_transport.send(
		harness.host.transport.self_peer_id,
		WireCodec.intent("wait", Vector2i.ZERO)
	)
	harness.host.network.poll_updates()
	assert_array(harness.host.outcomes).is_empty()
	assert_int(TestSupport.turn_count(harness.host_world.get_snapshot(), 1)).is_equal(0)
	var character := TestSupport.character_for_slot(harness.host_world.get_snapshot(), 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(harness.catalog.get_floor_one().entrance)


func test_network_session_client_silent_for_2000_milliseconds_is_dropped_and_character_removed() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.clock.advance_msec(2000)
	harness.host.network.poll_updates()
	harness.host.network.poll_notices()
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)).is_null()


func test_network_session_client_heartbeat_keeps_it_connected_past_2000_milliseconds() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	for _index: int in 4:
		harness.clock.advance_msec(1000)
		client.network.poll_updates()
		client.network.poll_notices()
		harness.host.network.poll_updates()
		harness.host.network.poll_notices()
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)).is_not_null()


func test_network_session_leave_session_as_client_sends_leave_and_resets_local_role() -> void:
	var harness := _m2_started_host()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	var result := client.network.leave_session()
	assert_bool(result.ok).is_true()
	assert_that(client.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	harness.pump()
	assert_object(TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)).is_null()


func test_network_session_leave_session_with_no_session_returns_ok_without_changing_role() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var client := harness.make_client()
	var result := client.network.leave_session()
	assert_bool(result.ok).is_true()
	assert_that(client.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.IDLE
	)


func test_network_session_leave_session_while_connecting_closes_attempt_and_returns_role_none() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	var client := harness.make_client()
	client.network.join_session("")
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.CONNECTING
	)
	var result := client.network.leave_session()
	assert_bool(result.ok).is_true()
	assert_that(client.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	assert_that(client.network.get_connection_status()).is_equal(
		NetworkSession.ConnectionStatus.IDLE
	)
	assert_bool(client.transport.closed).is_true()


func test_network_session_leave_session_as_host_sends_session_ended_to_every_client_and_resets_role() -> void:
	var harness := _m2_started_host()
	_add_joined_clients(harness, 2)
	harness.clear_records()
	var result := harness.host.network.leave_session()
	assert_bool(result.ok).is_true()
	harness.pump()
	for client: MultiPeerHarness.PeerRecord in harness.clients:
		assert_bool(_has_session_ended_notice(client.notices, "Session ended by host.")).is_true()
		assert_that(client.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)
	assert_that(harness.host.network.get_role()).is_equal(NetworkSession.SessionRole.NONE)


func test_network_session_send_move_send_wait_and_send_toggle_hold_return_false_without_session() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	assert_bool(harness.host.network.send_move(Vector2i(4, 1))).is_false()
	assert_bool(harness.host.network.send_wait()).is_false()
	assert_bool(harness.host.network.send_toggle_hold()).is_false()


func test_session_codec_outcome_round_trip_preserves_snapshot_tags_turn_slot_held_slots_and_message_addressee() -> void:
	var floor := FloorSnapshot.new()
	floor.number = 1
	floor.turn_count = 3
	floor.turn_slot = 2
	var held: Array[int] = [1, 3]
	floor.held_slots = held
	var entity := EntityState.new()
	entity.id = &"player_2"
	entity.kind = &"player"
	entity.category = EntityState.Category.CHARACTER
	entity.floor_number = 1
	entity.position = Vector2i(4, 5)
	entity.health = 19
	entity.max_health = 20
	var tags: Array[StringName] = [&"Burning", &"Wet"]
	entity.tags = tags
	entity.owner_slot = 2
	var entities: Array[EntityState] = [entity]
	floor.entities = entities
	var floors: Array[FloorSnapshot] = [floor]
	var snapshot := WorldSnapshot.new()
	snapshot.floors = floors
	var outcome := ActionOutcome.new()
	outcome.accepted = false
	outcome.message = "Not your turn."
	outcome.message_slot = 2
	outcome.turn_ended = false
	outcome.snapshot = snapshot
	var payload := SessionCodec.encode_outcome(outcome)
	var decoded := SessionCodec.decode_outcome(payload)
	assert_object(decoded).is_not_null()
	if decoded == null:
		return
	assert_bool(decoded.accepted).is_false()
	assert_str(decoded.message).is_equal("Not your turn.")
	assert_int(decoded.message_slot).is_equal(2)
	assert_bool(decoded.turn_ended).is_false()
	assert_object(decoded.snapshot).is_not_null()
	if decoded.snapshot == null:
		return
	var decoded_floor := TestSupport.floor_of(decoded.snapshot, 1)
	assert_object(decoded_floor).is_not_null()
	if decoded_floor == null:
		return
	assert_int(decoded_floor.turn_count).is_equal(3)
	assert_int(decoded_floor.turn_slot).is_equal(2)
	assert_array(decoded_floor.held_slots).contains_exactly([1, 3])
	var decoded_entity := TestSupport.character_for_slot(decoded.snapshot, 2)
	assert_object(decoded_entity).is_not_null()
	if decoded_entity != null:
		assert_that(decoded_entity.id).is_equal(&"player_2")
		assert_that(decoded_entity.position).is_equal(Vector2i(4, 5))
		assert_int(decoded_entity.health).is_equal(19)
		assert_int(decoded_entity.max_health).is_equal(20)
		assert_array(decoded_entity.tags).contains_exactly([&"Burning", &"Wet"])


func test_session_codec_malformed_bytes_do_not_produce_a_message() -> void:
	var malformed := PackedByteArray([0x00, 0x01, 0x02, 0x03])
	assert_object(SessionCodec.decode_outcome(malformed)).is_null()


func test_enet_transport_host_and_client_exchange_packet_on_localhost_udp_7777() -> void:
	var host := EnetTransport.new()
	_enet_host = host
	var host_result := host.open_host(NetworkSession.PORT, NetworkSession.MAX_REMOTE_CONNECTIONS)
	assert_int(host_result).is_equal(OK)
	_enet_host_opened = true
	var client := EnetTransport.new()
	_enet_client = client
	var client_result := client.open_client("127.0.0.1", NetworkSession.PORT)
	assert_int(client_result).is_equal(OK)
	_enet_client_opened = true
	var host_peer_id := 0
	var client_connected := false
	for _index: int in 120:
		host.poll()
		client.poll()
		for event: TransportEvent in host.take_events():
			if event.kind == TransportEvent.Kind.PEER_CONNECTED:
				host_peer_id = event.peer_id
		for event: TransportEvent in client.take_events():
			if event.kind == TransportEvent.Kind.PEER_CONNECTED:
				client_connected = true
		if host_peer_id != 0 and client_connected:
			break
		await get_tree().process_frame
	assert_bool(host_peer_id != 0).is_true()
	assert_bool(client_connected).is_true()
	if host_peer_id == 0:
		return
	var payload := PackedByteArray([7, 8, 9])
	client.send(host_peer_id, payload)
	var received := PackedByteArray()
	for _index: int in 120:
		host.poll()
		for event: TransportEvent in host.take_events():
			if event.kind == TransportEvent.Kind.PACKET_RECEIVED:
				received = event.payload
		if received == payload:
			break
		await get_tree().process_frame
	assert_bool(received == payload).is_true()


func test_enet_transport_close_releases_port_for_later_host() -> void:
	var first := EnetTransport.new()
	_enet_host = first
	var first_result := first.open_host(NetworkSession.PORT, NetworkSession.MAX_REMOTE_CONNECTIONS)
	assert_int(first_result).is_equal(OK)
	_enet_host_opened = true
	first.close()
	_enet_host_opened = false
	var second := EnetTransport.new()
	_enet_host = second
	var second_result := second.open_host(NetworkSession.PORT, NetworkSession.MAX_REMOTE_CONNECTIONS)
	assert_int(second_result).is_equal(OK)
	_enet_host_opened = true


func test_session_clock_now_msec_returns_a_nondecreasing_millisecond_value() -> void:
	var clock := SessionClock.new()
	var first := clock.now_msec()
	var second := clock.now_msec()
	assert_bool(second >= first).is_true()


func after_test() -> void:
	if _enet_host_opened and _enet_host != null:
		_enet_host.close()
	if _enet_client_opened and _enet_client != null:
		_enet_client.close()
	_enet_host_opened = false
	_enet_client_opened = false
	_enet_host = null
	_enet_client = null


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


func _last_outcome(outcomes: Array[ActionOutcome]) -> ActionOutcome:
	if outcomes.is_empty():
		return null
	return outcomes[outcomes.size() - 1]


func _has_joined_notice(notices: Array[SessionNotice], slot: int) -> bool:
	for notice: SessionNotice in notices:
		if notice.kind == SessionNotice.Kind.JOINED and notice.slot == slot:
			return true
	return false


func _has_refused_notice(notices: Array[SessionNotice], message: String) -> bool:
	for notice: SessionNotice in notices:
		if notice.kind == SessionNotice.Kind.JOIN_REFUSED and notice.message == message:
			return true
	return false


func _has_session_ended_notice(notices: Array[SessionNotice], message: String) -> bool:
	for notice: SessionNotice in notices:
		if notice.kind == SessionNotice.Kind.SESSION_ENDED and notice.message == message:
			return true
	return false


func test_network_session_client_attack_intent_reaches_host_and_resolves_for_sender_slot() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _m3_started_host(definition)
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	assert_int(TestSupport.turn_slot(harness.host_world.get_snapshot(), 1)).is_equal(2)
	var sent := client.network.send_attack(Vector2i(3, 2))
	assert_bool(sent).is_true()
	harness.pump()
	assert_object(TestSupport.entity_by_id(harness.host_world.get_snapshot(), &"creature_1")).is_null()
	assert_int(TestSupport.turn_count(harness.host_world.get_snapshot(), 1)).is_equal(2)


func test_network_session_client_pick_up_intent_reaches_host_and_resolves_for_sender_slot() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_started_host(definition)
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	var sent := client.network.send_pick_up(&"object_1")
	assert_bool(sent).is_true()
	harness.pump()
	var carried := harness.host_world.get_carried_objects(2)
	assert_int(carried.size()).is_equal(1)
	if carried.size() == 1:
		assert_that(carried[0].id).is_equal(&"object_1")


func test_network_session_client_drop_intent_reaches_host_and_resolves_for_sender_slot() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _m3_started_host(definition)
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	client.network.send_pick_up(&"object_1")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	var sent := client.network.send_drop(&"object_1")
	assert_bool(sent).is_true()
	harness.pump()
	var dropped := harness.host_world.get_entity(&"object_1")
	assert_object(dropped).is_not_null()
	if dropped != null:
		assert_that(dropped.position).is_equal(definition.entrance)
		assert_int(dropped.carrier_slot).is_equal(-1)
	assert_array(harness.host_world.get_carried_objects(2)).is_empty()


func test_network_session_client_throw_intent_reaches_host_and_resolves_for_sender_slot() -> void:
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
	var harness := _m3_started_host(definition)
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	client.network.send_pick_up(&"object_1")
	harness.pump()
	harness.host.network.send_wait()
	harness.pump()
	var sent := client.network.send_throw(&"object_1", Vector2i(6, 2))
	assert_bool(sent).is_true()
	harness.pump()
	var thrown := harness.host_world.get_entity(&"object_1")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(6, 2))
		assert_int(thrown.carrier_slot).is_equal(-1)


func test_network_session_m3_send_methods_return_false_without_a_session() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	assert_bool(harness.host.network.send_attack(Vector2i(3, 2))).is_false()
	assert_bool(harness.host.network.send_pick_up(&"object_1")).is_false()
	assert_bool(harness.host.network.send_drop(&"object_1")).is_false()
	assert_bool(harness.host.network.send_throw(&"object_1", Vector2i(3, 2))).is_false()


func test_session_codec_outcome_round_trip_preserves_carrier_slot_and_a_carried_object() -> void:
	var floor := FloorSnapshot.new()
	floor.number = 1
	floor.turn_count = 2
	floor.turn_slot = 1
	var carried := EntityState.new()
	carried.id = &"object_1"
	carried.kind = &"torch"
	carried.category = EntityState.Category.OBJECT
	carried.floor_number = 1
	carried.position = Vector2i(2, 2)
	carried.carrier_slot = 2
	var tags: Array[StringName] = [&"Burning"]
	carried.tags = tags
	var entities: Array[EntityState] = [carried]
	floor.entities = entities
	var floors: Array[FloorSnapshot] = [floor]
	var snapshot := WorldSnapshot.new()
	snapshot.floors = floors
	var outcome := ActionOutcome.new()
	outcome.accepted = true
	outcome.snapshot = snapshot
	var decoded := SessionCodec.decode_outcome(SessionCodec.encode_outcome(outcome))
	assert_object(decoded).is_not_null()
	if decoded == null:
		return
	var decoded_carried := TestSupport.entity_by_id(decoded.snapshot, &"object_1")
	assert_object(decoded_carried).is_not_null()
	if decoded_carried != null:
		assert_int(decoded_carried.carrier_slot).is_equal(2)
		assert_array(decoded_carried.tags).contains_exactly([&"Burning"])


func test_session_codec_outcome_round_trip_preserves_victory_reached_and_multiple_floors() -> void:
	var catalog := DungeonCatalog.new()
	var world := WorldState.new()
	for floor: FloorDefinition in catalog.get_all_floors():
		world.seed_floor(floor)
	world.add_character(1, 5, &"player", Vector2i(18, 12), 20)
	world.set_victory_reached(true)
	var outcome := ActionOutcome.new()
	outcome.accepted = true
	outcome.message = "Victory! The goal was reached, and the dungeon stays open."
	outcome.message_slot = -1
	outcome.turn_ended = true
	outcome.snapshot = world.get_snapshot()
	var decoded := SessionCodec.decode_outcome(SessionCodec.encode_outcome(outcome))
	assert_object(decoded).is_not_null()
	if decoded == null or decoded.snapshot == null:
		return
	assert_bool(decoded.snapshot.victory_reached).is_true()
	assert_int(decoded.snapshot.floors.size()).is_equal(5)
	var character := TestSupport.character_for_slot(decoded.snapshot, 1)
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.floor_number).is_equal(5)
		assert_that(character.position).is_equal(Vector2i(18, 12))


func test_network_session_send_reset_host_succeeds_and_client_is_refused_with_host_only_message() -> void:
	var harness := MultiPeerHarness.new(DungeonCatalog.new())
	assert_bool(harness.host.network.send_reset()).is_false()
	harness.host.network.host_session()
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host_world.set_victory_reached(true)
	harness.clear_records()
	assert_bool(client.network.send_reset()).is_true()
	harness.pump()
	assert_bool(harness.host_world.is_victory_reached()).is_true()
	assert_bool(client.outcomes.is_empty()).is_false()
	if not client.outcomes.is_empty():
		assert_str(client.outcomes[client.outcomes.size() - 1].message).is_equal(
			"Only the host can reset the dungeon."
		)
	if not harness.host.outcomes.is_empty():
		assert_str(harness.host.outcomes[harness.host.outcomes.size() - 1].message).is_empty()
	assert_bool(harness.host.network.send_reset()).is_true()
	harness.pump()
	assert_bool(harness.host_world.is_victory_reached()).is_false()


func test_session_codec_outcome_round_trip_preserves_tag_timers() -> void:
	var world := WorldState.new()
	world.seed_floor(
		TestSupport.make_floor(
			PackedStringArray(["#####", "#...#", "#...#", "#####"]),
			Vector2i(1, 1),
			[],
			[TestSupport.make_spawn(&"guardian", Vector2i(2, 1), 12)]
		)
	)
	world.add_tag(&"creature_1", &"Frozen")
	world.set_tag_timer(&"creature_1", &"Frozen", 3)
	var outcome := ActionOutcome.new()
	outcome.accepted = true
	outcome.snapshot = world.get_snapshot()
	var decoded := SessionCodec.decode_outcome(SessionCodec.encode_outcome(outcome))
	assert_object(decoded).is_not_null()
	if decoded == null or decoded.snapshot == null:
		return
	var guardian := TestSupport.entity_by_id(decoded.snapshot, &"creature_1")
	assert_object(guardian).is_not_null()
	if guardian != null:
		assert_array(guardian.tags).contains_exactly([&"Frozen"])
		assert_int(guardian.tag_timers.get(&"Frozen", 0)).is_equal(3)


func test_network_session_client_eat_intent_reaches_host_and_heals_sender() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"edible_ration", Vector2i(2, 2), 0, [&"Edible"])]
	)
	var harness := _m3_started_host(definition)
	var client := harness.make_client()
	client.network.join_session("")
	harness.pump()
	harness.host_world.damage_entity(&"player_2", 8)
	harness.host_world.attach_object(&"object_1", 2)
	harness.host.network.send_wait()
	harness.pump()
	assert_bool(client.network.send_eat(&"object_1")).is_true()
	harness.pump()
	var second := TestSupport.character_for_slot(harness.host_world.get_snapshot(), 2)
	assert_object(second).is_not_null()
	if second != null:
		assert_int(second.health).is_equal(17)
	assert_object(harness.host_world.get_entity(&"object_1")).is_null()


func _m3_started_host(definition: FloorDefinition) -> MultiPeerHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	var result := harness.host.network.host_session()
	assert_bool(result.ok).is_true()
	return harness