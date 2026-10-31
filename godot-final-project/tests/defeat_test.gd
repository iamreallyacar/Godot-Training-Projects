extends GdUnitTestSuite
# Checks that damage lowers HP, and that an object at 0 HP is defeated and leaves the map
# Covers: Requirements/Stats#Stats
# Covers: Requirements/Death#Terminology
# Covers: Requirements/Death#Defeat and Drops
# Covers: Requirements/Turn Rules#Multiplayer and Defeat

var _world: GameWorld
var _enemy: GameObject
var _context: ActionContext


# Starts every test on a fresh world with the enemy at full HP
func before_test() -> void:
	_world = NewGame.start()
	_enemy = _world.start_map().objects[1]
	_context = ActionContext.new(_world)


# Deals damage to the enemy and returns what clients are told
func _damage(object: GameObject, amount: int) -> Array[Dictionary]:
	_context.raise(object, HealthTag.DAMAGED, {"amount": amount})
	_context.run()
	return _context.results


# Returns the HP of an object
func _hp(object: GameObject) -> int:
	var health: HealthTag = object.tag(HealthTag.NAME)
	return health.hp


# Returns the types of some results, in order
func _types(results: Array[Dictionary]) -> Array[String]:
	var types: Array[String] = []
	for result: Dictionary in results:
		var result_type: String = result["type"]
		types.append(result_type)
	return types


func test_damage_lowers_hp_and_clients_hear_the_new_value() -> void:
	var results: Array[Dictionary] = _damage(_enemy, 2)
	assert_int(_hp(_enemy)).is_equal(4)
	assert_array(results).is_equal([{"type": "hp_changed", "id": _enemy.id, "hp": 4}])


func test_damage_below_0_hp_leaves_0() -> void:
	_damage(_enemy, 100)
	assert_int(_hp(_enemy)).is_equal(0)


func test_an_object_above_0_hp_stays_on_the_map() -> void:
	_damage(_enemy, 5)
	assert_array(_world.start_map().objects).contains([_enemy])


func test_reaching_0_hp_removes_the_object_after_clients_hear_the_hp() -> void:
	var results: Array[Dictionary] = _damage(_enemy, 6)
	assert_array(_types(results)).is_equal(["hp_changed", "removed"])
	assert_array(_world.start_map().objects).not_contains([_enemy])
	assert_int(_enemy.location).is_equal(Location.Kind.UNPLACED)


func test_two_blows_in_one_action_defeat_an_object_once() -> void:
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6})
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6})
	_context.run()
	assert_int(_types(_context.results).count("removed")).is_equal(1)


func test_a_defeated_object_no_longer_takes_turns() -> void:
	var turns: TurnCycle = TurnCycle.new(_world)
	var enemy_actor: ActorTag = _enemy.tag(ActorTag.NAME)
	_damage(_enemy, 6)
	turns.set_action(_world.player_in_slot(1), {"type": "move", "direction": Vector2i.DOWN})
	turns.advance(1.0)
	assert_float(enemy_actor.next_turn).is_equal(0.0)


func test_removing_an_object_not_on_the_map_fails() -> void:
	_world.start_map().remove(_enemy)
	await assert_error(func() -> void: _world.start_map().remove(_enemy)) \
		.is_runtime_error("Assertion failed: Object %d is not on this map" % _enemy.id)


func test_a_defeated_player_fails_until_player_defeat_exists() -> void:
	await assert_error(func() -> void: DefeatRules.defeat(_world.player_in_slot(1), _context)) \
		.is_runtime_error("Assertion failed: Player defeat is not built, and nothing can defeat a player yet")


func test_a_client_tracks_hp_and_forgets_a_removed_object() -> void:
	var host: GameHost = GameHost.new(NewGame.start())
	var client: GameClient = GameClient.new()
	var removed: Array[int] = []
	host.join(client)
	client.object_removed.connect(func(id: int) -> void: removed.append(id))
	var enemy_id: int = client.objects[1]["id"]
	client.receive_result({"type": "hp_changed", "id": enemy_id, "hp": 2})
	assert_int(client.objects[1]["hp"]).is_equal(2)
	client.receive_result({"type": "removed", "id": enemy_id})
	assert_int(client.objects.size()).is_equal(2)
	assert_array(removed).is_equal([enemy_id])
