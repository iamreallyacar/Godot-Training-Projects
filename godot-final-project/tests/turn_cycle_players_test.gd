extends GdUnitTestSuite
# Checks how several players share the turn cycle
# Covers: Requirements/Turn Rules#Who Acts
# Covers: Requirements/Turn Rules#Pacing
# Covers: Requirements/Turn Rules#What a Turn Costs
# Covers: Requirements/Turn Rules#Multiplayer and Defeat

const STEP: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_SECONDS: float = 0.2
const MAX_SEEDS: int = 1000

var _world: GameWorld
var _turns: TurnCycle


# Starts every test on a fresh world
func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)


# Returns the Next Turn of an object
func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn


# Sets the Next Turn of an object
func _set_next_turn(object: GameObject, ticks: float) -> void:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	actor.next_turn = ticks


# Sets the SPD of an object
func _set_spd(object: GameObject, spd: int) -> void:
	var attributes: AttributesTag = object.tag(AttributesTag.NAME)
	var from_tags: int = Stats.attribute(object, AttributesTag.SPD) - attributes.change(AttributesTag.SPD)
	attributes.changes[AttributesTag.SPD] = spd - from_tags


# Gives the slot 1 player an action and runs the cycle without letting time pass
func _act(action: Dictionary) -> Array[Dictionary]:
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(action))
	return _turns.advance(0.0)


# Puts a second player beside the first, both beside the enemy with 1 HP left
func _two_players_beside_a_weak_enemy() -> GameObject:
	var enemy: GameObject = _world.start_map().objects[1]
	var health: HealthTag = enemy.tag(HealthTag.NAME)
	health.hp = 1
	var second: GameObject = NewGame.add_player(_world, 2)
	_world.move(_world.player_in_slot(1), _world.player_in_slot(1).place.at_tile(enemy.tile + Vector2i.LEFT))
	_world.move(second, second.place.at_tile(enemy.tile + Vector2i.DOWN))
	return second


# Returns a click attacking an object
func _attack(target: GameObject) -> Dictionary:
	return {"type": "click", "button": Interaction.LEFT, "tile": target.tile, "focus": target.id}


# Sets the world's random numbers so the next attack on a target deals damage
func _make_next_attack_hit(attacker: GameObject, target: GameObject) -> void:
	for attempt: int in MAX_SEEDS:
		_world.rng.seed = attempt
		var state: int = _world.rng.state
		var attack: Dictionary = AttackRules.attack(attacker, target, _world.rng)
		var damage: int = attack["damage"]
		_world.rng.state = state
		if damage > 0:
			return
	assert(false, "No seed made the attack hit")


# Returns how many results of a type are in a list
func _count(results: Array[Dictionary], result_type: String) -> int:
	var count: int = 0
	for result: Dictionary in results:
		if result["type"] == result_type:
			count += 1
	return count


func test_players_ready_on_the_same_tick_act_in_slot_order() -> void:
	TestActions.remove_npcs(_world)
	var second: GameObject = NewGame.add_player(_world, 2)
	_set_next_turn(_world.player_in_slot(1), 100.0)
	_set_next_turn(second, 100.0)
	_turns.set_action(second, ActionCatalog.make(STEP))
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(STEP))
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(results[0]["id"]).is_equal(_world.player_in_slot(1).id)
	assert_int(results[1]["id"]).is_equal(second.id)


func test_two_players_act_at_once_when_both_are_ready() -> void:
	var second: GameObject = NewGame.add_player(_world, 2)
	var start: Vector2i = second.tile
	_act(STEP)
	_turns.set_action(second, ActionCatalog.make(STEP))
	_turns.advance(0.0)
	assert_object(second.tile).is_equal(start + Vector2i(1, 0))


func test_the_rate_uses_the_mean_spd_of_every_player() -> void:
	var second: GameObject = NewGame.add_player(_world, 2)
	_set_spd(second, 300)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal_approx(50.0, 0.000001)


func test_an_idle_player_counts_down_while_another_pays() -> void:
	var second: GameObject = NewGame.add_player(_world, 2)
	_set_next_turn(second, 40.0)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(second)).is_equal(0.0)


func test_a_player_whose_target_was_just_defeated_pays_nothing() -> void:
	var second: GameObject = _two_players_beside_a_weak_enemy()
	var enemy: GameObject = _world.start_map().objects[1]
	_make_next_attack_hit(_world.player_in_slot(1), enemy)
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(_attack(enemy)))
	_turns.set_action(second, ActionCatalog.make(_attack(enemy)))
	var results: Array[Dictionary] = _turns.advance(0.0)
	assert_bool(_world.start_map().objects.has(enemy)).is_false()
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(100.0)
	assert_float(_next_turn(second)).is_equal(0.0)
	assert_int(_count(results, "attacked")).is_equal(1)


func test_a_player_whose_target_was_just_defeated_is_told_they_are_still_ready() -> void:
	var second: GameObject = _two_players_beside_a_weak_enemy()
	var enemy: GameObject = _world.start_map().objects[1]
	_make_next_attack_hit(_world.player_in_slot(1), enemy)
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(_attack(enemy)))
	_turns.set_action(second, ActionCatalog.make(_attack(enemy)))
	var results: Array[Dictionary] = _turns.advance(0.0)
	assert_int(_count(results, "ready")).is_equal(1)
	assert_int(results[results.size() - 1]["id"]).is_equal(second.id)


func test_a_player_ready_on_the_tick_their_target_falls_is_told_once() -> void:
	var second: GameObject = _two_players_beside_a_weak_enemy()
	var enemy: GameObject = _world.start_map().objects[1]
	_set_next_turn(_world.player_in_slot(1), 100.0)
	_set_next_turn(second, 100.0)

	# An attack of the enemy's own would use up the roll
	_set_next_turn(enemy, 1000.0)
	_make_next_attack_hit(_world.player_in_slot(1), enemy)
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(_attack(enemy)))
	_turns.set_action(second, ActionCatalog.make(_attack(enemy)))
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(second)).is_equal(0.0)
	assert_int(_count(results, "ready")).is_equal(1)
