extends GdUnitTestSuite
# Checks who hears a result: each one names its audience, settled when it is told, and the host routes by that
# Covers: Requirements/Multiplayer#Shared World

const SECOND_MAP: int = 2
const FAR_TILE: Vector2i = Vector2i(40, 40)

var _host: GameHost
var _first: Listening
var _second: Listening


# A client that writes down the notes tests tell, which a real client does not know
class Listening:
	extends GameClient

	var notes: Array[Dictionary] = []


	# Writes down a note and passes on everything else
	func receive_result(result: Dictionary) -> void:
		if result["type"] == "note":
			notes.append(result)
		else:
			super(result)


# Starts every test with two clients on the start map
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_first = Listening.new()
	_second = Listening.new()
	_host.join(_first)
	_host.join(_second)


# Returns the character in a slot
func _character(slot: int) -> GameObject:
	return _host.world.player_in_slot(slot)


# Has slot 1's character carry out a step, as the turn cycle runs it
func _act(on_step: Callable) -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new()
	action.on_step = on_step
	var actor: ActorTag = _character(1).tag(ActorTag.NAME)
	actor.controller.action = action
	_host.advance(0.0)


func test_a_map_audience_is_the_players_on_it_when_it_is_told() -> void:
	var audience: Audience = Audience.on_map(_host.world, GameWorld.START_MAP)
	_host.world.move(_character(2), Place.on_map(SECOND_MAP, FAR_TILE, _character(2).location))
	assert_bool(audience.includes(_character(1))).is_true()
	assert_bool(audience.includes(_character(2))).is_true()
	assert_bool(Audience.on_map(_host.world, GameWorld.START_MAP).includes(_character(2))).is_false()


func test_a_map_with_no_players_has_an_empty_audience() -> void:
	assert_bool(Audience.on_map(_host.world, SECOND_MAP).includes(_character(1))).is_false()


func test_no_map_has_no_audience_even_with_a_character_nowhere() -> void:
	_host.leave(_second)
	assert_bool(Audience.on_map(_host.world, GameObject.NO_MAP).includes(_character(2))).is_false()


func test_one_player_is_an_audience() -> void:
	var audience: Audience = Audience.player(_character(2))
	assert_bool(audience.includes(_character(2))).is_true()
	assert_bool(audience.includes(_character(1))).is_false()


func test_any_list_of_players_is_an_audience() -> void:
	var audience: Audience = Audience.players([_character(1), _character(2)])
	assert_bool(audience.includes(_character(1))).is_true()
	assert_bool(audience.includes(_character(2))).is_true()


func test_everyone_is_an_audience() -> void:
	_host.world.move(_character(2), Place.on_map(SECOND_MAP, FAR_TILE, _character(2).location))
	assert_bool(Audience.everyone().includes(_character(2))).is_true()


func test_the_host_sends_a_result_only_to_its_audience() -> void:
	_act(func(context: ActionContext) -> void:
		context.tell({"type": "note", "id": 0}, Audience.player(_character(2)))
	)
	assert_array(_first.notes).is_empty()
	assert_array(_second.notes).has_size(1)


func test_a_result_for_everyone_reaches_clients_on_every_map() -> void:
	_host.world.move(_character(2), Place.on_map(SECOND_MAP, FAR_TILE, _character(2).location))
	_act(func(context: ActionContext) -> void: context.tell({"type": "note", "id": 0}, Audience.everyone()))
	assert_array(_first.notes).has_size(1)
	assert_array(_second.notes).has_size(1)


func test_each_result_of_one_action_has_its_own_audience() -> void:
	_act(func(context: ActionContext) -> void:
		context.tell({"type": "note", "id": 1}, Audience.player(_character(1)))
		context.tell({"type": "note", "id": 2}, Audience.player(_character(2)))
	)
	assert_int(_first.notes[0]["id"]).is_equal(1)
	assert_int(_second.notes[0]["id"]).is_equal(2)


func test_a_rule_can_tell_the_map_its_actor_moved_to() -> void:
	_host.world.move(_character(2), Place.on_map(SECOND_MAP, FAR_TILE, _character(2).location))
	_act(func(context: ActionContext) -> void:
		context.tell({"type": "note", "id": 0}, Audience.on_map(context.world, SECOND_MAP))
	)
	assert_array(_first.notes).is_empty()
	assert_array(_second.notes).has_size(1)


func test_what_a_client_hears_holds_no_audience() -> void:
	_act(func(context: ActionContext) -> void: context.tell({"type": "note", "id": 0}, Audience.everyone()))
	assert_bool(_first.notes[0].has("audience")).is_false()


func test_a_ready_result_goes_only_to_its_player() -> void:
	var turns: TurnCycle = TurnCycle.new(_host.world)
	var blocked: TestActions.Scripted = TestActions.Scripted.new()
	blocked.possible = false
	turns.set_action(_character(1), blocked)
	var results: Array[Dictionary] = turns.advance(0.0)
	assert_str(results[0]["type"]).is_equal("ready")
	assert_bool(TestActions.hears(results[0], _character(1))).is_true()
	assert_bool(TestActions.hears(results[0], _character(2))).is_false()
