extends GdUnitTestSuite

# Tests for TestMapMenu and BaseTestMap test scenario infrastructure

const TEST_MAP_MENU_SCENE: PackedScene = preload("res://scenes/ui/test_map_menu.tscn")
const TEST_PLAYGROUND_SCENE: PackedScene = preload("res://scenes/debug/test_playground.tscn")

var _menu: TestMapMenu
var _playground: BaseTestMap


# Cleans up test nodes after each test
func after_test() -> void:
	# Free menu if allocated
	if is_instance_valid(_menu):
		_menu.free()

	# Free playground if allocated
	if is_instance_valid(_playground):
		_playground.free()


# Formats scene filenames into human-readable titles matching Test Instructions
func test_format_scene_title() -> void:
	# Mapped scenario title matching test instructions
	assert_str(TestMapMenu.format_scene_title("test_playground.tscn")).is_equal("Playground Sandbox")
	assert_str(TestMapMenu.format_scene_title("test_combat.tscn")).is_equal("Combat & Targeting")

	# Unmapped multi word title fallback
	assert_str(TestMapMenu.format_scene_title("test_combat_arena.tscn")).is_equal("Combat Arena")

	# Unmapped long multi word title fallback
	assert_str(TestMapMenu.format_scene_title("test_inventory_weight_limit.tscn")).is_equal("Inventory Weight Limit")


# Retrieves test scenario files while excluding base_test_map.tscn
func test_get_test_scene_files_discovers_scenarios() -> void:
	# Scan debug directory
	var files: Array[String] = TestMapMenu.get_test_scene_files()

	# Ensure all planned scenarios are discovered
	assert_bool(files.has("res://scenes/debug/test_playground.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_combat.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_ranged_combat.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_dual_wield_and_equipment.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_inventory_and_ground_items.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_progression_and_skills.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_pathfinding_and_movement.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_settlement_and_claiming.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_world_map_travel.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_turn_pacing.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_edge_structures_and_doors.tscn")).is_true()
	assert_bool(files.has("res://scenes/debug/test_tools_and_harvesting.tscn")).is_true()

	# Ensure base_test_map.tscn is excluded
	assert_bool(files.has("res://scenes/debug/base_test_map.tscn")).is_false()


# Populates the item list in TestMapMenu and handles selection
func test_menu_populates_items_and_handles_selection() -> void:
	# Instantiate menu
	_menu = TEST_MAP_MENU_SCENE.instantiate() as TestMapMenu
	add_child(_menu)
	_menu.open()

	# Verify items are populated
	assert_bool(_menu.map_item_list.visible).is_true()
	assert_bool(_menu.no_maps_label.visible).is_false()
	assert_int(_menu.map_item_list.item_count).is_greater_equal(12)

	# Before selection, launch button should be disabled
	assert_bool(_menu.launch_button.disabled).is_true()

	# Select the first item
	_menu.map_item_list.select(0)
	_menu._on_map_item_list_item_selected(0)
	assert_bool(_menu.launch_button.disabled).is_false()


# BaseTestMap initializes world, player, controls, and scenario entities
func test_playground_initialization_and_entities() -> void:
	# Instantiate test playground
	_playground = TEST_PLAYGROUND_SCENE.instantiate() as BaseTestMap
	add_child(_playground)

	# Verify world is loaded
	var world: World = _playground.get_world()
	assert_object(world).is_not_null()

	# Verify player is spawned and placed
	var player: Character = _playground.get_player()
	assert_object(player).is_not_null()
	assert_bool(player.is_player).is_true()
	assert_vector(player.grid_pos).is_equal(_playground.player_spawn_tile)

	# Verify spawned scenario entities: Goblin, Villager, and ground items
	var goblin_found: bool = false
	var villager_found: bool = false
	var item_found: bool = false

	# Iterate over all world entities
	for entity: Entity in world.entities.values():
		var character: Character = entity as Character
		if character:
			if character.character_name == "Goblin":
				goblin_found = true
			elif character.character_name == "Villager":
				villager_found = true
		elif entity is GroundItem:
			var ground_item := entity as GroundItem
			assert_str(ground_item.item_id).is_not_empty()
			item_found = true

	# Assert that all scenario elements were successfully spawned
	assert_bool(goblin_found).is_true()
	assert_bool(villager_found).is_true()
	assert_bool(item_found).is_true()


# Verifies that every discovered test scenario scene can instantiate and initialize cleanly
func test_all_scenarios_instantiate_cleanly() -> void:
	# Retrieve all test scenario scene files
	var files: Array[String] = TestMapMenu.get_test_scene_files()

	# Test each scenario scene
	for file_path: String in files:
		var scene: PackedScene = load(file_path) as PackedScene
		assert_object(scene).is_not_null()

		# Instantiate scenario
		var scenario: BaseTestMap = scene.instantiate() as BaseTestMap
		assert_object(scenario).is_not_null()

		# Add to tree and verify world and player setup
		add_child(scenario)
		assert_object(scenario.get_world()).is_not_null()
		assert_object(scenario.get_player()).is_not_null()

		# Clean up scenario instance
		scenario.free()


# StandController produces WaitAction to keep test dummy entities stationary
func test_stand_controller_waits() -> void:
	# Create controller using NPCBehaviours
	var controller: CharacterController = NPCBehaviours.create(NPCBehaviours.STAND)
	assert_object(controller).is_not_null()
	assert_bool(controller is StandController).is_true()

	# Choose action and verify it is a WaitAction
	var action: Action = controller.choose_action()
	assert_object(action).is_not_null()
	assert_bool(action is WaitAction).is_true()

	# Clean up controller
	controller.free()


# Verifies that BaseTestMap and GameScene both extend BaseGameScene
func test_base_game_scene_inheritance() -> void:
	# Instantiate test playground scenario
	_playground = TEST_PLAYGROUND_SCENE.instantiate() as BaseTestMap
	assert_object(_playground).is_instanceof(BaseGameScene)
	assert_object(_playground).is_instanceof(BaseTestMap)


# Verifies that BaseTestMap includes a PauseMenu configured for test mode (BUG-8)
func test_test_map_pause_menu_configuration_and_resume() -> void:
	# Instantiate test playground scenario
	_playground = TEST_PLAYGROUND_SCENE.instantiate() as BaseTestMap
	add_child(_playground)

	# Verify pause menu exists on test scenario
	var pause_menu: PauseMenu = _playground.pause_menu
	assert_object(pause_menu).is_not_null()

	# In test scenario, save and load buttons must be hidden
	assert_bool(pause_menu.save_button.visible).is_false()
	assert_bool(pause_menu.load_button.visible).is_false()

	# Open the pause menu modal
	pause_menu.open()
	assert_bool(pause_menu.is_open()).is_true()

	# Trigger Resume: modal closes and player remains in the test scenario (BUG-8)
	pause_menu._on_resume_pressed()
	assert_bool(pause_menu.is_open()).is_false()
	assert_object(_playground.get_player()).is_not_null()


