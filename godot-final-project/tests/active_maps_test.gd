extends GdUnitTestSuite
# Checks that time moves only on maps where a player needs it, with one shared turn order
# Covers: Requirements/Turn Rules#Next Turn
# Covers: Requirements/Turn Rules#When Time Moves
# Covers: Requirements/Turn Rules#Pacing
# Covers: Requirements/Turn Rules#Who Acts
# Covers: Requirements/Turn Rules#Multiplayer and Defeat

const STEP: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_SECONDS: float = 0.2
const SECOND_MAP: int = 2
const FAR_TILE: Vector2i = Vector2i(5, 5)

var _world: GameWorld
var _turns: TurnCycle
var _first: GameObject
var _second: GameObject


# Starts every test with a player on each map
func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)
	_first = _world.player_in_slot(1)
	_second = NewGame.add_player(_world, 2)
	_world.move(_second, Place.on_map(SECOND_MAP, FAR_TILE, _second.location))


# Returns the Next Turn of an object
func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn


# Sets the Next Turn of an object
func _set_next_turn(object: GameObject, ticks: float) -> void:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	actor.next_turn = ticks


# Sets the SPD of an object
func _set_spd(object: GameObject, spd: int) -> void:
	var attributes: AttributesTag = object.tag(AttributesTag.NAME)
	var from_tags: int = Stats.attribute(object, AttributesTag.SPD) - attributes.change(AttributesTag.SPD)
	attributes.changes[AttributesTag.SPD] = spd - from_tags


# Puts a computer-controlled Actor on a map
func _npc_on(map_id: int) -> GameObject:
	var npc: GameObject = _world.builder.build("slime")
	_world.place(npc, map_id, Vector2i(1, 1))
	return npc


# Gives a player an action and runs the cycle without letting time pass
func _act(player: GameObject) -> void:
	_turns.set_action(player, ActionCatalog.make(STEP))
	_turns.advance(0.0)


# Returns the start map's exit
func _exit() -> GameObject:
	for object: GameObject in _world.start_map().objects:
		if object.has_tag(MapExitTag.NAME):
			return object
	assert(false, "The start map has no exit")
	return null


# Takes the first player through the start map's exit
func _take_exit() -> void:
	_world.move(_first, _first.place.at_tile(_exit().tile + Vector2i.LEFT))
	_act(_first)


func test_time_does_not_move_on_a_map_with_no_player_who_needs_it() -> void:
	var npc: GameObject = _npc_on(SECOND_MAP)
	_set_next_turn(npc, 40.0)
	_act(_first)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal(40.0)


func test_a_ready_npc_on_a_frozen_map_does_not_act() -> void:
	var npc: GameObject = _npc_on(SECOND_MAP)
	_act(_first)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal(0.0)


func test_time_moves_on_the_map_of_the_player_who_acts() -> void:
	var npc: GameObject = _npc_on(SECOND_MAP)
	var other: GameObject = _npc_on(GameWorld.START_MAP)
	_set_next_turn(npc, 300.0)
	_set_next_turn(other, 300.0)
	_act(_second)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal_approx(200.0, 0.000001)
	assert_float(_next_turn(other)).is_equal(300.0)


func test_two_maps_can_be_active_at_once() -> void:
	var here: GameObject = _npc_on(GameWorld.START_MAP)
	var there: GameObject = _npc_on(SECOND_MAP)
	_set_next_turn(here, 300.0)
	_set_next_turn(there, 300.0)
	_act(_first)
	_act(_second)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(here)).is_equal_approx(200.0, 0.000001)
	assert_float(_next_turn(there)).is_equal_approx(200.0, 0.000001)


func test_each_active_map_stops_when_its_own_player_is_done() -> void:
	var there: GameObject = _npc_on(SECOND_MAP)
	_set_next_turn(there, 300.0)
	_set_spd(_second, 200)
	_act(_second)
	_set_next_turn(_first, 100.0)
	_turns.advance(ONE_TURN_SECONDS * 10.0)
	assert_float(_next_turn(there)).is_equal_approx(250.0, 0.000001)


func test_an_npc_ready_when_time_stops_on_its_map_still_takes_its_turn() -> void:
	var there: GameObject = _npc_on(SECOND_MAP)
	_set_next_turn(there, 100.0)
	_act(_second)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(there)).is_equal(100.0)


func test_an_npc_ready_on_the_map_a_player_just_left_still_takes_its_turn() -> void:
	var npc: GameObject = _npc_on(GameWorld.START_MAP)
	_take_exit()
	assert_float(_next_turn(npc)).is_equal(100.0)


func test_a_map_a_player_left_stops_at_once() -> void:
	var npc: GameObject = _npc_on(GameWorld.START_MAP)
	_set_next_turn(npc, 300.0)
	_take_exit()
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal(300.0)


func test_the_map_a_player_arrives_on_starts_moving() -> void:
	var npc: GameObject = _npc_on(SECOND_MAP)
	_set_next_turn(npc, 300.0)
	_take_exit()
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(npc)).is_equal_approx(200.0, 0.000001)


func test_next_turn_keeps_counting_down_after_changing_maps() -> void:
	_take_exit()
	_turns.advance(ONE_TURN_SECONDS / 2.0)
	assert_float(_next_turn(_first)).is_equal_approx(50.0, 0.000001)


func test_the_rate_leaves_out_players_on_frozen_maps() -> void:
	_set_spd(_second, 300)
	_act(_first)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(_first)).is_equal(0.0)


func test_the_rate_uses_the_mean_spd_of_players_on_every_active_map() -> void:
	_set_spd(_second, 300)
	_set_next_turn(_first, 100.0)
	_set_next_turn(_second, 100.0)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(_next_turn(_first)).is_equal_approx(50.0, 0.000001)


func test_the_rate_changes_when_a_map_stops_during_an_advance() -> void:
	_set_spd(_second, 300)
	_set_next_turn(_first, 100.0)
	_set_next_turn(_second, 10.0)
	_turns.advance(0.12)
	assert_float(_next_turn(_first)).is_equal_approx(50.0, 0.000001)


func test_players_on_different_maps_share_the_turn_order() -> void:
	TestActions.remove_npcs(_world)
	_set_next_turn(_first, 100.0)
	_set_next_turn(_second, 100.0)
	_turns.set_action(_second, ActionCatalog.make(STEP))
	_turns.set_action(_first, ActionCatalog.make(STEP))
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(results[0]["id"]).is_equal(_first.id)
	assert_int(results[1]["id"]).is_equal(_second.id)


func test_a_player_with_no_action_on_a_frozen_map_is_not_told_they_are_ready() -> void:
	TestActions.remove_npcs(_world)
	_act(_first)
	var results: Array[Dictionary] = _turns.advance(ONE_TURN_SECONDS)
	assert_int(results.size()).is_equal(1)
	assert_int(results[0]["id"]).is_equal(_first.id)


func test_npcs_act_by_map_then_by_id_whatever_order_they_arrived_in() -> void:
	var first_id: GameObject = _npc_on(SECOND_MAP)
	var second_id: GameObject = _npc_on(SECOND_MAP)
	var third_id: GameObject = _npc_on(GameWorld.START_MAP)
	_world.move(first_id, Place.on_map(GameWorld.START_MAP, Vector2i(2, 2), first_id.location))
	_world.move(first_id, Place.on_map(SECOND_MAP, Vector2i(2, 2), first_id.location))
	var order: Array[GameObject] = _turns.actors_on([SECOND_MAP, GameWorld.START_MAP])
	assert_int(order.find(third_id)).is_less(order.find(_second))
	assert_array(order.slice(-3)).contains_exactly([_second, first_id, second_id])
