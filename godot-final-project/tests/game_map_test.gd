extends GdUnitTestSuite
# Checks map size, object placement and what a map tells clients
# Covers: Requirements/World#Map Properties
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/Objects#Location


func test_wild_map_is_fifty_tiles_square() -> void:
	var map: GameMap = GameMap.new(50)
	assert_int(map.size).is_equal(50)


func test_tile_inside_only_within_the_map() -> void:
	var map: GameMap = GameMap.new(50)
	assert_bool(map.is_inside(Vector2i(0, 0))).is_true()
	assert_bool(map.is_inside(Vector2i(49, 49))).is_true()
	assert_bool(map.is_inside(Vector2i(50, 0))).is_false()
	assert_bool(map.is_inside(Vector2i(0, -1))).is_false()


func test_placing_an_object_sets_its_tile() -> void:
	var map: GameMap = GameMap.new(50)
	var object: GameObject = GameObject.new("res://icon.svg")
	map.place(object, Vector2i(3, 4))
	assert_object(object.tile).is_equal(Vector2i(3, 4))
	assert_array(map.objects).contains([object])


func test_each_object_gets_its_own_id() -> void:
	var map: GameMap = GameMap.new(50)
	var first: GameObject = GameObject.new("res://icon.svg")
	var second: GameObject = GameObject.new("res://icon.svg")
	map.place(first, Vector2i(0, 0))
	map.place(second, Vector2i(1, 0))
	assert_int(first.id).is_not_equal(second.id)


func test_snapshot_holds_size_and_objects() -> void:
	var map: GameMap = GameMap.new(50)
	var object: GameObject = GameObject.new("res://icon.svg")
	map.place(object, Vector2i(3, 4))
	var snapshot: Dictionary = map.snapshot()
	var objects: Array = snapshot["objects"]
	var entry: Dictionary = objects[0]
	assert_int(snapshot["size"]).is_equal(50)
	assert_int(entry["id"]).is_equal(object.id)
	assert_object(entry["tile"]).is_equal(Vector2i(3, 4))
	assert_str(entry["sprite"]).is_equal("res://icon.svg")
