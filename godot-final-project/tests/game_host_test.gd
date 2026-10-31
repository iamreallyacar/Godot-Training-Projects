extends GdUnitTestSuite
# Checks that a new game starts correctly and reaches a client only as results
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/Turn Rules#Multiplayer and Defeat


func test_new_game_is_one_wild_map() -> void:
	var host: GameHost = GameHost.new()
	assert_int(host.map.size).is_equal(50)


func test_player_starts_at_the_center_of_the_map() -> void:
	var host: GameHost = GameHost.new()
	assert_object(host.player.tile).is_equal(Vector2i(25, 25))


func test_client_knows_nothing_until_told() -> void:
	var client: GameClient = GameClient.new()
	assert_bool(client.has_map()).is_false()


func test_client_receives_the_map_when_it_joins() -> void:
	var host: GameHost = GameHost.new()
	var client: GameClient = GameClient.new()
	host.join(client)
	assert_bool(client.has_map()).is_true()
	assert_int(client.map_size).is_equal(50)
	assert_int(client.objects.size()).is_equal(1)


func test_client_holds_a_copy_not_the_hosts_state() -> void:
	var host: GameHost = GameHost.new()
	var client: GameClient = GameClient.new()
	host.join(client)
	host.player.tile = Vector2i(1, 1)
	var entry: Dictionary = client.objects[0]
	assert_object(entry["tile"]).is_equal(Vector2i(25, 25))
