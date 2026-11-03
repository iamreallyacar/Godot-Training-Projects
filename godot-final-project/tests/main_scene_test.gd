extends GdUnitTestSuite
# Checks that a real key press in the real scene moves the player and the camera
# Covers: Requirements/Controls#Controls

const START_TILE: Vector2i = Vector2i(25, 25)
const FRAMES_TO_SETTLE: int = 3


# Presses a key in a fresh game, then checks the step reached the player and the camera
func _check_key_steps(key: Key, direction: Vector2i) -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	var scene: Node = runner.scene()
	TestContent.use_in(scene)
	scene.call("start_game", false)
	var client: GameClient = scene.get("client")
	var view: MapView = scene.get_node("MapView")
	await runner.simulate_frames(1)
	var start_center: Vector2 = view.camera.get_screen_center_position()
	assert_object(client.player_tile()).is_equal(START_TILE)

	# The key goes through the bindings in project.godot, as a real one does
	runner.simulate_key_press(key)
	await runner.await_input_processed()
	runner.simulate_key_release(key)
	await runner.simulate_frames(FRAMES_TO_SETTLE)

	# The camera moves with the player, so only the ground shows the step on screen
	var moved: Vector2 = view.camera.get_screen_center_position() - start_center
	assert_object(client.player_tile()).is_equal(START_TILE + direction)
	assert_object(moved).is_equal(Vector2(direction * MapView.TILE_SIZE))


func test_w_steps_up() -> void:
	await _check_key_steps(KEY_W, Vector2i.UP)


func test_a_steps_left() -> void:
	await _check_key_steps(KEY_A, Vector2i.LEFT)


func test_s_steps_down() -> void:
	await _check_key_steps(KEY_S, Vector2i.DOWN)


func test_d_steps_right() -> void:
	await _check_key_steps(KEY_D, Vector2i.RIGHT)
