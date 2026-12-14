extends GdUnitTestSuite

const TILE_SIZE: int = 64
const HALF_VIEWPORT_WIDTH: float = 640.0
const HALF_VIEWPORT_HEIGHT: float = 360.0
const MAP_PIXEL_WIDTH: float = 1920.0
const MAP_PIXEL_HEIGHT: float = 1920.0

const P1_SPAWN: Vector2i = Vector2i(15, 15)
const P2_SPAWN: Vector2i = Vector2i(13, 15)
const NPC_SPAWN: Vector2i = Vector2i(15, 12)

var _next_port: int = 18100


func after_test() -> void:
	Engine.time_scale = 1.0
	Engine.max_fps = 0


class InstanceHandle:
	extends RefCounted
	var viewport: Viewport
	var mp: SceneMultiplayer
	var main: Node2D
	var p1: Node2D
	var p2: Node2D
	var npc: Node2D
	var camera: Camera2D
	var label: Label


func _alloc_port() -> int:
	var assigned: int = _next_port
	_next_port += 1
	return assigned


func _tile_center(tile: Vector2i) -> Vector2:
	return Vector2(float(tile.x * TILE_SIZE) + 32.0, float(tile.y * TILE_SIZE) + 32.0)


func _world_to_exact_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(floori(world_pos.x / float(TILE_SIZE)), floori(world_pos.y / float(TILE_SIZE)))


func _is_actor_selected(actor: Node2D) -> bool:
	var value: Variant = actor.get("is_selected")
	return value == true


func _assert_grid_aligned_and_in_bounds(actor: Node2D) -> Vector2i:
	var tile: Vector2i = _world_to_exact_tile(actor.global_position)
	assert_bool(tile.x >= 0 and tile.x < 30).is_true()
	assert_bool(tile.y >= 0 and tile.y < 30).is_true()
	assert_vector(actor.global_position).is_equal(_tile_center(tile))
	return tile


func _assert_camera_invariants(tracked_player: Node2D, camera: Camera2D) -> void:
	assert_vector(camera.zoom).is_equal(Vector2.ONE)
	var center: Vector2 = camera.get_screen_center_position()
	assert_bool(center.x - HALF_VIEWPORT_WIDTH >= -0.01).is_true()
	assert_bool(center.x + HALF_VIEWPORT_WIDTH <= MAP_PIXEL_WIDTH + 0.01).is_true()
	assert_bool(center.y - HALF_VIEWPORT_HEIGHT >= -0.01).is_true()
	assert_bool(center.y + HALF_VIEWPORT_HEIGHT <= MAP_PIXEL_HEIGHT + 0.01).is_true()
	var target_pos: Vector2 = tracked_player.global_position
	var expected_x: float = clampf(target_pos.x, HALF_VIEWPORT_WIDTH, MAP_PIXEL_WIDTH - HALF_VIEWPORT_WIDTH)
	var expected_y: float = clampf(target_pos.y, HALF_VIEWPORT_HEIGHT, MAP_PIXEL_HEIGHT - HALF_VIEWPORT_HEIGHT)
	assert_float(center.x).is_equal_approx(expected_x, 0.5)
	assert_float(center.y).is_equal_approx(expected_y, 0.5)


func _spawn_instance_in_viewport(container: Node, instance_name: String, port: int) -> InstanceHandle:
	var vp: SubViewport = SubViewport.new()
	vp.name = instance_name
	vp.size = Vector2i(1280, 720)
	vp.handle_input_locally = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(vp)
	var mp: SceneMultiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(mp, vp.get_path())
	var packed_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node2D = packed_scene.instantiate() as Node2D
	main_node.find_child("MultiplayerSession", true, false).set("port", port)
	vp.add_child(main_node)
	var handle: InstanceHandle = InstanceHandle.new()
	handle.viewport = vp
	handle.mp = mp
	handle.main = main_node
	handle.p1 = main_node.find_child("Player1", true, false) as Node2D
	handle.p2 = main_node.find_child("Player2", true, false) as Node2D
	handle.npc = main_node.find_child("NPC", true, false) as Node2D
	handle.camera = main_node.find_child("Camera2D", true, false) as Camera2D
	handle.label = main_node.find_child("StatusLabel", true, false) as Label
	return handle


func _spawn_instance_in_window(container: Node, instance_name: String, port: int) -> InstanceHandle:
	var win: Window = Window.new()
	win.name = instance_name
	win.size = Vector2i(1280, 720)
	container.add_child(win)
	var mp: SceneMultiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(mp, win.get_path())
	var packed_scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_node: Node2D = packed_scene.instantiate() as Node2D
	main_node.find_child("MultiplayerSession", true, false).set("port", port)
	win.add_child(main_node)
	var handle: InstanceHandle = InstanceHandle.new()
	handle.viewport = win
	handle.mp = mp
	handle.main = main_node
	handle.p1 = main_node.find_child("Player1", true, false) as Node2D
	handle.p2 = main_node.find_child("Player2", true, false) as Node2D
	handle.npc = main_node.find_child("NPC", true, false) as Node2D
	handle.camera = main_node.find_child("Camera2D", true, false) as Camera2D
	handle.label = main_node.find_child("StatusLabel", true, false) as Label
	return handle


func _disconnect_and_free_instance(handle: InstanceHandle) -> void:
	if handle == null or not is_instance_valid(handle.viewport):
		return
	var vp_path: NodePath = handle.viewport.get_path()
	handle.viewport.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().set_multiplayer(null, vp_path)


func _cleanup_container(container: Node) -> void:
	var paths: Array[NodePath] = []
	for child: Node in container.get_children():
		if is_instance_valid(child):
			paths.append(child.get_path())
	container.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	for path: NodePath in paths:
		get_tree().set_multiplayer(null, path)


func _await_label_text(target_label: Label, expected_text: String, max_frames: int = 180) -> void:
	for i: int in range(max_frames):
		if target_label.text == expected_text:
			return
		await get_tree().process_frame
	assert_str(target_label.text).is_equal(expected_text)


func _click_tile(main_node: Node2D, tile: Vector2i, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var world_pos: Vector2 = _tile_center(tile)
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


func _await_client_connected(client_label: Label, max_frames: int = 120) -> void:
	for i: int in range(max_frames):
		if client_label.text == "Player 2 (Client)":
			return
		await get_tree().process_frame
	assert_str(client_label.text).is_equal("Player 2 (Client)")


func _await_converged_at_tiles(
	host: InstanceHandle,
	client: InstanceHandle,
	expected_p1: Vector2i,
	expected_p2: Vector2i,
	expected_npc: Vector2i,
	max_frames: int = 400
) -> void:
	var target_p1_pos: Vector2 = _tile_center(expected_p1)
	var target_p2_pos: Vector2 = _tile_center(expected_p2)
	var target_npc_pos: Vector2 = _tile_center(expected_npc)
	for i: int in range(max_frames):
		await get_tree().process_frame
		_assert_camera_invariants(host.p1, host.camera)
		_assert_camera_invariants(client.p2, client.camera)
		var host_done: bool = (
			host.p1.global_position == target_p1_pos
			and host.p2.global_position == target_p2_pos
			and host.npc.global_position == target_npc_pos
		)
		var client_done: bool = (
			client.p1.global_position == target_p1_pos
			and client.p2.global_position == target_p2_pos
			and client.npc.global_position == target_npc_pos
		)
		if host_done and client_done:
			break
	assert_vector(host.p1.global_position).is_equal(target_p1_pos)
	assert_vector(host.p2.global_position).is_equal(target_p2_pos)
	assert_vector(host.npc.global_position).is_equal(target_npc_pos)
	assert_vector(client.p1.global_position).is_equal(target_p1_pos)
	assert_vector(client.p2.global_position).is_equal(target_p2_pos)
	assert_vector(client.npc.global_position).is_equal(target_npc_pos)


func test_auto_host_auto_join_labels_window_title_and_connecting_input_gate() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	await runner.simulate_frames(2)
	var root_main: Node2D = runner.scene() as Node2D
	var root_label: Label = root_main.find_child("StatusLabel", true, false) as Label
	assert_str(root_label.text).is_equal("Player 1 (Host)")
	assert_str(root_main.get_window().title).is_equal("Applied Insanity - Player 1 (Host)")
	root_main.queue_free()
	await runner.simulate_frames(2)

	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	assert_str(host.label.text).is_equal("Player 1 (Host)")
	assert_bool(_is_actor_selected(host.p1)).is_true()
	assert_bool(_is_actor_selected(host.p2)).is_false()
	assert_bool(_is_actor_selected(host.npc)).is_false()

	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	assert_str(client.label.text).is_equal("Player 2 (Connecting...)")
	assert_bool(_is_actor_selected(client.p1)).is_false()
	assert_bool(_is_actor_selected(client.p2)).is_false()
	assert_bool(_is_actor_selected(client.npc)).is_false()
	_click_tile(client.main, Vector2i(13, 18))
	_click_tile(client.main, Vector2i(13, 19))

	await _await_client_connected(client.label)
	assert_bool(_is_actor_selected(client.p1)).is_false()
	assert_bool(_is_actor_selected(client.p2)).is_true()
	assert_bool(_is_actor_selected(client.npc)).is_false()
	_assert_camera_invariants(host.p1, host.camera)
	_assert_camera_invariants(client.p2, client.camera)
	for i: int in range(25):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(P2_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(P2_SPAWN)
	await _cleanup_container(container)


func test_host_independent_play_late_join_sync_and_mid_slide_join() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)

	_click_tile(host.main, Vector2i(18, 15))
	for i: int in range(180):
		await get_tree().process_frame
		if host.p1.global_position == _tile_center(Vector2i(18, 15)):
			break
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(Vector2i(18, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(P2_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(host.npc)).is_equal(Vector2i(12, 12))

	_click_tile(host.main, Vector2i(21, 15))
	await get_tree().process_frame
	await get_tree().process_frame
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	await _await_client_connected(client.label)
	await _await_converged_at_tiles(host, client, Vector2i(21, 15), P2_SPAWN, Vector2i(15, 12))

	_click_tile(client.main, Vector2i(13, 17))
	await _await_converged_at_tiles(host, client, Vector2i(21, 15), Vector2i(13, 17), Vector2i(17, 12))
	await _cleanup_container(container)


func test_no_local_switching_and_ownership_isolation_across_windows() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	await _await_client_connected(client.label)

	_press_key(host.main, KEY_2)
	_press_key(client.main, KEY_1)
	await get_tree().process_frame
	assert_bool(_is_actor_selected(host.p1)).is_true()
	assert_bool(_is_actor_selected(host.p2)).is_false()
	assert_bool(_is_actor_selected(client.p1)).is_false()
	assert_bool(_is_actor_selected(client.p2)).is_true()
	_assert_camera_invariants(host.p1, host.camera)
	_assert_camera_invariants(client.p2, client.camera)

	_click_tile(host.main, Vector2i(16, 15))
	await _await_converged_at_tiles(host, client, Vector2i(16, 15), P2_SPAWN, Vector2i(14, 12))

	_click_tile(client.main, Vector2i(13, 16))
	await _await_converged_at_tiles(host, client, Vector2i(16, 15), Vector2i(13, 16), Vector2i(13, 12))
	_click_tile(client.main, Vector2i(16, 15))
	for i: int in range(25):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(Vector2i(16, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(Vector2i(13, 16))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(Vector2i(16, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(Vector2i(13, 16))
	await _cleanup_container(container)


func test_top_left_corner_click_under_status_label_moves_player() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	runner.set_time_factor(4.0)
	await runner.simulate_frames(2)
	var main_node: Node2D = runner.scene() as Node2D
	var p1: Node2D = main_node.find_child("Player1", true, false) as Node2D
	var status_label: Label = main_node.find_child("StatusLabel", true, false) as Label
	assert_int(status_label.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	_click_tile(main_node, Vector2i(0, 15))
	for i: int in range(600):
		await runner.simulate_frames(1)
		if p1.global_position == _tile_center(Vector2i(0, 15)):
			break
	assert_vector(p1.global_position).is_equal(_tile_center(Vector2i(0, 15)))
	_click_tile(main_node, Vector2i(0, 0))
	for i: int in range(600):
		await runner.simulate_frames(1)
		if p1.global_position == _tile_center(Vector2i(0, 0)):
			break
	assert_vector(p1.global_position).is_equal(_tile_center(Vector2i(0, 0)))


func test_client_window_title_updates_from_connecting_to_connected() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	assert_str(host.label.text).is_equal("Player 1 (Host)")

	var client: InstanceHandle = _spawn_instance_in_window(container, "ClientWindow", port)
	assert_str(client.label.text).is_equal("Player 2 (Connecting...)")
	assert_str((client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Connecting...)")
	await _await_client_connected(client.label)
	assert_str((client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Client)")
	await _cleanup_container(container)


func test_client_jitter_early_replicated_step_converges_without_snap_back() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	await _await_client_connected(client.label)

	var start_x: float = _tile_center(P1_SPAWN).x
	var step1_x: float = _tile_center(Vector2i(16, 15)).x
	_click_tile(host.main, Vector2i(17, 15))
	var reached_mid: bool = false
	for i: int in range(80):
		await get_tree().process_frame
		if client.p1.global_position.x > start_x + 12.0 and client.p1.global_position.x < step1_x - 12.0:
			reached_mid = true
			break
	assert_bool(reached_mid).is_true()
	var mid_x_before_jitter: float = client.p1.global_position.x
	client.viewport.process_mode = Node.PROCESS_MODE_DISABLED
	var received_step2_early: bool = false
	for i: int in range(80):
		await get_tree().process_frame
		assert_bool(client.p1.global_position.x >= mid_x_before_jitter - 0.01).is_true()
		if _assert_grid_aligned_and_in_bounds(client.npc) == Vector2i(14, 12):
			received_step2_early = true
			break
	assert_bool(received_step2_early).is_true()
	assert_bool(client.p1.global_position.x >= step1_x - 0.01).is_true()
	client.viewport.process_mode = Node.PROCESS_MODE_INHERIT
	await _await_converged_at_tiles(host, client, Vector2i(17, 15), P2_SPAWN, Vector2i(13, 12))
	await _cleanup_container(container)


func test_host_multi_step_frame_hitch_keeps_slide_synchronized_with_step_timing() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostHitch", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientHitch", port)
	await _await_client_connected(client.label)

	_click_tile(host.main, Vector2i(20, 15))
	await get_tree().process_frame
	Engine.time_scale = 4.0
	OS.delay_msec(110)
	await get_tree().process_frame
	var hitch_dt: float = host.main.get_process_delta_time()
	await get_tree().process_frame
	Engine.time_scale = 1.0
	assert_float(hitch_dt).is_greater_equal(0.35)
	assert_bool(host.p1.global_position.x >= _tile_center(Vector2i(17, 15)).x - 0.01).is_true()
	var prev_x: float = host.p1.global_position.x
	for i: int in range(240):
		await get_tree().process_frame
		assert_bool(host.p1.global_position.x >= prev_x - 0.01).is_true()
		assert_bool(host.p1.global_position.x <= _tile_center(Vector2i(20, 15)).x + 0.01).is_true()
		prev_x = host.p1.global_position.x
		_assert_camera_invariants(host.p1, host.camera)
		_assert_camera_invariants(client.p2, client.camera)
		if (
			host.p1.global_position == _tile_center(Vector2i(20, 15))
			and client.p1.global_position == _tile_center(Vector2i(20, 15))
			and host.npc.global_position == client.npc.global_position
		):
			break
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(Vector2i(20, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(Vector2i(20, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.npc)).is_equal(Vector2i(14, 12))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.npc)).is_equal(Vector2i(14, 12))
	await _cleanup_container(container)


func test_client_disconnect_mid_slide_clears_remaining_queue_and_allows_reconnect() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client1: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport1", port)
	await _await_client_connected(client1.label)

	_click_tile(client1.main, Vector2i(13, 19))
	var p2_start_y: float = _tile_center(P2_SPAWN).y
	var p2_step1_y: float = _tile_center(Vector2i(13, 16)).y
	var saw_p2_mid_slide: bool = false
	for i: int in range(80):
		await get_tree().process_frame
		if host.p2.global_position.y > p2_start_y + 8.0 and host.p2.global_position.y < p2_step1_y - 8.0:
			saw_p2_mid_slide = true
			break
	assert_bool(saw_p2_mid_slide).is_true()

	var p2_y_at_disconnect: float = host.p2.global_position.y
	await _disconnect_and_free_instance(client1)
	_click_tile(host.main, Vector2i(18, 15))

	var prev_p2_y: float = p2_y_at_disconnect
	for i: int in range(220):
		await get_tree().process_frame
		assert_bool(host.p2.global_position.y >= prev_p2_y - 0.01).is_true()
		assert_bool(host.p2.global_position.y <= p2_step1_y + 0.01).is_true()
		prev_p2_y = host.p2.global_position.y
		_assert_camera_invariants(host.p1, host.camera)
		if host.p1.global_position == _tile_center(Vector2i(18, 15)) and host.p2.global_position == _tile_center(Vector2i(13, 16)):
			break

	for i: int in range(25):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(Vector2i(18, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(Vector2i(13, 16))
	var npc_tile_before_reconnect: Vector2i = _assert_grid_aligned_and_in_bounds(host.npc)

	var client2: InstanceHandle = _spawn_instance_in_window(container, "ClientWindow2", port)
	await _await_client_connected(client2.label)
	assert_str((client2.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Client)")
	assert_bool(_is_actor_selected(client2.p1)).is_false()
	assert_bool(_is_actor_selected(client2.p2)).is_true()
	assert_bool(_is_actor_selected(client2.npc)).is_false()
	assert_vector(_assert_grid_aligned_and_in_bounds(client2.p1)).is_equal(Vector2i(18, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(client2.p2)).is_equal(Vector2i(13, 16))
	assert_vector(_assert_grid_aligned_and_in_bounds(client2.npc)).is_equal(npc_tile_before_reconnect)
	_assert_camera_invariants(client2.p2, client2.camera)

	_click_tile(client2.main, Vector2i(13, 18))
	var expected_npc_x: int = npc_tile_before_reconnect.x
	for i: int in range(250):
		await get_tree().process_frame
		_assert_camera_invariants(host.p1, host.camera)
		_assert_camera_invariants(client2.p2, client2.camera)
		if host.p2.global_position == _tile_center(Vector2i(13, 18)) and client2.p2.global_position == _tile_center(Vector2i(13, 18)):
			break
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(Vector2i(13, 18))
	assert_vector(_assert_grid_aligned_and_in_bounds(client2.p2)).is_equal(Vector2i(13, 18))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(Vector2i(18, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(client2.p1)).is_equal(Vector2i(18, 15))
	var host_npc_after: Vector2i = _assert_grid_aligned_and_in_bounds(host.npc)
	var client_npc_after: Vector2i = _assert_grid_aligned_and_in_bounds(client2.npc)
	assert_vector(client_npc_after).is_equal(host_npc_after)
	assert_bool(host_npc_after.x != expected_npc_x).is_true()
	await _cleanup_container(container)


func test_client_disconnect_while_host_sliding_clears_p2_queue_without_stepping() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	await _await_client_connected(client.label)

	_click_tile(host.main, Vector2i(19, 15))
	_click_tile(client.main, Vector2i(13, 19))
	var p1_step1_x: float = _tile_center(Vector2i(16, 15)).x
	var p1_step2_x: float = _tile_center(Vector2i(17, 15)).x
	var p2_step1_pos: Vector2 = _tile_center(Vector2i(13, 16))
	var saw_p1_step2_mid_slide: bool = false
	for i: int in range(180):
		await get_tree().process_frame
		if (
			host.p2.global_position == p2_step1_pos
			and host.p1.global_position.x > p1_step1_x + 8.0
			and host.p1.global_position.x < p1_step2_x - 8.0
		):
			saw_p1_step2_mid_slide = true
			break
	assert_bool(saw_p1_step2_mid_slide).is_true()
	await _disconnect_and_free_instance(client)

	for i: int in range(260):
		await get_tree().process_frame
		_assert_camera_invariants(host.p1, host.camera)
		if host.p1.global_position == _tile_center(Vector2i(19, 15)):
			break
	for i: int in range(25):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(Vector2i(19, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(Vector2i(13, 16))
	assert_vector(_assert_grid_aligned_and_in_bounds(host.npc)).is_equal(Vector2i(13, 12))
	await _cleanup_container(container)


func test_host_disconnect_mid_slide_clears_ring_finishes_slide_updates_ui_and_blocks_input() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client: InstanceHandle = _spawn_instance_in_window(container, "ClientWindow", port)
	await _await_client_connected(client.label)
	assert_str((client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Client)")

	_click_tile(client.main, Vector2i(13, 19))
	var p2_start_y: float = _tile_center(P2_SPAWN).y
	var p2_step1_y: float = _tile_center(Vector2i(13, 16)).y
	var saw_client_mid_slide: bool = false
	for i: int in range(80):
		await get_tree().process_frame
		if client.p2.global_position.y > p2_start_y + 8.0 and client.p2.global_position.y < p2_step1_y - 8.0:
			saw_client_mid_slide = true
			break
	assert_bool(saw_client_mid_slide).is_true()

	await _disconnect_and_free_instance(host)
	await _await_label_text(client.label, "Player 2 (Disconnected)")
	assert_str((client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Disconnected)")
	assert_bool(_is_actor_selected(client.p1)).is_false()
	assert_bool(_is_actor_selected(client.p2)).is_false()
	assert_bool(_is_actor_selected(client.npc)).is_false()
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(Vector2i(13, 16))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(P1_SPAWN)
	_assert_camera_invariants(client.p2, client.camera)

	var npc_tile_at_disconnect: Vector2i = _assert_grid_aligned_and_in_bounds(client.npc)
	_click_tile(client.main, Vector2i(13, 19))
	_click_tile(client.main, Vector2i(16, 15))
	_click_tile(client.main, Vector2i(14, 16))
	_press_key(client.main, KEY_1)
	_press_key(client.main, KEY_2)
	for i: int in range(30):
		await get_tree().process_frame
	assert_str(client.label.text).is_equal("Player 2 (Disconnected)")
	assert_bool(_is_actor_selected(client.p1)).is_false()
	assert_bool(_is_actor_selected(client.p2)).is_false()
	assert_bool(_is_actor_selected(client.npc)).is_false()
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(Vector2i(13, 16))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(client.npc)).is_equal(npc_tile_at_disconnect)
	await _cleanup_container(container)


func test_host_disconnect_during_client_p1_slide_and_during_connecting_handshake() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port_a: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostP1Slide", port_a)
	var client: InstanceHandle = _spawn_instance_in_window(container, "ClientP1Slide", port_a)
	await _await_client_connected(client.label)

	_click_tile(host.main, Vector2i(18, 15))
	var p1_start_x: float = _tile_center(P1_SPAWN).x
	var p1_step1_x: float = _tile_center(Vector2i(16, 15)).x
	var saw_p1_mid: bool = false
	for i: int in range(80):
		await get_tree().process_frame
		if client.p1.global_position.x > p1_start_x + 8.0 and client.p1.global_position.x < p1_step1_x - 8.0:
			saw_p1_mid = true
			break
	assert_bool(saw_p1_mid).is_true()

	await _disconnect_and_free_instance(host)
	await _await_label_text(client.label, "Player 2 (Disconnected)")
	assert_str((client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Disconnected)")
	assert_bool(_is_actor_selected(client.p1)).is_false()
	assert_bool(_is_actor_selected(client.p2)).is_false()
	assert_bool(_is_actor_selected(client.npc)).is_false()
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(Vector2i(16, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(P2_SPAWN)
	_assert_camera_invariants(client.p2, client.camera)

	var port_b: int = _alloc_port()
	var silent_host_node: Node = Node.new()
	silent_host_node.name = "SilentHost"
	container.add_child(silent_host_node)
	var silent_mp: SceneMultiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(silent_mp, silent_host_node.get_path())
	var raw_server: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	raw_server.set_bind_ip("127.0.0.1")
	assert_int(raw_server.create_server(port_b, 2)).is_equal(OK)
	silent_mp.multiplayer_peer = raw_server

	var connecting_client: InstanceHandle = _spawn_instance_in_window(container, "ConnectingClient", port_b)
	assert_str(connecting_client.label.text).is_equal("Player 2 (Connecting...)")
	assert_str((connecting_client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Connecting...)")
	for i: int in range(80):
		await get_tree().process_frame
		if not silent_mp.get_peers().is_empty():
			break
	assert_bool(not silent_mp.get_peers().is_empty()).is_true()
	assert_str(connecting_client.label.text).is_equal("Player 2 (Connecting...)")
	for peer_id: int in silent_mp.get_peers():
		var enet_peer: ENetPacketPeer = raw_server.get_peer(peer_id)
		if enet_peer != null:
			enet_peer.peer_disconnect_now()
	raw_server.host.flush()
	raw_server.close()
	silent_mp.multiplayer_peer = null

	await _await_label_text(connecting_client.label, "Player 2 (Disconnected)")
	assert_str((connecting_client.viewport as Window).title).is_equal("Applied Insanity - Player 2 (Disconnected)")
	assert_bool(_is_actor_selected(connecting_client.p1)).is_false()
	assert_bool(_is_actor_selected(connecting_client.p2)).is_false()
	_click_tile(connecting_client.main, Vector2i(13, 17))
	for i: int in range(15):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(connecting_client.p2)).is_equal(P2_SPAWN)
	await _cleanup_container(container)


func test_third_window_rejected_server_full_without_affecting_active_players() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	await _await_client_connected(client.label)

	var third: InstanceHandle = _spawn_instance_in_window(container, "ThirdWindow", port)
	await _await_label_text(third.label, "Server Full")
	assert_str((third.viewport as Window).title).is_equal("Applied Insanity - Server Full")
	assert_bool(_is_actor_selected(third.p1)).is_false()
	assert_bool(_is_actor_selected(third.p2)).is_false()
	assert_bool(_is_actor_selected(third.npc)).is_false()

	_click_tile(third.main, Vector2i(13, 18))
	_click_tile(third.main, Vector2i(16, 15))
	for i: int in range(25):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(P2_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(P2_SPAWN)
	assert_str(host.label.text).is_equal("Player 1 (Host)")
	assert_str(client.label.text).is_equal("Player 2 (Client)")
	assert_bool(_is_actor_selected(host.p1)).is_true()
	assert_bool(_is_actor_selected(client.p2)).is_true()

	_click_tile(host.main, Vector2i(17, 15))
	_click_tile(client.main, Vector2i(13, 17))
	await _await_converged_at_tiles(host, client, Vector2i(17, 15), Vector2i(13, 17), Vector2i(13, 12))
	assert_str(third.label.text).is_equal("Server Full")
	assert_bool(_is_actor_selected(third.p1)).is_false()
	assert_bool(_is_actor_selected(third.p2)).is_false()

	await _disconnect_and_free_instance(client)
	var replacement: InstanceHandle = _spawn_instance_in_viewport(container, "ReplacementClient", port)
	await _await_client_connected(replacement.label)
	assert_vector(_assert_grid_aligned_and_in_bounds(replacement.p1)).is_equal(Vector2i(17, 15))
	assert_vector(_assert_grid_aligned_and_in_bounds(replacement.p2)).is_equal(Vector2i(13, 17))
	assert_vector(_assert_grid_aligned_and_in_bounds(replacement.npc)).is_equal(Vector2i(13, 12))
	_click_tile(replacement.main, Vector2i(13, 18))
	await _await_converged_at_tiles(host, replacement, Vector2i(17, 15), Vector2i(13, 18), Vector2i(12, 12))
	await _cleanup_container(container)


func test_host_ignores_unassigned_peer_remote_move_rpc() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostAuth", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientAuth", port)
	await _await_client_connected(client.label)

	var rogue: InstanceHandle = _spawn_instance_in_viewport(container, "RoguePeer", port)
	var rogue_session: Node = rogue.main.find_child("MultiplayerSession", true, false)
	var sent_forged_rpc: bool = false
	for i: int in range(60):
		if (
			rogue.mp.multiplayer_peer != null
			and rogue.mp.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
		):
			rogue_session.rpc_id(1, "_rpc_request_move", Vector2i(16, 15))
			sent_forged_rpc = true
			break
		await get_tree().process_frame
	assert_bool(sent_forged_rpc).is_true()
	await _await_label_text(rogue.label, "Server Full")
	for i: int in range(25):
		await get_tree().process_frame
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(host.p2)).is_equal(P2_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(host.npc)).is_equal(NPC_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p1)).is_equal(P1_SPAWN)
	assert_vector(_assert_grid_aligned_and_in_bounds(client.p2)).is_equal(P2_SPAWN)
	await _cleanup_container(container)


func test_simultaneous_excess_windows_rejected_without_disrupting_active_pair() -> void:
	var container: Node = Node.new()
	get_tree().root.add_child(container)
	var port: int = _alloc_port()
	var host: InstanceHandle = _spawn_instance_in_viewport(container, "HostViewport", port)
	var client: InstanceHandle = _spawn_instance_in_viewport(container, "ClientViewport", port)
	await _await_client_connected(client.label)

	var third: InstanceHandle = _spawn_instance_in_window(container, "ExcessWindow1", port)
	var fourth: InstanceHandle = _spawn_instance_in_window(container, "ExcessWindow2", port)
	await _await_label_text(third.label, "Server Full")
	await _await_label_text(fourth.label, "Server Full")
	assert_str((third.viewport as Window).title).is_equal("Applied Insanity - Server Full")
	assert_str((fourth.viewport as Window).title).is_equal("Applied Insanity - Server Full")
	assert_bool(_is_actor_selected(third.p1)).is_false()
	assert_bool(_is_actor_selected(third.p2)).is_false()
	assert_bool(_is_actor_selected(fourth.p1)).is_false()
	assert_bool(_is_actor_selected(fourth.p2)).is_false()
	_click_tile(third.main, Vector2i(13, 18))
	_click_tile(fourth.main, Vector2i(16, 15))
	assert_str(host.label.text).is_equal("Player 1 (Host)")
	assert_str(client.label.text).is_equal("Player 2 (Client)")
	assert_bool(_is_actor_selected(host.p1)).is_true()
	assert_bool(_is_actor_selected(client.p2)).is_true()

	_click_tile(host.main, Vector2i(16, 15))
	_click_tile(client.main, Vector2i(13, 16))
	await _await_converged_at_tiles(host, client, Vector2i(16, 15), Vector2i(13, 16), Vector2i(14, 12))
	await _cleanup_container(container)
