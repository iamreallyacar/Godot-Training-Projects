extends GdUnitTestSuite

# The turn log keeps recent history and reports broken rules


# Only the most recent lines are kept
func test_history_is_limited() -> void:
	var turn_log: TurnLog = TurnLog.new()
	for turn in TurnLog.HISTORY_SIZE + 10:
		turn_log.add(turn, "line")
	assert_int(turn_log._history.size()).is_equal(TurnLog.HISTORY_SIZE)
	assert_str(turn_log._history[0]).starts_with("[Turn] 10 ")


# A kept rule passes through
func test_check_returns_condition() -> void:
	assert_bool(TurnLog.new().check(true, "TR-0", "fine")).is_true()


# Energy is shown with a full turn as 100, zero when ready, and negative during debt
func test_energy_text() -> void:
	# Ready energy displays as 0
	assert_str(TurnLog.energy_text(0)).is_equal("0")

	# Single-turn debt displays as -100
	assert_str(TurnLog.energy_text(-Character.ENERGY_PER_TURN)).is_equal("-100")

	# Five-turn world map step debt displays as -500
	assert_str(TurnLog.energy_text(-5 * Character.ENERGY_PER_TURN)).is_equal("-500")
