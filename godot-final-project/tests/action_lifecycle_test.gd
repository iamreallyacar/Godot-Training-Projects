extends GdUnitTestSuite
# Checks what actions cost, actions that continue over turns, and actions that cost no turn
# Covers: Requirements/Turn Rules#What a Turn Costs
# Covers: Requirements/Turn Rules#Player Actions Over Several Turns
# Covers: Requirements/Turn Rules#When Time Moves

const STEP: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_TICKS: float = 100.0
const ONE_TURN_SECONDS: float = 0.2

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject


# Starts every test on a fresh world
func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)


# Returns the Next Turn of the player
func _next_turn() -> float:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	return actor.next_turn


# Gives the player an action and runs the cycle without letting time pass
func _act(action: Action) -> Array[Dictionary]:
	var results: Array[Dictionary] = _turns.set_action(_player, action)
	results.append_array(_turns.advance(0.0))
	return results


# Returns how many results of a type are in a list
func _count(results: Array[Dictionary], result_type: String) -> int:
	var count: int = 0
	for result: Dictionary in results:
		if result["type"] == result_type:
			count += 1
	return count


func test_a_multi_turn_cost_is_paid_before_the_action_runs() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(3)
	_act(action)
	assert_int(action.steps_taken).is_equal(1)
	assert_float(action.next_turns_seen[0]).is_equal(3.0 * ONE_TURN_TICKS)


func test_a_player_waits_out_the_rest_of_a_multi_turn_cost() -> void:
	_act(TestActions.Scripted.new(3))
	assert_int(_count(_turns.advance(2.0 * ONE_TURN_SECONDS), "ready")).is_equal(0)
	assert_float(_next_turn()).is_equal_approx(ONE_TURN_TICKS, 0.001)
	assert_int(_count(_turns.advance(ONE_TURN_SECONDS), "ready")).is_equal(1)


func test_the_cost_is_read_when_the_action_runs() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1)
	_act(ActionCatalog.make(STEP))
	_turns.set_action(_player, action)
	action.turns = 2
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn()).is_equal(2.0 * ONE_TURN_TICKS)


func test_an_action_that_continues_does_one_step_each_turn() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1, 3)
	_act(action)
	assert_int(action.steps_taken).is_equal(1)
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(2)
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(3)


func test_each_step_of_an_action_that_continues_pays_its_cost() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(2, 2)
	_act(action)
	_turns.advance(2.0 * ONE_TURN_SECONDS)
	assert_array(action.next_turns_seen).is_equal([2.0 * ONE_TURN_TICKS, 2.0 * ONE_TURN_TICKS])


func test_a_player_is_told_they_are_ready_only_when_it_finishes() -> void:
	_act(TestActions.Scripted.new(1, 2))
	assert_int(_count(_turns.advance(ONE_TURN_SECONDS), "ready")).is_equal(0)
	assert_int(_count(_turns.advance(ONE_TURN_SECONDS), "ready")).is_equal(1)


func test_an_action_that_finished_takes_no_more_steps() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1, 2)
	_act(action)
	_turns.advance(10.0 * ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(2)
	assert_float(_next_turn()).is_equal(0.0)


func test_an_action_that_cannot_make_progress_is_cancelled_and_spends_no_turn() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1, 3)
	_act(action)
	action.possible = false
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(1)
	assert_float(_next_turn()).is_equal(0.0)
	assert_int(_count(results, "ready")).is_equal(1)


func test_a_new_action_replaces_the_current_one_on_the_next_turn() -> void:
	var old: TestActions.Scripted = TestActions.Scripted.new(1, 3)
	var replacement: TestActions.Scripted = TestActions.Scripted.new()
	_act(old)
	_turns.set_action(_player, replacement)
	assert_int(replacement.steps_taken).is_equal(0)
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(old.steps_taken).is_equal(1)
	assert_int(replacement.steps_taken).is_equal(1)


func test_a_dropped_action_takes_no_more_steps() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1, 3)
	_act(action)
	_turns.drop_action(_player)
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(1)


func test_time_moves_while_an_action_continues() -> void:
	_act(TestActions.Scripted.new(1, 2))
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn()).is_equal(ONE_TURN_TICKS)
	_turns.advance(ONE_TURN_SECONDS / 2.0)
	assert_float(_next_turn()).is_equal_approx(ONE_TURN_TICKS / 2.0, 0.001)


func test_a_no_turn_action_runs_at_once_while_the_player_is_paying() -> void:
	var free: TestActions.Scripted = TestActions.Scripted.new(0)
	_act(ActionCatalog.make(STEP))
	_turns.set_action(_player, free)
	assert_int(free.steps_taken).is_equal(1)


func test_a_no_turn_action_adds_nothing_to_next_turn() -> void:
	_act(ActionCatalog.make(STEP))
	_turns.set_action(_player, TestActions.Scripted.new(0))
	assert_float(_next_turn()).is_equal(ONE_TURN_TICKS)


func test_a_no_turn_action_does_not_replace_the_queued_action() -> void:
	var queued: TestActions.Scripted = TestActions.Scripted.new()
	_act(ActionCatalog.make(STEP))
	_turns.set_action(_player, queued)
	_turns.set_action(_player, TestActions.Scripted.new(0))
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(queued.steps_taken).is_equal(1)


func test_a_no_turn_action_does_not_stop_one_that_continues() -> void:
	var walking: TestActions.Scripted = TestActions.Scripted.new(1, 2)
	_act(walking)
	_turns.set_action(_player, TestActions.Scripted.new(0))
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(walking.steps_taken).is_equal(2)


func test_a_no_turn_action_needs_no_time() -> void:
	_act(TestActions.Scripted.new(0))
	assert_bool(_turns.is_ready(_player)).is_true()


func test_a_no_turn_action_returns_its_results_with_their_audience() -> void:
	var free: TestActions.Scripted = TestActions.Scripted.new(0)
	free.on_step = func(context: ActionContext) -> void:
		context.tell({"type": "note", "id": 0}, Audience.on_map(_world, GameWorld.START_MAP))
	var results: Array[Dictionary] = _turns.set_action(_player, free)
	assert_str(results[0]["type"]).is_equal("note")
	assert_bool(TestActions.hears(results[0], _player)).is_true()


func test_a_ready_player_hears_they_are_still_ready_after_a_no_turn_action() -> void:
	assert_int(_count(_turns.set_action(_player, TestActions.Scripted.new(0)), "ready")).is_equal(1)


func test_a_paying_player_hears_nothing_after_a_no_turn_action() -> void:
	_act(ActionCatalog.make(STEP))
	assert_int(_count(_turns.set_action(_player, TestActions.Scripted.new(0)), "ready")).is_equal(0)


func test_a_player_with_a_queued_action_hears_nothing_after_a_no_turn_action() -> void:
	_act(ActionCatalog.make(STEP))
	_turns.advance(ONE_TURN_SECONDS / 2.0)
	_turns.set_action(_player, ActionCatalog.make(STEP))
	assert_int(_count(_turns.set_action(_player, TestActions.Scripted.new(0)), "ready")).is_equal(0)


func test_a_no_turn_action_that_cannot_happen_does_nothing() -> void:
	var free: TestActions.Scripted = TestActions.Scripted.new(0)
	free.possible = false
	var results: Array[Dictionary] = _turns.set_action(_player, free)
	assert_int(free.steps_taken).is_equal(0)
	assert_int(_count(results, "ready")).is_equal(1)


func test_a_no_turn_action_that_says_it_continues_is_a_mistake() -> void:
	await assert_error(func() -> void: _turns.set_action(_player, TestActions.Scripted.new(0, 2))).is_runtime_error(
		"Assertion failed: An action that costs no turn cannot continue, as nothing would run its next step"
	)


func test_a_queued_action_whose_cost_fell_to_nothing_still_costs_a_turn() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1)
	_act(ActionCatalog.make(STEP))
	_turns.set_action(_player, action)
	action.turns = 0
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn()).is_equal(ONE_TURN_TICKS)
