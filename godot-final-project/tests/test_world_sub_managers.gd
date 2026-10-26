extends GdUnitTestSuite

# Tests for World modular sub-managers: WorldBoundaryManager, WorldItemManager, and WorldNetworkSync

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")
const GENERATED_MAP_SCENE: String = "res://scenes/maps/generated_map.tscn"


# Helper to build a clean World instance with a generated map
func _create_test_world() -> World:
	var world: World = WORLD_SCENE.instantiate()
	world.setup("test_world", GENERATED_MAP_SCENE, MapGenerator.BIOME_FIELD, Vector2i.ZERO, 0)
	return world


# Helper to create a test Character
func _create_test_character(world: World, grid_pos: Vector2i, slot: int = 1) -> Character:
	var char_data: Dictionary = {
		"kind": Character.KIND,
		"species": "placeholder",
		"class": "placeholder",
		"slot": slot,
		"hp": 100,
		"team": Character.Team.PLAYER,
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
	}
	var character: Character = world.spawn_entity(char_data) as Character
	return character


# WorldBoundaryManager registers boundary structures, indexes by edge, and handles removal
func test_boundary_manager_registration_and_queries() -> void:
	var world: World = auto_free(_create_test_world())
	var manager: WorldBoundaryManager = world.boundary_manager

	# Create a wall boundary structure entity
	var wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 2,
		"tile_a_y": 2,
		"tile_b_x": 2,
		"tile_b_y": 3,
		"is_player_built": true,
	}) as BoundaryStructure

	# Query structure via manager and verify canonical edge key
	var key: String = WorldBoundaryManager.get_edge_key(Vector2i(2, 2), Vector2i(2, 3))
	assert_str(key).is_equal("h:2,2")
	assert_object(manager.get_boundary_structure_at(Vector2i(2, 2), Vector2i(2, 3))).is_same(wall)
	assert_object(manager.get_boundary_structure_at(Vector2i(2, 3), Vector2i(2, 2))).is_same(wall)
	assert_bool(manager.has_boundary_barrier(Vector2i(2, 2), Vector2i(2, 3))).is_true()
	assert_int(manager.get_boundary_structures().size()).is_equal(1)

	# Despawning structure unregisters from manager
	world.despawn_entity(wall.entity_id)
	assert_object(manager.get_boundary_structure_at(Vector2i(2, 2), Vector2i(2, 3))).is_null()
	assert_bool(manager.has_boundary_barrier(Vector2i(2, 2), Vector2i(2, 3))).is_false()
	assert_int(manager.get_boundary_structures().size()).is_equal(0)


# WorldBoundaryManager validates construction permissions and wipes unclaimed structures
func test_boundary_manager_construction_and_wipe() -> void:
	var world: World = auto_free(_create_test_world())
	var manager: WorldBoundaryManager = world.boundary_manager
	var character: Character = _create_test_character(world, Vector2i(5, 5))

	# Non-adjacent tiles are rejected
	assert_bool(manager.can_construct_at(character, Vector2i(5, 5), Vector2i(7, 5))).is_false()

	# Adjacent tiles are permitted on non-settlement maps
	assert_bool(manager.can_construct_at(character, Vector2i(5, 5), Vector2i(5, 6))).is_true()

	# Place structure on edge
	var wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 5,
		"tile_a_y": 5,
		"tile_b_x": 5,
		"tile_b_y": 6,
		"is_player_built": true,
	}) as BoundaryStructure
	assert_object(wall).is_not_null()

	# Cannot construct where structure already exists
	assert_bool(manager.can_construct_at(character, Vector2i(5, 5), Vector2i(5, 6))).is_false()

	# Wipe unclaimed structures on non-settlement map
	manager.wipe_unclaimed_player_structures()
	assert_object(manager.get_boundary_structure_at(Vector2i(5, 5), Vector2i(5, 6))).is_null()


# WorldItemManager handles dropping, stack limits, merging, and picking up items
func test_item_manager_drop_and_pickup() -> void:
	var world: World = auto_free(_create_test_world())
	var manager: WorldItemManager = world.item_manager
	var character: Character = _create_test_character(world, Vector2i(3, 3))

	# Drop items on tile
	manager.drop_items_at("wood", 15, Vector2i(3, 3))
	var items: Array[GroundItem] = manager.get_ground_items_at(Vector2i(3, 3))
	assert_int(items.size()).is_equal(1)
	assert_int(items[0].count).is_equal(15)

	# Drop more items to merge into existing pile
	manager.drop_items_at("wood", 10, Vector2i(3, 3))
	items = manager.get_ground_items_at(Vector2i(3, 3))
	assert_int(items.size()).is_equal(1)
	assert_int(items[0].count).is_equal(25)

	# Character picks up items
	manager.pick_up_items_at(character, Vector2i(3, 3))
	items = manager.get_ground_items_at(Vector2i(3, 3))
	assert_int(items.size()).is_equal(0)
	assert_int(character.inventory.count_item("wood")).is_equal(25)


# WorldNetworkSync validates item conservation and coordinates sync flags
func test_network_sync_validation_and_flags() -> void:
	var world: World = auto_free(_create_test_world())
	var sync: WorldNetworkSync = world.network_sync
	var character: Character = _create_test_character(world, Vector2i(1, 1))

	# Initial sync flags are false
	assert_bool(sync.suppress_host_sync).is_false()
	assert_bool(sync.applying_client_sync).is_false()

	# Character gains wood
	character.inventory.add_item("wood", 10)

	# Valid conservation check
	var valid_inventory: Array = [{"item": "wood", "count": 10}]
	var empty_equipment: Dictionary = {}
	assert_bool(sync.validate_item_conservation(character, valid_inventory, empty_equipment)).is_true()

	# Conservation check fails when inventing items
	var invalid_inventory: Array = [{"item": "wood", "count": 11}]
	assert_bool(sync.validate_item_conservation(character, invalid_inventory, empty_equipment)).is_false()
