extends BaseTestMap

# Test scenario for edge-based boundary structures (Walls, Doors), movement blocking, and automatic door opening (BLP-1 - BLP-9).


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up an enclosed room with walls, doors, and corners
func _setup_scenario() -> void:
	var world: World = get_world()
	if not world:
		return

	# Build an enclosed room east of the player (x=27..30, y=23..26)
	# 1. North horizontal walls (BLP-8)
	for x in range(27, 31):
		world.spawn_entity({
			"kind": BoundaryStructure.KIND,
			"structure_type": BoundaryStructure.TYPE_WALL,
			"tile_a_x": x,
			"tile_a_y": 22,
			"tile_b_x": x,
			"tile_b_y": 23,
		})

	# 2. South horizontal walls with a front-facing door at x=29 (BLP-8, BLP-2, BLP-7)
	for x in range(27, 31):
		var is_door: bool = (x == 29)
		world.spawn_entity({
			"kind": BoundaryStructure.KIND,
			"structure_type": BoundaryStructure.TYPE_DOOR if is_door else BoundaryStructure.TYPE_WALL,
			"tile_a_x": x,
			"tile_a_y": 26,
			"tile_b_x": x,
			"tile_b_y": 27,
		})

	# 3. West vertical walls with a side-facing door at y=24 (BLP-9, BLP-2, BLP-7)
	for y in range(23, 27):
		var is_door: bool = (y == 24)
		world.spawn_entity({
			"kind": BoundaryStructure.KIND,
			"structure_type": BoundaryStructure.TYPE_DOOR if is_door else BoundaryStructure.TYPE_WALL,
			"tile_a_x": 26,
			"tile_a_y": y,
			"tile_b_x": 27,
			"tile_b_y": y,
		})

	# 4. East vertical walls (BLP-9)
	for y in range(23, 27):
		world.spawn_entity({
			"kind": BoundaryStructure.KIND,
			"structure_type": BoundaryStructure.TYPE_WALL,
			"tile_a_x": 30,
			"tile_a_y": y,
			"tile_b_x": 31,
			"tile_b_y": y,
		})

	# 5. 1x1 single-tile test booth at (22, 25) showing exact 4-edge box (BLP-4, BLP-5)
	# Top edge (22, 24) - (22, 25)
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 22,
		"tile_a_y": 24,
		"tile_b_x": 22,
		"tile_b_y": 25,
	})
	# Bottom edge (22, 25) - (22, 26)
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 22,
		"tile_a_y": 25,
		"tile_b_x": 22,
		"tile_b_y": 26,
	})
	# Left edge (21, 25) - (22, 25)
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_WALL,
		"tile_a_x": 21,
		"tile_a_y": 25,
		"tile_b_x": 22,
		"tile_b_y": 25,
	})
	# Right edge (22, 25) - (23, 25) with side door
	world.spawn_entity({
		"kind": BoundaryStructure.KIND,
		"structure_type": BoundaryStructure.TYPE_DOOR,
		"tile_a_x": 22,
		"tile_a_y": 25,
		"tile_b_x": 23,
		"tile_b_y": 25,
	})

	# Spawn a friendly guide NPC inside the room at (28, 24)
	spawn_npc(Vector2i(28, 24), Character.Team.FRIENDLY, "wander", 100, "Room Guide")

	# Grant player walls, doors, and a pickaxe for construction testing (BLD-1 - BLD-12, GSC-31)
	var player: Character = get_player()
	if player:
		player.inventory.add_item("wall", 10)
		player.inventory.add_item("door", 5)
		player.inventory.add_item("pickaxe", 1)
