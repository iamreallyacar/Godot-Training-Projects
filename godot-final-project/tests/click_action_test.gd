extends GdUnitTestSuite
# Checks what a click does, and that only a click that does something costs a turn
# Covers: Requirements/Objects#Click Resolution
# Covers: Requirements/Auto Combat#Single Attacks
# Covers: Requirements/Turn Rules#What a Turn Costs

const ATTEMPTS_TO_LAND_A_HIT: int = 50

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject
var _enemy: GameObject


# Starts every test on a fresh world, with the player one tile from the enemy
func before_test() -> void:
	_world = NewGame.start()
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)
	_enemy = _world.start_map().objects[1]
	_world.move(_player, _player.place.at_tile(_enemy.tile + Vector2i(1, 1)))


# Returns a left click on a tile, with an object in focus or none
func _click(tile: Vector2i, focus: int) -> Dictionary:
	return {"type": "click", "button": Interaction.LEFT, "tile": tile, "focus": focus}


# Sends the player a click and returns the results
func _act(action: Dictionary) -> Array[Dictionary]:
	_turns.set_action(_player, ActionCatalog.make(action))
	return _turns.advance(0.0)


# Returns the Next Turn of the player
func _next_turn() -> float:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	return actor.next_turn


func test_clicking_a_neighbouring_enemy_attacks_it_for_one_turn() -> void:
	var results: Array[Dictionary] = _act(_click(_enemy.tile, _enemy.id))
	assert_str(results[0]["type"]).is_equal("attacked")
	assert_int(results[0]["id"]).is_equal(_player.id)
	assert_int(results[0]["target"]).is_equal(_enemy.id)
	assert_float(_next_turn()).is_greater(0.0)


func test_a_diagonal_neighbour_is_in_range_and_a_straight_one_too() -> void:
	_world.move(_player, _player.place.at_tile(_enemy.tile + Vector2i(0, 1)))
	assert_bool(TestActions.can_apply(_world, _player, _click(_enemy.tile, _enemy.id))).is_true()


func test_the_attacker_is_the_source_of_the_damage_and_of_the_defeat() -> void:
	var heard: Array[String] = []
	_enemy.add_tag(TestEvents.Hearing.new("Listening", [HealthTag.DAMAGED, HealthTag.DEFEATED], heard))
	var health: HealthTag = _enemy.tag(HealthTag.NAME)
	health.hp = 1
	for attempt: int in ATTEMPTS_TO_LAND_A_HIT:
		_world.rng.seed = attempt
		TestActions.apply(_world, _player, _click(_enemy.tile, _enemy.id))
		if not _world.has_object(_enemy.id):
			assert_array(heard).contains([
				"Listening:damaged<%d" % _player.id,
				"Listening:defeated<%d" % _player.id,
			])
			return
	fail("No attack did any damage")


func test_an_attack_says_whether_it_hit_and_the_damage() -> void:
	var results: Array[Dictionary] = _act(_click(_enemy.tile, _enemy.id))
	assert_dict(results[0]).contains_keys(["hit", "damage"])


func test_a_hit_for_damage_lowers_the_targets_hp_and_a_miss_does_not() -> void:
	var health: HealthTag = _enemy.tag(HealthTag.NAME)
	var results: Array[Dictionary] = []
	for attempt: int in ATTEMPTS_TO_LAND_A_HIT:
		var before: int = health.hp
		_world.rng.seed = attempt
		results = TestActions.apply(_world, _player, _click(_enemy.tile, _enemy.id))
		var damage: int = results[0]["damage"]
		assert_int(health.hp).is_equal(before - damage)
		if damage > 0:
			return
	fail("No attack did any damage")


func test_an_enemy_out_of_range_costs_nothing() -> void:
	_world.move(_player, _player.place.at_tile(_enemy.tile + Vector2i(2, 0)))
	var results: Array[Dictionary] = _act(_click(_enemy.tile, _enemy.id))
	assert_float(_next_turn()).is_equal(0.0)
	assert_str(results[0]["type"]).is_equal("ready")


func test_clicking_your_own_tile_waits_one_turn() -> void:
	var results: Array[Dictionary] = _act(_click(_player.tile, 0))
	assert_array(results).is_empty()
	assert_float(_next_turn()).is_greater(0.0)


func test_clicking_an_empty_tile_costs_nothing() -> void:
	_act(_click(Vector2i(0, 0), 0))
	assert_float(_next_turn()).is_equal(0.0)


func test_a_click_on_an_object_no_longer_there_costs_nothing() -> void:
	_act(_click(_enemy.tile + Vector2i.LEFT, _enemy.id))
	assert_float(_next_turn()).is_equal(0.0)


func test_a_click_naming_an_id_nothing_has_costs_nothing() -> void:
	_act(_click(_enemy.tile, 999))
	assert_float(_next_turn()).is_equal(0.0)


func test_the_players_own_character_cannot_be_the_focus() -> void:
	assert_bool(TestActions.can_apply(_world, _player, _click(_player.tile, _player.id))).is_false()


func test_a_friendly_object_with_health_is_not_attacked_by_left_click() -> void:
	var actor: ActorTag = _enemy.tag(ActorTag.NAME)
	actor.group = Relations.DEFAULT_FRIENDLY
	assert_bool(TestActions.can_apply(_world, _player, _click(_enemy.tile, _enemy.id))).is_false()


func test_a_fixed_enemy_cannot_be_attacked() -> void:
	_world.move(_enemy, Place.on_map(_enemy.map_id, _enemy.tile, Location.Kind.FIXED))
	assert_bool(TestActions.can_apply(_world, _player, _click(_enemy.tile, _enemy.id))).is_false()


func test_an_enemy_that_no_tag_gives_attack_cannot_be_attacked() -> void:
	var health: HealthTag = _enemy.tag(HealthTag.NAME)
	health.properties = {}
	assert_bool(TestActions.can_apply(_world, _player, _click(_enemy.tile, _enemy.id))).is_false()


func test_a_right_click_has_nothing_to_do_yet() -> void:
	var click: Dictionary = _click(_enemy.tile, _enemy.id)
	click["button"] = Interaction.RIGHT
	assert_bool(TestActions.can_apply(_world, _player, click)).is_false()


func test_the_highest_ranked_active_interaction_wins() -> void:
	var enemy_here: Dictionary = _click(_player.tile, _enemy.id)
	_world.move(_enemy, _enemy.place.at_tile(_player.tile))
	assert_array(_act(enemy_here)).is_empty()


func test_an_interaction_nothing_defines_fails() -> void:
	await assert_error(func() -> void: InteractionCatalog.find(&"Juggle")) \
		.is_runtime_error("Assertion failed: There is no interaction Juggle")
