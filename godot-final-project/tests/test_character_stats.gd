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
	assert_int(character.get_acc()).is_equal(100)
	assert_int(character.get_eva()).is_equal(0)
	assert_int(character.get_potential(Stats.ATK)).is_equal(Stats.DEFAULT_POTENTIAL)


# Class modifiers can modify Acc and Eva
func test_class_modifies_acc_and_eva() -> void:
	var character: Character = auto_free(Character.new())
	character.species = SpeciesResource.new()
	var character_class: ClassResource = ClassResource.new()
	character_class.stat_modifiers = {
		Stats.ACC: 15,
		Stats.EVA: 5,
	}
	character.character_class = character_class
	character.recalculate_stats()
	assert_int(character.get_acc()).is_equal(115)
	assert_int(character.get_eva()).is_equal(5)


# Known stat names and their Potentials are recognised; typos are not
func test_known_stat_names() -> void:
	assert_bool(Stats.is_known(Stats.SPEED)).is_true()
	assert_bool(Stats.is_known(Stats.ACC)).is_true()
	assert_bool(Stats.is_known(Stats.EVA)).is_true()
	assert_bool(Stats.is_known("atk_potential")).is_true()
	assert_bool(Stats.is_known("sped")).is_false()


# Equipped weapons and armor add their stat modifiers to character stats
func test_equipment_stat_modifiers_add_to_stats() -> void:
	var character: Character = auto_free(Character.new())
	character.species = SpeciesResource.new()
	character.recalculate_stats()
	var base_atk: int = character.get_atk()
	var base_def: int = character.get_def()

	# Equipping sword (+5 Atk) and shield (+3 Def)
	character.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	character.equipment.equip(Equipment.SLOT_OFF_HAND, "shield")
	assert_int(character.get_atk()).is_equal(base_atk + 5)
	assert_int(character.get_def()).is_equal(base_def + 3)

	# Unequipping restores base stats immediately
	character.equipment.unequip(Equipment.SLOT_MAIN_HAND)
	character.equipment.unequip(Equipment.SLOT_OFF_HAND)
	assert_int(character.get_atk()).is_equal(base_atk)
	assert_int(character.get_def()).is_equal(base_def)


# Dual wielding two melee weapons sums their stat bonuses
func test_dual_wielding_swords_stacks_atk() -> void:
	var character: Character = auto_free(Character.new())
	character.species = SpeciesResource.new()
	character.recalculate_stats()
	var base_atk: int = character.get_atk()

	# Equip a sword in both main hand and off hand (+5 Atk each = +10 Atk)
	character.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	character.equipment.equip(Equipment.SLOT_OFF_HAND, "sword")
	assert_int(character.get_atk()).is_equal(base_atk + 10)


# A character on Player or Friendly team counts as the player side
func test_character_is_player_side() -> void:
	var character: Character = auto_free(Character.new())

	# Player and Friendly teams return true
	character.team = Character.Team.PLAYER
	assert_bool(character.is_player_side()).is_true()
	character.team = Character.Team.FRIENDLY
	assert_bool(character.is_player_side()).is_true()

	# Neutral and Hostile teams return false
	character.team = Character.Team.NEUTRAL
	assert_bool(character.is_player_side()).is_false()
	character.team = Character.Team.HOSTILE
	assert_bool(character.is_player_side()).is_false()

