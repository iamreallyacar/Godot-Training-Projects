extends GdUnitTestSuite
# Checks that the game reaches a client only as results, and that clients act only through the host
# Covers: Requirements/Turn Rules#Multiplayer and Defeat


# Returns a client that has joined the given host
func _joined_client(host: GameHost) -> GameClient:
	var client: GameClient = GameClient.new()
	host.join(client)
	return client


func test_client_knows_nothing_until_told() -> void:
	var client: GameClient = GameClient.new()
	assert_bool(client.has_map()).is_false()


func test_client_receives_the_map_when_it_joins() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	assert_bool(client.has_map()).is_true()
	assert_int(client.map_size).is_equal(50)
	assert_int(client.objects.size()).is_equal(3)


func test_client_holds_a_copy_not_the_hosts_state() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	host.world.move(host.world.player_in_slot(1), host.world.player_in_slot(1).place.at_tile(Vector2i(1, 1)))
	var entry: Dictionary = client.objects[0]
	assert_object(entry["tile"]).is_equal(Vector2i(25, 25))


func test_client_learns_which_object_is_its_player() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = _joined_client(host)
	assert_int(client.player_id).is_equal(host.world.player_in_slot(1).id)
	assert_object(client.player_tile()).is_equal(Vector2i(25, 25))


func test_a_sent_action_changes_the_host_and_comes_back_as_a_result() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = _joined_client(host)
	client.send_action({"type": "move", "direction": Vector2i(1, 0)})
	assert_object(host.world.player_in_slot(1).tile).is_equal(Vector2i(26, 25))
	assert_object(client.player_tile()).is_equal(Vector2i(26, 25))


func test_client_does_not_move_itself_before_the_host_answers() -> void:
	var client: GameClient = GameClient.new()
	client.receive_player(1)
	client.receive_map({"map_id": 1, "size": 50, "biome": "Field", "terrain": PackedByteArray(), "objects": [{"id": 1, "tile": Vector2i(25, 25), "sprite": "x"}]})
	client.send_action({"type": "move", "direction": Vector2i(1, 0)})
	assert_object(client.player_tile()).is_equal(Vector2i(25, 25))


func test_a_blocked_move_sends_the_client_nothing() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = _joined_client(host)
	host.world.move(host.world.player_in_slot(1), host.world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	var moves: Array[int] = []
	client.object_moved.connect(moves.append)
	client.send_action({"type": "move", "direction": Vector2i(-1, 0)})
	assert_array(moves).is_empty()


func test_an_action_sent_too_early_waits_for_the_host() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = _joined_client(host)
	client.send_action({"type": "move", "direction": Vector2i(1, 0)})
	client.send_action({"type": "move", "direction": Vector2i(1, 0)})
	assert_object(client.player_tile()).is_equal(Vector2i(26, 25))
	host.advance(0.2)
	assert_object(client.player_tile()).is_equal(Vector2i(27, 25))


func test_client_is_told_when_its_player_is_ready() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = _joined_client(host)
	client.send_action({"type": "move", "direction": Vector2i(1, 0)})
	assert_bool(client.player_ready).is_false()
	host.advance(0.2)
	assert_bool(client.player_ready).is_true()


func test_a_blocked_move_leaves_the_client_ready() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = _joined_client(host)
	host.world.move(host.world.player_in_slot(1), host.world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	client.send_action({"type": "move", "direction": Vector2i(-1, 0)})
	assert_bool(client.player_ready).is_true()


func test_sending_an_action_uses_up_ready() -> void:
	var client: GameClient = GameClient.new()
	client.player_ready = true
	client.send_action({"type": "move", "direction": Vector2i(1, 0)})
	assert_bool(client.player_ready).is_false()


func test_client_ignores_another_players_ready() -> void:
	var client: GameClient = GameClient.new()
	client.receive_player(1)
	client.receive_result({"type": "ready", "id": 2})
	assert_bool(client.player_ready).is_false()
