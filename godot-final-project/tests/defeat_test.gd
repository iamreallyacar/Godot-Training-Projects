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
	_context.raise(object, HealthTag.DAMAGED, {"amount": amount}, null)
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
	assert_array(_types(results)).is_equal(["object_changed"])
	assert_int(results[0]["id"]).is_equal(_enemy.id)
	assert_int(results[0]["fields"]["hp"]).is_equal(4)


func test_damage_below_0_hp_leaves_0() -> void:
	_damage(_enemy, 100)
	assert_int(_hp(_enemy)).is_equal(0)


func test_an_object_above_0_hp_stays_on_the_map() -> void:
	_damage(_enemy, 5)
	assert_array(_world.start_map().objects).contains([_enemy])


func test_reaching_0_hp_removes_the_object_after_clients_hear_the_hp() -> void:
	var results: Array[Dictionary] = _damage(_enemy, 6)
	assert_array(_types(results)).is_equal(["object_changed", "removed"])
	assert_bool(_world.start_map().objects.has(_enemy)).is_false()
	assert_int(_enemy.location).is_equal(Location.Kind.UNPLACED)


func test_two_blows_in_one_action_defeat_an_object_once() -> void:
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6}, null)
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6}, null)
	_context.run()
	assert_int(_types(_context.results).count("removed")).is_equal(1)


func test_two_blows_in_one_action_are_heard_as_one_defeat() -> void:
	var heard: Array[String] = []
	_enemy.add_tag(TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED], heard))
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6}, null)
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6}, null)
	_context.run()
	assert_array(heard).is_equal(["before After Health:defeated", "After Health:defeated"])


func test_a_tag_added_after_health_hears_the_defeat_with_the_object_on_its_tile() -> void:
	var tile: Vector2i = _enemy.tile
	var on_tile: Array[bool] = []
	var after_health: TestEvents.Hearing = TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED], [])
	after_health.on_event = func(event: GameEvent, _context_: ActionContext) -> void:
		on_tile.append(_world.start_map().objects_at(tile).has(event.object))
	_enemy.add_tag(after_health)
	_damage(_enemy, 6)
	assert_array(on_tile).is_equal([true])
	assert_bool(_world.has_object(_enemy.id)).is_false()


func test_a_subscriber_hears_the_defeat_with_the_object_on_its_tile() -> void:
	var tile: Vector2i = _enemy.tile
	var on_tile: Array[bool] = []
	var subscriber: TestEvents.Subscriber = TestEvents.Subscriber.new("World", [])
	subscriber.on_event = func(event: GameEvent, _context_: ActionContext) -> void:
		on_tile.append(_world.start_map().objects_at(tile).has(event.object))
	_world.subscribe(HealthTag.DEFEATED, subscriber)
	_damage(_enemy, 6)
	assert_array(on_tile).is_equal([true])


func test_what_a_defeat_tells_clients_comes_before_the_object_is_removed() -> void:
	var after_health: TestEvents.Hearing = TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED], [])
	after_health.on_event = func(_event: GameEvent, context: ActionContext) -> void: context.tell({"type": "fell"}, Audience.everyone())
	_enemy.add_tag(after_health)
	assert_array(_types(_damage(_enemy, 6))).is_equal(["object_changed", "fell", "removed"])


func test_an_event_a_defeat_sets_off_still_finds_the_object_on_its_tile() -> void:
	var tile: Vector2i = _enemy.tile
	var on_tile: Array[bool] = []
	var after_health: TestEvents.Hearing = TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED, &"fell"], [])
	after_health.on_event = func(event: GameEvent, context: ActionContext) -> void:
		if event.name == HealthTag.DEFEATED:
			context.raise(event.object, &"fell", {}, null)
		else:
			on_tile.append(_world.start_map().objects_at(tile).has(event.object))
	_enemy.add_tag(after_health)
	_damage(_enemy, 6)
	assert_array(on_tile).is_equal([true])


func test_damage_passes_its_source_on_to_the_defeat() -> void:
	var player: GameObject = _world.player_in_slot(1)
	var heard: Array[String] = []
	_enemy.add_tag(TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED], heard))
	_context.raise(_enemy, HealthTag.DAMAGED, {"amount": 6}, player)
	_context.run()
	assert_array(heard).contains(["After Health:defeated<%d" % player.id])


func test_a_stopped_defeat_leaves_the_object_on_the_map_at_0_hp() -> void:
	var after_health: TestEvents.Hearing = TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED], [])
	after_health.stops = true
	_enemy.add_tag(after_health)
	assert_array(_types(_damage(_enemy, 6))).is_equal(["object_changed"])
	assert_int(_hp(_enemy)).is_equal(0)
	assert_bool(_world.start_map().objects.has(_enemy)).is_true()


func test_a_subscriber_can_stop_a_defeat() -> void:
	var subscriber: TestEvents.Subscriber = TestEvents.Subscriber.new("World", [])
	subscriber.stops = true
	_world.subscribe(HealthTag.DEFEATED, subscriber)
	_damage(_enemy, 6)
	assert_bool(_world.start_map().objects.has(_enemy)).is_true()


func test_a_blow_after_a_stopped_defeat_tries_again() -> void:
	var after_health: TestEvents.Hearing = TestEvents.Hearing.new("After Health", [HealthTag.DEFEATED], [])
	after_health.stops = true
	_enemy.add_tag(after_health)
	_damage(_enemy, 6)
	after_health.stops = false
	_context = ActionContext.new(_world)
	assert_array(_types(_damage(_enemy, 1))).is_equal(["removed"])


func test_a_defeated_object_no_longer_takes_turns() -> void:
	var turns: TurnCycle = TurnCycle.new(_world)
	var enemy_actor: ActorTag = _enemy.tag(ActorTag.NAME)
	_damage(_enemy, 6)
	turns.set_action(_world.player_in_slot(1), ActionCatalog.make({"type": "move", "direction": Vector2i.DOWN}))
	turns.advance(1.0)
	assert_float(enemy_actor.next_turn).is_equal(0.0)


func test_removing_an_object_not_in_the_world_fails() -> void:
	_world.remove(_enemy)
	await assert_error(func() -> void: _world.remove(_enemy)) \
		.is_runtime_error("Assertion failed: Object %d is not in this world" % _enemy.id)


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
	client.receive_result({"type": "object_changed", "id": enemy_id, "fields": {"hp": 2}})
	assert_int(client.objects[1]["hp"]).is_equal(2)
	client.receive_result({"type": "removed", "id": enemy_id})
	assert_int(client.objects.size()).is_equal(2)
	assert_array(removed).is_equal([enemy_id])
