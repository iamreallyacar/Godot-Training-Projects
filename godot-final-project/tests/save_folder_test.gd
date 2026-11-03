extends GdUnitTestSuite
# Checks how save files are named, written and listed
# Covers: Requirements/Save and Load#Saving

const FIRST_SAVED: String = "2026-11-01 12:00:00"
const LATER_SAVED: String = "2026-11-02 08:00:00"

var _folder: SaveFolder
var _path: String


# Starts every test with an empty folder
func before_test() -> void:
	_path = create_temp_dir("saves")
	_folder = SaveFolder.new(_path)


# Removes the saves a test left behind
func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(_path):
		DirAccess.remove_absolute(_path.path_join(file_name))


# Writes a small save and returns its name
func _write(save_name: String, saved_at: String) -> void:
	assert_int(_folder.write(save_name, {"saved_at": saved_at})).is_equal(OK)


# Returns the names of the listed saves in order
func _listed() -> Array:
	return _folder.entries().map(func(entry: Dictionary) -> String: return entry["name"])


func test_the_first_save_is_save_1() -> void:
	assert_str(_folder.next_name()).is_equal("save_1")


func test_the_next_name_is_the_highest_number_plus_one() -> void:
	_write("save_2", FIRST_SAVED)
	_write("save_7", FIRST_SAVED)
	assert_str(_folder.next_name()).is_equal("save_8")


func test_numbers_compare_as_numbers() -> void:
	_write("save_9", FIRST_SAVED)
	_write("save_10", FIRST_SAVED)
	assert_str(_folder.next_name()).is_equal("save_11")


func test_a_written_save_reads_back() -> void:
	_write("save_1", FIRST_SAVED)
	assert_dict(_folder.read("save_1")).is_equal({"saved_at": FIRST_SAVED})


func test_saving_overwrites_the_same_file() -> void:
	_write("save_1", FIRST_SAVED)
	_write("save_1", LATER_SAVED)
	assert_array(_listed()).is_equal(["save_1"])
	assert_str(_folder.entries()[0]["saved_at"]).is_equal(LATER_SAVED)


func test_the_most_recently_saved_is_listed_first() -> void:
	_write("save_1", LATER_SAVED)
	_write("save_2", FIRST_SAVED)
	assert_array(_listed()).is_equal(["save_1", "save_2"])


func test_saves_made_in_one_second_list_the_higher_number_first() -> void:
	_write("save_9", FIRST_SAVED)
	_write("save_10", FIRST_SAVED)
	assert_array(_listed()).is_equal(["save_10", "save_9"])


func test_a_file_that_is_no_save_is_not_listed() -> void:
	_write("save_1", FIRST_SAVED)
	var other: FileAccess = FileAccess.open(_path.path_join("notes.txt"), FileAccess.WRITE)
	other.store_string("hello")
	other.close()
	assert_array(_listed()).is_equal(["save_1"])


func test_a_broken_save_file_is_listed_with_no_date_and_reads_as_nothing() -> void:
	var broken: FileAccess = FileAccess.open(_path.path_join("save_1.json"), FileAccess.WRITE)
	broken.store_string("{not json")
	broken.close()
	assert_str(_folder.entries()[0]["saved_at"]).is_empty()
	assert_object(_folder.read("save_1")).is_null()


func test_a_folder_that_does_not_exist_yet_is_made() -> void:
	var nested: String = _path.path_join("deeper")
	assert_array(SaveFolder.new(nested).entries()).is_empty()
	assert_bool(DirAccess.dir_exists_absolute(nested)).is_true()
	DirAccess.remove_absolute(nested)


func test_saving_leaves_no_temporary_file() -> void:
	_write("save_1", FIRST_SAVED)
	_write("save_1", LATER_SAVED)
	assert_array(Array(DirAccess.get_files_at(_path))).is_equal(["save_1.json"])


func test_a_failed_write_keeps_the_old_save() -> void:
	_write("save_1", FIRST_SAVED)
	var blocker: String = _path.path_join("save_1.json" + SaveFolder.TEMPORARY_EXTENSION)
	DirAccess.make_dir_absolute(blocker)
	assert_int(_folder.write("save_1", {"saved_at": LATER_SAVED})).is_not_equal(OK)
	assert_dict(_folder.read("save_1")).is_equal({"saved_at": FIRST_SAVED})
	DirAccess.remove_absolute(blocker)
