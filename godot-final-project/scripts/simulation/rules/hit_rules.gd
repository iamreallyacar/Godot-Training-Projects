class_name HitRules
extends RefCounted
# The hit check (see [[Requirements/Hit Rules#Hit Check]]). Plain numbers go in, so any attack can use it

const TO_HIT_DEX_DIVISOR: int = 4
const TO_HIT_PARENT_DIVISOR: int = 3
const TO_HIT_CURVE_START: int = 50
const TO_HIT_CURVE_STEP: int = 25
const TO_HIT_BASE: int = 50

const TO_EVA_PER_DIVISOR: int = 3
const TO_EVA_CURVE_START: int = 50
const TO_EVA_CURVE_STEP: int = 10
const TO_EVA_BASE: int = 25

const MELEE_EVA_MULTIPLIER: int = 125


# Returns ToHit: ToHitBase plus the weapon's hit bonus
static func to_hit(dex: int, parent_attribute: int, weapon_skill: int, to_hit_fix: int) -> int:
	var is_valid: bool = dex >= 0 and parent_attribute >= 0 and weapon_skill >= 0
	assert(is_valid, "ToHit needs no negative input, got DEX %d, parent %d, skill %d" % [dex, parent_attribute, weapon_skill])
	var sum: int = dex / TO_HIT_DEX_DIVISOR + parent_attribute / TO_HIT_PARENT_DIVISOR + weapon_skill
	var total: int = Arithmetic.curve(sum, TO_HIT_CURVE_START, TO_HIT_CURVE_STEP) + TO_HIT_BASE + to_hit_fix
	assert(total >= 0, "ToHit is negative: %d" % total)
	return total


# Returns ToEva for a target
static func to_eva(per: int, evasion_skill: int, dodge: int) -> int:
	var is_valid: bool = per >= 0 and evasion_skill >= 0 and dodge >= 0
	assert(is_valid, "ToEva needs no negative input, got PER %d, skill %d, Dodge %d" % [per, evasion_skill, dodge])
	var sum: int = per / TO_EVA_PER_DIVISOR + evasion_skill
	return Arithmetic.curve(sum, TO_EVA_CURVE_START, TO_EVA_CURVE_STEP) + dodge + TO_EVA_BASE


# Returns whether an attack hits; a tie misses
static func hits(to_hit_value: int, to_eva_value: int, eva_multiplier: int, rng: RandomNumberGenerator) -> bool:
	var attack: int = Arithmetic.rnd(to_hit_value, rng)
	var evade: int = Arithmetic.rnd(to_eva_value * eva_multiplier / 100, rng)
	return attack > evade
