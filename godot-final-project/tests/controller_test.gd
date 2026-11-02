extends GdUnitTestSuite
# Checks that every Actor gets its actions from a controller, and that NPCs act through the same path as players
# Covers: Requirements/Turn Rules#What a Turn Costs
# Covers: Requirements/Turn Rules#Who Acts
# Covers: Requirements/Turn Rules#Multiplayer and Defeat

const ONE_TURN_TICKS: float = 100.0
const ONE_TURN_SECONDS: float = 0.2
const STEP: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject


# Starts every test on a fresh world
func before_test() -> void:
	_world = NewGame.start()
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)


# Puts a computer-controlled Actor on the map, trying an action if one is given
func _place_npc(tile: Vector2i, action: Action = null) -> GameObject:
	var npc: GameObject = GameObject.new()
	npc.add_tag(AttributesTag.new({AttributesTag.SPD: 100}))
	npc.add_tag(ActorTag.new(Relations.DEFAULT_HOSTILE))
	_world.place(npc, GameWorld.START_MAP, tile)
	if action != null:
		var actor: ActorTag = npc.tag(ActorTag.NAME)
		actor.controller = TestActions.Trying.new(action)
	return npc


# Returns the Next Turn of an object
func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn


# Starts time moving on the player's map
func _start_time() -> void:
	_turns.set_action(_player, ActionCatalog.make(STEP))
	_turns.advance(0.0)


func test_a_new_actor_is_under_computer_control() -> void:
	var actor: ActorTag = _place_npc(Vector2i(1, 1)).tag(ActorTag.NAME)
	assert_bool(actor.controller is ComputerControl).is_true()


func test_a_character_in_a_slot_is_under_player_control() -> void:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	assert_bool(actor.controller is PlayerControl).is_true()


func test_a_loaded_character_is_under_player_control() -> void:
	var saved: Variant = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_world, "2026-11-01 00:00:00")))
	var loaded: GameWorld = WorldSave.from_data(saved, ContentFile.load_folder(ContentFile.FOLDER))
	var actor: ActorTag = loaded.player_in_slot(1).tag(ActorTag.NAME)
	assert_bool(actor.controller is PlayerControl).is_true()


func test_each_actor_has_a_controller_of_its_own() -> void:
	var first: ActorTag = _place_npc(Vector2i(1, 1)).tag(ActorTag.NAME)
	var second: ActorTag = _place_npc(Vector2i(2, 1)).tag(ActorTag.NAME)
	assert_bool(first.controller == second.controller).is_false()


func test_computer_control_only_waits_for_now() -> void:
	var control: ComputerControl = ComputerControl.new()
	assert_bool(control.next_action(_world, _place_npc(Vector2i(1, 1))) is WaitAction).is_true()


func test_a_wait_is_one_turn_that_clients_hear_nothing_of() -> void:
	var context: ActionContext = ActionContext.new(_world)
	var wait: WaitAction = WaitAction.new()
	assert_bool(wait.can_apply(_world, _player)).is_true()
	assert_int(wait.cost(_world, _player)).is_equal(1)
	assert_bool(wait.step(context, _player)).is_false()
	assert_array(context.results).is_empty()


func test_an_npc_runs_the_action_its_controller_supplies() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new()
	_place_npc(Vector2i(1, 1), action)
	_start_time()
	assert_int(action.steps_taken).is_equal(1)


func test_an_npc_pays_what_its_action_costs_before_it_runs() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(3)
	var npc: GameObject = _place_npc(Vector2i(1, 1), action)
	_start_time()
	assert_float(action.next_turns_seen[0]).is_equal(3.0 * ONE_TURN_TICKS)
	assert_float(_next_turn(npc)).is_equal(3.0 * ONE_TURN_TICKS)


func test_an_npc_action_that_cannot_happen_becomes_a_wait() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(3)
	action.possible = false
	var npc: GameObject = _place_npc(Vector2i(1, 1), action)
	_start_time()
	assert_int(action.steps_taken).is_equal(0)
	assert_float(_next_turn(npc)).is_equal(ONE_TURN_TICKS)


func test_an_npc_turn_costs_at_least_one_turn() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(0)
	var npc: GameObject = _place_npc(Vector2i(1, 1), action)
	_start_time()
	assert_int(action.steps_taken).is_equal(1)
	assert_float(_next_turn(npc)).is_equal(ONE_TURN_TICKS)


func test_an_npc_action_that_continues_stays_until_it_finishes() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1, 2)
	_place_npc(Vector2i(1, 1), action)
	_start_time()
	_turns.set_action(_player, ActionCatalog.make(STEP))
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(2)
	_turns.set_action(_player, ActionCatalog.make(STEP))
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(2)


func test_an_npc_action_that_stops_being_possible_becomes_a_wait() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new(1, 3)
	var npc: GameObject = _place_npc(Vector2i(1, 1), action)
	_start_time()
	action.possible = false
	_turns.set_action(_player, ActionCatalog.make(STEP))
	_turns.advance(ONE_TURN_SECONDS)
	assert_int(action.steps_taken).is_equal(1)
	assert_float(_next_turn(npc)).is_equal(ONE_TURN_TICKS)


func test_what_an_npc_does_reaches_the_cycles_results() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new()
	action.on_step = func(context: ActionContext) -> void:
		context.tell({"type": "note", "id": 0}, Audience.on_map(_world, GameWorld.START_MAP))
	_place_npc(Vector2i(1, 1), action)
	_turns.set_action(_player, ActionCatalog.make(STEP))
	var notes: Array[Dictionary] = _turns.advance(0.0).filter(func(result: Dictionary) -> bool: return result["type"] == "note")
	assert_int(notes.size()).is_equal(1)
	assert_bool(TestActions.hears(notes[0], _player)).is_true()


func test_an_npc_defeated_earlier_in_a_pass_does_not_act() -> void:
	var victim_action: TestActions.Scripted = TestActions.Scripted.new()
	var action: TestActions.Scripted = TestActions.Scripted.new()
	_place_npc(Vector2i(1, 1), action)
	var victim: GameObject = _place_npc(Vector2i(2, 1), victim_action)
	action.on_step = func(context: ActionContext) -> void: context.world.remove(victim)
	_start_time()
	assert_int(action.steps_taken).is_equal(1)
	assert_int(victim_action.steps_taken).is_equal(0)
	assert_float(_next_turn(victim)).is_equal(0.0)


func test_an_npc_moved_off_the_map_earlier_in_a_pass_does_not_act() -> void:
	var moved_action: TestActions.Scripted = TestActions.Scripted.new()
	var action: TestActions.Scripted = TestActions.Scripted.new()
	_place_npc(Vector2i(1, 1), action)
	var moved: GameObject = _place_npc(Vector2i(2, 1), moved_action)
	action.on_step = func(context: ActionContext) -> void: context.world.move(moved, Place.nowhere(moved.place))
	_start_time()
	assert_int(moved_action.steps_taken).is_equal(0)


func test_a_later_npc_still_acts_after_one_was_defeated() -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new()
	var last_action: TestActions.Scripted = TestActions.Scripted.new()
	_place_npc(Vector2i(1, 1), action)
	var victim: GameObject = _place_npc(Vector2i(2, 1))
	_place_npc(Vector2i(3, 1), last_action)
	action.on_step = func(context: ActionContext) -> void: context.world.remove(victim)
	_start_time()
	assert_int(last_action.steps_taken).is_equal(1)
