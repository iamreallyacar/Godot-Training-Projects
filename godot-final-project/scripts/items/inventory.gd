extends RefCounted
class_name Inventory

# Emitted whenever slots are added to, removed from or replaced
signal changed

const DEFAULT_SLOT_COUNT: int = 100

# Each slot is {"item": item id, "count": n}, or an empty Dictionary if it's empty
var slots: Array[Dictionary] = []


# Creates an inventory with the given number of empty slots
func _init(slot_count: int = DEFAULT_SLOT_COUNT) -> void:
	for _slot_number in slot_count:
		slots.append({})


# ==============================================================================
# Adding & Removing
# ==============================================================================

# Adds items, topping up existing stacks first. Returns how many didn't fit
func add_item(item_id: String, count: int) -> int:
	if count <= 0:
		return 0

	# remaining counts down as items find a place
	var max_stack: int = _get_max_stack(item_id)
	var remaining: int = count

	# 1. Top up slots that already hold this item
	for slot in slots:
		if remaining <= 0:
			break
		if slot.get("item") == item_id:
			var held: int = slot["count"]
			var added: int = mini(remaining, max_stack - held)
			slot["count"] += added
			remaining -= added

	# 2. Put the rest into empty slots
	for slot in slots:
		if remaining <= 0:
			break
		if slot.is_empty():
			var added: int = mini(remaining, max_stack)
			slot["item"] = item_id
			slot["count"] = added
			remaining -= added

	# Only announce a change if anything was actually added
	if remaining < count:
		changed.emit()
	return remaining


# Removes items if there are enough. Otherwise removes nothing and returns false
func remove_item(item_id: String, count: int) -> bool:
	if count <= 0 or count_item(item_id) < count:
		return false

	# Take from the first slots holding the item until enough are gone
	var remaining: int = count
	for slot in slots:
		if remaining <= 0:
			break
		if slot.get("item") == item_id:
			var held: int = slot["count"]
			var removed: int = mini(remaining, held)
			slot["count"] -= removed
			remaining -= removed

			# A slot with nothing left becomes empty again
			if slot["count"] <= 0:
				slot.clear()
	changed.emit()
	return true


# Removes items from one slot if it holds enough. Otherwise removes nothing and returns false
func remove_from_slot(index: int, count: int) -> bool:
	if count <= 0 or count > get_slot_count(index):
		return false

	# Take the items out of the slot
	var slot: Dictionary = slots[index]
	slot["count"] -= count

	# A slot with nothing left becomes empty again
	if slot["count"] <= 0:
		slot.clear()
	changed.emit()
	return true


# ==============================================================================
# Queries
# ==============================================================================

# Returns how many of an item the inventory holds in total
func count_item(item_id: String) -> int:
	var total: int = 0
	for slot in slots:
		if slot.get("item") == item_id:
			total += slot["count"]
	return total


# Returns the item id in a slot, or "" if the slot is empty or doesn't exist
func get_slot_item(index: int) -> String:
	if index < 0 or index >= slots.size():
		return ""
	return slots[index].get("item", "")


# Returns how many items are in a slot, or 0 if the slot is empty or doesn't exist
func get_slot_count(index: int) -> int:
	if index < 0 or index >= slots.size():
		return 0
	return slots[index].get("count", 0)


# Returns how many of an item fit in one slot
func _get_max_stack(item_id: String) -> int:
	var item := GameData.get_item(item_id)
	if item == null:
		push_warning("[Items] Unknown item %s, so it doesn't stack" % item_id)
		return 1
	return item.max_stack


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns only the filled slots, for save files and network messages
func save() -> Array:
	var data: Array = []
	for index in slots.size():
		var slot: Dictionary = slots[index]
		if not slot.is_empty():
			data.append({"slot": index, "item": slot["item"], "count": slot["count"]})
	return data


# Replaces every slot with the saved data
func load_data(data: Array) -> void:
	# Empty every slot first
	for slot in slots:
		slot.clear()

	# Fill the saved slots, skipping (and reporting) any that are out of range, empty or not an entry at all
	for entry: Variant in data:
		if not entry is Dictionary:
			push_warning("[Save] Inventory: skipped an entry that isn't a slot: %s" % [entry])
			continue
		var entry_data: Dictionary = entry
		var index: int = SaveReader.read_int(entry_data, "slot", -1, "Inventory")
		var item_id: String = SaveReader.read_string(entry_data, "item", "", "Inventory")
		var count: int = SaveReader.read_int(entry_data, "count", 0, "Inventory")
		if index < 0 or index >= slots.size() or item_id.is_empty() or count <= 0:
			push_warning("[Save] Inventory: skipped a bad slot: %s" % entry_data)
			continue

		# The entry is good, so it fills its slot
		slots[index]["item"] = item_id
		slots[index]["count"] = count
	changed.emit()
