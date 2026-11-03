extends GdUnitTestSuite
# Checks the event raised on an Actor as its turn starts
# Covers: Requirements/Turn Rules#Next Turn
# Covers: Requirements/Turn Rules#What a Turn Costs

const ONE_TURN_SECONDS: float = 0.2

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject
var _heard: Array[String] = []
var _hearing: TestEvents.Hearing


func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)
	_world.move(_player, _player.place.at_tile(Vector2i(5, 5)))
	_heard = []
	_hearing = TestEvents.Hearing.new("Listening", [ActorTag.TURN_STARTED], _heard)
	_player.add_tag(_hearing)


func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn


func _place_npc(action: Action) -> GameObject:
	var npc: GameObject = _world.builder.build("slime")
	_world.place(npc, GameWorld.START_MAP, Vector2i(9, 9))
	var actor: ActorTag = npc.tag(ActorTag.NAME)
	actor.controller = TestActions.Trying.new(action)
	return npc


func test_an_actor_hears_its_turn_start() -> void:
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	assert_array(_heard).contains(["Listening:turn_started"])


func test_each_turn_of_an_action_that_continues_starts_a_turn() -> void:
	_turns.set_action(_player, TestActions.Scripted.new(1, 2))
	_turns.advance(0.0)
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(_heard.filter(func(note: String) -> bool: return note == "Listening:turn_started").size()).is_equal(2)


func test_an_action_that_does_nothing_starts_no_turn() -> void:
	var impossible: TestActions.Scripted = TestActions.Scripted.new()
	impossible.possible = false
	_turns.set_action(_player, impossible)
	_turns.advance(0.0)
	assert_array(_heard).is_empty()


func test_the_turn_is_paid_and_the_action_has_not_run_when_the_turn_starts() -> void:
	var paid: Array[float] = []
	var tile_at_start: Array[Vector2i] = []
	_hearing.on_event = func(_event: GameEvent, _context: ActionContext) -> void:
		paid.append(_next_turn(_player))
		tile_at_start.append(_player.tile)
	_turns.set_action(_player, MoveAction.new(Vector2i(1, 0)))
	_turns.advance(0.0)
	assert_float(paid[0]).is_greater(0.0)
	assert_vector(tile_at_start[0]).is_equal(Vector2i(5, 5))
	assert_vector(_player.tile).is_equal(Vector2i(6, 5))


func test_an_npc_turn_starts_too() -> void:
	var npc_heard: Array[String] = []
	var npc: GameObject = _place_npc(WaitAction.new())
	npc.add_tag(TestEvents.Hearing.new("Npc", [ActorTag.TURN_STARTED], npc_heard))
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	assert_array(npc_heard).contains(["Npc:turn_started"])


func test_a_subscriber_hears_every_actors_turn_start() -> void:
	var heard: Array[String] = []
	_world.subscribe(ActorTag.TURN_STARTED, TestEvents.Subscriber.new("World", heard))
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	assert_array(heard).contains(["World:turn_started"])


func test_an_actor_gone_at_its_turn_start_does_not_act() -> void:
	var scripted: TestActions.Scripted = TestActions.Scripted.new()
	var npc: GameObject = _place_npc(scripted)
	var npc_hearing: TestEvents.Hearing = TestEvents.Hearing.new("Npc", [ActorTag.TURN_STARTED], [])
	npc_hearing.on_event = func(_event: GameEvent, context: ActionContext) -> void:
		DefeatRules.defeat(npc, context)
	npc.add_tag(npc_hearing)
	_turns.set_action(_player, WaitAction.new())
	_turns.advance(0.0)
	assert_bool(_world.has_object(npc.id)).is_false()
	assert_int(scripted.steps_taken).is_equal(0)


func test_an_action_a_turn_start_makes_impossible_is_dropped_with_the_turn_spent() -> void:
	var scripted: TestActions.Scripted = TestActions.Scripted.new()
	_hearing.on_event = func(_event: GameEvent, _context: ActionContext) -> void:
		scripted.possible = false
	_turns.set_action(_player, scripted)
	_turns.advance(0.0)
	assert_int(scripted.steps_taken).is_equal(0)
	assert_float(_next_turn(_player)).is_greater(0.0)
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	assert_object(actor.controller.action).is_null()


func test_the_player_is_told_ready_after_a_dropped_action_is_paid_off() -> void:
	var scripted: TestActions.Scripted = TestActions.Scripted.new()
	_hearing.on_event = func(_event: GameEvent, _context: ActionContext) -> void:
		scripted.possible = false
	_turns.set_action(_player, scripted)
	_turns.advance(0.0)
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(results.filter(func(result: Dictionary) -> bool: return result["type"] == "ready").size()).is_equal(1)
