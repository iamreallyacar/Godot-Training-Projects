extends GdUnitTestSuite

# Tests for World client-side synchronization RPCs (team updates, logged messages, desync reporting)

var _world: World
var _character: Character


# Fresh world and character before each test
func before_test() -> void:
	_world = auto_free(World.new())
	_character = auto_free(TestHelpers.make_character(100, 0, 1))
	_character.team = Character.Team.NEUTRAL
	_world._register_entity(_character)


# Valid team RPC updates the target character's team
func test_client_set_team_updates_team() -> void:
	# Update team to HOSTILE via client RPC handler
	_world._client_set_team(_character.entity_id, Character.Team.HOSTILE)
	assert_int(_character.team).is_equal(Character.Team.HOSTILE)

	# Update team to FRIENDLY via client RPC handler
	_world._client_set_team(_character.entity_id, Character.Team.FRIENDLY)
	assert_int(_character.team).is_equal(Character.Team.FRIENDLY)


# Unknown entity ID in team RPC reports a desync without crashing
func test_client_set_team_unknown_entity_reports_desync() -> void:
	var initial_team: Character.Team = _character.team

	# Sending update for non-existent entity triggers desync handling
	_world._client_set_team(999, Character.Team.HOSTILE)

	# Existing character must remain unaffected
	assert_int(_character.team).is_equal(initial_team)


# Invalid team integer value is ignored with a warning
func test_client_set_team_invalid_team_is_rejected() -> void:
	var initial_team: Character.Team = _character.team

	# Sending unknown integer outside valid enum range
	_world._client_set_team(_character.entity_id, 9999)

	# Team must remain unchanged
	assert_int(_character.team).is_equal(initial_team)


# Client log message RPC emits the message_logged signal
func test_client_log_message_emits_signal() -> void:
	var received_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: received_messages.append(msg))

	# Receiving logged message from host
	_world._client_log_message("Player defeated Goblin")

	# Emitted message matches expected string
	assert_int(received_messages.size()).is_equal(1)
	assert_str(received_messages[0]).is_equal("Player defeated Goblin")


# Item conservation accepts valid slot rearrangements without item count changes
func test_validate_item_conservation_accepts_rearrangements() -> void:
	# Add items to character inventory
	_character.inventory.add_item("wood", 5)
	_character.inventory.add_item("sword", 1)

	# Client rearranged: wood in slot 3, sword in slot 7
	var new_inventory: Array = [
		{"item": "", "count": 0},
		{"item": "", "count": 0},
		{"item": "", "count": 0},
		{"item": "wood", "count": 5},
		{"item": "", "count": 0},
		{"item": "", "count": 0},
		{"item": "", "count": 0},
		{"item": "sword", "count": 1},
	]
	var new_equipment: Dictionary = {}

	# Conservation check must succeed
	assert_bool(_world._validate_item_conservation(_character, new_inventory, new_equipment)).is_true()


# Item conservation accepts moving weapon from inventory into valid equipment slot
func test_validate_item_conservation_accepts_equipping() -> void:
	# Add sword to character inventory
	_character.inventory.add_item("sword", 1)

	# Client equipped sword in main hand, removing from inventory
	var new_inventory: Array = [{"item": "", "count": 0}]
	var new_equipment: Dictionary = {Equipment.SLOT_MAIN_HAND: "sword"}

	# Conservation check must succeed
	assert_bool(_world._validate_item_conservation(_character, new_inventory, new_equipment)).is_true()


# Item conservation accepts fewer items when items are temporarily held on cursor
func test_validate_item_conservation_accepts_fewer_items() -> void:
	# Character has 5 wood
	_character.inventory.add_item("wood", 5)

	# Client has 2 wood in slot while 3 are on cursor
	var new_inventory: Array = [{"item": "wood", "count": 2}]
	var new_equipment: Dictionary = {}

	# Fewer items than existing inventory is accepted
	assert_bool(_world._validate_item_conservation(_character, new_inventory, new_equipment)).is_true()


# Item conservation rejects updates that invent additional items
func test_validate_item_conservation_rejects_extra_items() -> void:
	# Character has 5 wood
	_character.inventory.add_item("wood", 5)

	# Client attempts to report 6 wood
	var extra_wood_inventory: Array = [{"item": "wood", "count": 6}]
	var empty_equipment: Dictionary = {}
	assert_bool(_world._validate_item_conservation(_character, extra_wood_inventory, empty_equipment)).is_false()

	# Client attempts to report a sword they do not own
	var spawned_sword_inventory: Array = [
		{"item": "wood", "count": 5},
		{"item": "sword", "count": 1},
	]
	assert_bool(_world._validate_item_conservation(_character, spawned_sword_inventory, empty_equipment)).is_false()


# Item conservation rejects updates placing items into invalid equipment slots
func test_validate_item_conservation_rejects_invalid_equipment() -> void:
	# Character has shield in inventory
	_character.inventory.add_item("shield", 1)

	# Client attempts to equip shield in main hand (main hand only accepts melee weapons)
	var new_inventory: Array = [{"item": "", "count": 0}]
	var invalid_equipment: Dictionary = {Equipment.SLOT_MAIN_HAND: "shield"}
	assert_bool(_world._validate_item_conservation(_character, new_inventory, invalid_equipment)).is_false()


# Item conservation accepts moving furniture between inventory and carried state
func test_validate_item_conservation_accepts_carried_furniture_transfer() -> void:
	# Character has wall in inventory
	_character.inventory.add_item("wall", 1)

	# Moving wall from inventory to carried furniture
	var inventory_after_carry: Array = [{"item": "", "count": 0}]
	var empty_equipment: Dictionary = {}
	assert_bool(_world._validate_item_conservation(_character, inventory_after_carry, empty_equipment, "wall")).is_true()

	# Character is now carrying wall
	_character.inventory.set_slot(0, "", 0)
	_character.carry_furniture("wall")

	# Canceling or returning wall to inventory from carried state
	var inventory_after_return: Array = [{"item": "wall", "count": 1}]
	assert_bool(_world._validate_item_conservation(_character, inventory_after_return, empty_equipment, "")).is_true()


# Item conservation rejects creating carried furniture out of thin air
func test_validate_item_conservation_rejects_invented_carried_furniture() -> void:
	# Character has empty inventory and no carried furniture
	var empty_inventory: Array = []
	var empty_equipment: Dictionary = {}

	# Client reports carrying a wall without possessing one
	assert_bool(_world._validate_item_conservation(_character, empty_inventory, empty_equipment, "wall")).is_false()


# Item conservation validates active tool possession in inventory or tool belt
func test_validate_item_conservation_checks_active_tool() -> void:
	var empty_equipment: Dictionary = {}

	# Character with axe in inventory can hold axe
	_character.inventory.set_slot(0, "axe", 1)
	var inv_with_axe: Array = [{"item": "axe", "count": 1}]
	assert_bool(_world._validate_item_conservation(_character, inv_with_axe, empty_equipment, "", "axe")).is_true()

	# Character without pickaxe cannot declare holding pickaxe
	assert_bool(_world._validate_item_conservation(_character, inv_with_axe, empty_equipment, "", "pickaxe")).is_false()

	# Character with pickaxe in tool belt can hold pickaxe
	_character.set_tool_belt_slot(0, "pickaxe")
	assert_bool(_world._validate_item_conservation(_character, inv_with_axe, empty_equipment, "", "pickaxe")).is_true()


# Client carried furniture RPC updates the target character's carried furniture
func test_client_set_carried_furniture_updates_visual_and_id() -> void:
	# Set carried furniture to wall via client RPC handler
	_world._client_set_carried_furniture(_character.entity_id, "wall")
	assert_str(_character.get_carried_furniture_id()).is_equal("wall")
	assert_bool(_character.has_carried_furniture()).is_true()

	# Clear carried furniture via client RPC handler with empty string
	_world._client_set_carried_furniture(_character.entity_id, "")
	assert_str(_character.get_carried_furniture_id()).is_equal("")
	assert_bool(_character.has_carried_furniture()).is_false()


# Client active tool RPC updates the target character's active tool
func test_client_set_active_tool_updates_tool() -> void:
	# Set active tool to pickaxe via client RPC handler
	_world._client_set_active_tool(_character.entity_id, "pickaxe")
	assert_str(_character.get_active_tool_id()).is_equal("pickaxe")
	assert_bool(_character.is_holding_tool()).is_true()

	# Holster active tool via client RPC handler with empty string
	_world._client_set_active_tool(_character.entity_id, "")
	assert_str(_character.get_active_tool_id()).is_equal("")
	assert_bool(_character.is_holding_tool()).is_false()

