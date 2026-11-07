extends GdUnitTestSuite
# Checks the shared functions in [[Requirements/Arithmetic]]
# Covers: Requirements/Arithmetic#curve
# Covers: Requirements/Arithmetic#rnd
# Covers: Requirements/Arithmetic#roll


# Makes a generator with a fixed seed so results repeat
func _rng() -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12345
	return rng


func test_curve_returns_input_at_or_below_start() -> void:
	assert_int(Arithmetic.curve(8, 30, 10)).is_equal(8)
	assert_int(Arithmetic.curve(30, 30, 10)).is_equal(30)


func test_curve_compresses_above_start() -> void:
	assert_int(Arithmetic.curve(100, 50, 25)).is_equal(84)
	assert_int(Arithmetic.curve(50, 20, 10)).is_equal(39)


func test_curve_uses_given_rate() -> void:
	assert_int(Arithmetic.curve(68, 30, 10, 60)).is_equal(47)


func test_curve_stops_after_ten_passes() -> void:
	assert_int(Arithmetic.curve(1000, 0, 1)).is_equal(61)


func test_rnd_stays_between_zero_and_n_minus_one() -> void:
	var rng: RandomNumberGenerator = _rng()
	var seen: Dictionary[int, bool] = {}
	for i: int in 200:
		seen[Arithmetic.rnd(4, rng)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([0, 1, 2, 3])


func test_roll_stays_between_lowest_and_highest_total() -> void:
	var rng: RandomNumberGenerator = _rng()
	var seen: Dictionary[int, bool] = {}
	for i: int in 500:
		seen[Arithmetic.roll(2, 3, 10, rng)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([12, 13, 14, 15, 16])


func test_same_seed_gives_same_rolls() -> void:
	var first: int = Arithmetic.roll(5, 20, 0, _rng())
	var second: int = Arithmetic.roll(5, 20, 0, _rng())
	assert_int(first).is_equal(second)
