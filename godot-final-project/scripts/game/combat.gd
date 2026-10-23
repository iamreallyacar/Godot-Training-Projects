extends RefCounted
class_name Combat

# The rules for how characters hurt each other

# The least damage a hit can do, so every hit counts even against high Def
const MIN_DAMAGE: int = 1
# Minimum hit chance percentage for a physical attack (0%)
const MIN_HIT_CHANCE: int = 0
# Maximum hit chance percentage for a physical attack (100%)
const MAX_HIT_CHANCE: int = 100
# Raw skill experience granted when landing a standard physical attack (SKL-18, SKL-26)
const STANDARD_ATTACK_RAW_EXP: float = 10.0
# Raw skill experience granted when two-handing (SKL-25)
const TWO_HANDED_RAW_EXP: float = 20.0
# Raw skill experience granted to shield skill upon taking a hit (SKL-27)
const SHIELD_BLOCK_RAW_EXP: float = 10.0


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


# Awards combat experience to attacker and defender according to weapons and styles (SKL-18 to SKL-28)
static func apply_combat_exp(attacker: Character, defender: Character, is_ranged: bool = false) -> void:
	if attacker == null or defender == null:
		return

	# Attacker experience pipeline (SKL-18, SKL-24, SKL-25, SKL-26)
	if attacker.progression:
		if is_ranged:
			# Ranged attack with bow grants 10 raw exp to Bow skill (SKL-26)
			attacker.progression.add_raw_skill_exp(Skills.BOW, STANDARD_ATTACK_RAW_EXP)
		else:
			# Melee attack: determine equipped weapons and style
			var main_id: String = attacker.equipment.get_slot_item(Equipment.SLOT_MAIN_HAND) if attacker.equipment else ""
			var off_id: String = attacker.equipment.get_slot_item(Equipment.SLOT_OFF_HAND) if attacker.equipment else ""
			var main_item: ItemResource = GameData.get_item(main_id) if not main_id.is_empty() else null
			var off_item: ItemResource = GameData.get_item(off_id) if not off_id.is_empty() else null

			# Check if held items are melee weapons
			var main_is_melee: bool = main_item != null and main_item.is_melee_weapon()
			var off_is_melee: bool = off_item != null and off_item.is_melee_weapon()

			# Distribute raw skill experience based on combat style
			if main_is_melee and off_is_melee:
				# Dual wielding: 10 raw exp to main hand, 10 to off hand, 10 to Dual wield (SKL-24, EQP-12)
				var main_skill: String = main_item.get_weapon_type()
				var off_skill: String = off_item.get_weapon_type()
				if not main_skill.is_empty():
					attacker.progression.add_raw_skill_exp(main_skill, STANDARD_ATTACK_RAW_EXP)
				if not off_skill.is_empty():
					attacker.progression.add_raw_skill_exp(off_skill, STANDARD_ATTACK_RAW_EXP)
				attacker.progression.add_raw_skill_exp(Skills.DUAL_WIELD, STANDARD_ATTACK_RAW_EXP)
			elif (main_is_melee and off_id.is_empty()) or (off_is_melee and main_id.is_empty()):
				# Two-handing: melee in one hand and other empty grants 20 raw exp to weapon and Two-handed (SKL-25, EQP-8)
				var weapon_item: ItemResource = main_item if main_is_melee else off_item
				var weapon_skill: String = weapon_item.get_weapon_type()
				if not weapon_skill.is_empty():
					attacker.progression.add_raw_skill_exp(weapon_skill, TWO_HANDED_RAW_EXP)
				attacker.progression.add_raw_skill_exp(Skills.TWO_HANDED, TWO_HANDED_RAW_EXP)
			elif main_is_melee:
				# Single weapon in main hand
				var weapon_skill: String = main_item.get_weapon_type()
				if not weapon_skill.is_empty():
					attacker.progression.add_raw_skill_exp(weapon_skill, STANDARD_ATTACK_RAW_EXP)
			elif off_is_melee:
				# Single weapon in off hand
				var weapon_skill: String = off_item.get_weapon_type()
				if not weapon_skill.is_empty():
					attacker.progression.add_raw_skill_exp(weapon_skill, STANDARD_ATTACK_RAW_EXP)

	# Defender shield experience pipeline (SKL-27)
	if defender.progression and defender.equipment:
		# Check if defender has a shield equipped in either hand
		var main_id: String = defender.equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)
		var off_id: String = defender.equipment.get_slot_item(Equipment.SLOT_OFF_HAND)
		var main_item: ItemResource = GameData.get_item(main_id) if not main_id.is_empty() else null
		var off_item: ItemResource = GameData.get_item(off_id) if not off_id.is_empty() else null

		# Award shield experience if a shield is equipped
		if (main_item != null and main_item.is_shield()) or (off_item != null and off_item.is_shield()):
			defender.progression.add_raw_skill_exp(Skills.SHIELD, SHIELD_BLOCK_RAW_EXP)


# Resolves a physical attack: rolls Acc against Eva and returns whether it hit and damage dealt
static func resolve_attack(attacker: Character, defender: Character, roll: int = -1, is_ranged: bool = false) -> Dictionary:
	var hit: bool = roll_hit(attacker, defender, roll, is_ranged)
	var damage: int = calculate_damage(attacker, defender, is_ranged) if hit else 0

	# Attacks that land award experience even if damage is 0; misses grant 0 exp (SKL-28)
	if hit:
		apply_combat_exp(attacker, defender, is_ranged)

	# Return the attack resolution dictionary
	return {
		"hit": hit,
		"damage": damage,
	}
