extends GdUnitTestSuite
# Checks that a real mouse click in the real scene reaches the host and shows on the map
# Covers: Requirements/Controls#Mouse Buttons
# Covers: Requirements/Objects#Click Resolution
# Covers: Requirements/Controls#Focus
# Covers: Requirements/Death#Defeat and Drops

const TO_ENEMY: Vector2i = Vector2i(1, -1)
const ONE_TURN_SECONDS: float = 0.2
const FRAMES_TO_SETTLE: int = 3
const DEFEAT_SEED: int = 7
const MAX_CLICKS: int = 100

var _runner: GdUnitSceneRunner
var _host: GameHost
var _client: GameClient
var _view: MapView
var _enemy: GameObject


# Starts every test in a fresh game, with the player walked up next to the enemy
func before_test() -> void:
	_runner = scene_runner("res://scenes/main.tscn")
	var scene: Node = _runner.scene()
	scene.call("start_game", false)
	_host = scene.get("host")
	_client = scene.get("client")
	_view = scene.get_node("MapView")
	_enemy = _host.world.start_map().objects[1]
	await _runner.simulate_frames(1)
	for i: int in 2:
		_client.send_action({"type": "move", "direction": TO_ENEMY})
		_host.advance(ONE_TURN_SECONDS)

	# The camera follows on the next frame, and clicks are placed from where it is
	await _runner.simulate_frames(FRAMES_TO_SETTLE)


# Clicks the middle of a tile with a mouse button
func _click(tile: Vector2i, button: MouseButton) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	event.position = _view.get_canvas_transform() * _view.tile_center(tile)

	# The runner's own mouse scales positions by the headless window, so the event goes in directly
	_view.get_viewport().push_input(event, true)
	await _runner.simulate_frames(FRAMES_TO_SETTLE)


# Returns the Next Turn of the player
func _next_turn() -> float:
	var actor: ActorTag = _host.world.player_in_slot(1).tag(ActorTag.NAME)
	return actor.next_turn


# Returns the combat text labels on screen
func _shown_texts() -> Array[Node]:
	return _view.get_node("CombatText").get_children()


func test_left_clicking_the_enemy_shows_the_attack_above_it() -> void:
	await _click(_enemy.tile, MOUSE_BUTTON_LEFT)
	assert_int(_shown_texts().size()).is_equal(1)
	assert_float(_next_turn()).is_greater(0.0)


func test_clicking_the_enemy_until_it_is_defeated_takes_it_off_the_map() -> void:
	_host.world.rng.seed = DEFEAT_SEED
	var tile: Vector2i = _enemy.tile
	for i: int in MAX_CLICKS:
		if _client.object_at(tile).is_empty():
			break
		await _click(tile, MOUSE_BUTTON_LEFT)
		_host.advance(ONE_TURN_SECONDS)

	# The enemy is gone everywhere, and the tile has nothing left to click
	assert_int(_client.objects.size()).is_equal(2)
	assert_array(_host.world.start_map().objects).not_contains([_enemy])
	await _click(tile, MOUSE_BUTTON_LEFT)
	assert_float(_next_turn()).is_equal(0.0)


func test_left_clicking_your_own_tile_waits() -> void:
	await _click(_client.player_tile(), MOUSE_BUTTON_LEFT)
	assert_int(_shown_texts().size()).is_equal(0)
	assert_float(_next_turn()).is_greater(0.0)


func test_right_clicking_the_enemy_does_nothing_yet() -> void:
	await _click(_enemy.tile, MOUSE_BUTTON_RIGHT)
	assert_int(_shown_texts().size()).is_equal(0)
	assert_float(_next_turn()).is_equal(0.0)


func test_clicking_an_empty_tile_leaves_the_player_ready() -> void:
	await _click(_client.player_tile() + Vector2i(-2, 2), MOUSE_BUTTON_LEFT)
	assert_float(_next_turn()).is_equal(0.0)
	assert_bool(_client.player_ready).is_true()
