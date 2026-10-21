extends GdUnitTestSuite

# Energy rules on a single character (TR-1, TR-2, TR-4, TR-15)


# TR-4: a new character starts with a full turn of energy and can act at once
func test_new_character_can_act() -> void:
	var character: Character = auto_free(TestHelpers.make_character(100))
	assert_int(character.current_energy).is_equal(Character.ENERGY_PER_TURN)
	assert_bool(character.can_act()).is_true()


# TR-1: each tick a character gains its Speed in energy
func test_gain_energy_adds_speed_per_tick() -> void:
	var character: Character = auto_free(TestHelpers.make_character(100))
	character.consume_energy()
	character.gain_energy(30)
	assert_int(character.current_energy).is_equal(3000)


# TR-2: energy never goes above a full turn, however long the character waits
func test_energy_is_capped_at_one_turn() -> void:
	var character: Character = auto_free(TestHelpers.make_character(250))
	character.gain_energy(1000)
	assert_int(character.current_energy).is_equal(Character.ENERGY_PER_TURN)


# Speed 0 never gains energy
func test_speed_zero_gains_nothing() -> void:
	var character: Character = auto_free(TestHelpers.make_character(0))
	character.consume_energy()
	character.gain_energy(1000)
	assert_int(character.current_energy).is_equal(0)


# TR-15/TR-16: a multi-turn action leaves energy below zero, and the character can't act until it's paid back
func test_multi_turn_cost_goes_negative() -> void:
	var character: Character = auto_free(TestHelpers.make_character(100))
	character.consume_energy(Character.ENERGY_PER_TURN * 25)
	assert_int(character.current_energy).is_equal(-24 * Character.ENERGY_PER_TURN)
	assert_bool(character.can_act()).is_false()
