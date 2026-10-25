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


# Tests that Axe and Pickaxe items are loaded with correct tool properties (TLS-1, TLS-2, TLS-4, TLS-5)
func test_tool_items_and_properties() -> void:
	# Axe verification
	var axe: ItemResource = GameData.get_item("axe")
	assert_that(axe).is_not_null()
	assert_bool(axe.is_tool()).is_true()
	assert_bool(axe.is_axe()).is_true()
	assert_bool(axe.is_pickaxe()).is_false()
	assert_bool(axe.is_equipment()).is_false()
	assert_that(axe.tool_type).is_equal("axe")
	assert_that(axe.max_stack).is_equal(1)

	# Pickaxe verification
	var pickaxe: ItemResource = GameData.get_item("pickaxe")
	assert_that(pickaxe).is_not_null()
	assert_bool(pickaxe.is_tool()).is_true()
	assert_bool(pickaxe.is_pickaxe()).is_true()
	assert_bool(pickaxe.is_axe()).is_false()
	assert_bool(pickaxe.is_equipment()).is_false()
	assert_that(pickaxe.tool_type).is_equal("pickaxe")
	assert_that(pickaxe.max_stack).is_equal(1)

	# Stone drop verification
	var stone: ItemResource = GameData.get_item("stone")
	assert_that(stone).is_not_null()
	assert_bool(stone.is_tool()).is_false()
	assert_that(stone.max_stack).is_equal(999)


# Tests that characters support Tool Belt slot assignment and active tool holding (TLS-4, GSC-3, GSC-36 - GSC-40)
func test_character_tool_belt_and_held_tool() -> void:
	var world: World = _create_test_world()
	var character: Character = _create_test_character(world, Vector2i(10, 10))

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

	var new_character: Character = _create_test_character(world, Vector2i(12, 12), 2)
	new_character.load_data(saved)
	assert_that(new_character.get_tool_belt_slot(0)).is_equal("axe")
	assert_that(new_character.get_active_tool_id()).is_equal("axe")
	assert_bool(new_character.is_holding_tool()).is_true()

	world.free()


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


# Tests that HarvestAction requires holding the matching active tool (TLS-1, TLS-2, TLS-6)
func test_harvest_action_validation_and_tool_requirement() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))
	var tree: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 5,
		"grid_y": 6,
	}) as NaturalResource

	var harvest_action: HarvestAction = HarvestAction.new(tree.entity_id)

	# 1. Player has empty hands: invalid (TLS-6)
	assert_bool(player.is_holding_tool()).is_false()
	assert_bool(harvest_action.is_valid(world, player)).is_false()

	# 2. Player holds Pickaxe when targeting Tree: invalid (TLS-1 requires axe)
	player.hold_tool("pickaxe")
	assert_bool(harvest_action.is_valid(world, player)).is_false()

	# 3. Player holds Axe when targeting Tree: valid (TLS-1)
	player.hold_tool("axe")
	assert_bool(harvest_action.is_valid(world, player)).is_true()

	world.free()


# Tests that harvesting takes 3 turns, converts obstacle to empty walkable tile, and gives drops (TLS-7, TLS-8, TLS-9)
func test_harvest_action_3_turns_and_drops() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))
	var rock: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_ROCK,
		"grid_x": 5,
		"grid_y": 6,
	}) as NaturalResource

	player.hold_tool("pickaxe")
	var harvest_action: HarvestAction = HarvestAction.new(rock.entity_id)

	# Initial inventory check
	assert_that(player.inventory.count_item("stone")).is_equal(0)

	# Turn 1: hits rock, action does not finish (TLS-9)
	var finished_turn_1: bool = harvest_action.perform(world, player)
	assert_bool(finished_turn_1).is_false()
	assert_that(rock.current_hits).is_equal(1)
	assert_that(world.get_natural_resource_at(Vector2i(5, 6))).is_not_null()

	# Turn 2: hits rock, action does not finish (TLS-9)
	var finished_turn_2: bool = harvest_action.perform(world, player)
	assert_bool(finished_turn_2).is_false()
	assert_that(rock.current_hits).is_equal(2)

	# Turn 3: 3rd hit completes harvest (TLS-9)
	var finished_turn_3: bool = harvest_action.perform(world, player)
	assert_bool(finished_turn_3).is_true()

	# Resource entity is despawned, tile is now walkable (TLS-7)
	assert_that(world.get_natural_resource_at(Vector2i(5, 6))).is_null()
	assert_bool(world.is_tile_blocked_for(player, Vector2i(5, 6))).is_false()

	# Player received stone drops in inventory (TLS-8)
	assert_that(player.inventory.count_item("stone")).is_equal(2)

	world.free()


# Tests that left-clicking a resource from afar pathfinds adjacent before harvesting (MOV-16)
func test_harvest_action_pathfinds_then_harvests() -> void:
	var world: World = _create_test_world()
	var player: Character = _create_test_character(world, Vector2i(5, 5))
	# Tree placed 2 tiles away at (5, 7)
	var tree: NaturalResource = world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 5,
		"grid_y": 7,
	}) as NaturalResource

	player.hold_tool("axe")
	var harvest_action: HarvestAction = HarvestAction.new(tree.entity_id)
	assert_bool(harvest_action.is_valid(world, player)).is_true()

	# Step 1: Walks closer towards the tree (from (5,5) to (5,6), which is adjacent to (5,7))
	var step_1_finished: bool = harvest_action.perform(world, player)
	assert_bool(step_1_finished).is_false()
	assert_that(player.grid_pos).is_equal(Vector2i(5, 6))
	assert_that(tree.current_hits).is_equal(0)

	# Step 2: Now adjacent, performs harvest turn 1
	var step_2_finished: bool = harvest_action.perform(world, player)
	assert_bool(step_2_finished).is_false()
	assert_that(tree.current_hits).is_equal(1)

	# Step 3: Harvest turn 2
	harvest_action.perform(world, player)
	assert_that(tree.current_hits).is_equal(2)

	# Step 4: Harvest turn 3 finishes and awards wood
	var step_4_finished: bool = harvest_action.perform(world, player)
	assert_bool(step_4_finished).is_true()
	assert_that(player.inventory.count_item("wood")).is_equal(2)
	assert_that(world.get_natural_resource_at(Vector2i(5, 7))).is_null()

	world.free()
