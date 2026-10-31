extends GdUnitTestSuite
# Checks the damage check's formulas
# Covers: Requirements/Hit Rules#Damage Check
# Covers: Requirements/Hit Rules#Protection Reduction

const TRIES: int = 200

var _rng: RandomNumberGenerator


# Starts every test on the same random numbers
func before_test() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.seed = 5


func test_barehanded_at_skill_0_rolls_one_die_of_5_sides() -> void:
	var rolled: Array[int] = []
	for i: int in TRIES:
		rolled.append(DamageRules.barehanded_roll(0, _rng))
	assert_int(rolled.min()).is_equal(1)
	assert_int(rolled.max()).is_equal(5)


func test_barehanded_dice_grow_with_skill() -> void:
	# Skill 40 gives a base of 14, so 2 dice of 8 sides
	var rolled: Array[int] = []
	for i: int in TRIES:
		rolled.append(DamageRules.barehanded_roll(40, _rng))
	assert_int(rolled.min()).is_equal(2)
	assert_int(rolled.max()).is_equal(16)


func test_raw_damage_scales_the_roll_by_parent_and_skill() -> void:
	assert_int(DamageRules.raw_damage(10, 7, 6)).is_equal(10 * (60 + 14 + 6) / 100)


func test_raw_damage_multiplies_before_dividing() -> void:
	assert_int(DamageRules.raw_damage(3, 7, 0)).is_equal(2)


func test_effective_protection_adds_a_tenth_of_dex() -> void:
	assert_int(DamageRules.effective_protection(5, 3, 25)).is_equal(10)


func test_no_protection_loses_exactly_1_to_the_armor_roll() -> void:
	assert_int(DamageRules.final_damage(10, 0, _rng)).is_equal(9)


func test_negative_protection_counts_as_0() -> void:
	assert_int(DamageRules.final_damage(10, -30, _rng)).is_equal(9)


func test_protection_reduces_damage_before_the_armor_roll() -> void:
	# 100 protection halves 40 to 20; a base of 25 gives 3 dice of 9 sides
	var same_rolls: RandomNumberGenerator = RandomNumberGenerator.new()
	same_rolls.seed = _rng.seed
	for i: int in TRIES:
		var expected: int = maxi(20 - Arithmetic.roll(3, 9, 0, same_rolls), 0)
		assert_int(DamageRules.final_damage(40, 100, _rng)).is_equal(expected)


func test_damage_is_never_below_0() -> void:
	assert_int(DamageRules.final_damage(0, 0, _rng)).is_equal(0)
