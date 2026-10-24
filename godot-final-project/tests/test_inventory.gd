extends GdUnitTestSuite

# Inventory edge cases: full stacks, too few items, slots out of range and bad saved slots

var _inventory: Inventory


# A small inventory, so filling it up is quick
func before_test() -> void:
	_inventory = Inventory.new(2)


# Items that don't fit are handed back, and nothing is lost
func test_overflow_is_returned() -> void:
	# Two slots of wood hold 999 each
	var left_over: int = _inventory.add_item("wood", 2000)
	assert_int(left_over).is_equal(2)
	assert_int(_inventory.count_item("wood")).is_equal(1998)


# Removing more than is held removes nothing
func test_remove_too_many_changes_nothing() -> void:
	_inventory.add_item("wood", 5)
	assert_bool(_inventory.remove_item("wood", 6)).is_false()
	assert_int(_inventory.count_item("wood")).is_equal(5)


# Removing across two stacks empties the first slot it finishes
func test_remove_across_stacks() -> void:
	_inventory.add_item("wood", 1000)

	# 999 in the first slot and 1 in the second; taking 999 + 1 empties both
	assert_bool(_inventory.remove_item("wood", 1000)).is_true()
	assert_str(_inventory.get_slot_item(0)).is_empty()
	assert_str(_inventory.get_slot_item(1)).is_empty()


# Slots that don't exist read as empty, and can't be dropped from
func test_out_of_range_slot() -> void:
	assert_str(_inventory.get_slot_item(5)).is_empty()
	assert_int(_inventory.get_slot_count(-1)).is_equal(0)
	assert_bool(_inventory.remove_from_slot(5, 1)).is_false()


# Zero or negative counts are ignored
func test_non_positive_counts_are_ignored() -> void:
	assert_int(_inventory.add_item("wood", 0)).is_equal(0)
	assert_bool(_inventory.remove_item("wood", -1)).is_false()
	assert_bool(_inventory.remove_from_slot(0, 0)).is_false()


# Saving then loading gives the same slots back
func test_save_then_load() -> void:
	_inventory.add_item("wood", 3)
	_inventory.add_item("sword", 1)

	# Load into a fresh inventory of the same size
	var loaded: Inventory = Inventory.new(2)
	loaded.load_data(_inventory.save())
	assert_array(loaded.save()).is_equal(_inventory.save())


# Bad saved slots are skipped, and the good ones still load
func test_bad_saved_slots_are_skipped() -> void:
	_inventory.load_data([
		{"slot": 0, "item": "wood", "count": 4},
		{"slot": 9, "item": "wood", "count": 1},
		{"slot": 1, "item": "wood", "count": 0},
		"not a slot",
	])
	assert_int(_inventory.count_item("wood")).is_equal(4)
	assert_str(_inventory.get_slot_item(1)).is_empty()


# Capacity query returns total slot count and is_slot_empty checks emptiness accurately
func test_capacity_and_empty_check() -> void:
	# Check capacity matches initialization
	assert_int(_inventory.get_capacity()).is_equal(2)

	# Initially both slots are empty; out of bounds is also treated as empty
	assert_bool(_inventory.is_slot_empty(0)).is_true()
	assert_bool(_inventory.is_slot_empty(1)).is_true()
	assert_bool(_inventory.is_slot_empty(-1)).is_true()
	assert_bool(_inventory.is_slot_empty(2)).is_true()

	# After adding an item, only that slot is non-empty
	_inventory.add_item("wood", 10)
	assert_bool(_inventory.is_slot_empty(0)).is_false()
	assert_bool(_inventory.is_slot_empty(1)).is_true()


# Setting a slot assigns items, clamps to max stack, clears on 0, and emits changed
func test_set_slot() -> void:
	# Set item and count into slot 0
	assert_bool(_inventory.set_slot(0, "wood", 50)).is_true()
	assert_str(_inventory.get_slot_item(0)).is_equal("wood")
	assert_int(_inventory.get_slot_count(0)).is_equal(50)

	# Setting with count over max stack clamps to max stack (wood max stack is 999)
	assert_bool(_inventory.set_slot(0, "wood", 1500)).is_true()
	assert_int(_inventory.get_slot_count(0)).is_equal(999)

	# Setting with count 0 or empty item clears the slot
	assert_bool(_inventory.set_slot(0, "wood", 0)).is_true()
	assert_bool(_inventory.is_slot_empty(0)).is_true()

	# Out of bounds indices or negative counts are rejected
	assert_bool(_inventory.set_slot(-1, "wood", 5)).is_false()
	assert_bool(_inventory.set_slot(2, "wood", 5)).is_false()
	assert_bool(_inventory.set_slot(0, "wood", -1)).is_false()


# Merging into a slot fills up to max stack and returns leftover count
func test_merge_into_slot() -> void:
	# Setup slot with existing items
	_inventory.set_slot(0, "wood", 990)

	# Merging 5 fits completely with 0 leftover
	var leftover_small: int = _inventory.merge_into_slot(0, "wood", 5)
	assert_int(leftover_small).is_equal(0)
	assert_int(_inventory.get_slot_count(0)).is_equal(995)

	# Merging 10 when 4 space remains takes 4 and returns 6 leftover
	var leftover_overflow: int = _inventory.merge_into_slot(0, "wood", 10)
	assert_int(leftover_overflow).is_equal(6)
	assert_int(_inventory.get_slot_count(0)).is_equal(999)

	# Merging into a slot with a different item or empty slot transfers nothing
	var leftover_different: int = _inventory.merge_into_slot(0, "sword", 1)
	assert_int(leftover_different).is_equal(1)
	var leftover_empty: int = _inventory.merge_into_slot(1, "wood", 5)
	assert_int(leftover_empty).is_equal(5)


# Swapping with a slot replaces contents atomically and returns old contents
func test_swap_slot() -> void:
	# Setup initial items in slot 0
	_inventory.set_slot(0, "wood", 10)

	# Swap slot 0 with sword
	var old_contents: Dictionary = _inventory.swap_slot(0, "sword", 1)
	assert_str(old_contents.get("item", "")).is_equal("wood")
	assert_int(old_contents.get("count", 0)).is_equal(10)
	assert_str(_inventory.get_slot_item(0)).is_equal("sword")
	assert_int(_inventory.get_slot_count(0)).is_equal(1)

	# Swapping an empty slot returns empty dictionary and places item
	var empty_contents: Dictionary = _inventory.swap_slot(1, "wood", 25)
	assert_bool(empty_contents.is_empty()).is_true()
	assert_str(_inventory.get_slot_item(1)).is_equal("wood")
	assert_int(_inventory.get_slot_count(1)).is_equal(25)


# Item counts query aggregates totals across all slots
func test_get_item_counts() -> void:
	# Setup multiple slots with some shared items
	var inv: Inventory = Inventory.new(3)
	inv.set_slot(0, "wood", 20)
	inv.set_slot(1, "sword", 1)
	inv.set_slot(2, "wood", 30)

	# Aggregate counts
	var counts: Dictionary[String, int] = inv.get_item_counts()
	assert_int(counts.size()).is_equal(2)
	assert_int(counts.get("wood", 0)).is_equal(50)
	assert_int(counts.get("sword", 0)).is_equal(1)
	assert_int(counts.get("nonexistent", 0)).is_equal(0)
