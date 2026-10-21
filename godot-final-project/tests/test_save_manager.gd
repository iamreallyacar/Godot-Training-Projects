extends GdUnitTestSuite

# Writing and reading save files. Uses its own file name, removed after each test, so real saves are untouched

const FILE_NAME: String = "gdunit_test_save.json"

var _previous_save_file: String


# Remembers which save the game was using
func before_test() -> void:
	_previous_save_file = SaveManager.current_save_file


# Removes the test file and puts the current save back
func after_test() -> void:
	DirAccess.remove_absolute(SaveManager.SAVE_DIR + FILE_NAME)
	SaveManager.current_save_file = _previous_save_file


# Saving then loading gives back the same data, plus when it was saved
func test_save_then_load() -> void:
	assert_bool(SaveManager.save_game(FILE_NAME, {"version": 10, "maps": {"a": 1}})).is_true()

	# Loading it back gives the version and a save time
	var loaded: Dictionary = SaveManager.load_game(FILE_NAME)
	assert_int(SaveReader.read_int(loaded, "version", 0, "Test")).is_equal(10)
	assert_bool(loaded.has("last_saved_time")).is_true()


# The data passed in is left unchanged
func test_save_does_not_change_input() -> void:
	var data: Dictionary = {"version": 10}
	SaveManager.save_game(FILE_NAME, data)
	assert_dict(data).is_equal({"version": 10})


# Saving leaves no temporary file behind and records a save time
func test_no_temp_file_left() -> void:
	SaveManager.save_game(FILE_NAME, {"version": 10})
	assert_bool(FileAccess.file_exists(SaveManager.SAVE_DIR + FILE_NAME + ".tmp")).is_false()
	assert_float(SaveManager.get_save_time(FILE_NAME)).is_greater(0.0)
