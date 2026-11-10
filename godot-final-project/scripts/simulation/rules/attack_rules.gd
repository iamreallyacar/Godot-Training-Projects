class_name AttackRules
extends RefCounted
# Gathers an attack's numbers from the objects involved (see [[Requirements/Hit Rules]]). Every attack is
# Barehanded until equipment exists

const BAREHANDED_PARENT: StringName = AttributesTag.WIL
const BAREHANDED_TO_HIT_FIX: int = 0

# [Provisional] Attack preferences do not exist yet, so every attack reaches the 8 tiles around the attacker
const REACH_TILES: int = 1


# Returns whether an object is on the attacker's map and within reach of it
static func in_reach(attacker: GameObject, target: GameObject) -> bool:
	if target.map_id == GameObject.NO_MAP or target.map_id != attacker.map_id:
		return false
	return Pathfinding.tiles_apart(target.tile, attacker.tile) <= REACH_TILES


# Returns whether an object is an Enemy of the attacker that can be fought; only harvesting works on a fixed object
static func is_opponent(world: GameWorld, attacker: GameObject, target: GameObject) -> bool:
	return target.location != Location.Kind.FIXED and world.relations.is_enemy(attacker, target)


# Makes one attack; clients hear about it before what it does to the target
static func strike(context: ActionContext, attacker: GameObject, target: GameObject) -> void:
	var outcome: Dictionary = attack(attacker, target, context.world.rng)
	var damage: int = outcome["damage"]
	var result: Dictionary = {
		"type": "attacked",
		"id": attacker.id,
		"target": target.id,
		"hit": outcome["hit"],
		"damage": damage,
	}
	context.tell(result, Audience.on_map(context.world, target.map_id))
	if damage > 0:
		context.raise(target, HealthTag.DAMAGED, {"amount": damage}, attacker)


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
