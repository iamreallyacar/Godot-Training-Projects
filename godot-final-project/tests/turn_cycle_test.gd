extends GdUnitTestSuite
# Checks who acts, when, and what each action costs
# Covers: Requirements/Turn Rules#Next Turn
# Covers: Requirements/Turn Rules#When Time Moves
# Covers: Requirements/Turn Rules#Pacing
# Covers: Requirements/Turn Rules#Who Acts
# Covers: Requirements/Turn Rules#What a Turn Costs
# Covers: Requirements/Turn Rules#Player Actions Over Several Turns

const STEP: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const BLOCKED_STEP: Dictionary = {"type": "move", "direction": Vector2i(-1, 0)}
const ONE_TURN_SECONDS: float = 0.2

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


# Puts a computer-controlled Actor on the map
func _place_npc(spd: int) -> GameObject:
	var npc: GameObject = GameObject.new()
	npc.add_tag(AttributesTag.new({AttributesTag.SPD: spd}))
	npc.add_tag(ActorTag.new(Relations.DEFAULT_HOSTILE))
	_world.place(npc, GameWorld.START_MAP, Vector2i(1, 1))
	return npc


# Gives the player an action and runs the cycle without letting time pass
func _act(action: Dictionary) -> Array[Dictionary]:
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(action))
	return _turns.advance(0.0)


# Returns how many results of a type are in a list
func _count(results: Array[Dictionary], result_type: String) -> int:
	var count: int = 0
	for result: Dictionary in results:
		if result["type"] == result_type:
			count += 1
	return count


func test_a_turn_lasts_ten_thousand_over_spd_ticks() -> void:
	_act(STEP)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(100.0)


func test_a_turn_length_is_not_rounded() -> void:
	_set_spd(_world.player_in_slot(1), 30)
	_act(STEP)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal_approx(10000.0 / 30.0, 0.000001)


func test_a_ready_player_acts_at_once() -> void:
	_act(STEP)
	assert_object(_world.player_in_slot(1).tile).is_equal(Vector2i(26, 25))


func test_a_change_of_spd_applies_from_the_next_action() -> void:
	_act(STEP)
	_set_spd(_world.player_in_slot(1), 50)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(100.0)
	_turns.advance(ONE_TURN_SECONDS)
	_act(STEP)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(200.0)


func test_next_turn_counts_down_and_stops_at_zero() -> void:
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS / 2.0)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal_approx(50.0, 0.000001)
	_turns.advance(ONE_TURN_SECONDS * 10.0)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(0.0)


func test_one_turn_at_mean_player_spd_takes_a_fifth_of_a_second() -> void:
	_set_spd(_world.player_in_slot(1), 50)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS * 0.99)
	assert_float(_next_turn(_world.player_in_slot(1))).is_greater(0.0)
	_turns.advance(ONE_TURN_SECONDS * 0.01)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(0.0)


func test_the_number_of_actors_does_not_change_the_rate() -> void:
	_place_npc(100)
	_place_npc(300)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS / 2.0)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal_approx(50.0, 0.000001)


func test_a_queued_action_waits_for_the_players_turn() -> void:
	_act(STEP)
	_act(STEP)
	assert_object(_world.player_in_slot(1).tile).is_equal(Vector2i(26, 25))
	_turns.advance(ONE_TURN_SECONDS)
	assert_object(_world.player_in_slot(1).tile).is_equal(Vector2i(27, 25))


func test_a_new_action_replaces_the_queued_one() -> void:
	_act(STEP)
	_act({"type": "move", "direction": Vector2i(1, 0)})
	_act({"type": "move", "direction": Vector2i(0, 1)})
	_turns.advance(ONE_TURN_SECONDS)
	assert_object(_world.player_in_slot(1).tile).is_equal(Vector2i(26, 26))


func test_a_blocked_action_costs_nothing() -> void:
	_world.move(_world.player_in_slot(1), _world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	_act(BLOCKED_STEP)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(0.0)


func test_a_blocked_action_is_cancelled_before_time_passes() -> void:
	var npc: GameObject = _place_npc(100)
	_world.move(_world.player_in_slot(1), _world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	_act(BLOCKED_STEP)
	_turns.advance(1.0)
	assert_float(_next_turn(npc)).is_equal(0.0)


func test_time_does_not_move_while_the_player_is_idle() -> void:
	var npc: GameObject = _place_npc(100)
	_set_next_turn(npc, 40.0)
	_turns.advance(1.0)
	assert_float(_next_turn(npc)).is_equal(40.0)


func test_time_moves_while_a_player_pays_off_a_single_turn() -> void:
	var npc: GameObject = _place_npc(100)
	_set_next_turn(npc, 300.0)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal_approx(200.0, 0.000001)


func test_time_stops_once_the_turn_is_paid_off() -> void:
	var npc: GameObject = _place_npc(100)
	_set_next_turn(npc, 300.0)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS * 2.0)
	assert_float(_next_turn(npc)).is_equal_approx(200.0, 0.000001)


func test_time_moves_for_a_queued_action_until_it_runs() -> void:
	_set_next_turn(_world.player_in_slot(1), 100.0)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS)
	assert_object(_world.player_in_slot(1).tile).is_equal(Vector2i(26, 25))


func test_an_npc_turn_costs_one_turn() -> void:
	var npc: GameObject = _place_npc(50)
	_act(STEP)
	assert_float(_next_turn(npc)).is_equal(200.0)


func test_a_player_acts_before_an_npc_ready_on_the_same_tick() -> void:
	var npc: GameObject = _place_npc(100)
	_set_next_turn(_world.player_in_slot(1), 100.0)
	_set_next_turn(npc, 100.0)
	_turns.set_action(_world.player_in_slot(1), ActionCatalog.make(STEP))
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_str(results[0]["type"]).is_equal("moved")
	assert_float(_next_turn(npc)).is_equal(100.0)


func test_an_npc_ready_when_time_stops_still_takes_its_turn() -> void:
	var npc: GameObject = _place_npc(100)
	_set_next_turn(npc, 100.0)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal(100.0)


func test_every_ready_npc_acts_on_the_same_tick() -> void:
	var first: GameObject = _place_npc(100)
	var second: GameObject = _place_npc(50)
	_act(STEP)
	assert_float(_next_turn(first)).is_equal(100.0)
	assert_float(_next_turn(second)).is_equal(200.0)


func test_an_npc_cannot_use_up_an_idle_players_turn() -> void:
	var npc: GameObject = _place_npc(200)
	_act(STEP)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(_world.player_in_slot(1))).is_equal(0.0)
	assert_float(_next_turn(npc)).is_greater(0.0)


func test_a_player_who_finishes_paying_is_told_once_they_are_ready() -> void:
	TestActions.remove_npcs(_world)
	_act(STEP)
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(_count(results, "ready")).is_equal(1)
	assert_int(results[0]["id"]).is_equal(_world.player_in_slot(1).id)
	assert_array(_turns.advance(ONE_TURN_SECONDS)).is_empty()


func test_a_ready_player_whose_action_is_cancelled_is_told_they_are_still_ready() -> void:
	_world.move(_world.player_in_slot(1), _world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	assert_int(_count(_act(BLOCKED_STEP), "ready")).is_equal(1)


func test_a_cancelled_action_while_paying_tells_ready_once_when_paid() -> void:
	_act(STEP)
	_world.move(_world.player_in_slot(1), _world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	assert_int(_count(_act(BLOCKED_STEP), "ready")).is_equal(0)
	assert_int(_count(_turns.advance(ONE_TURN_SECONDS), "ready")).is_equal(1)


func test_a_player_who_acts_on_arrival_is_not_told_they_are_ready() -> void:
	_act(STEP)
	_act(STEP)
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(_count(results, "ready")).is_equal(0)
	assert_int(_count(results, "moved")).is_equal(1)
