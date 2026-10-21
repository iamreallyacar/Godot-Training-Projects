extends GdUnitTestSuite

# Actions sent over the network are rebuilt safely (TR-23)


# A move with a tile destination survives the trip
func test_move_round_trip() -> void:
	var action: Action = Actions.from_dict(MoveAction.new(Vector2i(3, 4)).to_dict())
	assert_object(action).is_instanceof(MoveAction)
	assert_vector((action as MoveAction).destination).is_equal(Vector2i(3, 4))


# Unknown or missing types are refused
func test_unknown_type_is_refused() -> void:
	assert_object(Actions.from_dict({"type": "fly"})).is_null()
	assert_object(Actions.from_dict({"type": 5})).is_null()
	assert_object(Actions.from_dict({})).is_null()


# Fields of the wrong type are refused
func test_bad_field_is_refused() -> void:
	assert_object(Actions.from_dict({"type": MoveAction.TYPE, "destination": "here"})).is_null()
