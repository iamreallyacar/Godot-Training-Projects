extends GdUnitTestSuite

# Equipment slots: hands and armor slots on characters and equipment objects

var _equipment: Equipment


# A fresh Equipment instance before each test
func before_test() -> void:
	_equipment = Equipment.new()


# Cleans up temporary test items from GameData after each test
func after_test() -> void:
	_unregister_test_ranged_weapon()


# Registers a temporary test ranged weapon in GameData
func _register_test_ranged_weapon() -> void:
	var bow: ItemResource = ItemResource.new()
	bow.id = "test_bow"
	bow.display_name = "Test Bow"
	bow.max_stack = 1
	bow.equipment_type = ItemResource.EquipmentType.RANGED_WEAPON
	bow.stat_modifiers = {Stats.ATK: 4}
	GameData._get_resources(GameData.ITEM_DIR)["test_bow"] = bow


# Removes the temporary test ranged weapon from GameData
func _unregister_test_ranged_weapon() -> void:
	GameData._get_resources(GameData.ITEM_DIR).erase("test_bow")


# New equipment starts with main hand, off hand, and ranged slots, all empty
func test_default_slots_empty() -> void:
	assert_bool(_equipment.has_slot(Equipment.SLOT_MAIN_HAND)).is_true()
	assert_bool(_equipment.has_slot(Equipment.SLOT_OFF_HAND)).is_true()
	assert_bool(_equipment.has_slot(Equipment.SLOT_RANGED)).is_true()
	assert_bool(_equipment.has_slot("head")).is_false()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_empty()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_empty()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_RANGED)).is_empty()
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_MAIN_HAND)).is_true()
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_OFF_HAND)).is_true()
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_RANGED)).is_true()


# Setting up custom slots configures available slots and readable names
func test_setup_slots_and_display_names() -> void:
	_equipment.setup_slots([Equipment.SLOT_HEAD, Equipment.SLOT_BODY, Equipment.SLOT_FEET])
	assert_bool(_equipment.has_slot(Equipment.SLOT_HEAD)).is_true()
	assert_bool(_equipment.has_slot(Equipment.SLOT_BODY)).is_true()
	assert_bool(_equipment.has_slot(Equipment.SLOT_FEET)).is_true()
	assert_bool(_equipment.has_slot(Equipment.SLOT_MAIN_HAND)).is_false()

	# Display names format cleanly for each slot
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_MAIN_HAND)).is_equal("Main Hand")
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_OFF_HAND)).is_equal("Off Hand")
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_RANGED)).is_equal("Ranged")
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_HEAD)).is_equal("Head")
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_BODY)).is_equal("Body")
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_LEGS)).is_equal("Legs")
	assert_str(Equipment.get_slot_display_name(Equipment.SLOT_FEET)).is_equal("Feet")


# Equipping and unequipping items updates the slot contents and emits changed
func test_equip_and_unequip() -> void:
	var changed_count: Array[int] = [0]
	_equipment.changed.connect(func() -> void: changed_count[0] += 1)

	# Equip a sword into main hand
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_MAIN_HAND)).is_false()
	assert_int(changed_count[0]).is_equal(1)

	# Equip a shield into off hand
	assert_bool(_equipment.equip(Equipment.SLOT_OFF_HAND, "shield")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("shield")
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_OFF_HAND)).is_false()
	assert_int(changed_count[0]).is_equal(2)

	# Unequipping main hand clears the slot and returns the item id
	assert_str(_equipment.unequip(Equipment.SLOT_MAIN_HAND)).is_equal("sword")
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_empty()
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_MAIN_HAND)).is_true()
	assert_int(changed_count[0]).is_equal(3)

	# Unequipping an already empty slot returns empty string
	assert_str(_equipment.unequip(Equipment.SLOT_MAIN_HAND)).is_empty()
	assert_int(changed_count[0]).is_equal(3)


# Invalid slot names, empty items, or unknown item IDs cannot be equipped
func test_invalid_equip_rejected() -> void:
	assert_bool(_equipment.equip("invalid_slot", "sword")).is_false()
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "")).is_false()
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "non_existent_item_id")).is_false()
	assert_str(_equipment.unequip("invalid_slot")).is_empty()


# Main hand accepts only melee weapons (EQP-6)
func test_main_hand_accepts_only_melee_weapons() -> void:
	# Melee weapon is accepted
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "sword")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")

	# Shield is rejected in main hand
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "shield")).is_false()
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "shield")).is_false()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")

	# Non-equipment item is rejected in main hand
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "wood")).is_false()
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "wood")).is_false()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")


# Off hand accepts melee weapons or a shield (EQP-7)
func test_off_hand_accepts_melee_weapons_or_shield() -> void:
	# Shield is accepted in off hand
	assert_bool(_equipment.can_equip(Equipment.SLOT_OFF_HAND, "shield")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_OFF_HAND, "shield")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("shield")

	# Melee weapon is accepted in off hand (dual wielding)
	assert_bool(_equipment.can_equip(Equipment.SLOT_OFF_HAND, "sword")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_OFF_HAND, "sword")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("sword")

	# Non-equipment item is rejected in off hand
	assert_bool(_equipment.can_equip(Equipment.SLOT_OFF_HAND, "wood")).is_false()
	assert_bool(_equipment.equip(Equipment.SLOT_OFF_HAND, "wood")).is_false()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("sword")


# Armor slots accept only the matching armor type and reject weapons
func test_armor_slot_validation() -> void:
	_equipment.setup_slots([Equipment.SLOT_MAIN_HAND, Equipment.SLOT_HEAD])

	# Head armor is accepted in the head slot
	assert_bool(_equipment.can_equip(Equipment.SLOT_HEAD, "helmet")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_HEAD, "helmet")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_HEAD)).is_equal("helmet")

	# Weapon, shield, and wood are rejected in head slot
	assert_bool(_equipment.can_equip(Equipment.SLOT_HEAD, "sword")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_HEAD, "shield")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_HEAD, "wood")).is_false()

	# Head armor is rejected in weapon hands
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "helmet")).is_false()


# Ranged slot accepts only ranged weapons and rejects melee, shields, and armor (EQP-5)
func test_ranged_slot_validation() -> void:
	_register_test_ranged_weapon()
	_equipment.setup_slots([
		Equipment.SLOT_MAIN_HAND,
		Equipment.SLOT_OFF_HAND,
		Equipment.SLOT_RANGED,
		Equipment.SLOT_HEAD,
	])

	# Ranged weapon is accepted in the ranged slot
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "test_bow")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_RANGED, "test_bow")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_RANGED)).is_equal("test_bow")

	# Melee weapons, shields, armor, and non-equipment are rejected in ranged slot
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "sword")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "shield")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "helmet")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "wood")).is_false()

	# Ranged weapons are rejected in melee hand and armor slots
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "test_bow")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_OFF_HAND, "test_bow")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_HEAD, "test_bow")).is_false()


# Equipping and unequipping ranged weapon updates slot contents and emits changed
func test_equip_and_unequip_ranged() -> void:
	_register_test_ranged_weapon()
	_equipment.setup_slots([Equipment.SLOT_RANGED])
	var changed_count: Array[int] = [0]
	_equipment.changed.connect(func() -> void: changed_count[0] += 1)

	# Equip test bow into ranged slot
	assert_bool(_equipment.equip(Equipment.SLOT_RANGED, "test_bow")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_RANGED)).is_equal("test_bow")
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_RANGED)).is_false()
	assert_int(changed_count[0]).is_equal(1)

	# Unequip clears the slot and returns the item id
	assert_str(_equipment.unequip(Equipment.SLOT_RANGED)).is_equal("test_bow")
	assert_str(_equipment.get_slot_item(Equipment.SLOT_RANGED)).is_empty()
	assert_bool(_equipment.is_slot_empty(Equipment.SLOT_RANGED)).is_true()
	assert_int(changed_count[0]).is_equal(2)


# Weapon resources (Mace, Spear, Bow) obey slot constraints and wielding rules (EQP-1, EQP-5, EQP-12)
func test_weapon_resources_equip_compatibility() -> void:
	_equipment.setup_slots([
		Equipment.SLOT_MAIN_HAND,
		Equipment.SLOT_OFF_HAND,
		Equipment.SLOT_RANGED,
	])

	# Mace and Spear can be equipped in main hand and off hand
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "mace")).is_true()
	assert_bool(_equipment.can_equip(Equipment.SLOT_OFF_HAND, "spear")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "mace")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_OFF_HAND, "spear")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("mace")
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("spear")

	# Dual wielding two spears is supported (EQP-12)
	assert_bool(_equipment.equip(Equipment.SLOT_MAIN_HAND, "spear")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("spear")
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("spear")

	# Bow equips into the ranged slot (EQP-5)
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "bow")).is_true()
	assert_bool(_equipment.equip(Equipment.SLOT_RANGED, "bow")).is_true()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_RANGED)).is_equal("bow")

	# Bow is rejected in melee hands
	assert_bool(_equipment.can_equip(Equipment.SLOT_MAIN_HAND, "bow")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_OFF_HAND, "bow")).is_false()

	# Mace and Spear are rejected in the ranged slot
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "mace")).is_false()
	assert_bool(_equipment.can_equip(Equipment.SLOT_RANGED, "spear")).is_false()


# Saving then loading gives back the equipped items
func test_save_and_load() -> void:
	_register_test_ranged_weapon()
	_equipment.setup_slots([
		Equipment.SLOT_MAIN_HAND,
		Equipment.SLOT_OFF_HAND,
		Equipment.SLOT_RANGED,
	])
	_equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	_equipment.equip(Equipment.SLOT_OFF_HAND, "shield")
	_equipment.equip(Equipment.SLOT_RANGED, "test_bow")
	var saved: Dictionary = _equipment.save()
	assert_str(saved.get(Equipment.SLOT_MAIN_HAND, "")).is_equal("sword")
	assert_str(saved.get(Equipment.SLOT_OFF_HAND, "")).is_equal("shield")
	assert_str(saved.get(Equipment.SLOT_RANGED, "")).is_equal("test_bow")

	# Load into fresh equipment
	var loaded: Equipment = Equipment.new([
		Equipment.SLOT_MAIN_HAND,
		Equipment.SLOT_OFF_HAND,
		Equipment.SLOT_RANGED,
	])
	loaded.load_data(saved)
	assert_str(loaded.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")
	assert_str(loaded.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("shield")
	assert_str(loaded.get_slot_item(Equipment.SLOT_RANGED)).is_equal("test_bow")


# Bad or unknown saved slots are skipped when loading
func test_load_skips_bad_data() -> void:
	_equipment.load_data({
		"invalid_slot": "sword",
		Equipment.SLOT_MAIN_HAND: "shield",
		Equipment.SLOT_OFF_HAND: "wood",
	})
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_empty()
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_empty()

	# Valid data loads properly
	_equipment.load_data({
		Equipment.SLOT_MAIN_HAND: "sword",
		Equipment.SLOT_OFF_HAND: "shield",
	})
	assert_str(_equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")
	assert_str(_equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_equal("shield")


# Character has equipment initialized from species, which saves and loads properly
func test_character_equipment_integration() -> void:
	var tile_map: TileMapLayer = auto_free(TileMapLayer.new())
	tile_map.tile_set = TileSet.new()
	var character: Character = auto_free(Character.new())
	character.tile_map = tile_map
	character.species = GameData.get_species("placeholder")
	character.character_class = GameData.get_class_resource("placeholder")
	assert_object(character.equipment).is_not_null()
	assert_bool(character.equipment.has_slot(Equipment.SLOT_MAIN_HAND)).is_true()
	assert_bool(character.equipment.has_slot(Equipment.SLOT_OFF_HAND)).is_true()
	assert_bool(character.equipment.has_slot(Equipment.SLOT_RANGED)).is_true()
	assert_bool(character.equipment.has_slot(Equipment.SLOT_HEAD)).is_true()
	assert_bool(character.equipment.has_slot(Equipment.SLOT_BODY)).is_true()

	# Equip weapons and armor on the character
	assert_bool(character.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")).is_true()
	assert_bool(character.equipment.equip(Equipment.SLOT_HEAD, "helmet")).is_true()
	var saved_data: Dictionary = character.save()
	assert_bool(saved_data.has("equipment")).is_true()

	# Load into a second character
	var loaded_character: Character = auto_free(Character.new())
	loaded_character.tile_map = tile_map
	loaded_character.load_data(saved_data)
	assert_str(loaded_character.equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_equal("sword")
	assert_str(loaded_character.equipment.get_slot_item(Equipment.SLOT_HEAD)).is_equal("helmet")
	assert_str(loaded_character.equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_empty()
	assert_str(loaded_character.equipment.get_slot_item(Equipment.SLOT_RANGED)).is_empty()

	# Loading older data without equipment leaves slots empty
	var older_data: Dictionary = saved_data.duplicate()
	older_data.erase("equipment")
	var older_character: Character = auto_free(Character.new())
	older_character.tile_map = tile_map
	older_character.load_data(older_data)
	assert_str(older_character.equipment.get_slot_item(Equipment.SLOT_MAIN_HAND)).is_empty()
	assert_str(older_character.equipment.get_slot_item(Equipment.SLOT_OFF_HAND)).is_empty()
	assert_str(older_character.equipment.get_slot_item(Equipment.SLOT_RANGED)).is_empty()
	assert_str(older_character.equipment.get_slot_item(Equipment.SLOT_HEAD)).is_empty()
