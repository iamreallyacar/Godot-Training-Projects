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
}

# Unique name stored in saves and network messages instead of the file path. Never change it once saves use it
@export var id: String = ""
@export var display_name: String = "Unknown Item"
@export var icon: Texture2D
# How many fit in one slot. 1 means the item doesn't stack
@export_range(1, 999) var max_stack: int = 1
# What gear slot this item fits into, if any
@export var equipment_type: EquipmentType = EquipmentType.NONE
# Stat bonuses granted to the wearer when this item is equipped (e.g. atk, def)
@export var stat_modifiers: Dictionary = {}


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


# Returns true if this item is a shield
func is_shield() -> bool:
	return equipment_type == EquipmentType.SHIELD


# Returns true if this item is a piece of armor
func is_armor() -> bool:
	return equipment_type == EquipmentType.HEAD \
		or equipment_type == EquipmentType.BODY \
		or equipment_type == EquipmentType.LEGS \
		or equipment_type == EquipmentType.FEET
