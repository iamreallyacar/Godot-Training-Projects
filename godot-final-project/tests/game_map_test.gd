extends GdUnitTestSuite
# Checks map size, object placement and what a map tells clients
# Covers: Requirements/World#Map Properties
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/Objects#Location


# Returns an object with a name and a sprite
func _object() -> GameObject:
	var object: GameObject = GameObject.new()
	object.id = 7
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
	var map: GameMap = GameMap.new(1, 50, "Field")
	var object: GameObject = _object()
	map.place(object, Vector2i(3, 4))
	assert_object(object.tile).is_equal(Vector2i(3, 4))
	assert_array(map.objects).contains([object])


func test_a_placed_object_knows_its_map() -> void:
	var map: GameMap = GameMap.new(3, 50, "Field")
	var object: GameObject = _object()
	map.place(object, Vector2i(3, 4))
	assert_int(object.map_id).is_equal(3)


func test_a_removed_object_is_on_no_map() -> void:
	var map: GameMap = GameMap.new(3, 50, "Field")
	var object: GameObject = _object()
	map.place(object, Vector2i(3, 4))
	map.remove(object)
	assert_int(object.map_id).is_equal(GameObject.NO_MAP)


func test_placing_an_object_with_no_id_fails() -> void:
	var map: GameMap = GameMap.new(1, 50, "Field")
	await assert_error(func() -> void: map.place(GameObject.new(), Vector2i(3, 4))) \
		.is_runtime_error("Assertion failed: Only the world gives objects their ids")


func test_a_character_stands_on_its_tile() -> void:
	var map: GameMap = GameMap.new(1, 50, "Field")
	var object: GameObject = GameObject.new()
	object.id = 7
	var catalog: TagCatalog = TagCatalog.new()
	catalog.give(object, [
		{"tag": "Actor", "properties": {}, "values": {"group": "Default Hostile"}},
		{"tag": "Character", "properties": {}, "values": {}},
	])
	map.place(object, Vector2i(1, 1))
	assert_int(object.location).is_equal(Location.Kind.STANDING)


func test_an_object_that_is_not_a_character_is_fixed() -> void:
	var map: GameMap = GameMap.new(1, 50, "Field")
	var object: GameObject = _object()
	map.place(object, Vector2i(1, 1))
	assert_int(object.location).is_equal(Location.Kind.FIXED)


func test_objects_at_finds_only_the_objects_on_a_tile() -> void:
	var map: GameMap = GameMap.new(1, 50, "Field")
	var here: GameObject = _object()
	map.place(here, Vector2i(1, 1))
	map.place(_object(), Vector2i(2, 1))
	assert_array(map.objects_at(Vector2i(1, 1))).contains_exactly([here])
