class_name AttackRules
extends RefCounted
# Gathers an attack's numbers from the objects involved (see Requirements/Hit Rules.md). Every attack is
# Barehanded until equipment exists

const BAREHANDED_PARENT: StringName = AttributesTag.WIL
const BAREHANDED_TO_HIT_FIX: int = 0


# Returns whether an attack hits and the damage it would deal
static func attack(attacker: GameObject, target: GameObject, rng: RandomNumberGenerator) -> Dictionary:
	if not _hits(attacker, target, rng):
		return {"hit": false, "damage": 0}
	return {"hit": true, "damage": _damage(attacker, target, rng)}


# Returns whether the hit check passes
static func _hits(attacker: GameObject, target: GameObject, rng: RandomNumberGenerator) -> bool:
	var dex: int = Stats.attribute(attacker, AttributesTag.DEX)
	var parent: int = Stats.attribute(attacker, BAREHANDED_PARENT)
	var skill: int = Stats.skill(attacker, Stats.BAREHANDED_SKILL)
	var to_hit: int = HitRules.to_hit(dex, parent, skill, BAREHANDED_TO_HIT_FIX)
	var per: int = Stats.attribute(target, AttributesTag.PER)
	var to_eva: int = HitRules.to_eva(per, Stats.skill(target, Stats.EVASION_SKILL), Stats.dodge(target))
	return HitRules.hits(to_hit, to_eva, HitRules.MELEE_EVA_MULTIPLIER, rng)


# Returns the damage of an attack that hit
static func _damage(attacker: GameObject, target: GameObject, rng: RandomNumberGenerator) -> int:
	var skill: int = Stats.skill(attacker, Stats.BAREHANDED_SKILL)
	var parent: int = Stats.attribute(attacker, BAREHANDED_PARENT)
	var raw: int = DamageRules.raw_damage(DamageRules.barehanded_roll(skill, rng), parent, skill)
	var dex: int = Stats.attribute(target, AttributesTag.DEX)
	var effective: int = DamageRules.effective_protection(Stats.protection(target), Stats.armor_skill(target), dex)
	return DamageRules.final_damage(raw, effective, rng)
