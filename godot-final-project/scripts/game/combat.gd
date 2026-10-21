extends RefCounted
class_name Combat

# The rules for how characters hurt each other

# The least damage a hit can do, so every hit counts even against high Def
const MIN_DAMAGE: int = 1


# Returns the damage the attacker's hit does to the defender: Atk minus Def, never below MIN_DAMAGE
static func calculate_damage(attacker: Character, defender: Character) -> int:
	return maxi(MIN_DAMAGE, attacker.get_atk() - defender.get_def())
