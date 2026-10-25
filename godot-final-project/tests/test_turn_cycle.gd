extends GdUnitTestSuite

# The turn cycle, one step at a time (TR-6 to TR-8, TR-11 to TR-13, TR-15 to TR-17, TR-18, TR-20, TR-21)

var _system: ActionSystem
var _maps: FakeMaps


# A fresh action system with no characters. It stays outside the scene tree, so nothing waits on its timer.
# The lock is held, so submitting an action never starts the real cycle; tests call run_step instead
func before_test() -> void:
	_maps = auto_free(FakeMaps.new())
	auto_free(_maps.world)
	_system = auto_free(ActionSystem.new())
	_system.maps = _maps
	_system.turn_manager = auto_free(TurnManager.new())
	_system.is_processing_turn = true


# Adds a player in a slot with Speed 100
func _add_player(slot: int) -> Character:
	var player: Character = auto_free(TestHelpers.make_character(100, slot))
	_maps.players[slot] = player
	_system.turn_manager.register_character(player, "home")
	return player


# Adds an NPC with Speed 100 that always waits
func _add_npc(entity_id: int) -> Character:
	var npc: Character = auto_free(TestHelpers.make_character(100, 0, entity_id))
	npc.set_controller(WaitController.new())
	_system.turn_manager.register_character(npc, "home")
	return npc


# TR-6: with no player action and no one ready, the cycle stops without passing time
func test_stops_when_no_player_needs_time() -> void:
	_add_player(1)
	_add_npc(1).consume_energy()

	# No step to take, so no ticks pass
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.STOP)
	assert_int(_system.turn_manager.ticks_passed).is_equal(0)


# TR-7: NPCs already ready still take their turns before the cycle stops
func test_ready_npcs_act_before_stopping() -> void:
	_add_player(1)
	var npc: Character = _add_npc(1)

	# The NPC spends its turn, then the cycle stops
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.ACT)
	assert_int(npc.current_energy).is_equal(-Character.ENERGY_PER_TURN)
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.STOP)


# TR-11, TR-13: a player who clicks while ready acts before a ready NPC
func test_ready_player_acts_before_npc() -> void:
	var player: Character = _add_player(1)
	var npc: Character = _add_npc(1)
	_system.submit_action(1, ScriptedAction.new())

	# Only the player spent energy
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.ACT)
	assert_int(player.current_energy).is_equal(-Character.ENERGY_PER_TURN)
	assert_int(npc.current_energy).is_equal(0)


# TR-6, TR-20: a long action passes time between its steps until it finishes, then the cycle stops
func test_long_action_runs_over_several_turns() -> void:
	_add_player(1)
	var action: ScriptedAction = ScriptedAction.new(1, 3)
	_system.submit_action(1, action)

	# Run steps until the cycle stops, with a cap in case it never does
	var steps: Array[ActionSystem.Step] = []
	for _attempt in 10:
		var step: ActionSystem.Step = _system.run_step()
		steps.append(step)
		if step == ActionSystem.Step.STOP:
			break

	# Three steps with time passing between and after them to pay off each turn's debt
	var act: ActionSystem.Step = ActionSystem.Step.ACT
	var pass_time: ActionSystem.Step = ActionSystem.Step.PASS_TIME
	assert_array(steps).contains_exactly([act, pass_time, act, pass_time, act, pass_time, ActionSystem.Step.STOP])
	assert_int(action.steps_done).is_equal(3)
	assert_int(_system.turn_manager.ticks_passed).is_equal(300)


# TR-16, TR-6: a multi-turn step is paid up front, and time keeps passing until the debt is paid off
func test_multi_turn_debt_is_paid_off_after_action() -> void:
	var player: Character = _add_player(1)
	_system.submit_action(1, ScriptedAction.new(5, 1))

	# The whole 5-turn cost is spent at once and the action is done
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.ACT)
	assert_bool(_system.pending_actions.has(1)).is_false()
	assert_int(player.current_energy).is_equal(-5 * Character.ENERGY_PER_TURN)

	# Time passes until the debt is gone, then the cycle stops
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.PASS_TIME)
	assert_int(player.current_energy).is_equal(0)
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.STOP)


# TR-12: while a player waits out their turn, an idle player's full energy doesn't block NPCs
func test_idle_player_does_not_block_others() -> void:
	_add_player(1)
	_add_player(2)
	var npc: Character = _add_npc(1)
	npc.consume_energy()
	_system.submit_action(2, ScriptedAction.new(1, 2))

	# Player 2 acts first
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.ACT)
	# Player 1 is full and idle, but time still passes so player 2 and the NPC can act again
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.PASS_TIME)
	assert_int(_system.turn_manager.ticks_passed).is_equal(100)


# TR-8: an action that can't make progress is cancelled before any time passes, for free
func test_stuck_action_is_cancelled_for_free() -> void:
	var player: Character = _add_player(1)
	var action: ScriptedAction = ScriptedAction.new(1, 5)
	_system.submit_action(1, action)
	action.can_go = false

	# Stops at once with nothing spent and no time passed
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.STOP)
	assert_bool(_system.pending_actions.has(1)).is_false()
	assert_int(_system.turn_manager.ticks_passed).is_equal(0)


# TR-17: a player action that cannot make progress costs nothing and the player keeps their full turn
func test_tr17_action_doing_nothing_spends_no_energy() -> void:
	# Add ready player with full energy
	var player: Character = _add_player(1)
	var action: ScriptedAction = ScriptedAction.new(1, 5)
	_system.submit_action(1, action)
	action.can_go = false

	# Action is cancelled without spending energy or passing time
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.STOP)
	assert_bool(_system.pending_actions.has(1)).is_false()
	assert_int(player.current_energy).is_equal(0)
	assert_int(_system.turn_manager.ticks_passed).is_equal(0)


# A click the action can't start with is refused and never queued
func test_invalid_click_is_refused() -> void:
	_add_player(1)
	var action: ScriptedAction = ScriptedAction.new()
	action.can_go = false
	_system.submit_action(1, action)

	# Nothing waits in the queue
	assert_bool(_system.pending_actions.has(1)).is_false()


# TR-21: a new click replaces the current action
func test_new_click_replaces_action() -> void:
	_add_player(1)
	var first: ScriptedAction = ScriptedAction.new(1, 5)
	var second: ScriptedAction = ScriptedAction.new(1, 5)
	_system.submit_action(1, first)
	_system.submit_action(1, second)

	# Only the newest action takes a step
	_system.run_step()
	assert_int(first.steps_done).is_equal(0)
	assert_int(second.steps_done).is_equal(1)


# TR-18: an NPC whose choice can't happen waits instead, and still spends its turn
func test_npc_invalid_choice_becomes_wait() -> void:
	var npc: Character = auto_free(TestHelpers.make_character(100, 0, 1))
	var blocked: ScriptedAction = ScriptedAction.new()
	blocked.can_go = false
	npc.set_controller(WaitController.new(blocked))
	_system.turn_manager.register_character(npc, "home")

	# The NPC waits instead of its blocked action
	assert_int(_system.run_step()).is_equal(ActionSystem.Step.ACT)
	assert_int(blocked.steps_done).is_equal(0)
	assert_int(npc.current_energy).is_equal(-Character.ENERGY_PER_TURN)


# Normal actions use base turn pacing
func test_turn_pace_returns_base_pace_by_default() -> void:
	_add_player(1)
	var action: ScriptedAction = ScriptedAction.new()
	_system.submit_action(1, action)

	# Action pacing is base pace
	assert_float(_system.get_turn_pace()).is_equal(ActionSystem.BASE_TURN_PACE)


# Mean player speed scales actor step duration
func test_mean_player_speed_scales_actor_duration() -> void:
	var player: Character = _add_player(1)
	assert_float(_system.get_mean_player_speed()).is_equal(100.0)
	assert_float(_system.get_actor_step_duration(player)).is_equal(ActionSystem.BASE_TURN_PACE)
