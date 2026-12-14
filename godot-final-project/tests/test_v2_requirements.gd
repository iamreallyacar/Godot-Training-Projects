extends GdUnitTestSuite

const GRID_WIDTH: int = 30
const GRID_HEIGHT: int = 30
const TILE_SIZE: int = 64
const MAP_PIXEL_WIDTH: float = 1920.0
const MAP_PIXEL_HEIGHT: float = 1920.0
const HALF_VIEWPORT_WIDTH: float = 640.0
const HALF_VIEWPORT_HEIGHT: float = 360.0
const STEP_INTERVAL: float = 0.20
const POS_EPSILON: float = 0.05

const P1_SPAWN: Vector2i = Vector2i(15, 15)
const P2_SPAWN: Vector2i = Vector2i(13, 15)
const NPC_SPAWN: Vector2i = Vector2i(15, 12)

var _next_port: int = 19100


func after_test() -> void:
	Engine.time_scale = 1.0


class PairHandle:
	extends RefCounted
	var container: Node
	var host_vp: SubViewport
	var client_vp: SubViewport
	var host_main: Node2D
	var client_main: Node2D
	var host_p1: ActorView
	var host_p2: ActorView
	var host_npc: ActorView
	var host_camera: Camera2D
	var host_label: Label
	var client_p1: ActorView
	var client_p2: ActorView
	var client_npc: ActorView
	var client_camera: Camera2D
	var client_label: Label


func _alloc_port() -> int:
	var assigned: int = _next_port
	_next_port += 1
	return assigned


func _tile_center(tile: Vector2i) -> Vector2:
	return Vector2(float(tile.x * TILE_SIZE) + 32.0, float(tile.y * TILE_SIZE) + 32.0)


func _world_to_exact_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(floori(world_pos.x / float(TILE_SIZE)), floori(world_pos.y / float(TILE_SIZE)))


func _is_on_tile_center_axis(coord: float) -> bool:
	var offset: float = fposmod(coord - 32.0, float(TILE_SIZE))
	return offset <= POS_EPSILON or float(TILE_SIZE) - offset <= POS_EPSILON


func _is_actor_at_rest(actor: Node2D) -> bool:
	var tile: Vector2i = _world_to_exact_tile(actor.global_position)
	return actor.global_position == _tile_center(tile)


func _assert_grid_aligned_and_in_bounds(actor: Node2D) -> Vector2i:
	var tile: Vector2i = _world_to_exact_tile(actor.global_position)
	assert_bool(tile.x >= 0 and tile.x < GRID_WIDTH).is_true()
	assert_bool(tile.y >= 0 and tile.y < GRID_HEIGHT).is_true()
	assert_vector(actor.global_position).is_equal(_tile_center(tile))
	return tile


func _assert_player_visual_invariants(player: Node2D) -> void:
	var pos: Vector2 = player.global_position
	assert_bool(pos.x >= 32.0 - POS_EPSILON and pos.x <= MAP_PIXEL_WIDTH - 32.0 + POS_EPSILON).is_true()
	assert_bool(pos.y >= 32.0 - POS_EPSILON and pos.y <= MAP_PIXEL_HEIGHT - 32.0 + POS_EPSILON).is_true()
	var x_aligned: bool = _is_on_tile_center_axis(pos.x)
	var y_aligned: bool = _is_on_tile_center_axis(pos.y)
	assert_bool(x_aligned or y_aligned).is_true()


func _assert_frame_actor_invariants(p1: Node2D, p2: Node2D, npc: Node2D) -> void:
	_assert_player_visual_invariants(p1)
	_assert_player_visual_invariants(p2)
	var npc_tile: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
	assert_bool(npc_tile.y == 12 and npc_tile.x >= 12 and npc_tile.x <= 18).is_true()
	var p1_resting: bool = _is_actor_at_rest(p1)
	var p2_resting: bool = _is_actor_at_rest(p2)
	assert_bool(p1_resting or p2_resting).is_true()
	if p1_resting and p2_resting:
		var t1: Vector2i = _assert_grid_aligned_and_in_bounds(p1)
		var t2: Vector2i = _assert_grid_aligned_and_in_bounds(p2)
		assert_bool(t1 != t2).is_true()
		assert_bool(t1 != npc_tile).is_true()
		assert_bool(t2 != npc_tile).is_true()
	elif p1_resting:
		var t1: Vector2i = _assert_grid_aligned_and_in_bounds(p1)
		assert_bool(t1 != npc_tile).is_true()
	else:
		var t2: Vector2i = _assert_grid_aligned_and_in_bounds(p2)
		assert_bool(t2 != npc_tile).is_true()


func _assert_all_at_rest_invariants(p1: Node2D, p2: Node2D, npc: Node2D) -> Array[Vector2i]:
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


func _spawn_connected_pair() -> PairHandle:
	var pair: PairHandle = PairHandle.new()
	pair.container = Node.new()
	get_tree().root.add_child(pair.container)
	var port: int = _alloc_port()
	var packed_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene

	pair.host_vp = SubViewport.new()
	pair.host_vp.name = "HostViewport"
	pair.host_vp.size = Vector2i(1280, 720)
	pair.host_vp.handle_input_locally = true
	pair.host_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	pair.container.add_child(pair.host_vp)
	var host_mp: SceneMultiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(host_mp, pair.host_vp.get_path())
	pair.host_main = packed_scene.instantiate() as Node2D
	var host_session: MultiplayerSession = pair.host_main.find_child("MultiplayerSession", true, false) as MultiplayerSession
	host_session.port = port
	pair.host_vp.add_child(pair.host_main)

	pair.client_vp = SubViewport.new()
	pair.client_vp.name = "ClientViewport"
	pair.client_vp.size = Vector2i(1280, 720)
	pair.client_vp.handle_input_locally = true
	pair.client_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	pair.container.add_child(pair.client_vp)
	var client_mp: SceneMultiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(client_mp, pair.client_vp.get_path())
	pair.client_main = packed_scene.instantiate() as Node2D
	var client_session: MultiplayerSession = pair.client_main.find_child("MultiplayerSession", true, false) as MultiplayerSession
	client_session.port = port
	pair.client_vp.add_child(pair.client_main)

	pair.host_p1 = pair.host_main.find_child("Player1", true, false) as ActorView
	pair.host_p2 = pair.host_main.find_child("Player2", true, false) as ActorView
	pair.host_npc = pair.host_main.find_child("NPC", true, false) as ActorView
	pair.host_camera = pair.host_main.find_child("Camera2D", true, false) as Camera2D
	pair.host_label = pair.host_main.find_child("StatusLabel", true, false) as Label

	pair.client_p1 = pair.client_main.find_child("Player1", true, false) as ActorView
	pair.client_p2 = pair.client_main.find_child("Player2", true, false) as ActorView
	pair.client_npc = pair.client_main.find_child("NPC", true, false) as ActorView
	pair.client_camera = pair.client_main.find_child("Camera2D", true, false) as Camera2D
	pair.client_label = pair.client_main.find_child("StatusLabel", true, false) as Label

	for i: int in range(120):
		if pair.client_label.text == "Player 2 (Client)":
			break
		await get_tree().process_frame
	assert_str(pair.host_label.text).is_equal("Player 1 (Host)")
	assert_str(pair.client_label.text).is_equal("Player 2 (Client)")
	return pair


func _cleanup_pair(pair: PairHandle) -> void:
	get_tree().set_multiplayer(null, pair.host_vp.get_path())
	get_tree().set_multiplayer(null, pair.client_vp.get_path())
	pair.container.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _pump_network_frames(frames: int = 4) -> void:
	for i: int in range(frames):
		await get_tree().process_frame


func _assert_pair_converged_at_rest(pair: PairHandle) -> Array[Vector2i]:
	var host_tiles: Array[Vector2i] = _assert_all_at_rest_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
	var client_tiles: Array[Vector2i] = _assert_all_at_rest_invariants(pair.client_p1, pair.client_p2, pair.client_npc)
	assert_vector(client_tiles[0]).is_equal(host_tiles[0])
	assert_vector(client_tiles[1]).is_equal(host_tiles[1])
	assert_vector(client_tiles[2]).is_equal(host_tiles[2])
	return host_tiles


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


func _step_fixed_duration(
	main_node: Node2D,
	selected_player: Node2D,
	p1: Node2D,
	p2: Node2D,
	npc: Node2D,
	camera: Camera2D,
	dt: float,
	duration: float
) -> void:
	var steps: int = roundi(duration / dt)
	for step_index: int in range(steps):
		main_node._process(dt)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(selected_player, camera)


func _step_pair_fixed_duration(pair: PairHandle, dt: float, duration: float) -> void:
	var steps: int = roundi(duration / dt)
	for step_index: int in range(steps):
		pair.host_main._process(dt)
		pair.client_main._process(dt)
		_assert_frame_actor_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
		_assert_camera_invariants(pair.host_p1, pair.host_camera)
		_assert_frame_actor_invariants(pair.client_p1, pair.client_p2, pair.client_npc)
		_assert_camera_invariants(pair.client_p2, pair.client_camera)
		if (step_index + 1) % 5 == 0:
			await _pump_network_frames(2)
	await _pump_network_frames(4)


func _simulate_frames_checking_invariants(
	runner: GdUnitSceneRunner,
	selected_player: Node2D,
	p1: Node2D,
	p2: Node2D,
	npc: Node2D,
	camera: Camera2D,
	frames: int
) -> Array[Vector2i]:
	_assert_frame_actor_invariants(p1, p2, npc)
	_assert_camera_invariants(selected_player, camera)
	var prev_npc: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
	var npc_history: Array[Vector2i] = [prev_npc]
	for frame_index: int in range(frames):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(selected_player, camera)
		var curr_npc: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
		if curr_npc != prev_npc:
			npc_history.append(curr_npc)
			prev_npc = curr_npc
	return npc_history


func _simulate_pair_frames(pair: PairHandle, frames: int) -> void:
	for frame_index: int in range(frames):
		await get_tree().process_frame
		_assert_frame_actor_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
		_assert_camera_invariants(pair.host_p1, pair.host_camera)
		_assert_frame_actor_invariants(pair.client_p1, pair.client_p2, pair.client_npc)
		_assert_camera_invariants(pair.client_p2, pair.client_camera)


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
) -> Dictionary:
	_assert_frame_actor_invariants(p1, p2, npc)
	_assert_camera_invariants(selected_player, camera)
	var main_node: Node2D = runner.scene() as Node2D
	var visited: Array[Vector2i] = [_world_to_exact_tile(actor.global_position)]
	var last_tile: Vector2i = visited[0]
	var prev_npc: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
	var target_center: Vector2 = _tile_center(target_tile)
	var elapsed_sec: float = 0.0
	for frame_index: int in range(max_frames):
		await runner.simulate_frames(1)
		elapsed_sec += main_node.get_process_delta_time()
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(selected_player, camera)
		var curr_npc: Vector2i = _assert_grid_aligned_and_in_bounds(npc)
		if curr_npc != prev_npc:
			var npc_dist: int = absi(curr_npc.x - prev_npc.x) + absi(curr_npc.y - prev_npc.y)
			assert_int(npc_dist).is_equal(1)
			prev_npc = curr_npc
		var curr_tile: Vector2i = _world_to_exact_tile(actor.global_position)
		if curr_tile != last_tile:
			var step_dist: int = absi(curr_tile.x - last_tile.x) + absi(curr_tile.y - last_tile.y)
			assert_int(step_dist).is_equal(1)
			visited.append(curr_tile)
			last_tile = curr_tile
		if actor.global_position == target_center:
			break
	assert_vector(actor.global_position).is_equal(target_center)
	return {
		"visited": visited,
		"elapsed_sec": elapsed_sec,
	}


func _await_pair_actor_arrival(
	pair: PairHandle,
	host_actor: Node2D,
	client_actor: Node2D,
	target_tile: Vector2i,
	max_frames: int
) -> void:
	var target_center: Vector2 = _tile_center(target_tile)
	for frame_index: int in range(max_frames):
		await get_tree().process_frame
		_assert_frame_actor_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
		_assert_camera_invariants(pair.host_p1, pair.host_camera)
		_assert_frame_actor_invariants(pair.client_p1, pair.client_p2, pair.client_npc)
		_assert_camera_invariants(pair.client_p2, pair.client_camera)
		if (
			host_actor.global_position == target_center
			and client_actor.global_position == target_center
			and pair.host_npc.global_position == pair.client_npc.global_position
		):
			break
	assert_vector(host_actor.global_position).is_equal(target_center)
	assert_vector(client_actor.global_position).is_equal(target_center)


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
	var tiles: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(tiles[0]).is_equal(P1_SPAWN)
	assert_vector(tiles[1]).is_equal(P2_SPAWN)
	assert_vector(tiles[2]).is_equal(NPC_SPAWN)
	_assert_camera_invariants(p1, camera)
	assert_vector(camera.get_screen_center_position()).is_equal(_tile_center(P1_SPAWN))
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 30)
	var idle_tiles: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(idle_tiles[0]).is_equal(P1_SPAWN)
	assert_vector(idle_tiles[1]).is_equal(P2_SPAWN)
	assert_vector(idle_tiles[2]).is_equal(NPC_SPAWN)


func test_viewport_config_distinct_actor_colors_and_per_window_selection() -> void:
	var viewport_width: Variant = ProjectSettings.get_setting("display/window/size/viewport_width")
	var viewport_height: Variant = ProjectSettings.get_setting("display/window/size/viewport_height")
	var stretch_mode: Variant = ProjectSettings.get_setting("display/window/stretch/mode")
	var texture_filter: Variant = ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter")
	assert_bool(viewport_width == 1280).is_true()
	assert_bool(viewport_height == 720).is_true()
	assert_bool(stretch_mode == "canvas_items").is_true()
	assert_bool(texture_filter == 0).is_true()
	var pair: PairHandle = await _spawn_connected_pair()
	assert_bool(pair.host_p1.fill_color != pair.host_p2.fill_color).is_true()
	assert_bool(pair.host_p1.fill_color != pair.host_npc.fill_color).is_true()
	assert_bool(pair.host_p2.fill_color != pair.host_npc.fill_color).is_true()
	assert_bool(pair.host_p1.is_selected).is_true()
	assert_bool(pair.host_p2.is_selected).is_false()
	assert_bool(pair.host_npc.is_selected).is_false()
	assert_bool(pair.client_p1.is_selected).is_false()
	assert_bool(pair.client_p2.is_selected).is_true()
	assert_bool(pair.client_npc.is_selected).is_false()
	_press_key(pair.host_main, KEY_2)
	_press_key(pair.client_main, KEY_1)
	assert_bool(pair.host_p1.is_selected).is_true()
	assert_bool(pair.host_p2.is_selected).is_false()
	assert_bool(pair.client_p1.is_selected).is_false()
	assert_bool(pair.client_p2.is_selected).is_true()
	await _cleanup_pair(pair)


func test_linear_slide_constant_speed_anti_easing_and_exact_60fps_landing() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	main_node.set_process(false)
	var start_pos: Vector2 = _tile_center(P1_SPAWN)
	var first_tile: Vector2i = Vector2i(16, 15)
	var second_tile: Vector2i = Vector2i(17, 15)
	var first_pos: Vector2 = _tile_center(first_tile)
	var second_pos: Vector2 = _tile_center(second_tile)
	var dt_60: float = 1.0 / 60.0
	_click_tile(main_node, second_tile)
	assert_vector(p1.global_position).is_equal(start_pos)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(NPC_SPAWN)
	var prev_x: float = start_pos.x
	var saw_early_quarter: bool = false
	var saw_late_quarter: bool = false
	for frame_idx: int in range(1, 13):
		main_node._process(dt_60)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		var curr_pos: Vector2 = p1.global_position
		assert_float(curr_pos.y).is_equal_approx(start_pos.y, 0.001)
		assert_bool(curr_pos.x >= prev_x).is_true()
		assert_bool(curr_pos.x <= first_pos.x).is_true()
		var expected_progress: float = float(frame_idx) / 12.0
		var measured_progress: float = (curr_pos.x - start_pos.x) / float(TILE_SIZE)
		assert_float(measured_progress).is_equal_approx(expected_progress, 0.005)
		if frame_idx < 12:
			assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(NPC_SPAWN)
			if expected_progress >= 0.20 and expected_progress <= 0.35:
				saw_early_quarter = true
			if expected_progress >= 0.65 and expected_progress <= 0.85:
				saw_late_quarter = true
		prev_x = curr_pos.x
	assert_bool(saw_early_quarter).is_true()
	assert_bool(saw_late_quarter).is_true()
	assert_vector(p1.global_position).is_equal(first_pos)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))
	for frame_idx: int in range(1, 13):
		main_node._process(dt_60)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		var expected_progress: float = float(frame_idx) / 12.0
		var measured_progress: float = (p1.global_position.x - first_pos.x) / float(TILE_SIZE)
		assert_float(measured_progress).is_equal_approx(expected_progress, 0.005)
		if frame_idx < 12:
			assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))
	assert_vector(p1.global_position).is_equal(second_pos)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(13, 12))


func test_camera_mid_slide_tracks_assigned_player_independently_per_window() -> void:
	var pair: PairHandle = await _spawn_connected_pair()
	var start_x: float = _tile_center(P1_SPAWN).x
	var next_x: float = _tile_center(Vector2i(16, 15)).x
	_click_tile(pair.host_main, Vector2i(18, 15))
	var reached_p1_mid_slide: bool = false
	for frame_index: int in range(60):
		await get_tree().process_frame
		_assert_frame_actor_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
		_assert_camera_invariants(pair.host_p1, pair.host_camera)
		_assert_camera_invariants(pair.client_p2, pair.client_camera)
		if pair.host_p1.global_position.x > start_x + 12.0 and pair.host_p1.global_position.x < next_x - 12.0:
			reached_p1_mid_slide = true
			break
	assert_bool(reached_p1_mid_slide).is_true()
	var mid_slide_pos: Vector2 = pair.host_p1.global_position
	_press_key(pair.host_main, KEY_2)
	_press_key(pair.client_main, KEY_1)
	assert_float(pair.host_camera.get_screen_center_position().x).is_equal_approx(mid_slide_pos.x, 0.5)
	assert_vector(pair.client_camera.get_screen_center_position()).is_equal(_tile_center(P2_SPAWN))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(18, 15), 250)

	var p2_start_y: float = _tile_center(P2_SPAWN).y
	var p2_next_y: float = _tile_center(Vector2i(13, 16)).y
	_click_tile(pair.client_main, Vector2i(13, 18))
	var reached_p2_mid_slide: bool = false
	for frame_index: int in range(80):
		await get_tree().process_frame
		_assert_frame_actor_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
		_assert_camera_invariants(pair.host_p1, pair.host_camera)
		_assert_camera_invariants(pair.client_p2, pair.client_camera)
		if pair.client_p2.global_position.y > p2_start_y + 12.0 and pair.client_p2.global_position.y < p2_next_y - 12.0:
			reached_p2_mid_slide = true
			break
	assert_bool(reached_p2_mid_slide).is_true()
	assert_vector(pair.host_camera.get_screen_center_position()).is_equal(_tile_center(Vector2i(18, 15)))
	await _await_pair_actor_arrival(pair, pair.host_p2, pair.client_p2, Vector2i(13, 18), 250)
	await _assert_pair_converged_at_rest(pair)
	await _cleanup_pair(pair)


func test_player_1_move_step_timing_and_npc_patrol_bounce() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	var first_target: Vector2i = Vector2i(18, 13)
	_click_tile(main_node, first_target)
	var first_result: Dictionary = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, first_target, 400)
	var visited: Array[Vector2i] = first_result["visited"]
	var elapsed_sec: float = first_result["elapsed_sec"]
	assert_int(visited.size() - 1).is_equal(5)
	assert_bool(elapsed_sec >= 5.0 * STEP_INTERVAL - 0.005).is_true()
	assert_bool(elapsed_sec <= 5.0 * STEP_INTERVAL + 0.08).is_true()
	var after_first: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(after_first[1]).is_equal(P2_SPAWN)
	assert_vector(after_first[2]).is_equal(Vector2i(14, 12))
	runner.set_time_factor(4.0)
	var second_target: Vector2i = Vector2i(18, 18)
	_click_tile(main_node, second_target)
	var second_result: Dictionary = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, second_target, 400)
	var second_visited: Array[Vector2i] = second_result["visited"]
	assert_int(second_visited.size() - 1).is_equal(5)
	var after_second: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(after_second[2]).is_equal(Vector2i(17, 12))
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 20)
	var idle_after: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(idle_after[0]).is_equal(second_target)
	assert_vector(idle_after[2]).is_equal(Vector2i(17, 12))


func test_two_window_camera_and_round_robin_order_and_timing() -> void:
	var pair: PairHandle = await _spawn_connected_pair()
	var p1_target: Vector2i = Vector2i(18, 15)
	var p2_target: Vector2i = Vector2i(13, 18)
	_click_tile(pair.host_main, p1_target)
	_click_tile(pair.client_main, p2_target)
	var prev_p1_tile: Vector2i = P1_SPAWN
	var prev_p2_tile: Vector2i = P2_SPAWN
	var prev_npc_tile: Vector2i = NPC_SPAWN
	var p1_steps: int = 0
	var p2_steps: int = 0
	var npc_steps: int = 0
	var p2_mid_slide_frames: int = 0
	var elapsed_sec: float = 0.0
	for frame_index: int in range(500):
		await get_tree().process_frame
		elapsed_sec += pair.host_main.get_process_delta_time()
		_assert_frame_actor_invariants(pair.host_p1, pair.host_p2, pair.host_npc)
		_assert_camera_invariants(pair.host_p1, pair.host_camera)
		_assert_frame_actor_invariants(pair.client_p1, pair.client_p2, pair.client_npc)
		_assert_camera_invariants(pair.client_p2, pair.client_camera)
		if not _is_actor_at_rest(pair.client_p2):
			p2_mid_slide_frames += 1
		var p1_curr: Vector2i = _world_to_exact_tile(pair.host_p1.global_position)
		if p1_curr != prev_p1_tile:
			p1_steps += 1
			prev_p1_tile = p1_curr
		var p2_curr: Vector2i = _world_to_exact_tile(pair.host_p2.global_position)
		if p2_curr != prev_p2_tile:
			p2_steps += 1
			prev_p2_tile = p2_curr
		var npc_curr: Vector2i = _assert_grid_aligned_and_in_bounds(pair.host_npc)
		if npc_curr != prev_npc_tile:
			npc_steps += 1
			prev_npc_tile = npc_curr
		assert_bool(p1_steps >= p2_steps and p1_steps - p2_steps <= 1).is_true()
		assert_bool(p2_steps >= npc_steps and p2_steps - npc_steps <= 1).is_true()
		if (
			pair.host_p1.global_position == _tile_center(p1_target)
			and pair.host_p2.global_position == _tile_center(p2_target)
			and pair.client_p1.global_position == _tile_center(p1_target)
			and pair.client_p2.global_position == _tile_center(p2_target)
		):
			break
	assert_int(p1_steps).is_equal(3)
	assert_int(p2_steps).is_equal(3)
	assert_int(npc_steps).is_equal(3)
	assert_int(p2_mid_slide_frames).is_greater_equal(3)
	assert_bool(elapsed_sec >= 6.0 * STEP_INTERVAL - 0.005).is_true()
	assert_bool(elapsed_sec <= 6.0 * STEP_INTERVAL + 0.15).is_true()
	_assert_pair_converged_at_rest(pair)
	assert_vector(pair.host_camera.get_screen_center_position()).is_equal(_tile_center(p1_target))
	assert_vector(pair.client_camera.get_screen_center_position()).is_equal(_tile_center(p2_target))
	await _cleanup_pair(pair)


func test_mid_walk_redirection_finishes_slide_without_snap_back() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	var start_pos: Vector2 = _tile_center(P1_SPAWN)
	var committed_tile: Vector2i = Vector2i(16, 15)
	var committed_pos: Vector2 = _tile_center(committed_tile)
	_click_tile(main_node, Vector2i(20, 15))
	var reached_mid_slide: bool = false
	for frame_index: int in range(60):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		if p1.global_position.x > start_pos.x + 12.0 and p1.global_position.x < committed_pos.x - 12.0:
			reached_mid_slide = true
			break
	assert_bool(reached_mid_slide).is_true()
	var pos_at_click: Vector2 = p1.global_position
	var redirect_target: Vector2i = Vector2i(16, 19)
	_click_tile(main_node, redirect_target)
	assert_vector(p1.global_position).is_equal(pos_at_click)
	var prev_x: float = pos_at_click.x
	var landed_on_committed: bool = false
	for frame_index: int in range(80):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		assert_bool(p1.global_position.x >= prev_x - 0.001).is_true()
		assert_bool(p1.global_position.x <= committed_pos.x + 0.001).is_true()
		prev_x = p1.global_position.x
		if p1.global_position.x == committed_pos.x:
			landed_on_committed = true
			break
	assert_bool(landed_on_committed).is_true()
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))
	runner.set_time_factor(4.0)
	var redirect_result: Dictionary = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, redirect_target, 200)
	var redirected_visited: Array[Vector2i] = redirect_result["visited"]
	assert_int(redirected_visited.size() - 1).is_equal(4)
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 15)
	var rest_tiles: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(rest_tiles[0]).is_equal(redirect_target)


func test_click_committed_tile_stops_on_arrival_and_click_leaving_tile_queues_return() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	var start_pos: Vector2 = _tile_center(P1_SPAWN)
	var committed_tile: Vector2i = Vector2i(16, 15)
	var committed_pos: Vector2 = _tile_center(committed_tile)
	_click_tile(main_node, Vector2i(20, 15))
	var reached_mid_slide: bool = false
	for frame_index: int in range(60):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		if p1.global_position.x > start_pos.x + 12.0 and p1.global_position.x < committed_pos.x - 12.0:
			reached_mid_slide = true
			break
	assert_bool(reached_mid_slide).is_true()
	var pos_before_stop_click: Vector2 = p1.global_position
	_click_tile(main_node, committed_tile)
	assert_vector(p1.global_position).is_equal(pos_before_stop_click)
	var prev_x: float = pos_before_stop_click.x
	for frame_index: int in range(80):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		assert_bool(p1.global_position.x >= prev_x - 0.001).is_true()
		assert_bool(p1.global_position.x <= committed_pos.x + 0.001).is_true()
		prev_x = p1.global_position.x
		if p1.global_position == committed_pos:
			break
	assert_vector(p1.global_position).is_equal(committed_pos)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(14, 12))
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 25)
	var stopped_tiles: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(stopped_tiles[0]).is_equal(committed_tile)
	assert_vector(stopped_tiles[2]).is_equal(Vector2i(14, 12))
	var leaving_tile: Vector2i = committed_tile
	var next_committed_tile: Vector2i = Vector2i(17, 15)
	var leaving_pos: Vector2 = _tile_center(leaving_tile)
	var next_committed_pos: Vector2 = _tile_center(next_committed_tile)
	_click_tile(main_node, Vector2i(21, 15))
	var reached_second_mid_slide: bool = false
	for frame_index: int in range(60):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		if p1.global_position.x > leaving_pos.x + 12.0 and p1.global_position.x < next_committed_pos.x - 12.0:
			reached_second_mid_slide = true
			break
	assert_bool(reached_second_mid_slide).is_true()
	var pos_before_return_click: Vector2 = p1.global_position
	_click_tile(main_node, leaving_tile)
	assert_vector(p1.global_position).is_equal(pos_before_return_click)
	var prev_forward_x: float = pos_before_return_click.x
	var reached_next_committed: bool = false
	for frame_index: int in range(80):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		if _assert_grid_aligned_and_in_bounds(npc) == Vector2i(13, 12):
			reached_next_committed = true
			break
		assert_bool(p1.global_position.x >= prev_forward_x - 0.001).is_true()
		prev_forward_x = p1.global_position.x
	assert_bool(reached_next_committed).is_true()
	for frame_index: int in range(80):
		await runner.simulate_frames(1)
		_assert_frame_actor_invariants(p1, p2, npc)
		_assert_camera_invariants(p1, camera)
		if p1.global_position == leaving_pos:
			break
	assert_vector(p1.global_position).is_equal(leaving_pos)
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(12, 12))
	await _simulate_frames_checking_invariants(runner, p1, p1, p2, npc, camera, 20)
	var after_return: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(after_return[0]).is_equal(leaving_tile)
	assert_vector(after_return[2]).is_equal(Vector2i(12, 12))


func test_player_2_mid_slide_redirect_stop_return_and_cross_player_mid_slide_commands() -> void:
	var pair: PairHandle = await _spawn_connected_pair()
	pair.host_main.set_process(false)
	pair.client_main.set_process(false)
	var dt: float = 0.02
	_click_tile(pair.client_main, Vector2i(13, 19))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.10)
	var mid_p2_pos: Vector2 = pair.host_p2.global_position
	assert_float(mid_p2_pos.y).is_equal_approx(_tile_center(P2_SPAWN).y + 32.0, 0.5)
	_click_tile(pair.client_main, Vector2i(11, 16))
	await _pump_network_frames(4)
	assert_vector(pair.host_p2.global_position).is_equal(mid_p2_pos)
	await _step_pair_fixed_duration(pair, dt, 0.10)
	assert_vector(pair.host_p2.global_position).is_equal(_tile_center(Vector2i(13, 16)))
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_npc)).is_equal(Vector2i(14, 12))
	await _step_pair_fixed_duration(pair, dt, 0.10)
	assert_float(pair.host_p2.global_position.x).is_equal_approx(_tile_center(Vector2i(13, 16)).x - 32.0, 0.5)
	_click_tile(pair.client_main, Vector2i(12, 16))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.30)
	var after_p2_stop: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(after_p2_stop[1]).is_equal(Vector2i(12, 16))
	assert_vector(after_p2_stop[2]).is_equal(Vector2i(13, 12))
	_click_tile(pair.client_main, Vector2i(10, 16))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.10)
	_click_tile(pair.client_main, Vector2i(12, 16))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.10)
	assert_vector(pair.host_p2.global_position).is_equal(_tile_center(Vector2i(11, 16)))
	await _step_pair_fixed_duration(pair, dt, 0.30)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_p2)).is_equal(Vector2i(12, 16))
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.client_p2)).is_equal(Vector2i(12, 16))
	_click_tile(pair.host_main, Vector2i(16, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.10)
	_click_tile(pair.client_main, Vector2i(16, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.20)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_p1)).is_equal(Vector2i(16, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_p2)).is_equal(Vector2i(12, 16))
	_click_tile(pair.host_main, Vector2i(15, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.10)
	_click_tile(pair.client_main, Vector2i(16, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 1.40)
	var after_cross: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(after_cross[0]).is_equal(Vector2i(15, 15))
	assert_vector(after_cross[1]).is_equal(Vector2i(16, 15))
	await _cleanup_pair(pair)


func test_routing_around_occupied_tiles_and_noop_clicks_including_mid_slide() -> void:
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
	var still_spawn: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(still_spawn[0]).is_equal(P1_SPAWN)
	assert_vector(still_spawn[1]).is_equal(P2_SPAWN)
	assert_vector(still_spawn[2]).is_equal(NPC_SPAWN)
	var around_target: Vector2i = Vector2i(11, 15)
	_click_tile(main_node, around_target)
	await runner.simulate_frames(2)
	_click_tile(main_node, P2_SPAWN)
	_click_tile(main_node, Vector2i(18, 15), MOUSE_BUTTON_RIGHT)
	_click_world_position(main_node, Vector2(-64.0, 992.0))
	_click_world_position(main_node, Vector2(MAP_PIXEL_WIDTH + 64.0, 992.0))
	var detour_result: Dictionary = await _await_actor_arrival(runner, p1, p1, p1, p2, npc, camera, around_target, 300)
	var detour_visited: Array[Vector2i] = detour_result["visited"]
	assert_int(detour_visited.size() - 1).is_equal(6)
	assert_vector(_assert_grid_aligned_and_in_bounds(p2)).is_equal(P2_SPAWN)


func _run_npc_block_scenario_at_dt(dt: float, follow_up_click: Vector2i) -> Array[Vector2i]:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var p2: Node2D = main_node.find_child("Player2", true, false) as Node2D
	var npc: Node2D = main_node.find_child("NPC", true, false) as Node2D
	var camera: Camera2D = main_node.find_child("Camera2D", true, false) as Camera2D
	main_node.set_process(false)
	_click_tile(main_node, Vector2i(13, 14))
	_step_fixed_duration(main_node, p1, p1, p2, npc, camera, dt, 0.80)
	assert_vector(_assert_grid_aligned_and_in_bounds(p1)).is_equal(Vector2i(13, 14))
	assert_vector(_assert_grid_aligned_and_in_bounds(npc)).is_equal(Vector2i(12, 12))
	_click_tile(main_node, Vector2i(13, 11))
	_step_fixed_duration(main_node, p1, p1, p2, npc, camera, dt, 0.20)
	var at_block_instant: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	assert_vector(at_block_instant[0]).is_equal(Vector2i(13, 13))
	assert_vector(at_block_instant[2]).is_equal(Vector2i(14, 12))
	_step_fixed_duration(main_node, p1, p1, p2, npc, camera, dt, 0.01 if dt <= 0.01 else dt)
	_click_tile(main_node, follow_up_click)
	_step_fixed_duration(main_node, p1, p1, p2, npc, camera, dt, 0.60)
	var result: Array[Vector2i] = _assert_all_at_rest_invariants(p1, p2, npc)
	main_node.queue_free()
	await runner.simulate_frames(1)
	return result


func _run_head_on_swap_scenario_at_dt(dt: float) -> Array[Vector2i]:
	var pair: PairHandle = await _spawn_connected_pair()
	pair.host_main.set_process(false)
	pair.client_main.set_process(false)
	_click_tile(pair.host_main, Vector2i(17, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.60)
	_click_tile(pair.client_main, Vector2i(12, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.40)
	_click_tile(pair.host_main, Vector2i(13, 15))
	_click_tile(pair.client_main, Vector2i(15, 15))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 0.80)
	var after_swap_block: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(after_swap_block[0]).is_equal(Vector2i(15, 15))
	assert_vector(after_swap_block[1]).is_equal(Vector2i(14, 15))
	await _step_pair_fixed_duration(pair, dt, 0.01 if dt <= 0.01 else dt)
	_click_tile(pair.host_main, Vector2i(15, 16))
	await _pump_network_frames(4)
	await _step_pair_fixed_duration(pair, dt, 1.00)
	var result: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	await _cleanup_pair(pair)
	return result


func test_blocked_round_resolves_immediately_and_is_fps_independent() -> void:
	var stop_200fps: Array[Vector2i] = await _run_npc_block_scenario_at_dt(0.005, Vector2i(13, 13))
	var stop_25fps: Array[Vector2i] = await _run_npc_block_scenario_at_dt(0.040, Vector2i(13, 13))
	assert_vector(stop_200fps[0]).is_equal(stop_25fps[0])
	assert_vector(stop_200fps[1]).is_equal(stop_25fps[1])
	assert_vector(stop_200fps[2]).is_equal(stop_25fps[2])
	assert_vector(stop_200fps[0]).is_equal(Vector2i(13, 13))
	assert_vector(stop_200fps[2]).is_equal(Vector2i(14, 12))
	var redirect_200fps: Array[Vector2i] = await _run_npc_block_scenario_at_dt(0.005, Vector2i(14, 13))
	var redirect_25fps: Array[Vector2i] = await _run_npc_block_scenario_at_dt(0.040, Vector2i(14, 13))
	assert_vector(redirect_200fps[0]).is_equal(redirect_25fps[0])
	assert_vector(redirect_200fps[1]).is_equal(redirect_25fps[1])
	assert_vector(redirect_200fps[2]).is_equal(redirect_25fps[2])
	assert_vector(redirect_200fps[0]).is_equal(Vector2i(14, 13))
	assert_vector(redirect_200fps[2]).is_equal(Vector2i(15, 12))
	var headon_200fps: Array[Vector2i] = await _run_head_on_swap_scenario_at_dt(0.005)
	var headon_25fps: Array[Vector2i] = await _run_head_on_swap_scenario_at_dt(0.040)
	assert_vector(headon_200fps[0]).is_equal(headon_25fps[0])
	assert_vector(headon_200fps[1]).is_equal(headon_25fps[1])
	assert_vector(headon_200fps[2]).is_equal(headon_25fps[2])
	assert_vector(headon_200fps[0]).is_equal(Vector2i(15, 16))
	assert_vector(headon_200fps[1]).is_equal(Vector2i(14, 15))


func test_same_round_contention_head_on_swap_and_blocked_queue_clear() -> void:
	var pair: PairHandle = await _spawn_connected_pair()
	Engine.time_scale = 4.0
	_click_tile(pair.host_main, Vector2i(15, 17))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(15, 17), 200)
	_click_tile(pair.host_main, Vector2i(15, 15))
	_click_tile(pair.client_main, Vector2i(17, 15))
	await _simulate_pair_frames(pair, 120)
	var after_convergence: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(after_convergence[0]).is_equal(Vector2i(15, 15))
	assert_vector(after_convergence[1]).is_equal(Vector2i(14, 15))
	_click_tile(pair.host_main, Vector2i(17, 15))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(17, 15), 200)
	await _simulate_pair_frames(pair, 30)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_p2)).is_equal(Vector2i(14, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.client_p2)).is_equal(Vector2i(14, 15))
	_click_tile(pair.client_main, Vector2i(12, 15))
	await _await_pair_actor_arrival(pair, pair.host_p2, pair.client_p2, Vector2i(12, 15), 200)
	_click_tile(pair.host_main, Vector2i(13, 15))
	_click_tile(pair.client_main, Vector2i(15, 15))
	await _simulate_pair_frames(pair, 140)
	var after_swap_block: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(after_swap_block[0]).is_equal(Vector2i(15, 15))
	assert_vector(after_swap_block[1]).is_equal(Vector2i(14, 15))
	_click_tile(pair.client_main, Vector2i(14, 16))
	await _await_pair_actor_arrival(pair, pair.host_p2, pair.client_p2, Vector2i(14, 16), 160)
	await _simulate_pair_frames(pair, 30)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_p1)).is_equal(Vector2i(15, 15))
	_click_tile(pair.host_main, Vector2i(15, 16))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(15, 16), 160)
	await _simulate_pair_frames(pair, 30)
	var final_tiles: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(final_tiles[0]).is_equal(Vector2i(15, 16))
	assert_vector(final_tiles[1]).is_equal(Vector2i(14, 16))
	Engine.time_scale = 1.0
	await _cleanup_pair(pair)


func test_npc_waits_when_blocked_and_resumes_same_direction() -> void:
	var pair: PairHandle = await _spawn_connected_pair()
	Engine.time_scale = 4.0
	_click_tile(pair.host_main, Vector2i(15, 13))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(15, 13), 200)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_npc)).is_equal(Vector2i(13, 12))
	_click_tile(pair.host_main, Vector2i(15, 12))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(15, 12), 200)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_npc)).is_equal(Vector2i(12, 12))
	_click_tile(pair.client_main, Vector2i(15, 15))
	await _await_pair_actor_arrival(pair, pair.host_p2, pair.client_p2, Vector2i(15, 15), 250)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_npc)).is_equal(Vector2i(14, 12))
	_click_tile(pair.client_main, Vector2i(15, 17))
	await _await_pair_actor_arrival(pair, pair.host_p2, pair.client_p2, Vector2i(15, 17), 250)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_npc)).is_equal(Vector2i(14, 12))
	_click_tile(pair.host_main, Vector2i(15, 13))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(15, 13), 200)
	assert_vector(_assert_grid_aligned_and_in_bounds(pair.host_npc)).is_equal(Vector2i(15, 12))
	_click_tile(pair.host_main, Vector2i(15, 14))
	await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, Vector2i(15, 14), 200)
	var final_tiles: Array[Vector2i] = _assert_pair_converged_at_rest(pair)
	assert_vector(final_tiles[2]).is_equal(Vector2i(16, 12))
	Engine.time_scale = 1.0
	await _cleanup_pair(pair)


func test_camera_tracks_and_clamps_across_all_four_corners_per_window() -> void:
	var pair: PairHandle = await _spawn_connected_pair()
	Engine.time_scale = 4.0
	var p1_waypoints: Array[Vector2i] = [
		Vector2i(29, 15),
		Vector2i(29, 0),
		Vector2i(0, 0),
		Vector2i(0, 29),
		Vector2i(29, 29),
	]
	for waypoint: Vector2i in p1_waypoints:
		_click_tile(pair.host_main, waypoint)
		await _await_pair_actor_arrival(pair, pair.host_p1, pair.client_p1, waypoint, 1500)
	assert_vector(pair.host_camera.get_screen_center_position()).is_equal(Vector2(1280.0, 1560.0))
	assert_vector(pair.client_camera.get_screen_center_position()).is_equal(_tile_center(P2_SPAWN))
	var p2_waypoints: Array[Vector2i] = [
		Vector2i(0, 15),
		Vector2i(0, 0),
	]
	for waypoint: Vector2i in p2_waypoints:
		_click_tile(pair.client_main, waypoint)
		await _await_pair_actor_arrival(pair, pair.host_p2, pair.client_p2, waypoint, 1000)
	assert_vector(pair.client_camera.get_screen_center_position()).is_equal(Vector2(640.0, 360.0))
	assert_vector(pair.host_camera.get_screen_center_position()).is_equal(Vector2(1280.0, 1560.0))
	_assert_pair_converged_at_rest(pair)
	Engine.time_scale = 1.0
	await _cleanup_pair(pair)
