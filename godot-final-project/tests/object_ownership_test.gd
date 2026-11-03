extends GdUnitTestSuite
# Checks that the world owns every object by id and that world.move alone changes a place
# Covers: Requirements/Objects#Location
# Covers: Requirements/Multiplayer#Character Slots

const SCRIPTS: String = "res://scripts/"
const TILE: Vector2i = Vector2i(3, 4)
const CHEST_SLOT: int = 0
const OTHER_MAP: int = 2

var _world: GameWorld
var _chest: GameObject
var _coin: GameObject


# Starts every test with two maps and two objects on the first
func before_test() -> void:
	_world = GameWorld.new()
	_world.add_map("Field")
	_world.add_map("Forest")
	_chest = GameObject.new()
	_coin = GameObject.new()
	_world.place(_chest, GameWorld.START_MAP, TILE)
	_world.place(_coin, GameWorld.START_MAP, TILE)


# Returns the place of the coin inside the chest
func _in_chest() -> Place:
	return Place.in_container(_chest.id, CHEST_SLOT, Location.Kind.CONTAINER)


# Returns the paths of every script under a folder
func _script_paths(folder: String) -> Array[String]:
	var paths: Array[String] = []
	for sub: String in DirAccess.get_directories_at(folder):
		paths.append_array(_script_paths(folder + sub + "/"))
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			paths.append(folder + file)
	return paths


func test_the_world_finds_an_object_by_id() -> void:
	assert_object(_world.object_with_id(_coin.id)).is_same(_coin)
	assert_bool(_world.has_object(_coin.id)).is_true()


func test_the_world_lists_every_object() -> void:
	assert_array(_world.objects()).contains_exactly_in_any_order([_chest, _coin])


func test_asking_for_an_object_that_does_not_exist_fails() -> void:
	await assert_error(func() -> void: _world.object_with_id(99)) \
		.is_runtime_error("Assertion failed: No object has id 99")


func test_a_removed_object_is_gone_from_the_world_and_its_map() -> void:
	var id: int = _coin.id
	_world.remove(_coin)
	assert_bool(_world.has_object(id)).is_false()
	assert_bool(_coin.place.is_nowhere()).is_true()
	assert_bool(_world.start_map().objects.has(_coin)).is_false()


func test_removing_an_object_that_holds_others_fails() -> void:
	_world.move(_coin, _in_chest())
	await assert_error(func() -> void: _world.remove(_chest)) \
		.is_runtime_error("Assertion failed: Object %d still holds objects, and nothing says where they go" % _chest.id)


func test_only_objects_of_the_world_can_move() -> void:
	await assert_error(func() -> void: _world.move(GameObject.new(), Place.nowhere())) \
		.is_runtime_error("Assertion failed: Object 0 is not in this world")


func test_moving_to_a_tile_off_the_map_fails() -> void:
	await assert_error(func() -> void: _world.move(_coin, _coin.place.at_tile(Vector2i(50, 0)))) \
		.is_runtime_error("Assertion failed: Tile (50, 0) is outside a 50 x 50 map")


func test_moving_to_a_map_that_does_not_exist_fails() -> void:
	await assert_error(func() -> void: _world.move(_coin, Place.on_map(9, TILE, Location.Kind.FIXED))) \
		.is_runtime_error("Assertion failed: There is no map 9")


func test_a_failed_move_changes_nothing() -> void:
	var from: Place = _coin.place
	await assert_error(func() -> void: _world.move(_coin, _coin.place.at_tile(Vector2i(50, 0)))) \
		.is_runtime_error("Assertion failed: Tile (50, 0) is outside a 50 x 50 map")
	assert_object(_coin.place).is_same(from)
	assert_array(_world.start_map().objects_at(TILE)).contains([_coin])


func test_an_object_can_change_maps_and_keep_its_location() -> void:
	_world.move(_coin, Place.on_map(OTHER_MAP, TILE, _coin.location))
	assert_int(_coin.map_id).is_equal(OTHER_MAP)
	assert_bool(_world.start_map().objects.has(_coin)).is_false()
	assert_array(_world.map_with_id(OTHER_MAP).objects).contains([_coin])
	assert_int(_coin.location).is_equal(Location.Kind.FIXED)


func test_an_object_moves_into_a_container() -> void:
	_world.move(_coin, _in_chest())
	assert_array(_chest.contents).contains([_coin])
	assert_bool(_world.start_map().objects.has(_coin)).is_false()
	assert_int(_coin.map_id).is_equal(GameObject.NO_MAP)
	assert_int(_coin.location).is_equal(Location.Kind.CONTAINER)


func test_an_object_moves_out_of_a_container() -> void:
	_world.move(_coin, _in_chest())
	_world.move(_coin, Place.on_map(GameWorld.START_MAP, TILE, Location.Kind.ITEM))
	assert_array(_chest.contents).is_empty()
	assert_array(_world.start_map().objects).contains([_coin])


func test_an_object_cannot_go_in_a_container_that_does_not_exist() -> void:
	await assert_error(func() -> void: _world.move(_coin, Place.in_container(99, 0, Location.Kind.CONTAINER))) \
		.is_runtime_error("Assertion failed: No object has id 99")


func test_an_object_cannot_go_inside_itself() -> void:
	await assert_error(func() -> void: _world.move(_chest, _in_chest())) \
		.is_runtime_error("Assertion failed: Object %d would end up inside itself" % _chest.id)


func test_an_object_cannot_go_inside_what_it_holds() -> void:
	_world.move(_coin, _in_chest())
	var inside_coin: Place = Place.in_container(_coin.id, 0, Location.Kind.CONTAINER)
	await assert_error(func() -> void: _world.move(_chest, inside_coin)) \
		.is_runtime_error("Assertion failed: Object %d would end up inside itself" % _chest.id)


func test_an_object_nowhere_is_still_in_the_world() -> void:
	var left: Place = _coin.place
	_world.move(_coin, Place.nowhere(left))
	assert_object(_world.object_with_id(_coin.id)).is_same(_coin)
	assert_bool(_world.start_map().objects.has(_coin)).is_false()
	assert_object(_coin.place.returns_to).is_same(left)


func test_an_object_nowhere_comes_back_with_its_location() -> void:
	var world: GameWorld = TestContent.world()
	var character: GameObject = world.player_in_slot(1)
	var tile: Vector2i = character.tile
	world.move(character, Place.nowhere(character.place))
	world.move(character, character.place.returns_to)
	assert_object(character.tile).is_equal(tile)
	assert_int(character.location).is_equal(Location.Kind.STANDING)
	assert_array(world.start_map().actors()).contains([character])


func test_asking_where_an_object_is_on_its_map_fails_when_it_is_on_none() -> void:
	_world.move(_coin, Place.nowhere())
	await assert_error(func() -> void: _coin.tile) \
		.is_runtime_error("Assertion failed: Object %d is on no tile" % _coin.id)


func test_tile_cannot_be_written() -> void:
	await assert_error(func() -> void: _coin.tile = TILE) \
		.is_runtime_error("Assertion failed: Only GameWorld.move changes a place")


func test_map_id_cannot_be_written() -> void:
	await assert_error(func() -> void: _coin.map_id = OTHER_MAP) \
		.is_runtime_error("Assertion failed: Only GameWorld.move changes a place")


func test_location_cannot_be_written() -> void:
	await assert_error(func() -> void: _coin.location = Location.Kind.ITEM) \
		.is_runtime_error("Assertion failed: Only GameWorld.move changes a place")


func test_only_the_world_writes_a_place() -> void:
	var writes: RegEx = RegEx.create_from_string("\\.place\\s*=[^=]")
	for path: String in _script_paths(SCRIPTS):
		if path.ends_with("/game_world.gd"):
			continue
		assert_object(writes.search(FileAccess.get_file_as_string(path))).override_failure_message(path).is_null()


func test_a_slot_finds_its_character_without_asking_the_others() -> void:
	var world: GameWorld = TestContent.world()
	var character: GameObject = world.player_in_slot(1)
	assert_int(world.slot_of(character)).is_equal(1)
	assert_bool(world.is_player(character)).is_true()
	assert_bool(world.is_player(world.start_map().objects[1])).is_false()


func test_slot_of_something_with_no_slot_fails() -> void:
	await assert_error(func() -> void: _world.slot_of(_coin)) \
		.is_runtime_error("Assertion failed: Object %d has no slot" % _coin.id)
