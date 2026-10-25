extends GdUnitTestSuite

# Tests for edge-based boundary structures, pathfinding barriers, wall dimensions, and door mechanics (BLP-1 - BLP-9).

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")
const GENERATED_MAP_SCENE: String = "res://scenes/maps/generated_map.tscn"


# Helper to build a clean World instance with a generated map
func _create_test_world() -> World:
	var world: World = WORLD_SCENE.instantiate()
	world.setup("test_world", GENERATED_MAP_SCENE, MapGenerator.BIOME_FIELD, Vector2i.ZERO, 0)
	return world


# Helper to create a standalone test Character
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


# Tests boundary structure properties, orientations, and sprite dimensions (BLP-8, BLP-9)
func test_boundary_structure_properties_and_dimensions() -> void:
	var world: World = _create_test_world()

	# 1. Front-facing (horizontal) wall between (10, 10) and (10, 11) (BLP-8)
	var front_wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 10,
		"tile_a_y": 10,
		"tile_b_x": 10,
		"tile_b_y": 11,
	}) as BoundaryStructure

	assert_that(front_wall).is_not_null()
	assert_that(front_wall.structure_type).is_equal(BoundaryStructure.TYPE_WALL)
	assert_that(front_wall.orientation).is_equal(BoundaryStructure.ORIENTATION_HORIZONTAL)
	assert_bool(front_wall.blocks_movement()).is_true()
	assert_that(front_wall.sprite.texture.get_width()).is_equal(48)
	assert_that(front_wall.sprite.texture.get_height()).is_equal(54)

	# 2. Side-facing (vertical) wall between (10, 10) and (11, 10) (BLP-9)
	var side_wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 10,
		"tile_a_y": 10,
		"tile_b_x": 11,
		"tile_b_y": 10,
	}) as BoundaryStructure

	assert_that(side_wall).is_not_null()
	assert_that(side_wall.structure_type).is_equal(BoundaryStructure.TYPE_WALL)
	assert_that(side_wall.orientation).is_equal(BoundaryStructure.ORIENTATION_VERTICAL)
	assert_bool(side_wall.blocks_movement()).is_true()
	assert_that(side_wall.sprite.texture.get_width()).is_equal(6)
	assert_that(side_wall.sprite.texture.get_height()).is_equal(96)

	# 3. Door structure (BLP-2)
	var door: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_DOOR,
		"tile_a_x": 10,
		"tile_a_y": 12,
		"tile_b_x": 10,
		"tile_b_y": 13,
	}) as BoundaryStructure

	assert_that(door).is_not_null()
	assert_that(door.structure_type).is_equal(BoundaryStructure.TYPE_DOOR)
	assert_bool(door.blocks_movement()).is_false()

	world.free()


# Tests edge key canonicalization regardless of tile order (BLP-4)
func test_edge_key_canonicalization() -> void:
	var key_a: String = Pathfinder.get_edge_key(Vector2i(5, 6), Vector2i(5, 7))
	var key_b: String = Pathfinder.get_edge_key(Vector2i(5, 7), Vector2i(5, 6))
	assert_that(key_a).is_equal(key_b)
	assert_that(key_a).is_equal("h:5,6")

	var key_v1: String = Pathfinder.get_edge_key(Vector2i(3, 4), Vector2i(4, 4))
	var key_v2: String = Pathfinder.get_edge_key(Vector2i(4, 4), Vector2i(3, 4))
	assert_that(key_v1).is_equal(key_v2)
	assert_that(key_v1).is_equal("v:3,4")


# Tests that a wall strictly blocks movement across its shared edge, while allowing parallel movement (BLP-1, BLP-5)
func test_wall_blocks_movement_across_edge_only() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(10, 10))

	# Place wall on horizontal boundary between (10, 10) and (10, 11)
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 10,
		"tile_a_y": 10,
		"tile_b_x": 10,
		"tile_b_y": 11,
	})

	assert_bool(world.has_boundary_barrier(Vector2i(10, 10), Vector2i(10, 11))).is_true()
	assert_bool(world.has_boundary_barrier(Vector2i(10, 11), Vector2i(10, 10))).is_true()

	# Movement parallel to wall is unblocked (e.g. (10, 10) to (11, 10)) (BLP-5)
	assert_bool(world.has_boundary_barrier(Vector2i(10, 10), Vector2i(11, 10))).is_false()
	assert_bool(world.has_boundary_barrier(Vector2i(10, 11), Vector2i(11, 11))).is_false()

	# Path from (10, 10) to (10, 11) cannot cross the wall edge directly; it must detour around
	var path: Array[Vector2i] = world.find_path(player, Vector2i(10, 11))
	assert_int(path.size()).is_greater(2)
	# Direct crossing step [(10, 10), (10, 11)] is impossible
	assert_bool(path[0] == Vector2i(10, 10) and path[1] == Vector2i(10, 11)).is_false()

	world.free()


# Tests wall corner joins and horizontal wall rendering over vertical wall (BLP-6)
func test_wall_corner_joining() -> void:
	var world: World = _create_test_world()

	# Horizontal wall meeting corner at (5, 5)
	var h_wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 5,
		"tile_a_y": 5,
		"tile_b_x": 5,
		"tile_b_y": 6,
	}) as BoundaryStructure

	# Vertical wall meeting corner at (5, 5)
	var v_wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 5,
		"tile_a_y": 5,
		"tile_b_x": 6,
		"tile_b_y": 5,
	}) as BoundaryStructure

	# Horizontal wall renders over vertical wall in Y-sort (BLP-6)
	assert_float(h_wall.position.y).is_greater(v_wall.position.y)
	assert_int(h_wall.z_index).is_equal(0)
	assert_int(v_wall.z_index).is_equal(0)

	# Crossing both edges from (5, 5) is blocked
	assert_bool(world.has_boundary_barrier(Vector2i(5, 5), Vector2i(5, 6))).is_true()
	assert_bool(world.has_boundary_barrier(Vector2i(5, 5), Vector2i(6, 5))).is_true()

	world.free()


# Tests that a player standing in front of a wall has a higher Y-sort position and is not covered by the wall
func test_player_in_front_of_wall_renders_on_top() -> void:
	var world: World = _create_test_world()
	# Horizontal wall at top edge of (10, 10), between (10, 9) and (10, 10)
	var wall: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 10,
		"tile_a_y": 9,
		"tile_b_x": 10,
		"tile_b_y": 10,
	}) as BoundaryStructure

	var player: Character = _create_test_character(world, Vector2i(10, 10))

	# Player standing in tile (10, 10) is in front of the wall, so player has higher Y-sort position
	assert_float(player.position.y).is_greater(wall.position.y)
	assert_int(wall.z_index).is_equal(0)

	world.free()


# Tests door automatic opening when adjacent and closing when unoccupied (BLP-7)
func test_door_automatic_open_when_adjacent() -> void:
	var world: World = _create_test_world()
	# Player initially at (10, 8), away from door
	var player: Character = _create_test_character(world, Vector2i(10, 8))

	# Spawn door between (10, 10) and (10, 11)
	var door: BoundaryStructure = world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_DOOR,
		"tile_a_x": 10,
		"tile_a_y": 10,
		"tile_b_x": 10,
		"tile_b_y": 11,
	}) as BoundaryStructure

	# Initially closed when no character is on adjacent tiles (BLP-7)
	assert_bool(door.is_open).is_false()

	# Player steps onto tile_a (10, 10): door opens (BLP-7)
	world.step_to(player, Vector2i(10, 10))
	assert_bool(door.is_open).is_true()

	# Player steps across door onto tile_b (10, 11): door remains open (BLP-7)
	world.step_to(player, Vector2i(10, 11))
	assert_bool(door.is_open).is_true()

	# Player steps away to (10, 12): door automatically closes (BLP-7)
	world.step_to(player, Vector2i(10, 12))
	assert_bool(door.is_open).is_false()

	world.free()


# Tests that walking through a door takes 1 turn without turn penalty (BLP-2)
func test_door_movement_pass_through_no_penalty() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(10, 10))

	# Spawn door between (10, 10) and (10, 11)
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_DOOR,
		"tile_a_x": 10,
		"tile_a_y": 10,
		"tile_b_x": 10,
		"tile_b_y": 11,
	})

	var move_action: MoveAction = MoveAction.new(Vector2i(10, 11))
	assert_bool(move_action.is_valid(world, player)).is_true()
	assert_that(move_action.get_step_cost(world, player)).is_equal(1)

	# Stepping through door succeeds in a single turn without penalty (BLP-2)
	var finished: bool = move_action.perform(world, player)
	assert_bool(finished).is_true()
	assert_that(player.grid_pos).is_equal(Vector2i(10, 11))

	world.free()


# Tests boundary structure map persistence through save and load
func test_boundary_structure_save_and_load() -> void:
	var world: World = _create_test_world()

	# Place wall and door
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 4,
		"tile_a_y": 4,
		"tile_b_x": 4,
		"tile_b_y": 5,
	})

	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_DOOR,
		"tile_a_x": 5,
		"tile_a_y": 4,
		"tile_b_x": 5,
		"tile_b_y": 5,
	})

	var saved_data: Dictionary = world.save(true)

	# Restore onto fresh world
	var restored_world: World = _create_test_world()
	restored_world.load_data(saved_data)

	assert_that(restored_world.get_boundary_structures().size()).is_equal(2)
	assert_bool(restored_world.has_boundary_barrier(Vector2i(4, 4), Vector2i(4, 5))).is_true()
	var restored_door: BoundaryStructure = restored_world.get_boundary_structure_at(Vector2i(5, 4), Vector2i(5, 5))
	assert_that(restored_door).is_not_null()
	assert_that(restored_door.structure_type).is_equal(BoundaryStructure.TYPE_DOOR)

	world.free()
	restored_world.free()


# Tests that melee attacks cannot hit across a solid wall boundary edge (BLP-1)
func test_melee_attack_blocked_by_wall() -> void:
	var world: World = _create_test_world()
	var attacker: Character = _create_test_character(world, Vector2i(8, 8), 1)

	# Enemy on adjacent tile (8, 9)
	var enemy_data: Dictionary = {
		"kind": Character.KIND,
		"species": "placeholder",
		"class": "placeholder",
		"slot": 2,
		"hp": 100,
		"team": Character.Team.HOSTILE,
		"grid_x": 8,
		"grid_y": 9,
	}
	var enemy: Character = world.spawn_entity(enemy_data) as Character

	# Without wall, melee attack is valid
	var attack_no_wall: AttackAction = AttackAction.new(enemy.entity_id)
	assert_bool(attack_no_wall.is_valid(world, attacker)).is_true()

	# Place wall between attacker and enemy
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 8,
		"tile_a_y": 8,
		"tile_b_x": 8,
		"tile_b_y": 9,
	})

	# With wall separating them, melee attack is invalid (BLP-1)
	var attack_with_wall: AttackAction = AttackAction.new(enemy.entity_id)
	assert_bool(attack_with_wall.is_valid(world, attacker)).is_false()

	world.free()
