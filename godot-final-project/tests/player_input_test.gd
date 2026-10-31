extends GdUnitTestSuite
# Checks that held keys turn into move actions at the pace of one step per interval
# Covers: Requirements/Controls#Controls

const ACTIONS: Array[StringName] = [&"move_up", &"move_down", &"move_left", &"move_right"]

var _client: GameClient
var _input: PlayerInput
var _sent: Array[Dictionary] = []


# Records what a fresh input node sends
func before_test() -> void:
	_client = GameClient.new()
	_client.action_sent.connect(_sent.append)
	_input = auto_free(PlayerInput.new())
	_input.client = _client
	_sent.clear()


# Input is global, so a pressed key would leak into the next test
func after_test() -> void:
	for action: StringName in ACTIONS:
		Input.action_release(action)


func test_no_keys_send_nothing() -> void:
	_input._process(1.0)
	assert_array(_sent).is_empty()


func test_a_key_sends_a_step_at_once() -> void:
	Input.action_press(&"move_up")
	_input._process(0.0)
	assert_int(_sent.size()).is_equal(1)
	assert_str(_sent[0]["type"]).is_equal("move")
	assert_object(_sent[0]["direction"]).is_equal(Vector2i(0, -1))


func test_two_adjacent_keys_step_diagonally() -> void:
	Input.action_press(&"move_up")
	Input.action_press(&"move_right")
	_input._process(0.0)
	assert_object(_sent[0]["direction"]).is_equal(Vector2i(1, -1))


func test_opposite_keys_cancel_out() -> void:
	Input.action_press(&"move_left")
	Input.action_press(&"move_right")
	_input._process(0.0)
	assert_array(_sent).is_empty()


func test_a_held_key_repeats_once_per_interval() -> void:
	Input.action_press(&"move_down")
	_input._process(0.0)
	_input._process(PlayerInput.STEP_SECONDS / 2.0)
	assert_int(_sent.size()).is_equal(1)
	_input._process(PlayerInput.STEP_SECONDS / 2.0)
	assert_int(_sent.size()).is_equal(2)
