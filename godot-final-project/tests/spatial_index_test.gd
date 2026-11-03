extends GdUnitTestSuite
# Checks that each map's tile index and Actor list stay right through every move
# Covers: Requirements/Objects#Location
# Covers: Requirements/Turn Rules#Who Acts

const TILE: Vector2i = Vector2i(3, 4)
const NEXT_TILE: Vector2i = Vector2i(4, 4)
const OTHER_MAP: int = 2

var _world: GameWorld
var _map: GameMap
var _cycle: TurnCycle


# Starts every test with a new game's two maps
func before_test() -> void:
	_world = TestContent.world()
	_map = _world.start_map()
	_cycle = TurnCycle.new(_world)


# Returns a new Slime on a tile
func _slime(map_id: int, tile: Vector2i) -> GameObject:
	var slime: GameObject = _world.builder.build("slime")
	_world.place(slime, map_id, tile)
	return slime


# Returns a new object that is no Actor on a tile
func _trail(tile: Vector2i) -> GameObject:
	var trail: GameObject = _world.builder.build("trail_to_forest")
	_world.place(trail, GameWorld.START_MAP, tile)
	return trail


func test_a_tile_lists_the_objects_on_it() -> void:
	var here: GameObject = _trail(TILE)
	_trail(NEXT_TILE)
	assert_array(_map.objects_at(TILE)).contains_exactly([here])


func test_an_empty_tile_lists_nothing() -> void:
	assert_array(_map.objects_at(Vector2i(0, 0))).is_empty()


func test_a_step_moves_an_object_in_the_tile_index() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, slime.place.at_tile(NEXT_TILE))
	assert_array(_map.objects_at(TILE)).is_empty()
	assert_array(_map.objects_at(NEXT_TILE)).contains_exactly([slime])


func test_a_step_keeps_an_objects_arrival_order() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_trail(NEXT_TILE)
	var order: Array[GameObject] = _map.objects.duplicate()
	_world.move(slime, slime.place.at_tile(NEXT_TILE))
	assert_array(_map.objects).is_equal(order)


func test_changing_maps_moves_an_object_in_both_tile_indexes() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, Place.on_map(OTHER_MAP, TILE, slime.location))
	assert_array(_map.objects_at(TILE)).is_empty()
	assert_array(_world.map_with_id(OTHER_MAP).objects_at(TILE)).contains_exactly([slime])


func test_going_nowhere_leaves_the_tile_index() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, Place.nowhere(slime.place))
	assert_array(_map.objects_at(TILE)).is_empty()


func test_removing_an_object_leaves_the_tile_index() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.remove(slime)
	assert_array(_map.objects_at(TILE)).is_empty()


func test_what_objects_at_returns_can_be_walked_while_objects_move() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	for object: GameObject in _map.objects_at(TILE):
		_world.move(object, object.place.at_tile(NEXT_TILE))
	assert_array(_map.objects_at(NEXT_TILE)).contains_exactly([slime])


func test_each_floor_of_a_tile_lists_its_own_objects() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	var first_floor: Place = Place.on_map(slime.map_id, TILE, slime.location, Place.FIRST_FLOOR)
	_world.move(slime, first_floor)
	assert_array(_map.objects_at(TILE)).is_empty()
	assert_array(_map.objects_at(TILE, Place.FIRST_FLOOR)).contains_exactly([slime])


func test_the_actor_list_holds_only_actors() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	var trail: GameObject = _trail(NEXT_TILE)
	assert_array(_map.actors()).contains([slime])
	assert_bool(_map.actors().has(trail)).is_false()


func test_the_actor_list_is_in_id_order_whoever_arrived_first() -> void:
	var first: GameObject = _slime(OTHER_MAP, TILE)
	var second: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(first, Place.on_map(GameWorld.START_MAP, NEXT_TILE, first.location))
	var ids: Array = _map.actors().map(func(actor: GameObject) -> int: return actor.id)
	var sorted: Array = ids.duplicate()
	sorted.sort()
	assert_array(ids).is_equal(sorted)
	assert_array(_map.actors()).contains([first, second])


func test_an_actor_leaves_the_list_when_it_changes_maps() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, Place.on_map(OTHER_MAP, TILE, slime.location))
	assert_bool(_map.actors().has(slime)).is_false()
	assert_array(_world.map_with_id(OTHER_MAP).actors()).contains([slime])


func test_a_step_does_not_repeat_an_actor() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, slime.place.at_tile(NEXT_TILE))
	assert_int(_map.actors().count(slime)).is_equal(1)


func test_an_actor_lying_as_an_item_takes_no_turns() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, Place.on_map(slime.map_id, TILE, Location.Kind.ITEM))
	assert_bool(_map.actors().has(slime)).is_false()


func test_an_actor_standing_up_takes_turns_again() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	_world.move(slime, Place.on_map(slime.map_id, TILE, Location.Kind.ITEM))
	_world.move(slime, Place.on_map(slime.map_id, TILE, Location.Kind.STANDING))
	assert_array(_map.actors()).contains([slime])


func test_an_actor_in_a_container_is_on_no_list() -> void:
	var slime: GameObject = _slime(GameWorld.START_MAP, TILE)
	var chest: GameObject = _trail(TILE)
	_world.move(slime, Place.in_container(chest.id, 0, Location.Kind.CONTAINER))
	assert_bool(_cycle.actors_on(_world.map_ids()).has(slime)).is_false()


func test_actors_on_goes_by_map_then_id_however_the_maps_are_named() -> void:
	var there: GameObject = _slime(OTHER_MAP, TILE)
	var here: GameObject = _slime(GameWorld.START_MAP, TILE)
	var actors: Array[GameObject] = _cycle.actors_on([OTHER_MAP, GameWorld.START_MAP, OTHER_MAP])
	assert_int(actors.count(there)).is_equal(1)
	assert_bool(actors.find(here) < actors.find(there)).is_true()
