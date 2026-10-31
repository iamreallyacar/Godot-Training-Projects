extends GdUnitTestSuite
# Checks that a new game starts correctly and that moves follow the rules
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/Controls#Controls
# Covers: Requirements/Turn Rules#What a Turn Costs


# Returns a move action in the given direction
func _move(direction: Vector2i) -> Dictionary:
	return {"type": "move", "direction": direction}


func test_new_game_is_one_wild_map() -> void:
	var world: GameWorld = GameWorld.new()
	assert_int(world.map.size).is_equal(50)


func test_player_starts_at_the_center_of_the_map() -> void:
	var world: GameWorld = GameWorld.new()
	assert_object(world.player.tile).is_equal(Vector2i(25, 25))


func test_player_can_step_in_all_eight_directions() -> void:
	var directions: Array[Vector2i] = [
		Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1),
		Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1),
	]
	for direction: Vector2i in directions:
		var world: GameWorld = GameWorld.new()
		world.apply_action(world.player, _move(direction))
		assert_object(world.player.tile).is_equal(Vector2i(25, 25) + direction)


func test_a_step_reports_the_new_tile() -> void:
	var world: GameWorld = GameWorld.new()
	var results: Array[Dictionary] = world.apply_action(world.player, _move(Vector2i(1, 0)))
	assert_int(results.size()).is_equal(1)
	assert_str(results[0]["type"]).is_equal("moved")
	assert_int(results[0]["id"]).is_equal(world.player.id)
	assert_object(results[0]["tile"]).is_equal(Vector2i(26, 25))


func test_each_map_edge_blocks_a_step_off_it() -> void:
	var cases: Array[Array] = [
		[Vector2i(0, 25), Vector2i(-1, 0)],
		[Vector2i(49, 25), Vector2i(1, 0)],
		[Vector2i(25, 0), Vector2i(0, -1)],
		[Vector2i(25, 49), Vector2i(0, 1)],
	]
	for edge_case: Array in cases:
		var world: GameWorld = GameWorld.new()
		var start: Vector2i = edge_case[0]
		var direction: Vector2i = edge_case[1]
		world.player.tile = start
		var results: Array[Dictionary] = world.apply_action(world.player, _move(direction))
		assert_array(results).is_empty()
		assert_object(world.player.tile).is_equal(start)


func test_diagonal_into_an_edge_is_blocked_without_sliding() -> void:
	var world: GameWorld = GameWorld.new()
	world.player.tile = Vector2i(25, 0)
	var results: Array[Dictionary] = world.apply_action(world.player, _move(Vector2i(1, -1)))
	assert_array(results).is_empty()
	assert_object(world.player.tile).is_equal(Vector2i(25, 0))


func test_a_move_onto_the_map_can_be_applied() -> void:
	var world: GameWorld = GameWorld.new()
	assert_bool(world.can_apply(world.player, _move(Vector2i(1, 0)))).is_true()


func test_a_move_off_the_map_cannot_be_applied() -> void:
	var world: GameWorld = GameWorld.new()
	world.player.tile = Vector2i(0, 25)
	assert_bool(world.can_apply(world.player, _move(Vector2i(-1, 0)))).is_false()
