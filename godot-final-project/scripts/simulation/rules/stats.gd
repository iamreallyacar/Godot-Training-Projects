class_name Stats
extends RefCounted
# Calculates stats from what an object's tags give (see [[Requirements/Stats]])

const MAX_HP_PER_END: int = 3
const MAX_HP_PER_STR: int = 1
const WIL_PER_MAX_HP: int = 2

const BAREHANDED_SKILL: StringName = &"Barehanded"
const EVASION_SKILL: StringName = &"Evasion"


# Returns an attribute's level: what tags give plus the changes made in play, never below its floor
static func attribute(object: GameObject, attribute_name: StringName) -> int:
	assert(AttributesTag.ALL.has(attribute_name), "There is no attribute %s" % attribute_name)
	var attributes: AttributesTag = object.tag(AttributesTag.NAME)
	var given: int = Properties.int_value(object, PropertyCatalog.attribute_property(attribute_name))
	var lowest: int = AttributesTag.MIN_SPD if attribute_name == AttributesTag.SPD else 0
	return maxi(given + attributes.change(attribute_name), lowest)


# Returns Max HP: the flat value plus what attributes add
static func max_hp(object: GameObject) -> int:
	var from_end: int = MAX_HP_PER_END * attribute(object, AttributesTag.END)
	var from_str: int = MAX_HP_PER_STR * attribute(object, AttributesTag.STR)
	var from_wil: int = attribute(object, AttributesTag.WIL) / WIL_PER_MAX_HP
	return Properties.int_value(object, PropertyCatalog.MAX_HP_FLAT) + from_end + from_str + from_wil


# Returns how far a character sees in tiles. A species gives it and raises add to it, so a character with no
# species behind it stops here (see [[Requirements/NPC AI#Sight]])
static func sight_range(character: GameObject) -> int:
	var tiles: int = Properties.int_value(character, PropertyCatalog.SIGHT_RANGE)
	assert(tiles > 0, "Object %d has no sight range" % character.id)
	return tiles


# Returns a skill's level; no object has the Skills tag yet, which means level 0 (see [[Requirements/Skills]])
static func skill(_object: GameObject, _skill_name: StringName) -> int:
	return 0


# Returns the Armor Skill of the armor an object wears; nothing can be worn yet, so it has none
static func armor_skill(_object: GameObject) -> int:
	return 0


# Returns an object's Protection; nothing can be worn yet, so it has none
static func protection(_object: GameObject) -> int:
	return 0


# Returns an object's Dodge; nothing can be worn yet, so it has none
static func dodge(_object: GameObject) -> int:
	return 0
