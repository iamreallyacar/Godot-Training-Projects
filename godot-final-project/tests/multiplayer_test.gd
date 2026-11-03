extends GdUnitTestSuite
# Checks that a host holds several players and that each client controls only its own
# Covers: Requirements/Multiplayer#Joining
# Covers: Requirements/Multiplayer#Character Slots
# Covers: Requirements/Multiplayer#Shared World
# Covers: Requirements/Turn Rules#Multiplayer and Defeat
# Covers: Requirements/Teams#Groups

const STEP_RIGHT: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const STEP_DOWN: Dictionary = {"type": "move", "direction": Vector2i(0, 1)}

var _host: GameHost
var _first: GameClient
var _second: GameClient


# Starts every test with two clients in one host
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_first = _joined_client()
	_second = _joined_client()


# Returns a client that has joined the host
func _joined_client() -> GameClient:
	var client: GameClient = GameClient.new()
	_host.join(client)
	return client


# Returns the group of a character
func _group(character: GameObject) -> StringName:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	return actor.group


func test_the_first_client_plays_the_slot_1_character() -> void:
	assert_int(_first.player_id).is_equal(_host.world.player_in_slot(1).id)


func test_a_joining_client_gets_a_new_character_in_the_next_slot() -> void:
	assert_int(_second.player_id).is_equal(_host.world.player_in_slot(2).id)
	assert_int(_second.player_id).is_not_equal(_first.player_id)


func test_each_player_has_their_own_group() -> void:
	assert_str(_group(_host.world.player_in_slot(1))).is_equal("Player 1")
	assert_str(_group(_host.world.player_in_slot(2))).is_equal("Player 2")


func test_a_joining_client_receives_the_world_state() -> void:
	assert_bool(_second.has_map()).is_true()
	assert_int(_second.objects.size()).is_equal(4)


func test_a_new_character_does_not_start_on_another_player() -> void:
	assert_object(_second.player_tile()).is_not_equal(_first.player_tile())


func test_clients_already_there_are_told_about_a_new_player() -> void:
	var added: Array[int] = []
	_first.object_added.connect(added.append)
	var third: GameClient = _joined_client()
	assert_array(added).is_equal([third.player_id])
	assert_object(_first.tile_of(third.player_id)).is_equal(third.player_tile())


func test_a_client_moves_only_its_own_player() -> void:
	var first_start: Vector2i = _first.player_tile()
	var second_start: Vector2i = _second.player_tile()
	_second.send_action(STEP_DOWN)
	assert_object(_second.player_tile()).is_equal(second_start + Vector2i.DOWN)
	assert_object(_first.player_tile()).is_equal(first_start)


func test_every_client_sees_every_player_move() -> void:
	_first.send_action(STEP_RIGHT)
	_second.send_action(STEP_DOWN)
	assert_object(_second.tile_of(_first.player_id)).is_equal(_first.player_tile())
	assert_object(_first.tile_of(_second.player_id)).is_equal(_second.player_tile())


func test_each_client_is_told_only_its_own_turn_comes() -> void:
	_second.player_ready = false
	_first.send_action(STEP_RIGHT)
	_host.advance(0.2)
	assert_bool(_first.player_ready).is_true()
	assert_bool(_second.player_ready).is_false()


func test_an_idle_player_waits_while_another_acts() -> void:
	var idle: ActorTag = _host.world.player_in_slot(2).tag(ActorTag.NAME)
	var start: Vector2i = _second.player_tile()
	_first.send_action(STEP_RIGHT)
	_host.advance(0.1)
	assert_float(idle.next_turn).is_equal(0.0)
	assert_object(_second.player_tile()).is_equal(start)


func test_a_game_session_has_up_to_4_players() -> void:
	_joined_client()
	_joined_client()
	await assert_error(func() -> void: _host.free_slot()) \
		.is_runtime_error("Assertion failed: A game session has up to 4 players")


func test_a_taken_slot_cannot_be_given_again() -> void:
	var world: GameWorld = _host.world
	await assert_error(func() -> void: world.assign_slot(1, GameObject.new())) \
		.is_runtime_error("Assertion failed: Slot 1 already has a character")


func test_there_is_no_fifth_slot() -> void:
	var world: GameWorld = _host.world
	await assert_error(func() -> void: world.assign_slot(5, GameObject.new())) \
		.is_runtime_error("Assertion failed: There is no character slot 5")


func test_asking_for_an_empty_slot_fails() -> void:
	var world: GameWorld = TestContent.world()
	await assert_error(func() -> void: world.player_in_slot(2)) \
		.is_runtime_error("Assertion failed: Slot 2 has no character")


func test_players_come_in_slot_order_whatever_order_they_joined() -> void:
	var world: GameWorld = TestContent.world()
	var third: GameObject = NewGame.add_player(world, 3)
	var second: GameObject = NewGame.add_player(world, 2)
	assert_array(world.players()).contains_exactly([world.player_in_slot(1), second, third])
