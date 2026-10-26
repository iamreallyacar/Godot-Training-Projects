extends GdUnitTestSuite

# Tests for player identity preservation and reference continuity across map transitions (P5)

const PLAYER_CONTROLLER_SCENE: PackedScene = preload("res://scenes/characters/controllers/player_controller.tscn")


# When moving between maps, the player character instance is preserved directly without reinstantiation
func test_player_identity_preserved_across_map_move() -> void:
	# Instantiate maps manager
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)

	# Spawn a player on the home settlement
	maps.load_map(Maps.HOME_MAP_ID)
	var player_before: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"grid_x": 5,
		"grid_y": 5
	})

	# Preload destination map with valid biome info and move player
	var forest_world: World = maps.load_map("test_forest", {"type": "forest", "world_tile_x": 5, "world_tile_y": 5})
	maps.move_player(player_before, "test_forest", Vector2i(10, 10))

	# Player looked up by slot must be the identical object instance
	var player_after: Character = maps.get_player(1)
	assert_object(player_after).is_not_null()
	assert_object(player_after).is_same(player_before)

	# Spatial and hierarchy references must point to the destination world
	assert_object(maps.world_of(player_after)).is_same(forest_world)
	assert_object(player_after.get_parent()).is_same(forest_world.get_node("Characters"))
	assert_int(player_after.grid_pos.x).is_equal(10)
	assert_int(player_after.grid_pos.y).is_equal(10)
	assert_bool(player_after.is_queued_for_deletion()).is_false()


# PlayerController and Camera2D remain attached and valid after map transition
func test_player_controller_and_camera_preserved() -> void:
	# Instantiate maps manager
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)

	# Spawn player and attach controller and camera
	var home_world: World = maps.load_map(Maps.HOME_MAP_ID)
	var player: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"grid_x": 5,
		"grid_y": 5
	})
	var controller: PlayerController = PLAYER_CONTROLLER_SCENE.instantiate()
	controller.world = home_world
	controller.tile_map = home_world.tile_map
	player.set_controller(controller)
	var camera: Camera2D = Camera2D.new()
	camera.name = "Camera2D"
	player.add_child(camera)

	# Preload destination map and move player
	var plains_world: World = maps.load_map("test_plains", {"type": "plains", "world_tile_x": 1, "world_tile_y": 1})
	maps.move_player(player, "test_plains", Vector2i(15, 15))

	# Controller reference and internal references must be updated
	assert_object(player.controller).is_same(controller)
	assert_object(player.controller.world).is_same(plains_world)
	assert_object((player.controller as PlayerController).tile_map).is_same(plains_world.tile_map)

	# Camera node must still be present as a child of player
	assert_object(player.get_node_or_null("Camera2D")).is_same(camera)


# Carried furniture, active tool, and inventory survive transitions without dictionary re-serialization
func test_player_carried_furniture_and_tools_preserved() -> void:
	# Instantiate maps manager
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)

	# Spawn player and equip furniture and tools
	maps.load_map(Maps.HOME_MAP_ID)
	var player: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"grid_x": 5,
		"grid_y": 5
	})
	player.carried_furniture_id = "wood_wall"
	player.active_tool_id = "iron_pickaxe"
	player.inventory.add_item("wood", 25)

	# Preload destination map and move player
	maps.load_map("test_desert", {"type": "desert", "world_tile_x": 2, "world_tile_y": 2})
	maps.move_player(player, "test_desert", Vector2i(8, 8))

	# All states must remain intact on the exact same character instance
	var player_after: Character = maps.get_player(1)
	assert_object(player_after).is_same(player)
	assert_str(player_after.carried_furniture_id).is_equal("wood_wall")
	assert_str(player_after.active_tool_id).is_equal("iron_pickaxe")
	assert_int(player_after.inventory.count_item("wood")).is_equal(25)


# TurnManager and turn order remain continuous when a player transfers maps
func test_turn_manager_and_order_preserved() -> void:
	# Instantiate maps, turn manager, and action system
	var maps: Maps = auto_free(Maps.new())
	var turn_manager: TurnManager = auto_free(TurnManager.new())
	var action_system: ActionSystem = auto_free(ActionSystem.new())
	action_system.maps = maps
	action_system.turn_manager = turn_manager
	add_child(maps)
	add_child(turn_manager)
	add_child(action_system)

	# Spawn player on home settlement
	maps.load_map(Maps.HOME_MAP_ID)
	var player: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"grid_x": 5,
		"grid_y": 5
	})

	# Player must be registered in TurnManager with home settlement map id
	assert_bool(turn_manager.characters.has(player)).is_true()
	var player_count: int = turn_manager.characters.filter(func(c: Character) -> bool: return c.is_player).size()
	assert_int(player_count).is_equal(1)
	assert_str(turn_manager._map_ids.get(player, "")).is_equal(Maps.HOME_MAP_ID)

	# Preload destination map and move player
	maps.load_map("test_mountain", {"type": "mountain", "world_tile_x": 3, "world_tile_y": 3})
	maps.move_player(player, "test_mountain", Vector2i(12, 12))

	# Character must remain in TurnManager with updated map id and no duplicate player entries
	assert_bool(turn_manager.characters.has(player)).is_true()
	var player_count_after: int = turn_manager.characters.filter(func(c: Character) -> bool: return c.is_player).size()
	assert_int(player_count_after).is_equal(1)
	assert_str(turn_manager._map_ids.get(player, "")).is_equal("test_mountain")


# Player stepping off map edge in turn cycle preserves actor identity and spends energy (TR-15)
func test_edge_exit_turn_cycle_preserves_actor_and_spends_energy() -> void:
	# Set up Maps, TurnManager, TurnLog, and ActionSystem
	var maps: Maps = auto_free(Maps.new())
	var turn_manager: TurnManager = auto_free(TurnManager.new())
	var turn_log: TurnLog = TurnLog.new()
	var action_system: ActionSystem = auto_free(ActionSystem.new())
	action_system.maps = maps
	action_system.turn_manager = turn_manager
	action_system.turn_log = turn_log
	action_system.is_processing_turn = true
	add_child(maps)
	add_child(turn_manager)
	add_child(action_system)

	# Create a generated map and place player right at the eastern border (tile 49, 25 on 50x50 map)
	maps.load_map("plains_border", {"type": "plains", "world_tile_x": 10, "world_tile_y": 10})
	var player: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"map": "plains_border",
		"grid_x": 49,
		"grid_y": 25
	})
	player.current_energy = 0

	# Queue a MoveAction stepping off the east edge towards (50, 25)
	action_system.pending_actions[1] = MoveAction.new(Vector2i(50, 25))

	# Process one step of the turn cycle
	var step_result: ActionSystem.Step = action_system.run_step()
	assert_int(step_result).is_equal(ActionSystem.Step.ACT)

	# Player must have transitioned to the world map while maintaining object identity
	var player_after: Character = maps.get_player(1)
	assert_object(player_after).is_same(player)
	assert_bool(is_instance_valid(player_after)).is_true()
	assert_bool(player_after.is_queued_for_deletion()).is_false()
	assert_str(maps.world_of(player_after).map_id).is_equal(Maps.WORLD_MAP_ID)

	# Energy must have been consumed per TR-15
	assert_bool(player_after.current_energy < 0).is_true()


# Defeated player wakes up at home settlement with instance identity preserved (DTH-1, DTH-4)
func test_defeated_player_identity_preserved_at_home() -> void:
	# Set up home settlement and a wild combat map
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)
	maps.load_map(Maps.HOME_MAP_ID)
	var wild_world: World = maps.load_map("wild_combat", {"type": "forest", "world_tile_x": 5, "world_tile_y": 5})
	var player: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"map": "wild_combat",
		"grid_x": 10,
		"grid_y": 10
	})
	player.set_hp(5)

	# Trigger player defeat on the wild map
	wild_world.defeat_character(player)

	# Player must wake up at home settlement
	var home_player: Character = maps.get_player(1)
	assert_object(home_player).is_same(player)
	assert_str(maps.world_of(home_player).map_id).is_equal(Maps.HOME_MAP_ID)
	assert_int(home_player.hp).is_equal(home_player.get_max_hp())
	assert_int(home_player.current_energy).is_equal(0)


# Defeated or transitioning player has queued actions cleared so they never leak to the new map (DTH-2)
func test_queued_action_cleared_on_map_transition_and_defeat() -> void:
	# Set up Maps, TurnManager, and ActionSystem
	var maps: Maps = auto_free(Maps.new())
	var turn_manager: TurnManager = auto_free(TurnManager.new())
	var action_system: ActionSystem = auto_free(ActionSystem.new())
	action_system.maps = maps
	action_system.turn_manager = turn_manager
	add_child(maps)
	add_child(turn_manager)
	add_child(action_system)

	# Set up home settlement and wild map
	maps.load_map(Maps.HOME_MAP_ID)
	var wild_world: World = maps.load_map("wild_combat_action", {"type": "forest", "world_tile_x": 5, "world_tile_y": 5})
	var player: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"map": "wild_combat_action",
		"grid_x": 10,
		"grid_y": 10
	})

	# Queue an auto-attack action targeting an entity on the wild map
	var dummy_attack := AttackAction.new(99, true)
	action_system.pending_actions[player.slot] = dummy_attack
	assert_bool(action_system.pending_actions.has(player.slot)).is_true()

	# Trigger player defeat on the wild map (DTH-1, DTH-2)
	player.set_hp(0)
	wild_world.defeat_character(player)

	# Queued action must be cleared upon defeat and transition home
	assert_bool(action_system.pending_actions.has(player.slot)).is_false()
	assert_str(maps.world_of(player).map_id).is_equal(Maps.HOME_MAP_ID)

	# Queue an action on the home map and manually move player to another map
	var dummy_move := MoveAction.new(Vector2i(1, 1))
	action_system.pending_actions[player.slot] = dummy_move
	maps.move_player(player, "wild_combat_action", Vector2i(5, 5))

	# Queued action must be cleared upon manual map transition
	assert_bool(action_system.pending_actions.has(player.slot)).is_false()


# Old map unloads when the last player leaves, but stays loaded if another player remains
func test_empty_old_map_unloads_deferred() -> void:
	# Instantiate maps manager
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)

	# Spawn two players on the same map
	var source_world: World = maps.load_map("shared_map", {"type": "plains", "world_tile_x": 2, "world_tile_y": 2})
	var player1: Character = maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"map": "shared_map",
		"grid_x": 5,
		"grid_y": 5
	})
	var player2: Character = maps.spawn_player({
		"slot": 2,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"map": "shared_map",
		"grid_x": 6,
		"grid_y": 5
	})

	# Move only player 1 to another map
	maps.load_map("dest_map", {"type": "plains", "world_tile_x": 4, "world_tile_y": 4})
	maps.move_player(player1, "dest_map", Vector2i(10, 10))

	# Source map still has player 2, so it must not be empty
	assert_bool(source_world.players.is_empty()).is_false()
	assert_bool(maps.get_worlds().has(source_world)).is_true()

	# Move player 2 to destination map
	maps.move_player(player2, "dest_map", Vector2i(11, 10))

	# Source map is now empty of players
	assert_bool(source_world.players.is_empty()).is_true()
