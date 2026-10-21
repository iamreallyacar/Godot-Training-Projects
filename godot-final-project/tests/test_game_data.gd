extends GdUnitTestSuite

# Resources are found by id


# Every resource in data/ is found by its id
func test_lookups_by_id() -> void:
	assert_object(GameData.get_species("placeholder")).is_not_null()
	assert_object(GameData.get_class_resource("placeholder")).is_not_null()
	assert_str(GameData.get_item("wood").display_name).is_equal("Wood")
	assert_object(GameData.get_item("nothing")).is_null()


# Character Creation's choices must name a real species and class, and have a name
func test_choice_validation() -> void:
	assert_bool(GameData.is_valid_choice({"name": "Mei", "species": "placeholder", "class": "placeholder"})).is_true()
	assert_bool(GameData.is_valid_choice({"name": "  ", "species": "placeholder", "class": "placeholder"})).is_false()
	assert_bool(GameData.is_valid_choice({"name": "Mei", "species": "res://data/species/placeholder_species.tres", "class": "placeholder"})).is_false()
	assert_bool(GameData.is_valid_choice({"name": "Mei", "species": 5, "class": "placeholder"})).is_false()


# Inventories stack items by id, using the item's max stack
func test_inventory_stacks_by_id() -> void:
	var inventory: Inventory = Inventory.new()
	assert_int(inventory.add_item("wood", 5)).is_equal(0)
	assert_int(inventory.add_item("wood", 5)).is_equal(0)
	assert_int(inventory.count_item("wood")).is_equal(10)
	assert_str(inventory.get_slot_item(0)).is_equal("wood")
	assert_int(inventory.get_slot_count(0)).is_equal(10)
