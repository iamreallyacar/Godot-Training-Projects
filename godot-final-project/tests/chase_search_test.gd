extends GdUnitTestSuite
# Checks the search an NPC makes each turn, which must stay cheap on a real map
# Covers: Requirements/NPC AI#Enemy Behavior

const FROM: Vector2i = Vector2i(10, 10)

var _world: GameWorld
var _map: GameMap
var _walker: GameObject


# Starts every test with a character on open ground
func before_test() -> void:
	_world = TestContent.world()
	_map = _world.start_map()
	_walker = _world.builder.build("slime")
	_world.place(_walker, _map.id, FROM)


func _wall_at(x: int, from_y: int, to_y: int) -> void:
	for y: int in range(from_y, to_y + 1):
		_map.set_ground(Vector2i(x, y), Terrain.Ground.WATER)


func test_a_step_goes_straight_on_open_ground() -> void:
	assert_vector(Pathfinding.step_towards(_world, _walker, FROM + Vector2i(5, 0), 0)).is_equal(FROM + Vector2i(1, 0))


func test_a_step_goes_diagonally_when_that_is_the_way() -> void:
	assert_vector(Pathfinding.step_towards(_world, _walker, FROM + Vector2i(5, 5), 0)).is_equal(FROM + Vector2i(1, 1))


func test_within_the_stopping_distance_it_stays() -> void:
	assert_vector(Pathfinding.step_towards(_world, _walker, FROM + Vector2i(1, 0), 1)).is_equal(FROM)


func test_on_the_tile_it_stays() -> void:
	assert_vector(Pathfinding.step_towards(_world, _walker, FROM, 0)).is_equal(FROM)


func test_the_steps_around_a_wall_are_as_few_as_a_full_search_finds() -> void:
	_wall_at(12, 6, 14)
	var destination: Vector2i = FROM + Vector2i(5, 0)
	var fewest: int = Pathfinding.path_towards(_world, _walker, destination).size()
	var taken: int = 0
	while _walker.tile != destination and taken < 30:
		var next: Vector2i = Pathfinding.step_towards(_world, _walker, destination, 0)
		_world.move(_walker, _walker.place.at_tile(next))
		taken += 1
	assert_int(taken).is_equal(fewest)


func test_with_no_way_through_it_gets_as_near_as_it_can_and_then_stays() -> void:
	for y: int in range(0, GameWorld.WILD_MAP_SIZE):
		_map.set_ground(Vector2i(12, y), Terrain.Ground.WATER)
	var destination: Vector2i = Vector2i(14, 10)
	for _turn: int in 3:
		var next: Vector2i = Pathfinding.step_towards(_world, _walker, destination, 0)
		_world.move(_walker, _walker.place.at_tile(next))
	assert_int(_walker.tile.x).is_equal(11)
	assert_vector(Pathfinding.step_towards(_world, _walker, destination, 0)).is_equal(_walker.tile)
