extends GdUnitTestSuite
# Checks map size, object placement and what a map tells clients
# Covers: Requirements/World#Map Properties
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/Objects#Location


# Returns a world with one map, of an id, to place objects on
func _world_with_map(map_id: int = 1) -> GameWorld:
	var world: GameWorld = GameWorld.new()
	for _map: int in map_id:
		world.add_map("Field")
	return world


# Returns an object with a name and a sprite
func _object() -> GameObject:
	var object: GameObject = GameObject.new()
	object.add_tag(ObjectTag.new(TagDefinition.from_data({
		"name": "Rock",
		"description": "A tag for tests.",
		"requires": [],
		"exclusive_group": "",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["everywhere"],
		"properties": {"name": "Rock", "sprite": "res://icon.svg"},
		"reacts_to": [],
	})))
	return object


func test_wild_map_is_fifty_tiles_square() -> void:
	var map: GameMap = GameMap.new(1, 50, "Field")
	assert_int(map.size).is_equal(50)


func test_a_map_has_a_biome() -> void:
	assert_str(GameMap.new(1, 50, "Forest").biome).is_equal("Forest")


func test_tile_inside_only_within_the_map() -> void:
	var map: GameMap = GameMap.new(1, 50, "Field")
	assert_bool(map.is_inside(Vector2i(0, 0))).is_true()
	assert_bool(map.is_inside(Vector2i(49, 49))).is_true()
	assert_bool(map.is_inside(Vector2i(50, 0))).is_false()
	assert_bool(map.is_inside(Vector2i(0, -1))).is_false()


func test_placing_an_object_sets_its_tile() -> void:
	var world: GameWorld = _world_with_map()
	var object: GameObject = _object()
	world.place(object, 1, Vector2i(3, 4))
	assert_object(object.tile).is_equal(Vector2i(3, 4))
	assert_array(world.start_map().objects).contains([object])


func test_a_placed_object_knows_its_map() -> void:
	var world: GameWorld = _world_with_map(3)
	var object: GameObject = _object()
	world.place(object, 3, Vector2i(3, 4))
	assert_int(object.map_id).is_equal(3)


func test_a_removed_object_is_on_no_map() -> void:
	var world: GameWorld = _world_with_map(3)
	var object: GameObject = _object()
	world.place(object, 3, Vector2i(3, 4))
	world.remove(object)
	assert_int(object.map_id).is_equal(GameObject.NO_MAP)


func test_placing_an_object_gives_it_its_id() -> void:
	var world: GameWorld = _world_with_map()
	var object: GameObject = _object()
	world.place(object, 1, Vector2i(3, 4))
	assert_int(object.id).is_equal(1)


func test_placing_an_object_twice_fails() -> void:
	var world: GameWorld = _world_with_map()
	var object: GameObject = _object()
	world.place(object, 1, Vector2i(3, 4))
	await assert_error(func() -> void: world.add(object)) \
		.is_runtime_error("Assertion failed: Object 1 is in a world already")


func test_a_character_stands_on_its_tile() -> void:
	var world: GameWorld = _world_with_map()
	var object: GameObject = GameObject.new()
	var catalog: TagCatalog = TagCatalog.new()
	catalog.give(object, [
		{"tag": "Actor", "properties": {}, "values": {"group": "Default Hostile"}},
		{"tag": "Character", "properties": {}, "values": {}},
	])
	world.place(object, 1, Vector2i(1, 1))
	assert_int(object.location).is_equal(Location.Kind.STANDING)


func test_an_object_that_is_not_a_character_is_fixed() -> void:
	var world: GameWorld = _world_with_map()
	var object: GameObject = _object()
	world.place(object, 1, Vector2i(1, 1))
	assert_int(object.location).is_equal(Location.Kind.FIXED)


func test_objects_at_finds_only_the_objects_on_a_tile() -> void:
	var world: GameWorld = _world_with_map()
	var here: GameObject = _object()
	world.place(here, 1, Vector2i(1, 1))
	world.place(_object(), 1, Vector2i(2, 1))
	assert_array(world.start_map().objects_at(Vector2i(1, 1))).contains_exactly([here])
