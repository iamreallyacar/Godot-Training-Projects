extends RefCounted
class_name Equipment

# Equipment slots for a character: hands, ranged, and armor based on species (GSC-5, EQP-5, EQP-6, EQP-7)

# Emitted whenever an equipment slot changes
signal changed

# Slot names for hands, ranged weapons, and armor
const SLOT_MAIN_HAND: String = "main_hand"
const SLOT_OFF_HAND: String = "off_hand"
const SLOT_RANGED: String = "ranged"
const SLOT_HEAD: String = "head"
const SLOT_BODY: String = "body"
const SLOT_LEGS: String = "legs"
const SLOT_FEET: String = "feet"

# Default equipment slots when no custom slots are specified
const DEFAULT_SLOTS: Array[String] = [
	SLOT_MAIN_HAND,
	SLOT_OFF_HAND,
	SLOT_RANGED,
]

# Alias for backwards compatibility
const SLOTS: Array[String] = DEFAULT_SLOTS

# Currently available equipment slots on this instance
var _available_slots: Array[String] = []

# Currently equipped items by slot name, holding item ids
var _slots: Dictionary[String, String] = {}


# Initializes equipment slots to default hands or given slot list
func _init(initial_slots: Array[String] = []) -> void:
	var slots_to_use: Array[String] = initial_slots if not initial_slots.is_empty() else DEFAULT_SLOTS
	setup_slots(slots_to_use)


# Configures the active equipment slots on this instance
func setup_slots(new_slots: Array[String]) -> void:
	_available_slots = new_slots.duplicate()
	for slot_name: String in _available_slots:
		if not _slots.has(slot_name):
			_slots[slot_name] = ""

	# Remove entries for slots that are no longer available
	for slot_name: String in _slots.keys():
		if not _available_slots.has(slot_name):
			_slots.erase(slot_name)
	changed.emit()


# Returns a readable display name for a slot
static func get_slot_display_name(slot: String) -> String:
	match slot:
		SLOT_MAIN_HAND:
			return "Main Hand"
		SLOT_OFF_HAND:
			return "Off Hand"
		SLOT_RANGED:
			return "Ranged"
		SLOT_HEAD:
			return "Head"
		SLOT_BODY:
			return "Body"
		SLOT_LEGS:
			return "Legs"
		SLOT_FEET:
			return "Feet"
		_:
			return slot.capitalize()


# Returns a copy of the available equipment slots
func get_slots() -> Array[String]:
	return _available_slots.duplicate()


# Returns true if the slot is an available equipment slot on this instance
func has_slot(slot: String) -> bool:
	return _available_slots.has(slot)


# Returns the item id in a slot, or "" if empty or not a slot
func get_slot_item(slot: String) -> String:
	if not has_slot(slot):
		return ""
	return _slots.get(slot, "")


# Returns true if a slot is empty, or false if occupied or invalid
func is_slot_empty(slot: String) -> bool:
	return has_slot(slot) and get_slot_item(slot).is_empty()


# Returns true if an item can be equipped into the given slot
func can_equip(slot: String, item_id: String) -> bool:
	if not has_slot(slot) or item_id.is_empty():
		return false

	# Must be a recognized item in game data
	var item: ItemResource = GameData.get_item(item_id)
	if item == null:
		return false

	# Main hand accepts only melee weapons (EQP-6)
	if slot == SLOT_MAIN_HAND and not item.is_melee_weapon():
		return false

	# Off hand accepts melee weapons or a shield (EQP-7)
	if slot == SLOT_OFF_HAND and not (item.is_melee_weapon() or item.is_shield()):
		return false

	# Ranged slot accepts only ranged weapons (EQP-5)
	if slot == SLOT_RANGED and not item.is_ranged_weapon():
		return false

	# Head slot accepts only head armor
	if slot == SLOT_HEAD and item.equipment_type != ItemResource.EquipmentType.HEAD:
		return false

	# Body slot accepts only body armor
	if slot == SLOT_BODY and item.equipment_type != ItemResource.EquipmentType.BODY:
		return false

	# Legs slot accepts only legs armor
	if slot == SLOT_LEGS and item.equipment_type != ItemResource.EquipmentType.LEGS:
		return false

	# Feet slot accepts only feet armor
	if slot == SLOT_FEET and item.equipment_type != ItemResource.EquipmentType.FEET:
		return false

	return true


# Equips an item into a slot. Returns true if successful
func equip(slot: String, item_id: String) -> bool:
	if not can_equip(slot, item_id):
		return false

	# Put the item into the slot and notify listeners
	_slots[slot] = item_id
	changed.emit()
	return true


# Removes an item from a slot and returns the item id that was removed
func unequip(slot: String) -> String:
	if not has_slot(slot) or is_slot_empty(slot):
		return ""

	# Clear the slot and notify listeners
	var removed_item_id: String = _slots[slot]
	_slots[slot] = ""
	changed.emit()
	return removed_item_id


# Returns the equipped slots for save files and network messages
func save() -> Dictionary:
	var data: Dictionary = {}
	for slot_name: String in _available_slots:
		var item_id: String = _slots.get(slot_name, "")
		if not item_id.is_empty():
			data[slot_name] = item_id
	return data


# Restores equipped slots from saved data
func load_data(data: Dictionary) -> void:
	# Clear every slot first
	for slot_name: String in _available_slots:
		_slots[slot_name] = ""

	# Fill saved slots, reporting and skipping bad or unknown ones
	for slot_name_variant: Variant in data.keys():
		var slot_name: String = str(slot_name_variant)
		if not has_slot(slot_name):
			push_warning("[Save] Equipment: skipped unknown slot %s" % slot_name)
			continue

		var item_id: String = SaveReader.read_string(data, slot_name, "", "Equipment")
		if item_id.is_empty() or not can_equip(slot_name, item_id):
			push_warning("[Save] Equipment: skipped bad item %s in slot %s" % [item_id, slot_name])
			continue

		# Slot and item are valid, place it into the slot
		_slots[slot_name] = item_id
	changed.emit()
