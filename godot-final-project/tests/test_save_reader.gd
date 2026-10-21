extends GdUnitTestSuite

# Reading saved and network data safely


# JSON stores whole numbers as floats, which still read as ints
func test_read_int_accepts_whole_float() -> void:
	assert_int(SaveReader.read_int({"x": 5.0}, "x", 0, "Test")).is_equal(5)


# A missing key quietly uses the default
func test_missing_key_uses_default() -> void:
	assert_int(SaveReader.read_int({}, "x", 7, "Test")).is_equal(7)
	assert_str(SaveReader.read_string({}, "x", "none", "Test")).is_equal("none")
	assert_dict(SaveReader.read_dict({}, "x", "Test")).is_empty()


# A value of the wrong type uses the default instead of being converted
func test_wrong_type_uses_default() -> void:
	assert_int(SaveReader.read_int({"x": "abc"}, "x", 3, "Test")).is_equal(3)
	assert_int(SaveReader.read_int({"x": 2.5}, "x", 3, "Test")).is_equal(3)
	assert_bool(SaveReader.read_bool({"x": "false"}, "x", true, "Test")).is_true()
	assert_array(SaveReader.read_array({"x": {}}, "x", "Test")).is_empty()


# Floats accept whole numbers too
func test_read_float_accepts_int() -> void:
	assert_float(SaveReader.read_float({"x": 2}, "x", 0.0, "Test")).is_equal(2.0)
