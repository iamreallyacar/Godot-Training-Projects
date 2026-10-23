extends RefCounted
class_name Skills

# The names of every skill, so code refers to them by a checked name instead of raw strings.
# Also defines the associated attribute for each skill (SKL-2, SKL-22, SKL-23)

# Weapon and wielding skills
const SWORD: String = "sword"
const MACE: String = "mace"
const SPEAR: String = "spear"
const BOW: String = "bow"
const TWO_HANDED: String = "two_handed"
const DUAL_WIELD: String = "dual_wield"
const SHIELD: String = "shield"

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

# Magic skills (SKL-15)
const CASTING: String = "casting"
const MYSTICAL_ARTS: String = "mystical_arts"

# Maps skills to their governing attribute (SKL-22, SKL-23)
const ASSOCIATED_ATTRIBUTES: Dictionary[String, String] = {
	SWORD: Stats.ATK,
	MACE: Stats.ATK,
	SPEAR: Stats.ATK,
	BOW: Stats.ATK,
	TWO_HANDED: Stats.ATK,
	DUAL_WIELD: Stats.ATK,
	SHIELD: Stats.DEF,
}


# Returns true if the skill is known
static func is_known(skill: String) -> bool:
	return ASSOCIATED_ATTRIBUTES.has(skill) \
		or skill == CRAFTING or skill == CARPENTRY or skill == STONEWORK \
		or skill == BLACKSMITHING or skill == COOKING \
		or skill == FORAGING or skill == CHOPPING or skill == MINING or skill == DIGGING \
		or skill == CASTING or skill == MYSTICAL_ARTS


# Returns the associated attribute for a given skill, or an empty string if none (SKL-2, SKL-22, SKL-23)
static func get_associated_attribute(skill: String) -> String:
	return ASSOCIATED_ATTRIBUTES.get(skill, "")


# Returns a user-readable display name for a skill
static func get_skill_display_name(skill: String) -> String:
	match skill:
		TWO_HANDED:
			return "Two-handed"
		DUAL_WIELD:
			return "Dual Wield"
		MYSTICAL_ARTS:
			return "Mystical Arts"
		_:
			return skill.capitalize()
