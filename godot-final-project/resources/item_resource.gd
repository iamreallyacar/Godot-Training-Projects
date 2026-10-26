extends Resource
class_name ItemResource

# Shown when an item has no icon yet
const MISSING_ICON: Texture2D = preload("res://icon.svg")

# What kind of equipment slot or role an item fills
enum EquipmentType {
	NONE,
	MELEE_WEAPON,
	SHIELD,
	HEAD,
	BODY,
	LEGS,
	FEET,
	RANGED_WEAPON,
}

# Unique name stored in saves and network messages instead of the file path. Never change it once saves use it
@export var id: String = ""
@export var display_name: String = "Unknown Item"
@export var icon: Texture2D
# How many fit in one slot. 1 means the item doesn't stack
@export_range(1, 999) var max_stack: int = 1
# What gear slot this item fits into, if any
@export var equipment_type: EquipmentType = EquipmentType.NONE
# Weapon or equipment subtype for progression skills (e.g. sword, mace, spear, bow, shield, SKL-11)
@export var weapon_type: String = ""
# Stat bonuses granted to the wearer when this item is equipped (e.g. atk, def)
@export var stat_modifiers: Dictionary = {}
# Tool type for gathering and harvesting (e.g. "axe", "pickaxe", "shovel", TLS-1, TLS-2, TLS-3)
@export var tool_type: String = ""
# Structure type for building parts and furniture (e.g. "wall", "door", BLD-5, GSC-31)
@export var structure_type: String = ""


# Returns the item's icon, or MISSING_ICON if it has none yet
func get_display_icon() -> Texture2D:
	return icon if icon else MISSING_ICON


# Returns the bonus to a stat granted by this item, or 0 if none
func get_stat_modifier(stat: String) -> int:
	var value: Variant = stat_modifiers.get(stat, 0)
	if value is int:
		var whole: int = value
		return whole
	if value is float:
		var decimal_number: float = value
		return roundi(decimal_number)
	return 0


# Returns true if this item can be equipped
func is_equipment() -> bool:
	return equipment_type != EquipmentType.NONE


# Returns true if this item is a melee weapon
func is_melee_weapon() -> bool:
	return equipment_type == EquipmentType.MELEE_WEAPON


# Returns true if this item is a ranged weapon
func is_ranged_weapon() -> bool:
	return equipment_type == EquipmentType.RANGED_WEAPON


# Returns true if this item is a shield
func is_shield() -> bool:
	return equipment_type == EquipmentType.SHIELD


# Returns true if this item is a piece of armor
func is_armor() -> bool:
	return equipment_type == EquipmentType.HEAD \
		or equipment_type == EquipmentType.BODY \
		or equipment_type == EquipmentType.LEGS \
		or equipment_type == EquipmentType.FEET


# Returns true if this item is a gathering tool (TLS-4)
func is_tool() -> bool:
	# Checks if this item has a defined tool type
	return not tool_type.is_empty()


# Returns true if this item is an axe (TLS-1)
func is_axe() -> bool:
	# Matches axe tool type
	return tool_type == "axe"


# Returns true if this item is a pickaxe (TLS-2)
func is_pickaxe() -> bool:
	# Matches pickaxe tool type
	return tool_type == "pickaxe"


# Returns true if this item is a shovel (TLS-3)
func is_shovel() -> bool:
	# Matches shovel tool type
	return tool_type == "shovel"


# Returns the collection skill associated with this tool (SKL-10)
func get_tool_skill() -> String:
	# Resolves tool type to corresponding collection skill
	return Skills.get_skill_for_tool(tool_type)


# Returns true if this item is a building part or furniture (BLD-5, GSC-31)
func is_building_part() -> bool:
	return not structure_type.is_empty()


# Returns true if this item places a wall structure (BLD-5)
func is_wall() -> bool:
	return structure_type == "wall"


# Returns true if this item places a door structure (BLD-5)
func is_door() -> bool:
	return structure_type == "door"


# Returns the weapon subtype for skill progression (SKL-11, SKL-12, SKL-13)
func get_weapon_type() -> String:
	# Explicit weapon type takes precedence if defined
	if not weapon_type.is_empty():
		return weapon_type

	# Infer weapon skill from equipment type or item identifier
	if is_shield():
		return Skills.SHIELD
	if is_ranged_weapon():
		return Skills.BOW
	if id.begins_with("sword"):
		return Skills.SWORD
	if id.begins_with("mace"):
		return Skills.MACE
	if id.begins_with("spear"):
		return Skills.SPEAR
	return ""


# Returns a readable name for the equipment type
func get_equipment_type_name() -> String:
	match equipment_type:
		EquipmentType.MELEE_WEAPON:
			return "Melee Weapon"
		EquipmentType.RANGED_WEAPON:
			return "Ranged Weapon"
		EquipmentType.SHIELD:
			return "Shield"
		EquipmentType.HEAD:
			return "Head"
		EquipmentType.BODY:
			return "Body"
		EquipmentType.LEGS:
			return "Legs"
		EquipmentType.FEET:
			return "Feet"
		_:
			return ""


# Returns a formatted display name for a stat key
static func format_stat_name(stat_key: String) -> String:
	match stat_key:
		Stats.MAX_HP:
			return "Max HP"
		Stats.ATK:
			return "Atk"
		Stats.DEF:
			return "Def"
		Stats.SPEED:
			return "Speed"
		Stats.ACC:
			return "Acc"
		Stats.EVA:
			return "Eva"
		_:
			return stat_key.capitalize()


# Returns the detailed tooltip text for this item (GSC-5)
func get_tooltip_text() -> String:
	var lines: Array[String] = [display_name]

	# Add equipment type line if equippable
	if is_equipment():
		var type_name: String = get_equipment_type_name()
		if not type_name.is_empty():
			lines.append("Type: %s" % type_name)

	# Add tool type line if tool
	if is_tool():
		lines.append("Type: Tool (%s)" % tool_type.capitalize())

	# Add stat bonus lines
	for stat_key: String in stat_modifiers:
		var bonus: int = get_stat_modifier(stat_key)
		var sign_prefix: String = "+" if bonus >= 0 else ""
		lines.append("%s%d %s" % [sign_prefix, bonus, format_stat_name(stat_key)])

	# Add max stack count if the item stacks
	if max_stack > 1:
		lines.append("Max Stack: %d" % max_stack)

	# Combine all lines into the final tooltip text
	return "\n".join(lines)
