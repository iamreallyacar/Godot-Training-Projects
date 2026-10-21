extends GdUnitTestSuite

# The turn log keeps recent history and reports broken rules


# Only the most recent lines are kept
func test_history_is_limited() -> void:
	var log: TurnLog = TurnLog.new()
	for i in TurnLog.HISTORY_SIZE + 10:
		log.add(i, "line")
	assert_int(log._history.size()).is_equal(TurnLog.HISTORY_SIZE)
	assert_str(log._history[0]).starts_with("[Turn] 10 ")


# A kept rule passes through
func test_check_returns_condition() -> void:
	assert_bool(TurnLog.new().check(true, "TR-0", "fine")).is_true()


# Energy is shown with a full turn as 100
func test_energy_text() -> void:
	assert_str(TurnLog.energy_text(Character.ENERGY_PER_TURN)).is_equal("100")
	assert_str(TurnLog.energy_text(-24 * Character.ENERGY_PER_TURN)).is_equal("-2400")
