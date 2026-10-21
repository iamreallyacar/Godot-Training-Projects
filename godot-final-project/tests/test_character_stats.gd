extends GdUnitTestSuite

# Stats come from species plus class, with defaults for anything unset


# Class modifiers add to the species' stats
func test_class_adds_to_species() -> void:
	var character: Character = auto_free(Character.new())
	character.species = SpeciesResource.new()
	character.character_class = ClassResource.new()
	character.recalculate_stats()
	assert_int(character.get_max_hp()).is_equal(110)
	assert_int(character.get_atk()).is_equal(10)


# With no species or class, every stat uses its default
func test_defaults_without_resources() -> void:
	var character: Character = auto_free(Character.new())
	character.recalculate_stats()
	assert_int(character.get_max_hp()).is_equal(Stats.DEFAULTS[Stats.MAX_HP])
	assert_float(character.get_speed()).is_equal(100.0)
	assert_int(character.get_potential(Stats.ATK)).is_equal(Stats.DEFAULT_POTENTIAL)


# Known stat names and their Potentials are recognised; typos are not
func test_known_stat_names() -> void:
	assert_bool(Stats.is_known(Stats.SPEED)).is_true()
	assert_bool(Stats.is_known("atk_potential")).is_true()
	assert_bool(Stats.is_known("sped")).is_false()
