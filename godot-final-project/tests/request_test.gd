extends GdUnitTestSuite
# Checks asking the host something: a client asks, the host answers from InteractionCatalog, and neither time
# nor the game changes
# Covers: Requirements/Controls#Mouse Buttons
# Covers: Requirements/Objects#Click Resolution
# Covers: Requirements/Auto Combat#Single Attacks
# Covers: Requirements/Multiplayer#Host Controls

const INTERACTIONS: String = InteractionsRequest.TYPE

var _host: GameHost
var _client: GameClient
var _friend: GameClient
var _enemy: GameObject
var _player: GameObject


# Starts every test with two players and the enemy on the start map
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_client = GameClient.new()
	_friend = GameClient.new()
	_host.join(_client)
	_host.join(_friend)
	_enemy = _host.world.start_map().objects[1]
	_player = _host.world.player_in_slot(1)


# Returns what the host answers about an object on a tile
func _listed(tile: Vector2i, focus: int) -> Dictionary:
	var replies: Array[Dictionary] = []
	_client.ask({"type": INTERACTIONS, "tile": tile, "focus": focus}, replies.append)
	assert_array(replies).has_size(1)
	return replies[0]


# Returns a message with one key changed
func _with(key: String, value: Variant) -> Dictionary:
	var message: Dictionary = {"type": INTERACTIONS, "tile": Vector2i(1, 1), "focus": 0, "number": 1}
	message[key] = value
	return message


func test_an_enemy_lists_attack_on_left_click_and_auto_combat_on_right_click() -> void:
	var reply: Dictionary = _listed(_enemy.tile, _enemy.id)
	assert_array(reply["left"]).is_equal(["Attack"])
	assert_array(reply["right"]).is_equal(["Auto Combat"])
	assert_array(reply["middle"]).is_equal(["Walk"])


func test_an_object_with_health_that_is_no_enemy_lists_attack_on_middle_click() -> void:
	var friend: GameObject = _host.world.player_in_slot(2)
	var reply: Dictionary = _listed(friend.tile, friend.id)
	assert_array(reply["left"]).is_equal(["Walk"])
	assert_array(reply["middle"]).is_equal(["Attack"])


func test_a_fixed_object_lists_no_attack() -> void:
	var fixed: GameObject = _host.world.builder.build("slime")
	_host.world.add(fixed)
	_host.world.move(fixed, Place.on_map(GameWorld.START_MAP, Vector2i(2, 2), Location.Kind.FIXED))
	var reply: Dictionary = _listed(Vector2i(2, 2), fixed.id)
	assert_array(reply["left"]).is_equal(["Walk"])
	assert_array(reply["middle"]).is_empty()


func test_the_players_own_tile_lists_wait() -> void:
	assert_array(_listed(_player.tile, 0)["left"]).is_equal(["Wait"])


func test_an_outranked_interaction_is_on_the_middle_click_list() -> void:
	_host.world.move(_enemy, _enemy.place.at_tile(_player.tile))
	var reply: Dictionary = _listed(_player.tile, _enemy.id)
	assert_array(reply["left"]).is_equal(["Wait"])
	assert_array(reply["middle"]).is_equal(["Attack"])


func test_an_object_gone_from_the_tile_lists_nothing() -> void:
	var reply: Dictionary = _listed(Vector2i(2, 2), _enemy.id)
	assert_array(reply["left"]).is_empty()
	assert_array(reply["right"]).is_empty()
	assert_array(reply["middle"]).is_empty()


func test_each_player_hears_their_own_answer() -> void:
	var friend_replies: Array[Dictionary] = []
	_friend.ask({"type": INTERACTIONS, "tile": _player.tile, "focus": _player.id}, friend_replies.append)
	assert_array(friend_replies[0]["middle"]).is_equal(["Attack"])
	assert_array(_listed(_player.tile, 0)["left"]).is_equal(["Wait"])


func test_a_reply_goes_to_who_asked_and_only_once() -> void:
	var first: Array[Dictionary] = []
	var second: Array[Dictionary] = []
	_client.ask({"type": INTERACTIONS, "tile": _enemy.tile, "focus": _enemy.id}, first.append)
	_client.ask({"type": INTERACTIONS, "tile": _player.tile, "focus": 0}, second.append)
	assert_array(first).has_size(1)
	assert_array(second).has_size(1)
	assert_array(second[0]["left"]).is_equal(["Wait"])


func test_asking_spends_no_time_and_changes_nothing() -> void:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	var state: int = _host.world.rng.state
	var saved: Dictionary = WorldSave.to_data(_host.world, "now")
	_client.player_ready = true
	_listed(_enemy.tile, _enemy.id)
	assert_float(actor.next_turn).is_equal(0.0)
	assert_int(_host.world.rng.state).is_equal(state)
	assert_bool(_client.player_ready).is_true()
	assert_dict(WorldSave.to_data(_host.world, "now")).is_equal(saved)


func test_a_request_needs_a_type() -> void:
	assert_array(RequestCatalog.problems({})).is_equal(["A request needs a type"])
	assert_array(RequestCatalog.problems({"type": 5})).is_equal(["A request needs a type"])


func test_an_unknown_request_is_a_problem() -> void:
	assert_array(RequestCatalog.problems({"type": "shout"})).is_equal(["Unknown request type shout"])


func test_a_request_with_the_wrong_keys_is_a_problem() -> void:
	assert_array(RequestCatalog.problems({"type": INTERACTIONS})).is_not_empty()
	assert_array(RequestCatalog.problems(_with("extra", 1))).is_not_empty()


func test_a_request_of_the_wrong_shape_is_a_problem() -> void:
	assert_array(RequestCatalog.problems(_with("tile", "here"))).is_not_empty()
	assert_array(RequestCatalog.problems(_with("focus", 1.5))).is_not_empty()
	assert_array(RequestCatalog.problems(_with("number", "1"))).is_not_empty()


func test_a_good_request_has_no_problems() -> void:
	assert_array(RequestCatalog.problems(_with("focus", 3))).is_empty()


func test_a_bad_request_gets_no_answer_and_the_game_goes_on() -> void:
	_client.send_request(_with("tile", "here"))
	assert_array(_listed(_player.tile, 0)["left"]).is_equal(["Wait"])


func test_the_tooltip_text_names_each_button_with_something_to_do() -> void:
	var reply: Dictionary = {"left": ["Attack"], "right": [], "middle": ["Talk", "Attack"]}
	assert_str(TagHover.interaction_text(reply)).is_equal("Left click: Attack\nMiddle click: Talk, Attack")


func test_the_tooltip_says_nothing_of_a_reply_that_lists_nothing() -> void:
	assert_str(TagHover.interaction_text({"left": [], "right": [], "middle": []})).is_equal("")


func test_the_tooltip_shows_the_list_the_host_gave() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	var scene: Node = runner.scene()
	TestContent.use_in(scene)
	scene.call("start_game", false)
	var hover: TagHover = scene.get("tag_hover")
	var client: GameClient = scene.get("client")
	var entry: Dictionary = client.objects[1]
	var tile: Vector2i = entry["tile"]
	hover.show_tile(tile)
	assert_str(hover.text).contains("Left click: Attack")
