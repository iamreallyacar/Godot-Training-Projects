extends GdUnitTestSuite

# Tests progression data model, experience calculations, level-ups, and combat triggers (CHR-5, PRG-1 to PRG-11, SKL-1 to SKL-29)


# New character progression starts at level 1 with 0 exp and default thresholds (PRG-4, PRG-8)
func test_default_progression_values() -> void:
	# Create a character and inspect its default progression state
	var character: Character = auto_free(Character.new())
	var progression: Progression = character.progression
	assert_int(progression.get_character_level()).is_equal(1)
	assert_float(progression.get_character_exp()).is_equal(0.0)
	assert_float(progression.get_character_exp_required()).is_equal(800.0)

	# Skills and attributes default to level 1 and 0 exp
	assert_int(progression.get_skill_level(Skills.SWORD)).is_equal(1)
	assert_float(progression.get_skill_exp(Skills.SWORD)).is_equal(0.0)
	assert_int(progression.get_attribute_level(Stats.ATK)).is_equal(1)
	assert_float(progression.get_attribute_exp(Stats.ATK)).is_equal(0.0)


# Skill exp gain follows the formula: Raw Exp * (Potential / (100 + 25 * Skill Level)) (SKL-19, SKL-29)
func test_skill_exp_gain_formula() -> void:
	# Level 1 skill with 100 potential gets 8.0 exp from 10 raw exp (10 * 100 / 125)
	var gain_lvl_1: float = Progression.calculate_skill_exp_gain(10.0, 1, 100.0)
	assert_float(gain_lvl_1).is_equal_approx(8.0, 0.001)

	# Level 2 skill with 100 potential gets 10 * 100 / 150 = 6.6667 exp
	var gain_lvl_2: float = Progression.calculate_skill_exp_gain(10.0, 2, 100.0)
	assert_float(gain_lvl_2).is_equal_approx(100.0 / 15.0, 0.001)


# Skills level up upon reaching 1,000 exp and carry over excess exp (SKL-20, SKL-21)
func test_skill_level_up_and_carryover() -> void:
	# Add raw exp until the skill exceeds 1,000 exp
	var character: Character = auto_free(Character.new())
	var progression: Progression = character.progression

	# Directly grant enough raw exp to trigger a level up (1000 exp needed at level 1 requires 1000 / 0.8 = 1250 raw exp)
	progression.add_raw_skill_exp(Skills.SWORD, 1262.5)

	# 1262.5 * 0.8 = 1010.0 exp; 1000 deducted, 10.0 carried over, level increases to 2
	assert_int(progression.get_skill_level(Skills.SWORD)).is_equal(2)
	assert_float(progression.get_skill_exp(Skills.SWORD)).is_equal_approx(10.0, 0.001)


# Skill exp gains grant character level exp at a 1:1 ratio (PRG-2)
func test_skill_exp_grants_character_level_exp_1_to_1() -> void:
	# Add raw exp and check that character level exp matches the gained skill exp
	var character: Character = auto_free(Character.new())
	var progression: Progression = character.progression

	# 10 raw exp yields 8.0 skill exp at level 1
	progression.add_raw_skill_exp(Skills.SWORD, 10.0)
	assert_float(progression.get_skill_exp(Skills.SWORD)).is_equal_approx(8.0, 0.001)
	assert_float(progression.get_character_exp()).is_equal_approx(8.0, 0.001)


# Character levels up upon reaching required exp and carries over excess (PRG-1, PRG-8, PRG-9)
func test_character_level_up_and_carryover() -> void:
	# Level 1 requires 500 + 300 * 1 = 800 exp
	var character: Character = auto_free(Character.new())
	var progression: Progression = character.progression

	# Grant 1012.5 raw exp -> 810.0 skill exp and 810.0 character exp
	progression.add_raw_skill_exp(Skills.SWORD, 1012.5)

	# 810 exp >= 800 exp threshold -> level increases to 2, 10 exp carried over
	assert_int(progression.get_character_level()).is_equal(2)
	assert_float(progression.get_character_exp()).is_equal_approx(10.0, 0.001)
	# Next level required is 500 + 300 * 2 = 1100 exp
	assert_float(progression.get_character_exp_required()).is_equal(1100.0)


# Raw skill exp grants 10% raw attribute exp to its associated attribute (PRG-7, PRG-10, SKL-2, SKL-22, SKL-23)
func test_raw_skill_exp_grants_attribute_exp() -> void:
	# Sword has associated attributes: Atk (70%) and Def (30%)
	var character: Character = auto_free(Character.new())
	var progression: Progression = character.progression

	# 10 raw skill exp grants 1.0 raw attribute exp split as 0.7 to Atk and 0.3 to Def
	# At level 1 with 100 potential, Atk gains 0.7 * (100 / 125) = 0.56, Def gains 0.3 * (100 / 125) = 0.24
	progression.add_raw_skill_exp(Skills.SWORD, 10.0)
	assert_float(progression.get_attribute_exp(Stats.ATK)).is_equal_approx(0.56, 0.001)
	assert_float(progression.get_attribute_exp(Stats.DEF)).is_equal_approx(0.24, 0.001)


# Attributes require 1,000 exp to level up and increase the character's base stat by 1 (PRG-5, PRG-6, PRG-11)
func test_attribute_level_up_and_stat_bonus() -> void:
	# Setup character with species to observe stat change
	var character: Character = auto_free(Character.new())
	character.species = SpeciesResource.new()
	character.recalculate_stats()
	var base_atk: int = character.get_atk()

	# Add enough raw exp to trigger an Atk attribute level up (1000 attr exp at level 1 requires 1250 raw attr exp)
	# Sword awards 70% of 10% raw skill exp to Atk (0.07 raw attr exp per raw skill exp)
	# 18050.0 raw skill exp yields 1263.5 raw Atk attr exp -> 1010.8 attr exp at level 1
	character.progression.add_raw_skill_exp(Skills.SWORD, 18050.0)

	# Attribute levels up to 2 with 10.8 carried over
	assert_int(character.progression.get_attribute_level(Stats.ATK)).is_equal(2)
	assert_float(character.progression.get_attribute_exp(Stats.ATK)).is_equal_approx(10.8, 0.001)
	# Base Atk increases by 1
	assert_int(character.get_atk()).is_equal(base_atk + 1)


# Two-handing grants double skill exp (20 raw exp) to weapon and two-handed style skills (SKL-25, EQP-8)
func test_combat_two_handed_exp() -> void:
	# Setup attacker with sword in main hand and empty off hand
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()
	attacker.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Resolve an attack that lands
	Combat.resolve_attack(attacker, defender, 0, false)

	# 20 raw exp at level 1 -> 16.0 skill exp for Sword and Two-handed skills
	assert_float(attacker.progression.get_skill_exp(Skills.SWORD)).is_equal_approx(16.0, 0.001)
	assert_float(attacker.progression.get_skill_exp(Skills.TWO_HANDED)).is_equal_approx(16.0, 0.001)


# Dual wielding grants 10 raw exp to main hand, off hand, and dual wield skills (SKL-24, EQP-12)
func test_combat_dual_wield_exp() -> void:
	# Setup attacker with sword in main hand and mace in off hand
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()
	attacker.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	attacker.equipment.equip(Equipment.SLOT_OFF_HAND, "mace")
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Resolve an attack that lands
	Combat.resolve_attack(attacker, defender, 0, false)

	# 10 raw exp at level 1 -> 8.0 skill exp for Sword, Mace, and Dual Wield
	assert_float(attacker.progression.get_skill_exp(Skills.SWORD)).is_equal_approx(8.0, 0.001)
	assert_float(attacker.progression.get_skill_exp(Skills.MACE)).is_equal_approx(8.0, 0.001)
	assert_float(attacker.progression.get_skill_exp(Skills.DUAL_WIELD)).is_equal_approx(8.0, 0.001)


# Landing a ranged attack with a bow grants 10 raw exp to Bow skill (SKL-26)
func test_combat_bow_exp() -> void:
	# Setup attacker with bow in ranged slot
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()
	attacker.equipment.equip(Equipment.SLOT_RANGED, "bow")
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Resolve ranged attack that lands
	Combat.resolve_attack(attacker, defender, 0, true)

	# 10 raw exp at level 1 -> 8.0 skill exp for Bow
	assert_float(attacker.progression.get_skill_exp(Skills.BOW)).is_equal_approx(8.0, 0.001)


# Defender equipped with a shield gains 10 raw exp in Shield skill on enemy hit (SKL-27, SKL-23)
func test_combat_shield_exp_on_hit() -> void:
	# Attacker attacks defender equipped with a shield
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()
	defender.equipment.equip(Equipment.SLOT_OFF_HAND, "shield")
	attacker.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Defender takes a hit
	Combat.resolve_attack(attacker, defender, 0, false)

	# Defender gains 8.0 Shield exp (10 raw exp at level 1), Def attr exp (0.7 * 0.8 = 0.56), and Max HP attr exp (0.3 * 0.8 = 0.24)
	assert_float(defender.progression.get_skill_exp(Skills.SHIELD)).is_equal_approx(8.0, 0.001)
	assert_float(defender.progression.get_attribute_exp(Stats.DEF)).is_equal_approx(0.56, 0.001)
	assert_float(defender.progression.get_attribute_exp(Stats.MAX_HP)).is_equal_approx(0.24, 0.001)


# Attacks that miss grant 0 exp; attacks that land grant exp even if damage dealt is 0 (SKL-28)
func test_combat_miss_and_zero_damage_exp() -> void:
	# Setup attacker and high evasion defender
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()
	attacker.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	defender.equipment.equip(Equipment.SLOT_OFF_HAND, "shield")
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Explicit miss (roll 101 > 100)
	Combat.resolve_attack(attacker, defender, 101, false)
	assert_float(attacker.progression.get_skill_exp(Skills.SWORD)).is_equal(0.0)
	assert_float(defender.progression.get_skill_exp(Skills.SHIELD)).is_equal(0.0)

	# High defence defender so calculated damage is 0 (MIN_DAMAGE overridden or base calculation = 0)
	defender.current_stats[Stats.DEF] = 9999
	# Hit lands (roll 0 <= 100)
	Combat.resolve_attack(attacker, defender, 0, false)
	# Full exp is granted despite high defense
	assert_float(attacker.progression.get_skill_exp(Skills.SWORD)).is_greater(0.0)
	assert_float(defender.progression.get_skill_exp(Skills.SHIELD)).is_greater(0.0)


# Unified progression system structure is shared by Players and NPCs (CHR-5)
func test_npc_shares_same_progression() -> void:
	# NPC character (slot = 0) has progression and gains exp just like player
	var npc: Character = auto_free(Character.new())
	npc.slot = 0
	assert_bool(npc.is_player).is_false()
	assert_object(npc.progression).is_not_null()

	# NPC trains skill identically
	npc.progression.add_raw_skill_exp(Skills.SWORD, 10.0)
	assert_float(npc.progression.get_skill_exp(Skills.SWORD)).is_equal_approx(8.0, 0.001)
	assert_float(npc.progression.get_character_exp()).is_equal_approx(8.0, 0.001)


# Progression data survives saving and loading faithfully
func test_progression_save_and_load() -> void:
	var tile_map: TileMapLayer = auto_free(TileMapLayer.new())
	tile_map.tile_set = TileSet.new()

	# Setup character with modified progression values
	var original: Character = auto_free(Character.new())
	original.tile_map = tile_map
	original.progression.add_raw_skill_exp(Skills.SWORD, 10.0)
	original.progression.add_raw_skill_exp(Skills.BOW, 20.0)

	# Save character data and restore into a new character
	var saved_data: Dictionary = original.save()
	var loaded: Character = auto_free(Character.new())
	loaded.tile_map = tile_map
	loaded.load_data(saved_data)

	# Verify restored progression matches original
	assert_int(loaded.progression.get_character_level()).is_equal(original.progression.get_character_level())
	assert_float(loaded.progression.get_character_exp()).is_equal_approx(original.progression.get_character_exp(), 0.001)
	assert_float(loaded.progression.get_skill_exp(Skills.SWORD)).is_equal_approx(original.progression.get_skill_exp(Skills.SWORD), 0.001)
	assert_float(loaded.progression.get_skill_exp(Skills.BOW)).is_equal_approx(original.progression.get_skill_exp(Skills.BOW), 0.001)


# Tests that Chopping, Mining, and Digging have their defined primary and secondary attributes (SKL-2, SKL-10, SKL-22, SKL-23)
func test_collection_skill_associated_attributes() -> void:
	# Primary attributes match the highest-weighted attribute in the catalog
	assert_str(Skills.get_associated_attribute(Skills.CHOPPING)).is_equal(Stats.MAX_STAMINA)
	assert_str(Skills.get_associated_attribute(Skills.MINING)).is_equal(Stats.MAX_HP)
	assert_str(Skills.get_associated_attribute(Skills.DIGGING)).is_equal(Stats.MAX_STAMINA)

	# Full attribute weights match the defined skill distribution
	var chopping_attrs: Dictionary = Skills.get_associated_attributes(Skills.CHOPPING)
	assert_float(chopping_attrs[Stats.MAX_STAMINA]).is_equal_approx(0.6, 0.001)
	assert_float(chopping_attrs[Stats.MAX_HP]).is_equal_approx(0.4, 0.001)
	assert_str(Skills.get_skill_for_tool("axe")).is_equal(Skills.CHOPPING)
	assert_str(Skills.get_skill_for_tool("pickaxe")).is_equal(Skills.MINING)
	assert_str(Skills.get_skill_for_tool("shovel")).is_equal(Skills.DIGGING)


# Max HP attribute level ups grant +10 Max HP rather than +1 (PRG-11)
func test_max_hp_attribute_bonus_multiplier() -> void:
	# Setup character with baseline species stats
	var character: Character = auto_free(Character.new())
	character.species = SpeciesResource.new()
	character.recalculate_stats()
	var base_hp: int = character.get_max_hp()

	# Add enough raw exp to trigger a Max HP attribute level up via Mining (60% weight to Max HP)
	# 1000 attr exp at level 1 requires 1250 raw attr exp; 0.06 raw attr exp per raw skill exp
	# 21050 raw skill exp gives 1263.0 raw attr exp -> 1010.4 attr exp
	character.progression.add_raw_skill_exp(Skills.MINING, 21050.0)

	# Max HP attribute levels up to 2 and grants +10 Max HP
	assert_int(character.progression.get_attribute_level(Stats.MAX_HP)).is_equal(2)
	assert_int(character.progression.get_attribute_bonus(Stats.MAX_HP)).is_equal(10)
	assert_int(character.get_max_hp()).is_equal(base_hp + 10)
