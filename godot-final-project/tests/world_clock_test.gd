extends GdUnitTestSuite
# Checks the world clock, the calendar and how the clock moves with the turn cycle
# Covers: Requirements/Time#World Clock
# Covers: Requirements/Time#Calendar
# Covers: Requirements/Turn Rules#When Time Moves
# Covers: Requirements/Save and Load#Save Contents

const ONE_TURN_TICKS: float = 100.0
const ONE_TURN_SECONDS: float = 0.2
const SAVED_AT: String = "2026-11-02 12:00:00"

var _content: Dictionary
var _world: GameWorld
var _clock: WorldClock
var _turns: TurnCycle
var _player: GameObject


func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	_world = NewGame.from_content(_content)
	_clock = _world.clock
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)


func _set_time(day: int, hour: int) -> void:
	_clock.ticks = (day - 1) * WorldClock.TICKS_PER_DAY + hour * WorldClock.TICKS_PER_HOUR


func _loaded() -> GameWorld:
	var data: Dictionary = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_world, SAVED_AT)))
	return WorldSave.from_data(data, _content)


func test_a_new_world_starts_at_six_on_sunday_day_1_of_month_1_year_543() -> void:
	assert_int(_clock.hour()).is_equal(6)
	assert_int(_clock.clock_turn()).is_equal(0)
	assert_str(_clock.day_name()).is_equal("Sunday")
	assert_int(_clock.day_of_month()).is_equal(1)
	assert_int(_clock.month()).is_equal(1)
	assert_int(_clock.year()).is_equal(543)


func test_100_ticks_make_a_clock_turn() -> void:
	var first_turn: int = _clock.clock_turn()
	_clock.ticks += 99.0
	assert_int(_clock.clock_turn()).is_equal(first_turn)
	_clock.ticks += 1.0
	assert_int(_clock.clock_turn()).is_equal(first_turn + 1)


func test_100_clock_turns_make_an_hour() -> void:
	var first_hour: int = _clock.hour()
	_clock.ticks += 100.0 * 100.0
	assert_int(_clock.hour()).is_equal(first_hour + 1)
	assert_int(_clock.clock_turn()).is_equal(0)


func test_24_hours_make_a_day() -> void:
	_set_time(1, 23)
	_clock.ticks += WorldClock.TICKS_PER_HOUR
	assert_int(_clock.hour()).is_equal(0)
	assert_str(_clock.day_name()).is_equal("Monday")
	assert_int(_clock.day_of_month()).is_equal(2)


func test_the_days_of_the_week_run_in_order_and_start_again_on_sunday() -> void:
	var names: Array[String] = []
	for day: int in range(1, 9):
		_set_time(day, 0)
		names.append(_clock.day_name())
	assert_array(names).is_equal(["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"])


func test_a_month_has_28_days() -> void:
	_set_time(28, 0)
	assert_int(_clock.day_of_month()).is_equal(28)
	assert_int(_clock.month()).is_equal(1)
	_set_time(29, 0)
	assert_int(_clock.day_of_month()).is_equal(1)
	assert_int(_clock.month()).is_equal(2)
	assert_str(_clock.day_name()).is_equal("Sunday")


func test_a_year_has_12_months() -> void:
	_set_time(12 * 28, 0)
	assert_int(_clock.month()).is_equal(12)
	assert_int(_clock.year()).is_equal(543)
	_set_time(12 * 28 + 1, 0)
	assert_int(_clock.month()).is_equal(1)
	assert_int(_clock.year()).is_equal(544)


func test_the_clock_stands_still_while_no_time_moves() -> void:
	var start: float = _clock.ticks
	_turns.advance(5.0)
	assert_float(_clock.ticks).is_equal(start)


func test_a_turn_at_100_spd_moves_the_clock_100_ticks() -> void:
	var start: float = _clock.ticks
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_clock.ticks - start).is_equal_approx(ONE_TURN_TICKS, 0.001)


func test_the_clock_stops_when_time_stops() -> void:
	var start: float = _clock.ticks
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	_turns.advance(5.0)
	assert_float(_clock.ticks - start).is_equal_approx(ONE_TURN_TICKS, 0.001)


func test_two_active_maps_move_the_clock_at_the_rate_of_one() -> void:
	var second: GameObject = NewGame.add_player(_world, 2)
	_world.move(second, Place.on_map(GameWorld.START_MAP + 1, Vector2i(1, 1), second.location))
	var start: float = _clock.ticks
	_turns.set_action(_player, WaitAction.new())
	_turns.set_action(second, WaitAction.new())
	_turns.advance(0.0)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_clock.ticks - start).is_equal_approx(ONE_TURN_TICKS, 0.001)


func test_the_time_survives_saving_and_loading_exactly() -> void:
	_clock.ticks += 10000.0 / 7.0
	assert_float(_loaded().clock.ticks).is_equal(_clock.ticks)


func test_a_save_must_hold_the_time() -> void:
	var save: Dictionary = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_world, SAVED_AT)))
	var systems: Dictionary = save["systems"]
	var clock: Dictionary = systems[WorldClock.KEY]
	clock["ticks"] = -1.0
	assert_array(WorldSave.problems(save, _content)).is_equal(["The clock's ticks must be a number of at least 0"])
