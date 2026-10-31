extends GdUnitTestSuite
# Checks the hit check's formulas
# Covers: Requirements/Hit Rules#Hit Check

const SEED: int = 11
const TRIES: int = 200

var _rng: RandomNumberGenerator


# Starts every test on the same random numbers
func before_test() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.seed = SEED


func test_to_hit_adds_the_divided_attributes_and_the_skill_to_50() -> void:
	assert_int(HitRules.to_hit(8, 7, 3, 0)).is_equal(2 + 2 + 3 + 50)


func test_to_hit_curves_the_sum_above_50_before_adding_50() -> void:
	assert_int(HitRules.to_hit(0, 0, 60, 0)).is_equal(Arithmetic.curve(60, 50, 25) + 50)


func test_to_hit_adds_the_weapons_hit_bonus_after_the_curve() -> void:
	assert_int(HitRules.to_hit(0, 0, 60, 5)).is_equal(Arithmetic.curve(60, 50, 25) + 55)


func test_to_eva_adds_divided_per_the_skill_and_dodge_to_25() -> void:
	assert_int(HitRules.to_eva(6, 4, 3)).is_equal(2 + 4 + 3 + 25)


func test_to_eva_curves_before_adding_dodge() -> void:
	assert_int(HitRules.to_eva(0, 60, 3)).is_equal(Arithmetic.curve(60, 50, 10) + 28)


func test_a_tie_misses() -> void:
	for i: int in TRIES:
		assert_bool(HitRules.hits(1, 1, 100, _rng)).is_false()


func test_a_much_higher_to_hit_almost_always_hits() -> void:
	var hit_count: int = 0
	for i: int in TRIES:
		if HitRules.hits(1000000, 1, 100, _rng):
			hit_count += 1
	assert_int(hit_count).is_equal(TRIES)


func test_eva_multiplier_scales_to_eva_before_dividing() -> void:
	var first: RandomNumberGenerator = RandomNumberGenerator.new()
	var second: RandomNumberGenerator = RandomNumberGenerator.new()
	first.seed = SEED
	second.seed = SEED
	for i: int in TRIES:
		var expected: bool = HitRules.hits(54, 33, 100, first)
		assert_bool(HitRules.hits(54, 27, HitRules.MELEE_EVA_MULTIPLIER, second)).is_equal(expected)


func test_a_negative_attribute_or_skill_in_to_hit_fails() -> void:
	await assert_error(func() -> void: HitRules.to_hit(-1, 0, 0, 0)) \
		.is_runtime_error("Assertion failed: ToHit needs no negative input, got DEX -1, parent 0, skill 0")


func test_a_negative_to_hit_fails() -> void:
	await assert_error(func() -> void: HitRules.to_hit(0, 0, 0, -51)) \
		.is_runtime_error("Assertion failed: ToHit is negative: -1")


func test_a_negative_input_to_to_eva_fails() -> void:
	await assert_error(func() -> void: HitRules.to_eva(0, 0, -1)) \
		.is_runtime_error("Assertion failed: ToEva needs no negative input, got PER 0, skill 0, Dodge -1")
