extends GdUnitTestSuite

const GRID_WIDTH: int = 30
const GRID_HEIGHT: int = 30
const TILE_SIZE: int = 64
const MAP_PIXEL_WIDTH: float = 1920.0
const MAP_PIXEL_HEIGHT: float = 1920.0
const HALF_VIEWPORT_WIDTH: float = 640.0
const HALF_VIEWPORT_HEIGHT: float = 360.0
const STEP_INTERVAL: float = 0.10

const P1_SPAWN: Vector2i = Vector2i(15, 15)
const P2_SPAWN: Vector2i = Vector2i(13, 15)
const NPC_SPAWN: Vector2i = Vector2i(15, 12)


func _tile_center(tile: Vector2i) -> Vector2:
	return Vector2(float(tile.x * TILE_SIZE) + 32.0, float(tile.y * TILE_SIZE) + 32.0)


func _world_to_exact_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(floori(world_pos.x / float(TILE_SIZE)), floori(world_pos.y / float(TILE_SIZE)))


func _assert_grid_aligned_and_in_bounds(actor: Node2D) -> Vector2i:
	var tile: Vector2i = _world_to_exact_tile(actor.global_position)
	assert_bool(tile.x >= 0 and tile.x < GRID_WIDTH).is_true()
	assert_bool(tile.y >= 0 and tile.y < GRID_HEIGHT).is_true()
	assert_vector(actor.global_position).is_equal(_tile_center(tile))
	return tile


func _assert_all_actor_invariants(p1: Node2D, p2: Node2D, npc: Node2D) -> Array[Vector2i]:
	var t1: Vector2i = _assert_grid_aligned_and_in_bounds(p1)
	var t2: Vector2i = _assert_grid_aligned_and_in_bounds(p2)
	var tn: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
	assert_bool(t1 != t2).is_true()
	assert_bool(t1 != tn).is_true()
	assert_bool(t2 != tn).is_true()
	assert_bool(tn.y == 12 and tn.x >= 12 and tn.x <= 18).is_true()
	var result: Array[Vector2i] = [t1, t2, tn]
	return result


func _assert_camera_invariants(selected_player: Node2D, camera: Camera2D) -> void:
	assert_vector(camera.zoom).is_equal(Vector2.ONE)
	var center: Vector2 = camera.get_screen_center_position()
	var left: float = center.x - HALF_VIEWPORT_WIDTH
	var right: float = center.x + HALF_VIEWPORT_WIDTH
	var top: float = center.y - HALF_VIEWPORT_HEIGHT
	var bottom: float = center.y + HALF_VIEWPORT_HEIGHT
	assert_bool(left >= -0.01 and right <= MAP_PIXEL_WIDTH + 0.01).is_true()
	assert_bool(top >= -0.01 and bottom <= MAP_PIXEL_HEIGHT + 0.01).is_true()
	var target_pos: Vector2 = selected_player.global_position
	var expected_x: float = clampf(target_pos.x, HALF_VIEWPORT_WIDTH, MAP_PIXEL_WIDTH - HALF_VIEWPORT_WIDTH)
	var expected_y: float = clampf(target_pos.y, HALF_VIEWPORT_HEIGHT, MAP_PIXEL_HEIGHT - HALF_VIEWPORT_HEIGHT)
	assert_float(center.x).is_equal_approx(expected_x, 0.5)
	assert_float(center.y).is_equal_approx(expected_y, 0.5)


func _click_world_position(main_node: Node2D, world_pos: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var viewport_pos: Vector2 = main_node.get_canvas_transform() * world_pos
	var press_event: InputEventMouseButton = InputEventMouseButton.new()
	press_event.button_index = button
	press_event.pressed = true
	press_event.position = viewport_pos
	main_node.get_viewport().push_input(press_event, true)
	var release_event: InputEventMouseButton = InputEventMouseButton.new()
	release_event.button_index = button
	release_event.pressed = false
	release_event.position = viewport_pos
	main_node.get_viewport().push_input(release_event, true)


func _click_tile(main_node: Node2D, tile: Vector2i, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	_click_world_position(main_node, _tile_center(tile), button)


func _press_key(main_node: Node2D, keycode: Key) -> void:
	var press_event: InputEventKey = InputEventKey.new()
	press_event.keycode = keycode
	press_event.physical_keycode = keycode
	press_event.pressed = true
	main_node.get_viewport().push_input(press_event, true)
	var release_event: InputEventKey = InputEventKey.new()
	release_event.keycode = keycode
	release_event.physical_keycode = keycode
	release_event.pressed = false
	main_node.get_viewport().push_input(release_event, true)


func _simulate_frames_checking_invariants(
	runner: GdUnitSceneRunner,
	selected_player: Node2D,
	p1: Node2D,
	p2: Node2D,
	npc: Node2D,
	camera: Camera2D,
	frames: int
) -> Array[Vector2i]:
	var prev_tiles: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	_assert_camera_invariants(selected_player, camera)
	var npc_history: Array[Vector2i] = [prev_tiles[2]]
	for frame_index: int in range(frames):
		await runner.simulate_frames(1)
		var curr_tiles: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(selected_player, camera)
		for idx: int in range(3):
			if curr_tiles[idx] != prev_tiles[idx]:
				var step_dist: int = absi(curr_tiles[idx].x - prev_tiles[idx].x) + absi(curr_tiles[idx].y - prev_tiles[idx].y)
				assert_int(step_dist).is_equal(1)
		if curr_tiles[2] != prev_tiles[2]:
			npc_history.append(curr_tiles[2])
		prev_tiles = curr_tiles
	return npc_history


func _await_actor_arrival(
	runner: GdUnitSceneRunner,
	actor: Node2D,
	selected_player: Node2D,
	p1: Node2D,
	p2: Node2D,
	npc: Node2D,
	camera: Camera2D,
	target_tile: Vector2i,
	max_frames: int
) -> Array[Vector2i]:
	var visited: Array[Vector2i] = []
	var prev_tiles: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	_assert_camera_invariants(selected_player, camera)
	var last_actor_tile: Vector2i = _assert_grid_aligned_and_in_bounds(actor)
	visited.append(last_actor_tile)
	for frame_index: int in range(max_frames):
		await runner.simulate_frames(1)
		var curr_tiles: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(selected_player, camera)
		for idx: int in range(3):
			if curr_tiles[idx] != prev_tiles[idx]:
				var step_dist: int = absi(curr_tiles[idx].x - prev_tiles[idx].x) + absi(curr_tiles[idx].y - prev_tiles[idx].y)
				assert_int(step_dist).is_equal(1)
		prev_tiles = curr_tiles
		var curr_actor_tile: Vector2i = _assert_grid_aligned_and_in_bounds(actor)
		if curr_actor_tile != last_actor_tile:
			visited.append(curr_actor_tile)
			last_actor_tile = curr_actor_tile
		if curr_actor_tile == target_tile:
			break
	assert_vector(last_actor_tile).is_equal(target_tile)
	return visited


func test_initial_spawns_idle_pause_and_initial_camera() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	assert_object(p1).is_not_null()
	assert_object(p2).is_not_null()
	assert_object(npc).is_not_null()
	assert_object(camera).is_not_null()
	var tiles: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	assert_vector(tiles[0]).is_equal(P1_SPAWN)
	assert_vector(tiles[1]).is_equal(P2_SPAWN)
	assert_vector(tiles[2]).is_equal(NPC_SPAWN)
	_assert_camera_invariants(p1, camera)
	assert_vector(camera.get_screen_center_position()).is_equal(_tile_center(P1_SPAWN))
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 30)
	var idle_tiles: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	assert_vector(idle_tiles[0]).is_equal(P1_SPAWN)
	assert_vector(idle_tiles[1]).is_equal(P2_SPAWN)
	assert_vector(idle_tiles[2]).is_equal(NPC_SPAWN)


func test_viewport_config_distinct_actor_colors_and_selection_transfer() -> void:
	var viewport_width: Variant = ProjectSettings.get_setting("display/window/size/viewport_width")
	var viewport_height: Variant = ProjectSettings.get_setting("display/window/size/viewport_height")
	var stretch_mode: Variant = ProjectSettings.get_setting("display/window/stretch/mode")
	var texture_filter: Variant = ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter")
	assert_bool(viewport_width == 1280).is_true()
	assert_bool(viewport_height == 720).is_true()
	assert_bool(stretch_mode == "canvas_items").is_true()
	assert_bool(texture_filter == 0).is_true()
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: ActorView = main_node.find_child("Player1", true, false) as ActorView
	var p2: ActorView = main_node.find_child("Player2", true, false) as ActorView
	var npc: ActorView = main_node.find_child("NPC", true, false) as ActorView
	assert_bool(p1.fill_color != p2.fill_color).is_true()
	assert_bool(p1.fill_color != npc.fill_color).is_true()
	assert_bool(p2.fill_color != npc.fill_color).is_true()
	assert_bool(p1.is_selected).is_true()
	assert_bool(p2.is_selected).is_false()
	assert_bool(npc.is_selected).is_false()
	_press_key(main_node, KEY_2)
	assert_bool(p1.is_selected).is_false()
	assert_bool(p2.is_selected).is_true()
	assert_bool(npc.is_selected).is_false()
	_press_key(main_node, KEY_1)
	assert_bool(p1.is_selected).is_true()
	assert_bool(p2.is_selected).is_false()
	assert_bool(npc.is_selected).is_false()


func test_player_1_move_step_timing_and_npc_patrol_bounce() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	var first_target: Vector2i = Vector2i(18, 13)
	var start_usec: int = Time.get_ticks_usec()
	_click_tile(main_node, first_target)
	var visited: Array[Vector2i] = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, first_target, 300)
	var elapsed_sec: float = float(Time.get_ticks_usec() - start_usec) / 1000000.0
	assert_int(visited.size() - 1).is_equal(5)
	assert_bool(elapsed_sec >= 5.0 * STEP_INTERVAL - 0.05).is_true()
	assert_bool(elapsed_sec <= 5.0 * STEP_INTERVAL + 0.28).is_true()
	var after_first: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	assert_vector(after_first[1]).is_equal(P2_SPAWN)
	assert_vector(after_first[2]).is_equal(Vector2i(14, 12))
	runner.set_time_factor(4.0)
	var second_target: Vector2i = Vector2i(18, 18)
	_click_tile(main_node, second_target)
	var second_visited: Array[Vector2i] = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, second_target, 400)
	assert_int(second_visited.size() - 1).is_equal(5)
	var after_second: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	assert_vector(after_second[2]).is_equal(Vector2i(17, 12))
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 20)
	var idle_after: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	assert_vector(idle_after[0]).is_equal(second_target)
	assert_vector(idle_after[2]).is_equal(Vector2i(17, 12))


func test_player_switching_camera_and_round_robin_order_and_timing() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	var p1_target: Vector2i = Vector2i(19, 15)
	var p2_target: Vector2i = Vector2i(13, 19)
	var start_usec: int = Time.get_ticks_usec()
	_click_tile(main_node, p1_target)
	_press_key(main_node, KEY_2)
	_assert_camera_invariants(p2, camera)
	_click_tile(main_node, p2_target)
	var prev_p1: Vector2i = P1_SPAWN
	var prev_p2: Vector2i = P2_SPAWN
	var prev_npc: Vector2i = NPC_SPAWN
	var p1_steps: int = 0
	var p2_steps: int = 0
	var npc_steps: int = 0
	for frame_index: int in range(400):
		await runner.simulate_frames(1)
		var curr: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p2, camera)
		if curr[0] != prev_p1:
			p1_steps += 1
			prev_p1 = curr[0]
		if curr[1] != prev_p2:
			p2_steps += 1
			prev_p2 = curr[1]
		if curr[2] != prev_npc:
			npc_steps += 1
			prev_npc = curr[2]
		assert_bool(p1_steps >= p2_steps and p1_steps - p2_steps <= 1).is_true()
		assert_bool(p2_steps >= npc_steps and p2_steps - npc_steps <= 1).is_true()
		if curr[0] == p1_target and curr[1] == p2_target:
			break
	var elapsed_sec: float = float(Time.get_ticks_usec() - start_usec) / 1000000.0
	assert_int(p1_steps).is_equal(4)
	assert_int(p2_steps).is_equal(4)
	assert_int(npc_steps).is_equal(4)
	assert_bool(elapsed_sec >= 8.0 * STEP_INTERVAL - 0.08).is_true()
	assert_bool(elapsed_sec <= 8.0 * STEP_INTERVAL + 0.28).is_true()
	_press_key(main_node, KEY_1)
	_assert_camera_invariants(p1, camera)
	assert_vector(camera.get_screen_center_position()).is_equal(_tile_center(p1_target))


func test_mid_walk_redirection_and_click_own_tile_to_stop() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	_click_tile(main_node, Vector2i(22, 15))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(17, 15), 200)
	var redirect_target: Vector2i = Vector2i(17, 19)
	_click_tile(main_node, redirect_target)
	var redirected_path: Array[Vector2i] = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, redirect_target, 200)
	assert_int(redirected_path.size() - 1).is_equal(4)
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 15)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(redirect_target)
	_click_tile(main_node, Vector2i(17, 25))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(17, 21), 200)
	_click_tile(main_node, Vector2i(17, 21))
	var npc_at_stop: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 25)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(17, 21))
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(npc_at_stop)


func test_player_2_cancel_and_both_cancel_never_trigger_phantom_npc_movement() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	_press_key(main_node, KEY_2)
	for attempt: int in range(3):
		_click_tile(main_node, Vector2i(13, 18))
		_click_tile(main_node, P2_SPAWN)
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 20)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(P2_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(NPC_SPAWN)
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(16, 15))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(13, 16))
	_press_key(main_node, KEY_1)
	_click_tile(main_node, P1_SPAWN)
	_press_key(main_node, KEY_2)
	_click_tile(main_node, P2_SPAWN)
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 20)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(P2_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(NPC_SPAWN)
	_click_tile(main_node, Vector2i(13, 25))
	await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, Vector2i(13, 18), 200)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(12, 12))
	_click_tile(main_node, Vector2i(13, 18))
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 25)
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(13, 18))
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(12, 12))
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(16, 15))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(13, 19))
	await _await_actor_arrival(runner, p1, p2, p1, p2, npc, camera, Vector2i(16, 15), 100)
	_click_tile(main_node, Vector2i(13, 18))
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 20)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(16, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(13, 18))
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(13, 12))


func test_routing_around_occupied_tiles_and_noop_clicks() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	_click_tile(main_node, P1_SPAWN)
	_click_tile(main_node, P2_SPAWN)
	_click_tile(main_node, NPC_SPAWN)
	_click_world_position(main_node, Vector2(-32.0, 32.0))
	_click_world_position(main_node, Vector2(MAP_PIXEL_WIDTH + 32.0, 32.0))
	_click_tile(main_node, Vector2i(16, 15), MOUSE_BUTTON_RIGHT)
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 20)
	var still_spawn: Array[Vector2i] = _assert_all_actor_invariants(p1, p2, npc)
	assert_vector(still_spawn[0]).is_equal(P1_SPAWN)
	assert_vector(still_spawn[1]).is_equal(P2_SPAWN)
	assert_vector(still_spawn[2]).is_equal(NPC_SPAWN)
	var around_target: Vector2i = Vector2i(11, 15)
	_click_tile(main_node, around_target)
	var first_leg: Array[Vector2i] = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(14, 15), 100)
	_click_tile(main_node, P2_SPAWN)
	var second_leg: Array[Vector2i] = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, around_target, 250)
	var total_detour_steps: int = (first_leg.size() - 1) + (second_leg.size() - 1)
	assert_int(total_detour_steps).is_equal(6)
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(P2_SPAWN)


func test_blocked_round_never_teleports_npc_two_tiles_in_one_frame() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	_click_tile(main_node, Vector2i(13, 14))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(13, 14), 200)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(12, 12))
	runner.set_time_factor(1.0)
	_click_tile(main_node, Vector2i(13, 11))
	var npc_history: Array[Vector2i] = await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 40)
	assert_bool(npc_history.has(Vector2i(13, 12))).is_true()
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(13, 13))
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))


func test_same_round_contention_head_on_swap_and_blocked_queue_clear() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	_click_tile(main_node, Vector2i(15, 16))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(15, 16), 120)
	_click_tile(main_node, Vector2i(15, 15))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(17, 15))
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 80)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(15, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(14, 15))
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(15, 16))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(15, 16), 120)
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 30)
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(14, 15))
	_click_tile(main_node, Vector2i(16, 15))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(16, 15), 120)
	_click_tile(main_node, Vector2i(15, 15))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(15, 15))
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 60)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(15, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(14, 15))
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(16, 15))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(16, 15), 120)
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(14, 16))
	await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, Vector2i(14, 16), 120)
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(12, 15))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(14, 15))
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 80)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(15, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(14, 15))
	_click_tile(main_node, Vector2i(14, 16))
	await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, Vector2i(14, 16), 120)
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 30)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(15, 15))
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(16, 15))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(16, 15), 120)
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(13, 15))
	await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, Vector2i(13, 15), 120)
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(14, 15))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(15, 15))
	await _simulate_frames_checking_invariants(runner, p2, p1, p2, npc, camera, 80)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(15, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(Vector2i(14, 15))


func test_npc_waits_when_blocked_and_resumes_same_direction() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	_click_tile(main_node, Vector2i(15, 13))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(15, 13), 120)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(13, 12))
	_click_tile(main_node, Vector2i(15, 12))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(15, 12), 120)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(12, 12))
	_press_key(main_node, KEY_2)
	_click_tile(main_node, Vector2i(15, 15))
	await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, Vector2i(15, 15), 150)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))
	_click_tile(main_node, Vector2i(15, 17))
	await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, Vector2i(15, 17), 150)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))
	_press_key(main_node, KEY_1)
	_click_tile(main_node, Vector2i(15, 13))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(15, 13), 120)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(15, 12))
	_click_tile(main_node, Vector2i(15, 14))
	await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, Vector2i(15, 14), 120)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(16, 12))


func test_camera_tracks_and_clamps_across_all_four_corners_and_player_switch() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	var p1_waypoints: Array[Vector2i] = [
		Vector2i(29, 15),
		Vector2i(29, 0),
		Vector2i(0, 0),
		Vector2i(0, 29),
		Vector2i(29, 29),
	]
	for waypoint: Vector2i in p1_waypoints:
		_click_tile(main_node, waypoint)
		await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, waypoint, 1200)
	_press_key(main_node, KEY_2)
	_assert_camera_invariants(p2, camera)
	var p2_waypoints: Array[Vector2i] = [
		Vector2i(0, 15),
		Vector2i(0, 0),
	]
	for waypoint: Vector2i in p2_waypoints:
		_click_tile(main_node, waypoint)
		await _await_actor_arrival(runner, p2, p2, p1, p2, npc, camera, waypoint, 800)
	_press_key(main_node, KEY_1)
	_assert_camera_invariants(p1, camera)
	assert_vector(camera.get_screen_center_position()).is_equal(Vector2(1280.0, 1560.0))
