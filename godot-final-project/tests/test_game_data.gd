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


# Sword and shield equipment items are loaded and have correct equipment types
func test_equipment_items_defined() -> void:
	# Sword item checks
	var sword: ItemResource = GameData.get_item("sword")
	assert_object(sword).is_not_null()
	assert_str(sword.display_name).is_equal("Sword")
	assert_int(sword.max_stack).is_equal(1)
	assert_bool(sword.is_equipment()).is_true()
	assert_bool(sword.is_melee_weapon()).is_true()
	assert_bool(sword.is_ranged_weapon()).is_false()
	assert_bool(sword.is_shield()).is_false()
	assert_object(sword.icon).is_not_null()
	assert_int(sword.icon.get_width()).is_equal(48)
	assert_int(sword.icon.get_height()).is_equal(48)

	# Shield item checks
	var shield: ItemResource = GameData.get_item("shield")
	assert_object(shield).is_not_null()
	assert_str(shield.display_name).is_equal("Shield")
	assert_int(shield.max_stack).is_equal(1)
	assert_bool(shield.is_equipment()).is_true()
	assert_bool(shield.is_melee_weapon()).is_false()
	assert_bool(shield.is_ranged_weapon()).is_false()
	assert_bool(shield.is_shield()).is_true()

	# Non-equipment item checks
	var wood: ItemResource = GameData.get_item("wood")
	assert_object(wood).is_not_null()
	assert_bool(wood.is_equipment()).is_false()
	assert_bool(wood.is_melee_weapon()).is_false()
	assert_bool(wood.is_ranged_weapon()).is_false()
	assert_bool(wood.is_shield()).is_false()


# Equipment items with max_stack of 1 do not stack together in inventory slots
func test_equipment_items_in_inventory() -> void:
	var inventory: Inventory = Inventory.new()
	assert_int(inventory.add_item("sword", 1)).is_equal(0)
	assert_int(inventory.add_item("shield", 1)).is_equal(0)
	assert_int(inventory.count_item("sword")).is_equal(1)
	assert_int(inventory.count_item("shield")).is_equal(1)
	assert_str(inventory.get_slot_item(0)).is_equal("sword")
	assert_int(inventory.get_slot_count(0)).is_equal(1)
	assert_str(inventory.get_slot_item(1)).is_equal("shield")
	assert_int(inventory.get_slot_count(1)).is_equal(1)


# Ranged weapons are identified as equipment and ranged weapons, not melee or shield
func test_ranged_weapon_item_type() -> void:
	var bow: ItemResource = ItemResource.new()
	bow.id = "mock_bow"
	bow.display_name = "Mock Bow"
	bow.equipment_type = ItemResource.EquipmentType.RANGED_WEAPON
	assert_bool(bow.is_equipment()).is_true()
	assert_bool(bow.is_ranged_weapon()).is_true()
	assert_bool(bow.is_melee_weapon()).is_false()
	assert_bool(bow.is_shield()).is_false()
	assert_bool(bow.is_armor()).is_false()
	assert_str(bow.get_equipment_type_name()).is_equal("Ranged Weapon")
