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
	assert_bool(main_hand_button.tooltip_text.contains("Sword")).is_true()
	assert_bool(main_hand_button.tooltip_text.contains("+5 Atk")).is_true()

	equipment.equip(Equipment.SLOT_HEAD, "helmet")
	assert_bool(head_button.disabled).is_false()
	assert_bool(head_button.tooltip_text.contains("Helmet")).is_true()
	assert_bool(head_button.tooltip_text.contains("+2 Def")).is_true()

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

	# Placeholder species has seven slots: main_hand, off_hand, ranged, head, body, legs, feet
	var container: Container = _window.equipment_container
	assert_int(container.get_child_count()).is_equal(7)

	# Main hand, ranged, and head slots reflect the equipped items and layout
	var main_hand_button: InventorySlot = container.get_child(0).get_node("SlotButton") as InventorySlot
	var off_hand_button: InventorySlot = container.get_child(1).get_node("SlotButton") as InventorySlot
	var ranged_button: InventorySlot = container.get_child(2).get_node("SlotButton") as InventorySlot
	var head_button: InventorySlot = container.get_child(3).get_node("SlotButton") as InventorySlot
	assert_bool(main_hand_button.tooltip_text.contains("Sword")).is_true()
	assert_bool(off_hand_button.disabled).is_true()
	assert_bool(ranged_button.disabled).is_true()
	assert_bool(head_button.tooltip_text.contains("Helmet")).is_true()


# Tooltips display detailed information including name, type, and stats (GSC-6)
func test_detailed_item_tooltips_in_inventory_and_equipment() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 10)
	inventory.add_item("sword", 1)
	_window.set_inventory(inventory)

	# Slot 0 has wood with max stack info
	var slot_0: InventorySlot = _window.slot_grid.get_child(0) as InventorySlot
	assert_bool(slot_0.tooltip_text.contains("Wood")).is_true()
	assert_bool(slot_0.tooltip_text.contains("Max Stack: 999")).is_true()

	# Slot 1 has sword with weapon type and attack bonus
	var slot_1: InventorySlot = _window.slot_grid.get_child(1) as InventorySlot
	assert_bool(slot_1.tooltip_text.contains("Sword")).is_true()
	assert_bool(slot_1.tooltip_text.contains("Type: Melee Weapon")).is_true()
	assert_bool(slot_1.tooltip_text.contains("+5 Atk")).is_true()


# Clicking an item attaches its stack to the cursor and clears the slot (GSC-20)
func test_cursor_picks_up_item_from_inventory() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 5)
	_window.set_inventory(inventory)

	# Click slot 0: attaches stack to cursor and clears slot 0
	_window._on_inventory_slot_clicked(0)
	assert_bool(_window.has_held_item()).is_true()
	assert_str(_window.get_held_item_id()).is_equal("wood")
	assert_int(_window.get_held_count()).is_equal(5)
	assert_str(inventory.get_slot_item(0)).is_empty()
	assert_int(inventory.get_slot_count(0)).is_equal(0)


# Clicking an empty slot while holding an item places the stack into that slot (GSC-21)
func test_cursor_places_item_in_empty_slot() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 3)
	_window.set_inventory(inventory)

	# Pick up from slot 0 and place into slot 1
	_window._on_inventory_slot_clicked(0)
	_window._on_inventory_slot_clicked(1)
	assert_bool(_window.has_held_item()).is_false()
	assert_str(inventory.get_slot_item(0)).is_empty()
	assert_str(inventory.get_slot_item(1)).is_equal("wood")
	assert_int(inventory.get_slot_count(1)).is_equal(3)


# Clicking an occupied slot with a different item swaps the stacks (GSC-21)
func test_cursor_swaps_different_items() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 4)
	inventory.add_item("sword", 1)
	_window.set_inventory(inventory)

	# Pick up wood from slot 0, then click slot 1 (sword)
	_window._on_inventory_slot_clicked(0)
	_window._on_inventory_slot_clicked(1)

	# Cursor now holds sword; slot 1 now holds wood
	assert_bool(_window.has_held_item()).is_true()
	assert_str(_window.get_held_item_id()).is_equal("sword")
	assert_int(_window.get_held_count()).is_equal(1)
	assert_str(inventory.get_slot_item(1)).is_equal("wood")
	assert_int(inventory.get_slot_count(1)).is_equal(4)


# Clicking an occupied slot with matching items merges them up to max stack (GSC-21)
func test_cursor_merges_same_item_stacks() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 5)
	inventory.add_item("wood", 10)
	_window.set_inventory(inventory)

	# Pick up wood from slot 0 (count 5) and merge into slot 1 (count 10)
	_window._on_inventory_slot_clicked(0)
	_window._on_inventory_slot_clicked(1)
	assert_bool(_window.has_held_item()).is_false()
	assert_int(inventory.get_slot_count(1)).is_equal(15)


# Merging matching items over max stack fills slot and leaves remainder on cursor (GSC-21)
func test_cursor_merges_overflow_keeps_remainder() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 600)
	inventory.add_item("wood", 600)
	_window.set_inventory(inventory)

	# Pick up 600 wood and click slot with 600 (max stack 999)
	_window._on_inventory_slot_clicked(0)
	_window._on_inventory_slot_clicked(1)
	assert_int(inventory.get_slot_count(1)).is_equal(999)
	assert_bool(_window.has_held_item()).is_true()
	assert_int(_window.get_held_count()).is_equal(201)


# Equipping a valid item into empty equipment slot and unequipping onto cursor (GSC-22)
func test_cursor_equips_and_unequips() -> void:
	var species: SpeciesResource = SpeciesResource.new()
	species.equipment_slots = [Equipment.SLOT_MAIN_HAND, Equipment.SLOT_OFF_HAND]
	var equipment: Equipment = Equipment.new(species.equipment_slots)
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("sword", 1)
	_window.set_inventory(inventory)
	_window.set_equipment(equipment, species)

	# Pick up sword and equip into main hand
	_window._on_inventory_slot_clicked(0)
	var main_hand_cell: Control = _window.equipment_container.get_child(0)
	_window._on_equipment_cell_clicked(main_hand_cell)
	assert_bool(_window.has_held_item()).is_false()
	assert_str(equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")

	# Clicking equipped main hand unequips it back onto cursor
	_window._on_equipment_cell_clicked(main_hand_cell)
	assert_bool(_window.has_held_item()).is_true()
	assert_str(_window.get_held_item_id()).is_equal("sword")
	assert_bool(equipment.is_slot_empty(Equipment.SLOT_MAIN_HAND)).is_true()


# Attempting to equip an invalid item keeps the item on cursor and leaves slot empty (GSC-22)
func test_cursor_rejects_invalid_equipment() -> void:
	var species: SpeciesResource = SpeciesResource.new()
	species.equipment_slots = [Equipment.SLOT_MAIN_HAND]
	var equipment: Equipment = Equipment.new(species.equipment_slots)
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 1)
	_window.set_inventory(inventory)
	_window.set_equipment(equipment, species)

	# Wood cannot be equipped in weapon slot
	_window._on_inventory_slot_clicked(0)
	var main_hand_cell: Control = _window.equipment_container.get_child(0)
	_window._on_equipment_cell_clicked(main_hand_cell)
	assert_bool(_window.has_held_item()).is_true()
	assert_str(_window.get_held_item_id()).is_equal("wood")
	assert_bool(equipment.is_slot_empty(Equipment.SLOT_MAIN_HAND)).is_true()


# Closing the inventory window returns held items to inventory (GSC-23)
func test_closing_window_returns_held_item() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 5)
	_window.set_inventory(inventory)
	_window.window.visible = true

	# Pick up wood onto cursor
	_window._on_inventory_slot_clicked(0)
	assert_bool(_window.has_held_item()).is_true()

	# Close window via toggle
	_window.toggle()
	assert_bool(_window.window.visible).is_false()
	assert_bool(_window.has_held_item()).is_false()
	assert_int(inventory.count_item("wood")).is_equal(5)


# Drop 1 and Drop All buttons drop from the cursor stack (GSC-24)
func test_drop_buttons_with_cursor_item() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 3)
	_window.set_inventory(inventory)

	var drop_calls: Array[Dictionary] = []
	_window.drop_requested.connect(func(slot: int, count: int, item: String) -> void:
		drop_calls.append({"slot": slot, "count": count, "item": item})
	)

	# Drop buttons are disabled when cursor is empty
	assert_bool(_window.drop_one_button.disabled).is_true()
	assert_bool(_window.drop_all_button.disabled).is_true()

	# Pick up 3 wood: buttons become enabled
	_window._on_inventory_slot_clicked(0)
	assert_bool(_window.drop_one_button.disabled).is_false()
	assert_bool(_window.drop_all_button.disabled).is_false()

	# Drop 1: drops 1, leaves 2 on cursor
	_window._on_drop_one_button_pressed()
	assert_int(drop_calls.size()).is_equal(1)
	assert_int(drop_calls[0]["count"]).is_equal(1)
	assert_str(drop_calls[0]["item"]).is_equal("wood")
	assert_int(_window.get_held_count()).is_equal(2)

	# Drop All: drops remaining 2, clears cursor and disables buttons
	_window._on_drop_all_button_pressed()
	assert_int(drop_calls.size()).is_equal(2)
	assert_int(drop_calls[1]["count"]).is_equal(2)
	assert_bool(_window.has_held_item()).is_false()
	assert_bool(_window.drop_one_button.disabled).is_true()


# Clicking outside the inventory window drops the held stack (GSC-24)
func test_click_outside_drops_held_item() -> void:
	var inventory: Inventory = Inventory.new(5)
	inventory.add_item("wood", 4)
	_window.set_inventory(inventory)
	_window.window.visible = true
	_window.window.size = Vector2(200, 200)
	_window.window.global_position = Vector2(300, 300)

	var drop_calls: Array[Dictionary] = []
	_window.drop_requested.connect(func(slot: int, count: int, item: String) -> void:
		drop_calls.append({"slot": slot, "count": count, "item": item})
	)

	# Pick up wood onto cursor
	_window._on_inventory_slot_clicked(0)
	assert_bool(_window.has_held_item()).is_true()

	# Simulate left mouse click outside window bounds (at 10, 10)
	var mouse_event := InputEventMouseButton.new()
	mouse_event.button_index = MOUSE_BUTTON_LEFT
	mouse_event.pressed = true
	mouse_event.position = Vector2(10, 10)
	_window._unhandled_input(mouse_event)

	assert_int(drop_calls.size()).is_equal(1)
	assert_int(drop_calls[0]["count"]).is_equal(4)
	assert_str(drop_calls[0]["item"]).is_equal("wood")
	assert_bool(_window.has_held_item()).is_false()


# Equipping and unequipping a ranged weapon in the dedicated ranged slot via UI interaction
func test_ranged_slot_ui_equip_and_unequip() -> void:
	var bow: ItemResource = ItemResource.new()
	bow.id = "test_bow_ui"
	bow.display_name = "Longbow"
	bow.max_stack = 1
	bow.equipment_type = ItemResource.EquipmentType.RANGED_WEAPON
	bow.stat_modifiers = {Stats.ATK: 7}
	GameData._get_resources(GameData.ITEM_DIR)["test_bow_ui"] = bow

	var species: SpeciesResource = SpeciesResource.new()
	species.equipment_slots = [Equipment.SLOT_MAIN_HAND, Equipment.SLOT_RANGED]
	var equipment: Equipment = Equipment.new(species.equipment_slots)
	_window.set_equipment(equipment, species)

	var container: Container = _window.equipment_container
	assert_int(container.get_child_count()).is_equal(2)
	var ranged_cell: Control = container.get_child(1)
	var ranged_label: Label = ranged_cell.get_node("SlotLabel") as Label
	var ranged_button: InventorySlot = ranged_cell.get_node("SlotButton") as InventorySlot
	assert_str(ranged_label.text).is_equal("Ranged")
	assert_bool(ranged_button.disabled).is_true()

	# Equip bow onto ranged slot
	equipment.equip(Equipment.SLOT_RANGED, "test_bow_ui")
	assert_bool(ranged_button.disabled).is_false()
	assert_bool(ranged_button.tooltip_text.contains("Longbow")).is_true()
	assert_bool(ranged_button.tooltip_text.contains("Type: Ranged Weapon")).is_true()
	assert_bool(ranged_button.tooltip_text.contains("+7 Atk")).is_true()

	# Clicking the occupied ranged cell picks up the bow onto cursor
	_window._on_equipment_cell_clicked(ranged_cell)
	assert_bool(_window.has_held_item()).is_true()
	assert_str(_window.get_held_item_id()).is_equal("test_bow_ui")
	assert_int(_window.get_held_count()).is_equal(1)
	assert_bool(equipment.is_slot_empty(Equipment.SLOT_RANGED)).is_true()

	# Clean up registered test resource
	GameData._get_resources(GameData.ITEM_DIR).erase("test_bow_ui")


# Equipment slot buttons maintain square dimensions and shrink centering across all slot types
func test_equipment_slot_buttons_are_square_and_not_stretched() -> void:
	# Configure species with all equipment slot types
	var species: SpeciesResource = SpeciesResource.new()
	species.equipment_slots = [
		Equipment.SLOT_MAIN_HAND,
		Equipment.SLOT_OFF_HAND,
		Equipment.SLOT_RANGED,
		Equipment.SLOT_HEAD,
		Equipment.SLOT_BODY,
		Equipment.SLOT_LEGS,
		Equipment.SLOT_FEET,
	]
	var equipment: Equipment = Equipment.new(species.equipment_slots)
	_window.set_equipment(equipment, species)

	var container: Container = _window.equipment_container
	assert_int(container.get_child_count()).is_equal(7)

	# Verify every equipment slot button is square and all cells have standardized equal width for even spacing
	for index: int in container.get_child_count():
		var cell: Control = container.get_child(index)
		assert_float(cell.custom_minimum_size.x).is_equal(InventoryWindow.EQUIPMENT_SLOT_CELL_WIDTH)
		assert_float(cell.get_combined_minimum_size().x).is_equal(InventoryWindow.EQUIPMENT_SLOT_CELL_WIDTH)
		var slot_button: InventorySlot = cell.get_node("SlotButton") as InventorySlot
		assert_object(slot_button).is_not_null()
		assert_int(slot_button.size_flags_horizontal).is_equal(Control.SIZE_SHRINK_CENTER)
		assert_float(slot_button.custom_minimum_size.x).is_equal(slot_button.custom_minimum_size.y)
		assert_float(slot_button.custom_minimum_size.x).is_equal(40.0)

	# Verify equipping sword sets the 48x48 sword texture onto the slot's icon
	equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	var main_hand_button: InventorySlot = container.get_child(0).get_node("SlotButton") as InventorySlot
	var icon_rect: TextureRect = main_hand_button.get_node("Icon") as TextureRect
	assert_object(icon_rect.texture).is_not_null()
	assert_int(icon_rect.texture.get_width()).is_equal(48)
	assert_int(icon_rect.texture.get_height()).is_equal(48)
