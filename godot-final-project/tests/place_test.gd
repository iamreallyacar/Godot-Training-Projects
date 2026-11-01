extends GdUnitTestSuite
# Checks what a Place holds and that it survives a trip through a save
# Covers: Requirements/Objects#Location

const TILE: Vector2i = Vector2i(3, 4)


# Returns a place after a trip through JSON text
func _through_json(place: Place) -> Place:
	var data: Dictionary = JSON.parse_string(JSON.stringify(place.to_data()))
	return Place.from_data(data)


func test_a_new_object_is_nowhere() -> void:
	var object: GameObject = GameObject.new()
	assert_bool(object.place.is_nowhere()).is_true()
	assert_int(object.map_id).is_equal(GameObject.NO_MAP)
	assert_int(object.location).is_equal(Location.Kind.UNPLACED)


func test_a_place_on_a_map_holds_its_map_tile_and_location() -> void:
	var place: Place = Place.on_map(2, TILE, Location.Kind.FIXED)
	assert_bool(place.is_on_map()).is_true()
	assert_int(place.map_id).is_equal(2)
	assert_object(place.tile).is_equal(TILE)
	assert_int(place.location).is_equal(Location.Kind.FIXED)
	assert_int(place.floor_number).is_equal(Place.GROUND_FLOOR)
	assert_int(place.edge).is_equal(Place.Edge.NONE)


func test_a_place_in_a_container_holds_its_container_and_slot() -> void:
	var place: Place = Place.in_container(9, 2, Location.Kind.EQUIPPED)
	assert_bool(place.is_in_container()).is_true()
	assert_int(place.container_id).is_equal(9)
	assert_int(place.slot).is_equal(2)
	assert_int(place.location).is_equal(Location.Kind.EQUIPPED)


func test_at_tile_keeps_everything_but_the_tile() -> void:
	var place: Place = Place.on_map(2, TILE, Location.Kind.ITEM, Place.FIRST_FLOOR, Place.Edge.VERTICAL)
	var moved: Place = place.at_tile(Vector2i(8, 9))
	assert_object(moved.tile).is_equal(Vector2i(8, 9))
	assert_int(moved.map_id).is_equal(2)
	assert_int(moved.location).is_equal(Location.Kind.ITEM)
	assert_int(moved.floor_number).is_equal(Place.FIRST_FLOOR)
	assert_int(moved.edge).is_equal(Place.Edge.VERTICAL)


func test_a_place_on_a_map_needs_a_location_on_a_tile() -> void:
	await assert_error(func() -> void: Place.on_map(1, TILE, Location.Kind.EQUIPPED)) \
		.is_runtime_error("Assertion failed: equipped is not a way to be on a tile")


func test_a_place_in_a_container_needs_a_location_in_one() -> void:
	await assert_error(func() -> void: Place.in_container(1, 0, Location.Kind.STANDING)) \
		.is_runtime_error("Assertion failed: standing is not a way to be in a container")


func test_a_place_cannot_be_inside_nowhere() -> void:
	await assert_error(func() -> void: Place.nowhere(Place.nowhere())) \
		.is_runtime_error("Assertion failed: Nowhere cannot lead back to nowhere")


func test_a_map_place_survives_a_trip_through_json() -> void:
	var place: Place = _through_json(Place.on_map(2, TILE, Location.Kind.FURNITURE, Place.FIRST_FLOOR, Place.Edge.HORIZONTAL))
	assert_bool(place.is_on_map()).is_true()
	assert_int(place.map_id).is_equal(2)
	assert_object(place.tile).is_equal(TILE)
	assert_int(place.location).is_equal(Location.Kind.FURNITURE)
	assert_int(place.floor_number).is_equal(Place.FIRST_FLOOR)
	assert_int(place.edge).is_equal(Place.Edge.HORIZONTAL)


func test_a_container_place_survives_a_trip_through_json() -> void:
	var place: Place = _through_json(Place.in_container(9, 2, Location.Kind.HELD))
	assert_bool(place.is_in_container()).is_true()
	assert_int(place.container_id).is_equal(9)
	assert_int(place.slot).is_equal(2)
	assert_int(place.location).is_equal(Location.Kind.HELD)


func test_nowhere_survives_a_trip_through_json_with_where_it_leads_back() -> void:
	var place: Place = _through_json(Place.nowhere(Place.on_map(2, TILE, Location.Kind.STANDING)))
	assert_bool(place.is_nowhere()).is_true()
	assert_object(place.returns_to.tile).is_equal(TILE)
	assert_int(place.returns_to.map_id).is_equal(2)


func test_nowhere_with_nothing_to_go_back_to_survives_a_trip_through_json() -> void:
	var place: Place = _through_json(Place.nowhere())
	assert_bool(place.is_nowhere()).is_true()
	assert_object(place.returns_to).is_null()
