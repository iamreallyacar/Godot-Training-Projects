extends GdUnitTestSuite

# Physical attacks roll Acc against Eva and can miss (HIT-1, EQP-11)


# Hit chance is Acc minus Eva clamped between 0% and 100% (HIT-1)
func test_hit_chance_calculation_and_clamping() -> void:
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Baseline characters with default Acc (100) and Eva (0) have a 100% hit chance
	assert_int(Combat.calculate_hit_chance(attacker, defender)).is_equal(100)
	assert_bool(Combat.roll_hit(attacker, defender)).is_true()

	# Defender Eva reduces hit chance by the Eva amount
	defender.current_stats[Stats.EVA] = 25
	assert_int(Combat.calculate_hit_chance(attacker, defender)).is_equal(75)

	# Hit chance never drops below MIN_HIT_CHANCE (0%) even with high defender Eva
	defender.current_stats[Stats.EVA] = 150
	assert_int(Combat.calculate_hit_chance(attacker, defender)).is_equal(0)
	assert_bool(Combat.roll_hit(attacker, defender)).is_false()

	# Hit chance never exceeds MAX_HIT_CHANCE (100%) even with high attacker Acc
	defender.current_stats[Stats.EVA] = 0
	attacker.current_stats[Stats.ACC] = 150
	assert_int(Combat.calculate_hit_chance(attacker, defender)).is_equal(100)


# Roll at or below hit chance succeeds; roll above hit chance fails
func test_roll_hit_with_explicit_roll() -> void:
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.recalculate_stats()
	defender.recalculate_stats()
	defender.current_stats[Stats.EVA] = 20

	# Hit chance is 80%: roll of 80 hits, 81 misses
	assert_bool(Combat.roll_hit(attacker, defender, 80)).is_true()
	assert_bool(Combat.roll_hit(attacker, defender, 81)).is_false()


# Hit chance of 0% never hits even with an explicit roll of 0
func test_0_percent_hit_chance_misses_even_with_roll_zero() -> void:
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.recalculate_stats()
	defender.recalculate_stats()
	defender.current_stats[Stats.EVA] = 100

	# 0% hit chance always misses and deals 0 damage
	assert_bool(Combat.roll_hit(attacker, defender, 0)).is_false()
	var result: Dictionary = Combat.resolve_attack(attacker, defender, 0)
	assert_bool(result["hit"]).is_false()
	assert_int(result["damage"]).is_equal(0)


# Resolving an attack returns hit status and calculated damage on hit, 0 damage on miss
func test_resolve_attack_hit_and_miss() -> void:
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.recalculate_stats()
	defender.recalculate_stats()
	attacker.current_stats[Stats.ATK] = 15
	defender.current_stats[Stats.DEF] = 5

	# On hit (explicit roll 50 <= 100)
	var hit_result: Dictionary = Combat.resolve_attack(attacker, defender, 50)
	assert_bool(hit_result["hit"]).is_true()
	assert_int(hit_result["damage"]).is_equal(10)

	# On miss (explicit roll 101 > 100)
	var miss_result: Dictionary = Combat.resolve_attack(attacker, defender, 101)
	assert_bool(miss_result["hit"]).is_false()
	assert_int(miss_result["damage"]).is_equal(0)


# Combat damage scales with equipped weapons and shields and respects MIN_DAMAGE (EQP-11)
func test_combat_damage_calculation() -> void:
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Base unarmed damage
	var base_damage: int = Combat.calculate_damage(attacker, defender)

	# Equipping a sword (+5 Atk) increases damage dealt
	attacker.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	assert_int(Combat.calculate_damage(attacker, defender)).is_equal(base_damage + 5)

	# Dual wielding two swords (+10 Atk) increases damage by both weapons
	attacker.equipment.equip(Equipment.SLOT_OFF_HAND, "sword")
	assert_int(Combat.calculate_damage(attacker, defender)).is_equal(base_damage + 10)

	# Equipping a shield (+3 Def) reduces damage taken
	defender.equipment.equip(Equipment.SLOT_OFF_HAND, "shield")
	assert_int(Combat.calculate_damage(attacker, defender)).is_equal(base_damage + 7)

	# Overwhelming defense clamps damage to at least MIN_DAMAGE (1) (EQP-11)
	defender.current_stats[Stats.DEF] = 1000
	assert_int(Combat.calculate_damage(attacker, defender)).is_equal(Combat.MIN_DAMAGE)


# Ranged attacks use the ranged slot weapon without swapping hand gear (EQP-11)
func test_ranged_attack_damage_uses_ranged_slot_weapon() -> void:
	var attacker: Character = auto_free(Character.new())
	var defender: Character = auto_free(Character.new())
	attacker.species = SpeciesResource.new()
	defender.species = SpeciesResource.new()

	# Attacker dual-wields two swords (+10 Atk) and holds a bow in ranged slot (+4 Atk)
	attacker.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	attacker.equipment.equip(Equipment.SLOT_OFF_HAND, "sword")
	attacker.equipment.equip(Equipment.SLOT_RANGED, "bow")
	attacker.recalculate_stats()
	defender.recalculate_stats()

	# Base attacker Atk is 10, defender Def is 5
	# Melee attack damage uses dual swords: (10 + 10) - 5 = 15
	var melee_damage: int = Combat.calculate_damage(attacker, defender, false)
	assert_int(melee_damage).is_equal(15)

	# Ranged attack damage uses bow without hand weapon bonuses: (10 + 4) - 5 = 9 (EQP-11)
	var ranged_damage: int = Combat.calculate_damage(attacker, defender, true)
	assert_int(ranged_damage).is_equal(9)
