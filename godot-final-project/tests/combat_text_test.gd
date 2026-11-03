extends GdUnitTestSuite
# Checks what a player is told about an attack
# Covers: Requirements/Auto Combat#Single Attacks


# Returns a client that knows the new game, and the host it joined
func _joined_client() -> GameClient:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	return client


func test_a_miss_says_miss() -> void:
	assert_str(CombatText.text_for(false, 0)).is_equal("miss")


func test_a_hit_for_0_says_0_so_it_is_not_mistaken_for_a_miss() -> void:
	assert_str(CombatText.text_for(true, 0)).is_equal("0")


func test_a_hit_says_its_damage() -> void:
	assert_str(CombatText.text_for(true, 3)).is_equal("3")


func test_the_client_passes_on_an_attack_it_is_told_about() -> void:
	var client: GameClient = _joined_client()
	var heard: Array[Dictionary] = []
	client.object_attacked.connect(func(target: int, hit: bool, damage: int) -> void:
		heard.append({"target": target, "hit": hit, "damage": damage}))
	var enemy_id: int = client.objects[1]["id"]
	client.receive_result({"type": "attacked", "id": client.player_id, "target": enemy_id, "hit": true, "damage": 2})
	assert_array(heard).is_equal([{"target": enemy_id, "hit": true, "damage": 2}])
