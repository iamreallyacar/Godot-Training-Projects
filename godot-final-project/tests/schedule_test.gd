extends GdUnitTestSuite
# Checks that scheduled effects run on their tick, and the schedule's save
# Covers: Requirements/Time#Weekly Cycle
# Covers: Requirements/Turn Rules#When Time Moves
# Covers: Requirements/Save and Load#Save Contents

const TEST_KIND: String = "test"
const SAVED_AT: String = "2026-11-02 12:00:00"
const ONE_TURN_SECONDS: float = 0.2

var _content: Dictionary
var _world: GameWorld
var _clock: WorldClock
var _turns: TurnCycle
var _player: GameObject

# What the test effect saw, in the order it ran
var _ran: Array[Dictionary] = []


func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	_world = NewGame.from_content(_content)
	_clock = _world.clock
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)
	_ran = []
	_clock.add_effect(TEST_KIND, _note_effect)


func _note_effect(context: ActionContext, data: Dictionary) -> void:
	_ran.append({"data": data, "ticks": context.world.clock.ticks, "next_turn": _next_turn()})


func _next_turn() -> float:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	return actor.next_turn


# Takes one turn, which moves time, and pays it off
func _pass_a_turn() -> Array[Dictionary]:
	_turns.set_action(_player, WaitAction.new())
	var results: Array[Dictionary] = _turns.advance(0.0)
	results.append_array(_turns.advance(ONE_TURN_SECONDS))
	return results


func _saved() -> Dictionary:
	var data: Dictionary = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_world, SAVED_AT)))
	return data


func _problems_with_schedule(value: Variant) -> Array[String]:
	var save: Dictionary = _saved()
	var systems: Dictionary = save["systems"]
	var clock: Dictionary = systems[WorldClock.KEY]
	clock["schedule"] = value
	return WorldSave.problems(save, _content)


func _weekly_entry() -> Dictionary:
	var systems: Dictionary = _saved()["systems"]
	var clock: Dictionary = systems[WorldClock.KEY]
	var entries: Array = clock["schedule"]
	var entry: Dictionary = entries[0]
	return entry


func test_an_effect_runs_on_its_exact_tick_inside_a_turn() -> void:
	var due: float = _clock.ticks + 37.5
	_clock.schedule_at(due, TEST_KIND, {"note": "seen"})
	_pass_a_turn()
	assert_int(_ran.size()).is_equal(1)
	assert_float(_ran[0]["ticks"]).is_equal(due)
	assert_dict(_ran[0]["data"]).is_equal({"note": "seen"})


func test_an_effect_waits_while_no_time_moves() -> void:
	_clock.schedule_at(_clock.ticks + 1.0, TEST_KIND, {})
	_turns.advance(30.0)
	assert_array(_ran).is_empty()


func test_an_effect_after_this_turn_has_not_run_yet() -> void:
	_clock.schedule_at(_clock.ticks + 150.0, TEST_KIND, {})
	_pass_a_turn()
	assert_array(_ran).is_empty()
	_pass_a_turn()
	assert_int(_ran.size()).is_equal(1)


func test_an_effect_due_as_an_actor_gets_ready_runs_first() -> void:
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	_clock.schedule_at(_clock.ticks + _next_turn(), TEST_KIND, {})
	_turns.set_action(_player, WaitAction.new())
	var paid: float = _next_turn()
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(_ran.size()).is_equal(1)
	assert_float(_ran[0]["next_turn"]).is_equal_approx(0.0, 0.001)
	assert_float(_next_turn()).is_equal_approx(paid, 0.001)


func test_effects_on_one_tick_run_in_the_order_they_were_scheduled() -> void:
	var due: float = _clock.ticks + 10.0
	_clock.schedule_at(due, TEST_KIND, {"order": 1})
	_clock.schedule_at(due, TEST_KIND, {"order": 2})
	_pass_a_turn()
	var first: Dictionary = _ran[0]["data"]
	var second: Dictionary = _ran[1]["data"]
	assert_int(first["order"]).is_equal(1)
	assert_int(second["order"]).is_equal(2)


func test_what_an_effect_tells_clients_comes_out_of_the_cycle() -> void:
	_clock.add_effect("telling", func(context: ActionContext, _data: Dictionary) -> void:
		context.tell({"type": "ready", "id": _player.id}, Audience.player(_player))
	)
	_clock.schedule_at(_clock.ticks + 10.0, "telling", {})
	var heard: Array[Dictionary] = _pass_a_turn().filter(
		func(result: Dictionary) -> bool: return result["type"] == "ready"
	)
	assert_int(heard.size()).is_greater_equal(1)


func test_an_effect_can_raise_events_that_run() -> void:
	var heard: Array[String] = []
	_player.add_tag(TestEvents.Hearing.new("Listening", [HealthTag.DAMAGED], heard))
	_clock.add_effect("raising", func(context: ActionContext, _data: Dictionary) -> void:
		context.raise(_player, HealthTag.DAMAGED, {"amount": 0}, null)
	)
	_clock.schedule_at(_clock.ticks + 10.0, "raising", {})
	_pass_a_turn()
	assert_array(heard).contains(["Listening:damaged"])


func test_an_effect_can_schedule_another() -> void:
	_clock.add_effect("chaining", func(context: ActionContext, _data: Dictionary) -> void:
		context.world.clock.schedule_at(context.world.clock.ticks + 10.0, TEST_KIND, {})
	)
	_clock.schedule_at(_clock.ticks + 10.0, "chaining", {})
	_pass_a_turn()
	assert_int(_ran.size()).is_equal(1)


func test_an_effect_cannot_be_scheduled_in_the_past() -> void:
	await assert_error(func() -> void: _clock.schedule_at(_clock.ticks - 1.0, TEST_KIND, {})) \
		.is_runtime_error("Assertion failed: A scheduled effect cannot be due before now")


func test_an_effect_must_be_a_known_kind() -> void:
	await assert_error(func() -> void: _clock.schedule_at(_clock.ticks + 1.0, "mystery", {})) \
		.is_runtime_error("Assertion failed: There is no scheduled effect mystery")


func test_a_new_world_has_its_first_weekly_cycle_on_the_next_sunday_at_midnight() -> void:
	assert_float(_clock.next_due_tick()).is_equal(WorldClock.TICKS_PER_WEEK)


func test_the_weekly_cycle_comes_round_again_every_week() -> void:
	_clock.ticks = WorldClock.TICKS_PER_WEEK - 10.0
	_pass_a_turn()
	assert_float(_clock.next_due_tick()).is_equal(2.0 * WorldClock.TICKS_PER_WEEK)
	_clock.ticks = 2.0 * WorldClock.TICKS_PER_WEEK - 10.0
	_pass_a_turn()
	assert_float(_clock.next_due_tick()).is_equal(3.0 * WorldClock.TICKS_PER_WEEK)


func test_the_schedule_survives_saving_and_loading() -> void:
	_clock.ticks = WorldClock.TICKS_PER_WEEK - 5.0
	_clock.schedule_at(2.0 * WorldClock.TICKS_PER_WEEK + 3.0, WeeklyCycle.KIND, {"extra": 1.0})
	var loaded: GameWorld = WorldSave.from_data(_saved(), _content)
	assert_float(loaded.clock.ticks).is_equal(_clock.ticks)
	assert_array(loaded.clock.to_data()["schedule"]).is_equal(_clock.to_data()["schedule"])


func test_a_saved_good_schedule_has_no_problems() -> void:
	assert_array(WorldSave.problems(_saved(), _content)).is_empty()


func test_the_schedule_must_be_a_list() -> void:
	assert_array(_problems_with_schedule(1)).is_equal(["The schedule must be a list"])


func test_a_scheduled_effect_must_have_its_keys() -> void:
	assert_array(_problems_with_schedule([{"kind": WeeklyCycle.KIND}])) \
		.is_equal(["A scheduled effect must have exactly the keys [\"at\", \"data\", \"kind\"]"])


func test_a_scheduled_effect_must_be_a_known_kind() -> void:
	var entry: Dictionary = _weekly_entry()
	var mystery: Dictionary = entry.duplicate()
	mystery["kind"] = "mystery"
	assert_array(_problems_with_schedule([entry, mystery])).is_equal(["A scheduled effect has the unknown kind mystery"])


func test_a_scheduled_effect_cannot_be_overdue() -> void:
	var entry: Dictionary = _weekly_entry()
	var overdue: Dictionary = entry.duplicate()
	overdue["at"] = 0.0
	assert_array(_problems_with_schedule([overdue, entry])).is_equal(["A scheduled effect was due before the save's time"])


func test_scheduled_effects_must_be_in_order() -> void:
	var entry: Dictionary = _weekly_entry()
	var later: Dictionary = entry.duplicate()
	var due: float = entry["at"]
	later["at"] = due + 1.0
	assert_array(_problems_with_schedule([later, entry])).is_equal(["The schedule must be in the order effects are due"])


func test_a_scheduled_effects_data_must_be_a_dictionary() -> void:
	var entry: Dictionary = _weekly_entry()
	entry["data"] = 1.0
	assert_array(_problems_with_schedule([entry])).is_equal(["A scheduled effect's data must be a Dictionary"])


func test_the_schedule_must_hold_the_weekly_cycle() -> void:
	assert_array(_problems_with_schedule([])).is_equal(["The schedule must hold the weekly cycle"])
