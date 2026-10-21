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
