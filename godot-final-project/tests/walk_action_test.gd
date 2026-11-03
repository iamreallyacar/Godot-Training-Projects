extends GdUnitTestSuite
# Checks walking to a clicked tile over several turns
# Covers: Requirements/Controls#Pathfinding
# Covers: Requirements/Turn Rules#Player Actions Over Several Turns
# Covers: Requirements/Auto Combat#Single Attacks
# Covers: Requirements/Objects#Click Resolution

const START: Vector2i = Vector2i(5, 5)
const MOST_TURNS_TO_FINISH: int = 200
const ONE_TURN_SECONDS: float = 0.2
const AROUND: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1),
]

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject
var _map: GameMap


func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)
	_map = _world.start_map()
	_world.move(_player, _player.place.at_tile(START))


func _enemy_at(tile: Vector2i) -> GameObject:
	var enemy: GameObject = _world.builder.build("slime")
	_world.place(enemy, _map.id, tile)
	return enemy


func _exit() -> GameObject:
	for object: GameObject in _map.objects:
		if object.has_tag(MapExitTag.NAME):
			return object
	assert(false, "The start map has an exit")
	return null


func _click(tile: Vector2i, focus: int = 0) -> Array[Dictionary]:
	var message: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": tile, "focus": focus}
	_turns.set_action(_player, ActionCatalog.make(message))
	return _turns.advance(0.0)


func _action() -> Action:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	return actor.controller.action


func _next_turn() -> float:
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	return actor.next_turn


# Returns the results of the walk's remaining turns
func _finish_walking() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for turn: int in MOST_TURNS_TO_FINISH:
		if _action() == null:
			return results
		results.append_array(_turns.advance(ONE_TURN_SECONDS))
	fail("The walk never finished")
	return results


func test_a_click_on_a_free_tile_takes_one_step_on_the_players_turn() -> void:
	_click(START + Vector2i(3, 0))
	assert_vector(_player.tile).is_equal(START + Vector2i(1, 0))
	assert_float(_next_turn()).is_greater(0.0)


func test_the_walk_continues_over_turns_to_the_clicked_tile() -> void:
	_click(START + Vector2i(3, 0))
	_finish_walking()
	assert_vector(_player.tile).is_equal(START + Vector2i(3, 0))


func test_each_step_tells_clients_the_character_moved() -> void:
	var moved: int = 0
	for result: Dictionary in _click(START + Vector2i(3, 0)) + _finish_walking():
		if result["type"] == "moved":
			moved += 1
	assert_int(moved).is_equal(3)


func test_a_diagonal_walk_takes_as_many_steps_as_the_longer_side() -> void:
	var moved: int = 0
	for result: Dictionary in _click(START + Vector2i(4, 2)) + _finish_walking():
		if result["type"] == "moved":
			moved += 1
	assert_vector(_player.tile).is_equal(START + Vector2i(4, 2))
	assert_int(moved).is_equal(4)


func test_a_walk_goes_around_an_enemy_character() -> void:
	_enemy_at(START + Vector2i(1, 0))
	_click(START + Vector2i(2, 0))
	_finish_walking()
	assert_vector(_player.tile).is_equal(START + Vector2i(2, 0))


func test_an_unreachable_tile_walks_to_the_nearest_reachable_tile() -> void:
	var destination: Vector2i = START + Vector2i(4, 0)
	_map.set_ground(destination, Terrain.Ground.WATER)
	_click(destination)
	_finish_walking()
	assert_int(maxi(absi(_player.tile.x - destination.x), absi(_player.tile.y - destination.y))).is_equal(1)


func test_a_walk_is_recalculated_when_the_next_tile_becomes_blocked() -> void:
	_click(START + Vector2i(3, 0))
	_enemy_at(START + Vector2i(2, 0))
	_finish_walking()
	assert_vector(_player.tile).is_equal(START + Vector2i(3, 0))


func test_a_walk_with_no_way_forward_stops_and_that_stop_costs_no_turn() -> void:
	_click(START + Vector2i(3, 0))
	_turns.advance(ONE_TURN_SECONDS)
	var stuck_at: Vector2i = _player.tile
	for direction: Vector2i in AROUND:
		_enemy_at(stuck_at + direction)
	var paid: float = _next_turn()
	_turns.advance(0.0)
	assert_object(_action()).is_null()
	assert_vector(_player.tile).is_equal(stuck_at)
	assert_float(_next_turn()).is_equal(paid)


func test_a_click_with_nowhere_to_go_costs_no_turn() -> void:
	for direction: Vector2i in AROUND:
		_enemy_at(START + direction)
	var results: Array[Dictionary] = _click(START + Vector2i(5, 0))
	assert_vector(_player.tile).is_equal(START)
	assert_float(_next_turn()).is_equal(0.0)
	assert_str(results[0]["type"]).is_equal("ready")


func test_a_new_click_replaces_the_walk_and_starts_on_the_next_turn() -> void:
	_click(START + Vector2i(5, 0))
	var new_destination: Vector2i = _player.tile + Vector2i(0, 2)
	_click(new_destination)
	assert_vector(_player.tile).is_equal(START + Vector2i(1, 0))
	_finish_walking()
	assert_vector(_player.tile).is_equal(new_destination)


func test_a_key_press_interrupts_a_walk() -> void:
	_click(START + Vector2i(5, 0))
	_turns.set_action(_player, MoveAction.new(Vector2i(0, 1)))
	_finish_walking()
	assert_vector(_player.tile).is_equal(START + Vector2i(1, 1))


func test_a_click_outside_the_map_walks_to_the_nearest_edge() -> void:
	_click(Vector2i(-3, START.y))
	_finish_walking()
	assert_int(_player.tile.x).is_equal(0)


func test_a_click_outside_the_map_from_the_edge_costs_no_turn() -> void:
	_world.move(_player, _player.place.at_tile(Vector2i(0, START.y)))
	_click(Vector2i(-1, START.y))
	assert_float(_next_turn()).is_equal(0.0)


func test_a_walk_goes_around_an_exit_it_was_not_sent_to() -> void:
	var exit_tile: Vector2i = _exit().tile
	_world.move(_player, _player.place.at_tile(exit_tile - Vector2i(1, 0)))
	_click(exit_tile + Vector2i(1, 0))
	_finish_walking()
	assert_int(_player.map_id).is_equal(_map.id)
	assert_vector(_player.tile).is_equal(exit_tile + Vector2i(1, 0))


func test_a_walk_to_an_exit_takes_it_and_ends() -> void:
	var exit_tile: Vector2i = _exit().tile
	_world.move(_player, _player.place.at_tile(exit_tile - Vector2i(3, 0)))
	_click(exit_tile, _exit().id)
	_finish_walking()
	assert_int(_player.map_id).is_not_equal(_map.id)


func test_clicking_an_enemy_out_of_reach_walks_beside_it_and_does_not_attack() -> void:
	var enemy: GameObject = _enemy_at(START + Vector2i(4, 0))
	var results: Array[Dictionary] = _click(enemy.tile, enemy.id) + _finish_walking()

	# The enemy comes to meet the player, so where they meet depends on who moved
	assert_int(Pathfinding.tiles_apart(enemy.tile, _player.tile)).is_equal(1)
	var player_attacks: Array[Dictionary] = results.filter(func(result: Dictionary) -> bool:
		return result["type"] == "attacked" and result["id"] == _player.id)
	assert_array(player_attacks).is_empty()


func test_walking_at_an_enemy_does_not_chase_it_when_it_moves() -> void:
	var enemy: GameObject = _enemy_at(START + Vector2i(4, 0))
	var clicked_tile: Vector2i = enemy.tile
	_click(clicked_tile, enemy.id)
	_world.move(enemy, enemy.place.at_tile(enemy.tile + Vector2i(10, 0)))
	_finish_walking()
	assert_vector(_player.tile).is_equal(clicked_tile - Vector2i(1, 0))


func test_walk_is_active_on_any_tile_and_ranks_below_the_rest() -> void:
	var enemy: GameObject = _enemy_at(START + Vector2i(1, 0))
	var empty: Click = Click.new(_world, _player, Interaction.LEFT, START + Vector2i(3, 0), null)
	var on_enemy: Click = Click.new(_world, _player, Interaction.LEFT, enemy.tile, enemy)
	assert_object(InteractionCatalog.chosen(empty)).is_instanceof(WalkInteraction)
	assert_object(InteractionCatalog.chosen(on_enemy)).is_instanceof(AttackInteraction)


func test_walking_is_not_listed_on_the_players_own_tile() -> void:
	var own_tile: Click = Click.new(_world, _player, Click.NO_BUTTON, START, null)
	assert_array(InteractionCatalog.listed(own_tile)["middle"]).is_empty()


func test_the_next_step_waits_for_the_players_next_turn() -> void:
	_click(START + Vector2i(30, 30))
	var tile_before: Vector2i = _player.tile
	_turns.advance(0.01)
	assert_vector(_player.tile).is_equal(tile_before)
