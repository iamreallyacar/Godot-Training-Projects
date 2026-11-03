extends GdUnitTestSuite
# Checks that a shape declared once checks plain data and reads it into typed values
# Covers: Requirements/Objects#Content Entries


# Returns a shape with one key of each use
func _shape() -> ValueShape:
	return ValueShape.new({
		"size": ValueShape.whole().at_least(1).at_most(9),
		"label": ValueShape.text(["a", "b"]).optional_in_content(),
		"age": ValueShape.number().at_least(0.0).saved_only(),
	})


func test_values_that_fit_have_no_problems() -> void:
	assert_array(_shape().problems("Box", {"size": 3.0}, false)).is_empty()
	assert_array(_shape().problems("Box", {"size": 3.0, "label": "a"}, false)).is_empty()


func test_a_save_needs_every_key() -> void:
	assert_array(_shape().problems("Box", {"size": 3.0, "label": "a"}, true)).is_equal(["Box needs the value age"])
	assert_array(_shape().problems("Box", {"size": 3.0, "label": "a", "age": 2}, true)).is_empty()


func test_content_data_needs_only_its_required_keys() -> void:
	assert_array(_shape().problems("Box", {}, false)).is_equal(["Box needs the value size"])


func test_content_data_cannot_give_saved_state() -> void:
	assert_array(_shape().problems("Box", {"size": 3.0, "age": 1.0}, false)).is_equal(["Box keeps age in a save only"])


func test_an_unknown_key_is_a_problem() -> void:
	assert_array(_shape().problems("Box", {"size": 3.0, "color": 1}, false)).is_equal(["Box has no value color"])


func test_a_value_outside_its_limits_is_a_problem() -> void:
	assert_array(_shape().problems("Box", {"size": 10.0}, false)).is_equal(["Box's size must be a whole number from 1 to 9"])
	assert_array(_shape().problems("Box", {"size": 1.5}, false)).is_not_empty()


func test_text_must_be_one_of_its_choices() -> void:
	assert_array(_shape().problems("Box", {"size": 3.0, "label": "c"}, false)).is_equal(['Box\'s label must be one of ["a", "b"]'])


func test_a_check_that_says_no_is_a_problem() -> void:
	var is_even: Callable = func(value: Variant) -> bool:
		var number: float = value
		return int(number) % 2 == 0
	var even: ValueShape = ValueShape.new({"n": ValueShape.whole().accepting(is_even, "even")})
	assert_array(even.problems("Box", {"n": 3.0}, false)).is_equal(["Box's n must be even"])
	assert_array(even.problems("Box", {"n": 4.0}, false)).is_empty()


func test_reading_turns_plain_data_into_typed_values() -> void:
	var read: Dictionary = ValueShape.new({
		"count": ValueShape.whole(),
		"at": ValueShape.tile().at_least(0),
		"levels": ValueShape.whole_by_name([&"STR", &"END"]),
	}).read({"count": 3.0, "at": [1.0, 2.0], "levels": {"STR": 2.0}})
	assert_int(typeof(read["count"])).is_equal(TYPE_INT)
	assert_vector(read["at"]).is_equal(Vector2i(1, 2))
	var levels: Dictionary[StringName, int] = read["levels"]
	assert_dict(levels).is_equal({&"STR": 2})


func test_a_tile_must_be_two_whole_numbers_within_its_limits() -> void:
	var shape: ValueShape = ValueShape.new({"at": ValueShape.tile().at_least(0).at_most(4)})
	assert_array(shape.problems("Box", {"at": [4.0, 0.0]}, false)).is_empty()
	assert_array(shape.problems("Box", {"at": [5.0, 0.0]}, false)).is_not_empty()
	assert_array(shape.problems("Box", {"at": [1.0]}, false)).is_not_empty()
	assert_array(shape.problems("Box", {"at": 1.0}, false)).is_not_empty()


func test_an_exact_int_refuses_a_float() -> void:
	var shape: ValueShape = ValueShape.new({"id": ValueShape.integer()})
	assert_array(shape.problems("Box", {"id": 2}, false)).is_empty()
	assert_array(shape.problems("Box", {"id": 2.0}, false)).is_equal(["Box's id must be a whole number"])


func test_limits_read_as_one_phrase() -> void:
	var shape: ValueShape = ValueShape.new({
		"low": ValueShape.whole().at_least(2),
		"high": ValueShape.number().at_most(5),
		"both": ValueShape.tile().at_least(0).at_most(49),
	})
	var found: Array[String] = shape.problems("Box", {"low": 1.0, "high": 6.0, "both": [50.0, 0.0]}, false)
	assert_array(found).is_equal([
		"Box's low must be a whole number of at least 2",
		"Box's high must be a number of at most 5",
		"Box's both must be two whole numbers from 0 to 49",
	])
