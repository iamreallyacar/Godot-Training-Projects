class_name DamageRules
extends RefCounted
# The damage check (see [[Requirements/Hit Rules#Damage Check]]). Plain numbers go in, so any attack can use it

const BAREHANDED_SKILL_DIVISOR: int = 4
const BAREHANDED_DICE_BASE: int = 4

# Both dice pools share this shape: a base turned into a count and sides
const DICE_PER_BASE: int = 10

const RAW_DAMAGE_BASE: int = 60
const RAW_DAMAGE_PER_PARENT: int = 2
const PROTECTION_DEX_DIVISOR: int = 10
const REDUCTION_SCALE: int = 100
const ARMOR_DICE_DIVISOR: int = 4


# Returns the base roll of an attack without a weapon
static func barehanded_roll(barehanded_skill: int, rng: RandomNumberGenerator) -> int:
	return _roll_pool(barehanded_skill / BAREHANDED_SKILL_DIVISOR + BAREHANDED_DICE_BASE, rng)


# Returns Raw Damage; multiplying first keeps what integer division would drop
static func raw_damage(base_roll: int, parent_attribute: int, weapon_skill: int) -> int:
	return base_roll * (RAW_DAMAGE_BASE + RAW_DAMAGE_PER_PARENT * parent_attribute + weapon_skill) / 100


# Returns the target's Effective Protection
static func effective_protection(protection: int, armor_skill: int, dex: int) -> int:
	return protection + armor_skill + dex / PROTECTION_DEX_DIVISOR


# Returns Final Damage. Effective Protection below 0 counts as 0, so it never amplifies damage
static func final_damage(raw: int, effective: int, rng: RandomNumberGenerator) -> int:
	var protection: int = maxi(effective, 0)
	var reduced: int = raw * REDUCTION_SCALE / (REDUCTION_SCALE + protection)
	return maxi(reduced - _roll_pool(protection / ARMOR_DICE_DIVISOR, rng), 0)


# Rolls the dice a base gives: one die more per DICE_PER_BASE, with the base shared among their sides
static func _roll_pool(base: int, rng: RandomNumberGenerator) -> int:
	var count: int = base / DICE_PER_BASE + 1
	return Arithmetic.roll(count, base / count + 1, 0, rng)
