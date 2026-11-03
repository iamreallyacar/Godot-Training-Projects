extends GdUnitTestSuite
# Checks that a new game starts correctly and that moves follow the rules
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/Controls#Controls
# Covers: Requirements/Turn Rules#What a Turn Costs


# Returns a move action in the given direction
func _move(direction: Vector2i) -> Dictionary:
	return {"type": "move", "direction": direction}


func test_the_map_a_new_game_starts_on_is_wild() -> void:
	var world: GameWorld = TestContent.world()
	assert_int(world.start_map().size).is_equal(50)


func test_ids_are_unique_across_every_map() -> void:
	var world: GameWorld = GameWorld.new()
	var first: GameMap = world.add_map("Field")
	var second: GameMap = world.add_map("Forest")
	var here: GameObject = GameObject.new()
	var there: GameObject = GameObject.new()
	world.place(here, first.id, Vector2i(0, 0))
	world.place(there, second.id, Vector2i(0, 0))
	assert_int(here.id).is_not_equal(there.id)
	assert_int(there.map_id).is_equal(second.id)


func test_a_map_id_is_never_given_out_again() -> void:
	var world: GameWorld = GameWorld.new()
	world.add_map("Field")
	world.add_map("Forest")
	world.next_map_id = 7
	assert_int(world.add_map("Field").id).is_equal(7)
	assert_int(world.next_map_id).is_equal(8)


func test_a_new_game_has_a_world_seed_apart_from_its_random_numbers() -> void:
	var world: GameWorld = TestContent.world()
	assert_int(world.world_seed).is_not_equal(world.rng.seed)
	var state: int = world.rng.state
	world.world_seed += 1
	assert_int(world.rng.state).is_equal(state)


func test_changing_maps_keeps_the_objects_id() -> void:
	var world: GameWorld = TestContent.world()
	var player: GameObject = world.player_in_slot(1)
	var id: int = player.id
	var second: GameMap = world.add_map("Forest")
	world.move(player, Place.on_map(second.id, Vector2i(2, 3), player.location))
	assert_int(player.id).is_equal(id)
	assert_object(player.tile).is_equal(Vector2i(2, 3))
	assert_array(second.objects).contains([player])
	assert_array(world.start_map().objects).not_contains([player])
	assert_int(player.location).is_equal(Location.Kind.STANDING)


func test_asking_for_a_map_that_does_not_exist_fails() -> void:
	var world: GameWorld = GameWorld.new()
	await assert_error(func() -> void: world.map_with_id(9)) \
		.is_runtime_error("Assertion failed: There is no map 9")


func test_asking_for_the_map_of_an_object_on_none_fails() -> void:
	var world: GameWorld = GameWorld.new()
	await assert_error(func() -> void: world.map_of(GameObject.new())) \
		.is_runtime_error("Assertion failed: Object 0 is on no map")


func test_player_starts_at_the_center_of_the_map() -> void:
	var world: GameWorld = TestContent.world()
	assert_object(world.player_in_slot(1).tile).is_equal(Vector2i(25, 25))


func test_player_can_step_in_all_eight_directions() -> void:
	var directions: Array[Vector2i] = [
		Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1),
		Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1),
	]
	for direction: Vector2i in directions:
		var world: GameWorld = TestContent.world()
		TestActions.apply(world, world.player_in_slot(1), _move(direction))
		assert_object(world.player_in_slot(1).tile).is_equal(Vector2i(25, 25) + direction)


func test_a_step_reports_the_new_tile() -> void:
	var world: GameWorld = TestContent.world()
	var results: Array[Dictionary] = TestActions.apply(world, world.player_in_slot(1), _move(Vector2i(1, 0)))
	assert_int(results.size()).is_equal(1)
	assert_str(results[0]["type"]).is_equal("moved")
	assert_int(results[0]["id"]).is_equal(world.player_in_slot(1).id)
	assert_object(results[0]["tile"]).is_equal(Vector2i(26, 25))


func test_each_map_edge_blocks_a_step_off_it() -> void:
	var cases: Array[Array] = [
		[Vector2i(0, 25), Vector2i(-1, 0)],
		[Vector2i(49, 25), Vector2i(1, 0)],
		[Vector2i(25, 0), Vector2i(0, -1)],
		[Vector2i(25, 49), Vector2i(0, 1)],
	]
	for edge_case: Array in cases:
		var world: GameWorld = TestContent.world()
		var start: Vector2i = edge_case[0]
		var direction: Vector2i = edge_case[1]
		world.move(world.player_in_slot(1), world.player_in_slot(1).place.at_tile(start))
		var results: Array[Dictionary] = TestActions.apply(world, world.player_in_slot(1), _move(direction))
		assert_array(results).is_empty()
		assert_object(world.player_in_slot(1).tile).is_equal(start)


func test_diagonal_into_an_edge_is_blocked_without_sliding() -> void:
	var world: GameWorld = TestContent.world()
	world.move(world.player_in_slot(1), world.player_in_slot(1).place.at_tile(Vector2i(25, 0)))
	var results: Array[Dictionary] = TestActions.apply(world, world.player_in_slot(1), _move(Vector2i(1, -1)))
	assert_array(results).is_empty()
	assert_object(world.player_in_slot(1).tile).is_equal(Vector2i(25, 0))


func test_a_move_onto_the_map_can_be_applied() -> void:
	var world: GameWorld = TestContent.world()
	assert_bool(TestActions.can_apply(world, world.player_in_slot(1), _move(Vector2i(1, 0)))).is_true()


func test_a_move_off_the_map_cannot_be_applied() -> void:
	var world: GameWorld = TestContent.world()
	world.move(world.player_in_slot(1), world.player_in_slot(1).place.at_tile(Vector2i(0, 25)))
	assert_bool(TestActions.can_apply(world, world.player_in_slot(1), _move(Vector2i(-1, 0)))).is_false()
