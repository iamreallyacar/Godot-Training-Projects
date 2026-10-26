extends GdUnitTestSuite

# Tests for tools, tool belt, natural resource obstacle entities, and 3-turn harvesting (TLS-1 - TLS-9, MOV-16, GSC-3, GSC-36 - GSC-40).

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


# Tests that characters support Tool Belt slot assignment, active tool holding, and infinite durability (TLS-4, TLS-5, GSC-3, GSC-36 - GSC-40)
func test_character_tool_belt_and_held_tool() -> void:
	var character: Character = auto_free(Character.new())

	# Verify 10 empty tool belt slots initially (GSC-3)
	assert_that(character.get_tool_belt_slots().size()).is_equal(10)
	for i in 10:
		assert_str(character.get_tool_belt_slot(i)).is_empty()

	# Assign tools to slots (GSC-36)
	character.set_tool_belt_slot(0, "axe")
	character.set_tool_belt_slot(1, "pickaxe")
	assert_that(character.get_tool_belt_slot(0)).is_equal("axe")
	assert_that(character.get_tool_belt_slot(1)).is_equal("pickaxe")

	# Reject assigning non-tool items
	character.set_tool_belt_slot(2, "sword")
	assert_str(character.get_tool_belt_slot(2)).is_empty()

	# Holding and holstering tool in hand (TLS-4, GSC-37, GSC-38)
	assert_bool(character.is_holding_tool()).is_false()
	character.hold_tool("axe")
	assert_bool(character.is_holding_tool()).is_true()
	assert_that(character.get_active_tool_id()).is_equal("axe")
	assert_bool(character.get_active_tool().is_axe()).is_true()

	# Switching directly to another tool (GSC-39)
	character.hold_tool("pickaxe")
	assert_that(character.get_active_tool_id()).is_equal("pickaxe")

	# Holstering tool back to empty hands (GSC-38)
	character.holster_tool()
	assert_bool(character.is_holding_tool()).is_false()
	assert_str(character.get_active_tool_id()).is_empty()

	# Test persistence through save and load
	character.set_tool_belt_slot(0, "axe")
	character.hold_tool("axe")
	var saved: Dictionary = character.save()

	# Restoring into a fresh character verifies tool belt persistence
	var new_character: Character = auto_free(Character.new())
	new_character.load_data(saved)
	assert_that(new_character.get_tool_belt_slot(0)).is_equal("axe")
	assert_that(new_character.get_active_tool_id()).is_equal("axe")
	assert_bool(new_character.is_holding_tool()).is_true()


# Tests that NaturalResource entities spawn and block movement across their tiles (TLS-6, TLS-7)
func test_natural_resource_entity_and_collision() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))

	# Spawn a Tree at (5, 6)
	var tree: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 5,
		"grid_y": 6,
	}) as NaturalResource

	assert_that(tree).is_not_null()
	assert_that(tree.required_tool).is_equal("axe")
	assert_that(tree.drop_item_id).is_equal("wood")
	assert_that(world.get_natural_resource_at(Vector2i(5, 6))).is_equal(tree)

	# Verify the tile occupied by the tree is blocked (TLS-6, TLS-7)
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 6))).is_true()

	# Spawn a Rock at (6, 5)
	var rock: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_ROCK,
		"grid_x": 6,
		"grid_y": 5,
	}) as NaturalResource

	assert_that(rock).is_not_null()
	assert_that(rock.required_tool).is_equal("pickaxe")
	assert_that(rock.drop_item_id).is_equal("stone")
	assert_bool(world.is_tile_blocked_for(player, Vector2i(6, 5))).is_true()

	# Empty adjacent tile is not blocked
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 4))).is_false()

	world.free()


# Tests that HarvestAction requires holding the matching active tool and target adjacency (TLS-1, TLS-2, TLS-6)
func test_harvest_action_validation_and_tool_requirement() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))

	# Spawn a Tree at (5, 6)
	var tree: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 5,
		"grid_y": 6,
	}) as NaturalResource

	# Validation fails when hands are empty (TLS-6)
	var harvest_action: HarvestAction = HarvestAction.new(tree.entity_id)
	assert_bool(harvest_action.is_valid(world, player)).is_false()

	# Validation fails when holding wrong tool (Pickaxe instead of Axe) (TLS-6)
	player.hold_tool("pickaxe")
	assert_bool(harvest_action.is_valid(world, player)).is_false()

	# Validation succeeds when holding correct tool (Axe) (TLS-1)
	player.hold_tool("axe")
	assert_bool(harvest_action.is_valid(world, player)).is_true()

	world.free()


# Tests that harvesting takes 3 turns, converts obstacle to empty floor, and yields drops (TLS-7, TLS-8, TLS-9)
func test_harvest_action_3_turns_and_drops() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))
	player.hold_tool("pickaxe")

	# Spawn a Rock at (5, 6)
	var rock: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_ROCK,
		"grid_x": 5,
		"grid_y": 6,
	}) as NaturalResource

	# Verify rock is initially present and blocking
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 6))).is_true()
	assert_int(player.inventory.count_item("stone")).is_equal(0)

	var harvest: HarvestAction = HarvestAction.new(rock.entity_id)
	assert_bool(harvest.is_valid(world, player)).is_true()

	# Turn 1: hits rock, not finished (TLS-9)
	var finished_turn_1: bool = harvest.perform(world, player)
	assert_bool(finished_turn_1).is_false()
	assert_int(rock.current_hits).is_equal(1)
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 6))).is_true()

	# Turn 2: hits rock, not finished (TLS-9)
	var finished_turn_2: bool = harvest.perform(world, player)
	assert_bool(finished_turn_2).is_false()
	assert_int(rock.current_hits).is_equal(2)
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 6))).is_true()

	# Turn 3: 3rd hit finishes harvest and clears entity (TLS-7, TLS-9)
	var finished_turn_3: bool = harvest.perform(world, player)
	assert_bool(finished_turn_3).is_true()

	# Obstacle is cleared and tile becomes walkable (TLS-7)
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 6))).is_false()
	assert_object(world.get_natural_resource_at(Vector2i(5, 6))).is_null()

	# Yielded 2 stone dropped directly into player inventory (TLS-8)
	assert_int(player.inventory.count_item("stone")).is_equal(2)

	world.free()


# Tests that left-clicking a resource from afar pathfinds adjacent, then harvests (MOV-16)
func test_harvest_action_pathfinds_then_harvests() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 2))
	player.hold_tool("axe")

	# Spawn Tree at (5, 5) - player is 3 tiles away
	var tree: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 5,
		"grid_y": 5,
	}) as NaturalResource

	# Create HarvestAction from afar
	var harvest: HarvestAction = HarvestAction.new(tree.entity_id)
	assert_bool(harvest.is_valid(world, player)).is_true()

	# Step 1: Walks towards adjacent tile (5, 3)
	var step1_done: bool = harvest.perform(world, player)
	assert_bool(step1_done).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(5, 3))

	# Step 2: Arrives adjacent at (5, 4)
	var step2_done: bool = harvest.perform(world, player)
	assert_bool(step2_done).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(5, 4))

	# Step 3: Hits tree (hit 1 of 3)
	var hit1_done: bool = harvest.perform(world, player)
	assert_bool(hit1_done).is_false()
	assert_int(tree.current_hits).is_equal(1)

	# Step 4: Hits tree (hit 2 of 3)
	var hit2_done: bool = harvest.perform(world, player)
	assert_bool(hit2_done).is_false()
	assert_int(tree.current_hits).is_equal(2)

	# Step 5: Final hit finishes harvest (hit 3 of 3)
	var hit3_done: bool = harvest.perform(world, player)
	assert_bool(hit3_done).is_true()
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 5))).is_false()
	assert_int(player.inventory.count_item("wood")).is_equal(2)

	world.free()


# Tests that harvesting natural resources grants Chopping / Mining skill exp (SKL-1, SKL-10, SKL-18, SKL-19, PRG-2, PRG-7)
func test_harvest_grants_collection_skill_and_attribute_exp() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))

	# Spawn adjacent Tree
	var tree: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 5,
		"grid_y": 6,
	}) as NaturalResource

	# Verify initial exp state
	assert_float(player.progression.get_skill_exp(Skills.CHOPPING)).is_equal(0.0)

	# Hold axe and perform 1 turn of harvest
	player.hold_tool("axe")
	var axe_harvest: HarvestAction = HarvestAction.new(tree.entity_id)
	axe_harvest.perform(world, player)

	# Harvesting awards Chopping skill exp, character exp, and stamina attribute exp (SKL-19, PRG-2, PRG-7)
	assert_float(player.progression.get_skill_exp(Skills.CHOPPING)).is_greater(0.0)
	assert_float(player.progression.get_character_exp()).is_greater(0.0)
	assert_float(player.progression.get_attribute_exp(Stats.MAX_STAMINA)).is_greater(0.0)

	world.free()
