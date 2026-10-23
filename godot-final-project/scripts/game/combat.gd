extends RefCounted
class_name Combat

# The rules for how characters hurt each other

# The least damage a hit can do, so every hit counts even against high Def
const MIN_DAMAGE: int = 1
# Minimum hit chance percentage for a physical attack (0%)
const MIN_HIT_CHANCE: int = 0
# Maximum hit chance percentage for a physical attack (100%)
const MAX_HIT_CHANCE: int = 100


# Returns the damage the attacker's hit does to the defender: Atk minus Def, never below MIN_DAMAGE (EQP-11)
static func calculate_damage(attacker: Character, defender: Character, is_ranged: bool = false) -> int:
	return maxi(MIN_DAMAGE, attacker.get_atk(is_ranged) - defender.get_def())


# Returns the hit chance percentage for a physical attack: Acc minus Eva, clamped between 0 and 100 (HIT-1)
static func calculate_hit_chance(attacker: Character, defender: Character, is_ranged: bool = false) -> int:
	return clampi(attacker.get_acc(is_ranged) - defender.get_eva(), MIN_HIT_CHANCE, MAX_HIT_CHANCE)


# Rolls whether a physical attack hits: true if roll is at or below hit chance.
# If roll is negative, generates a random roll from 1 to 100
static func roll_hit(attacker: Character, defender: Character, roll: int = -1, is_ranged: bool = false) -> bool:
	var chance: int = calculate_hit_chance(attacker, defender, is_ranged)

	# 0% hit chance always misses regardless of roll
	if chance <= MIN_HIT_CHANCE:
		return false

	# Roll against hit chance
	var actual_roll: int = roll if roll >= 0 else randi_range(1, 100)
	return actual_roll <= chance


# Resolves a physical attack: rolls Acc against Eva and returns whether it hit and damage dealt
static func resolve_attack(attacker: Character, defender: Character, roll: int = -1, is_ranged: bool = false) -> Dictionary:
	var hit: bool = roll_hit(attacker, defender, roll, is_ranged)
	var damage: int = calculate_damage(attacker, defender, is_ranged) if hit else 0
	return {
		"hit": hit,
		"damage": damage,
	}
