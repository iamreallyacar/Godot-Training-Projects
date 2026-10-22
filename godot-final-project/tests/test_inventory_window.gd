extends GdUnitTestSuite

# Equipment slot display in the inventory window based on species (GSC-5)

const INVENTORY_WINDOW_SCENE: PackedScene = preload("res://scenes/ui/inventory_window.tscn")

var _window: InventoryWindow


# Instantiates an inventory window before each test and adds it to the tree
func before_test() -> void:
	_window = INVENTORY_WINDOW_SCENE.instantiate()
	add_child(_window)


# Frees the inventory window after each test
func after_test() -> void:
	if is_instance_valid(_window):
		_window.free()


# Window builds equipment slot cells based on species slots
func test_builds_equipment_slots_from_species() -> void:
	var custom_species: SpeciesResource = SpeciesResource.new()
	custom_species.equipment_slots = [
		Equipment.SLOT_HEAD,
		Equipment.SLOT_BODY,
		Equipment.SLOT_FEET,
	]
	var equipment: Equipment = Equipment.new(custom_species.equipment_slots)
	_window.set_equipment(equipment, custom_species)

	# Container has three cells with appropriate labels
	var container: Container = _window.equipment_container
	assert_int(container.get_child_count()).is_equal(3)
	var first_label: Label = container.get_child(0).get_node("SlotLabel") as Label
	var second_label: Label = container.get_child(1).get_node("SlotLabel") as Label
	var third_label: Label = container.get_child(2).get_node("SlotLabel") as Label
	assert_str(first_label.text).is_equal("Head")
	assert_str(second_label.text).is_equal("Body")
	assert_str(third_label.text).is_equal("Feet")


# Window reflects equipped items and updates reactively when equipment changes
func test_equipment_slot_updates_reactively() -> void:
	var species: SpeciesResource = SpeciesResource.new()
	species.equipment_slots = [Equipment.SLOT_MAIN_HAND, Equipment.SLOT_HEAD]
	var equipment: Equipment = Equipment.new(species.equipment_slots)
	_window.set_equipment(equipment, species)

	# Initially both slots are empty
	var container: Container = _window.equipment_container
	var main_hand_button: InventorySlot = container.get_child(0).get_node("SlotButton") as InventorySlot
	var head_button: InventorySlot = container.get_child(1).get_node("SlotButton") as InventorySlot
	assert_bool(main_hand_button.disabled).is_true()
	assert_bool(head_button.disabled).is_true()

	# Equipping items immediately updates the UI slots
	equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	assert_bool(main_hand_button.disabled).is_false()
	assert_str(main_hand_button.tooltip_text).is_equal("Sword")

	equipment.equip(Equipment.SLOT_HEAD, "helmet")
	assert_bool(head_button.disabled).is_false()
	assert_str(head_button.tooltip_text).is_equal("Helmet")

	# Unequipping immediately updates the slot back to empty
	equipment.unequip(Equipment.SLOT_MAIN_HAND)
	assert_bool(main_hand_button.disabled).is_true()


# Setting a character wires inventory and species equipment slots
func test_set_character_integration() -> void:
	var character: Character = auto_free(Character.new())
	character.species = GameData.get_species("placeholder")
	character.character_class = GameData.get_class_resource("placeholder")
	character.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	character.equipment.equip(Equipment.SLOT_HEAD, "helmet")
	_window.set_character(character)

	# Placeholder species has six slots: main_hand, off_hand, head, body, legs, feet
	var container: Container = _window.equipment_container
	assert_int(container.get_child_count()).is_equal(6)

	# Main hand and head slots reflect the equipped items
	var main_hand_button: InventorySlot = container.get_child(0).get_node("SlotButton") as InventorySlot
	var off_hand_button: InventorySlot = container.get_child(1).get_node("SlotButton") as InventorySlot
	var head_button: InventorySlot = container.get_child(2).get_node("SlotButton") as InventorySlot
	assert_str(main_hand_button.tooltip_text).is_equal("Sword")
	assert_bool(off_hand_button.disabled).is_true()
	assert_str(head_button.tooltip_text).is_equal("Helmet")
