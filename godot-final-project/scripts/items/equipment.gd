extends RefCounted
class_name Equipment

# Equipment slots for a character: main hand and off hand (EQP-6, EQP-7)

# Emitted whenever an equipment slot changes
signal changed

# Slot names for the hands
const SLOT_MAIN_HAND: String = "main_hand"
const SLOT_OFF_HAND: String = "off_hand"

# The recognized hand equipment slots
const SLOTS: Array[String] = [
	SLOT_MAIN_HAND,
	SLOT_OFF_HAND,
]

# Currently equipped items by slot name, holding item ids
var _slots: Dictionary[String, String] = {}


# Initializes main hand and off hand slots to empty
func _init() -> void:
	for slot_name: String in SLOTS:
		_slots[slot_name] = ""


# Returns a copy of the available equipment slots
func get_slots() -> Array[String]:
	return SLOTS.duplicate()


# Returns true if the slot is a recognized equipment slot
func has_slot(slot: String) -> bool:
	return SLOTS.has(slot)


# Returns the item id in a slot, or "" if empty or not a slot
func get_slot_item(slot: String) -> String:
	if not has_slot(slot):
		return ""
	return _slots[slot]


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
	for slot_name: String in SLOTS:
		var item_id: String = _slots[slot_name]
		if not item_id.is_empty():
			data[slot_name] = item_id
	return data


# Restores equipped slots from saved data
func load_data(data: Dictionary) -> void:
	# Clear every slot first
	for slot_name: String in SLOTS:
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
