extends GdUnitTestSuite
# Checks that what a client sends is checked at the host, so a bad action changes nothing and stops nothing
# Covers: Requirements/Multiplayer#Host Controls

const GOOD_MOVE: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const GOOD_CLICK: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": Vector2i(1, 2), "focus": 0}

var _host: GameHost
var _client: GameClient


# Starts every test with one client
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_client = GameClient.new()
	_host.join(_client)


func test_the_actions_the_game_sends_have_no_problems() -> void:
	assert_array(ActionChecks.problems(GOOD_MOVE)).is_empty()
	assert_array(ActionChecks.problems(GOOD_CLICK)).is_empty()


func test_a_right_click_has_no_problems() -> void:
	var click: Dictionary = GOOD_CLICK.duplicate()
	click["button"] = Interaction.RIGHT
	assert_array(ActionChecks.problems(click)).is_empty()


func test_an_action_of_no_known_type_is_a_problem() -> void:
	assert_array(ActionChecks.problems({})).is_not_empty()
	assert_array(ActionChecks.problems({"type": 3})).is_not_empty()
	assert_array(ActionChecks.problems({"type": "teleport"})).is_not_empty()
	assert_array(ActionChecks.problems({"type": [1, 2]})).is_not_empty()


func test_a_move_of_the_wrong_shape_is_a_problem() -> void:
	for direction: Variant in [Vector2i(2, 0), Vector2i.ZERO, Vector2(1, 0), "right", null, Vector2i(-1, 5)]:
		assert_array(ActionChecks.problems({"type": "move", "direction": direction})).is_not_empty()
	assert_array(ActionChecks.problems({"type": "move"})).is_not_empty()
	assert_array(ActionChecks.problems({"type": "move", "direction": Vector2i(1, 0), "extra": 1})).is_not_empty()


func test_a_click_of_the_wrong_shape_is_a_problem() -> void:
	for changed: Dictionary in [{"button": "middle"}, {"button": 1}, {"tile": Vector2(1, 2)}, {"tile": null}, {"focus": 1.5}, {"focus": "1"}]:
		var click: Dictionary = GOOD_CLICK.duplicate()
		click.merge(changed, true)
		assert_array(ActionChecks.problems(click)).is_not_empty()
	var short: Dictionary = GOOD_CLICK.duplicate()
	short.erase("focus")
	assert_array(ActionChecks.problems(short)).is_not_empty()


func test_a_bad_action_never_reaches_the_turn_cycle() -> void:
	var tile: Vector2i = _client.player_tile()
	_client.send_action({"type": "move", "direction": Vector2i(9, 9)})
	_client.send_action({"type": "teleport"})
	_host.advance(1.0)
	assert_object(_host.world.player_in_slot(1).tile).is_equal(tile)


func test_a_click_on_a_tile_off_the_map_does_nothing() -> void:
	_client.send_action({"type": "click", "button": Interaction.LEFT, "tile": Vector2i(-5, 9000), "focus": 123456})
	_host.advance(1.0)
	assert_bool(_host.world.player_in_slot(1).map_id == GameWorld.START_MAP).is_true()
