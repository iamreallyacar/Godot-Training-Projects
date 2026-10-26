extends RefCounted
class_name Skills

# The names of every skill, so code refers to them by a checked name instead of raw strings.
# Also defines the associated attribute for each skill (SKL-2, SKL-22, SKL-23)

# Weapon and wielding skills
const SWORD: String = "sword"
const MACE: String = "mace"
const SPEAR: String = "spear"
const DAGGER: String = "dagger"
const BAREHANDED: String = "barehanded"
const BOW: String = "bow"
const CROSSBOW: String = "crossbow"
const GUN: String = "gun"
const TWO_HANDED: String = "two_handed"
const DUAL_WIELD: String = "dual_wield"
const SHIELD: String = "shield"
const HEAVY_ARMOR: String = "heavy_armor"
const LIGHT_ARMOR: String = "light_armor"

# Production skills (SKL-5)
const CRAFTING: String = "crafting"
const CARPENTRY: String = "carpentry"
const STONEWORK: String = "stonework"
const BLACKSMITHING: String = "blacksmithing"
const COOKING: String = "cooking"

# Collection skills (SKL-10)
const FORAGING: String = "foraging"
const CHOPPING: String = "chopping"
const MINING: String = "mining"
const DIGGING: String = "digging"
const FARMING: String = "farming"

# Magic skills (SKL-15)
const CASTING: String = "casting"
const MYSTICAL_ARTS: String = "mystical_arts"

# Maps skills to their governing attributes and percentage weights (SKL-2, SKL-22, SKL-23)
const ASSOCIATED_ATTRIBUTES: Dictionary[String, Dictionary] = {
	SWORD: {Stats.ATK: 0.7, Stats.DEF: 0.3},
	MACE: {Stats.ATK: 0.7, Stats.MAX_HP: 0.3},
	SPEAR: {Stats.ATK: 0.7, Stats.MAX_STAMINA: 0.3},
	DAGGER: {Stats.ATK: 0.7, Stats.MAX_SP: 0.3},
	BAREHANDED: {Stats.MAX_HP: 0.7, Stats.ATK: 0.3},
	BOW: {Stats.MAX_STAMINA: 0.7, Stats.ATK: 0.3},
	CROSSBOW: {Stats.ATK: 0.7, Stats.DEF: 0.3},
	GUN: {Stats.ATK: 0.7, Stats.MAX_SP: 0.3},
	TWO_HANDED: {Stats.ATK: 0.7, Stats.MAX_STAMINA: 0.3},
	DUAL_WIELD: {Stats.MAX_STAMINA: 0.7, Stats.ATK: 0.3},
	SHIELD: {Stats.DEF: 0.7, Stats.MAX_HP: 0.3},
	HEAVY_ARMOR: {Stats.DEF: 0.7, Stats.MAX_HP: 0.3},
	LIGHT_ARMOR: {Stats.MAX_STAMINA: 0.7, Stats.RES: 0.3},
	CASTING: {Stats.MYS: 0.7, Stats.MAX_SP: 0.3},
	MYSTICAL_ARTS: {Stats.MYS: 0.7, Stats.RES: 0.3},
	BLACKSMITHING: {Stats.ATK: 0.6, Stats.MAX_STAMINA: 0.4},
	CARPENTRY: {Stats.DEF: 0.6, Stats.MAX_STAMINA: 0.4},
	STONEWORK: {Stats.DEF: 0.6, Stats.MAX_HP: 0.4},
	COOKING: {Stats.MAX_HP: 0.6, Stats.MAX_STAMINA: 0.4},
	CRAFTING: {Stats.CHA: 0.6, Stats.MAX_SP: 0.4},
	CHOPPING: {Stats.MAX_STAMINA: 0.6, Stats.MAX_HP: 0.4},
	MINING: {Stats.MAX_HP: 0.6, Stats.DEF: 0.4},
	DIGGING: {Stats.MAX_STAMINA: 0.6, Stats.DEF: 0.4},
	FORAGING: {Stats.CHA: 0.6, Stats.RES: 0.4},
	FARMING: {Stats.MAX_STAMINA: 0.6, Stats.MAX_HP: 0.4},
}


# Returns true if the skill is known
static func is_known(skill: String) -> bool:
	return ASSOCIATED_ATTRIBUTES.has(skill)


# Returns the associated attributes and percentage weights for a given skill (SKL-2, SKL-22, SKL-23)
static func get_associated_attributes(skill: String) -> Dictionary:
	return ASSOCIATED_ATTRIBUTES.get(skill, {})


# Returns the primary associated attribute for a given skill, or an empty string if none (SKL-2, SKL-22, SKL-23)
static func get_associated_attribute(skill: String) -> String:
	var attrs: Dictionary = get_associated_attributes(skill)
	var best_stat: String = ""
	var best_weight: float = -1.0
	for stat: String in attrs:
		var weight: float = attrs[stat]
		if weight > best_weight:
			best_weight = weight
			best_stat = stat
	return best_stat


# Returns the collection skill associated with a given tool type (SKL-10)
static func get_skill_for_tool(tool_type: String) -> String:
	# Match tool type string to registered collection skill
	match tool_type:
		"axe":
			return CHOPPING
		"pickaxe":
			return MINING
		"shovel":
			return DIGGING
		_:
			return ""


# Returns a user-readable display name for a skill
static func get_skill_display_name(skill: String) -> String:
	match skill:
		TWO_HANDED:
			return "Two-handed"
		DUAL_WIELD:
			return "Dual Wield"
		HEAVY_ARMOR:
			return "Heavy Armor"
		LIGHT_ARMOR:
			return "Light Armor"
		MYSTICAL_ARTS:
			return "Mystical Arts"
		_:
			return skill.capitalize()
