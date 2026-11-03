extends GdUnitTestSuite
# Checks that content is read from a whole folder and that bad content stops the load
# Covers: Requirements/Objects#Content Entries

const FOLDER: String = "user://content_file_test"
const GOOD: Dictionary = {
	"tags": [{
		"name": "Blob",
		"description": "A tag for tests.",
		"requires": ["Attributes"],
		"exclusive_group": "",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["everywhere"],
		"properties": {"name": "Blob", "sprite": "res://icon.svg"},
		"reacts_to": [],
	}],
	"objects": [{"id": "blob", "tags": [{"tag": "Blob", "properties": {}, "values": {}}]}],
	"new_game": [{"entry": "blob", "map": 1, "offset": [1, 2]}],
	"retired_ids": ["old_blob"],
}
const EMPTY: Dictionary = {"tags": [], "objects": [], "new_game": [], "retired_ids": []}


# Starts every test on an empty folder
func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_clear_folder()


# Leaves nothing behind
func after_test() -> void:
	_clear_folder()


# Removes what a test wrote
func _clear_folder() -> void:
	for file_name: String in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute("%s/%s" % [FOLDER, file_name])


# Writes a file into the folder
func _write(file_name: String, text: String) -> void:
	var file: FileAccess = FileAccess.open("%s/%s" % [FOLDER, file_name], FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_a_section_no_file_holds_comes_back_empty() -> void:
	_write("a.json", JSON.stringify({"retired_ids": ["old"]}))
	var content: Dictionary = ContentFile.load_folder(FOLDER)
	assert_array(content["tags"]).is_empty()
	assert_dict(content["objects"]).is_empty()
	assert_array(content["retired_ids"]).is_equal(["old"])


func test_every_file_in_the_folder_is_read_as_one() -> void:
	_write("a.json", JSON.stringify(GOOD))
	_write("b.json", JSON.stringify(EMPTY))
	var content: Dictionary = ContentFile.load_folder(FOLDER)
	assert_array(content["tags"]).has_size(1)
	assert_dict(content["objects"]).contains_keys(["blob"])
	assert_array(content["new_game"]).has_size(1)


func test_files_are_read_in_name_order() -> void:
	var first: Dictionary = EMPTY.duplicate(true)
	first["tags"] = GOOD["tags"]
	first["objects"] = GOOD["objects"]
	first["new_game"] = [{"entry": "blob", "map": 1, "offset": [1, 0]}]
	var second: Dictionary = EMPTY.duplicate(true)
	second["new_game"] = [{"entry": "blob", "map": 1, "offset": [2, 0]}]
	_write("b.json", JSON.stringify(second))
	_write("a.json", JSON.stringify(first))
	assert_float(ContentFile.load_folder(FOLDER)["new_game"][0]["offset"][0]).is_equal(1.0)


func test_a_file_that_is_not_json_data_fails_the_folder() -> void:
	_write("notes.txt", "not content")
	await assert_error(func() -> void: ContentFile.load_folder(FOLDER)).is_runtime_error(
		"Assertion failed: Content data has problems:\nContent folder %s holds notes.txt, which is not a JSON file" % FOLDER
	)


func test_an_empty_folder_fails() -> void:
	await assert_error(func() -> void: ContentFile.load_folder(FOLDER)).is_runtime_error(
		"Assertion failed: Content data has problems:\nContent folder %s holds no content" % FOLDER
	)


func test_broken_json_fails_and_names_its_line() -> void:
	_write("bad.json", "{\n\t\"tags\": [\n}")
	assert_array(ContentFile.problems(FOLDER)).is_equal(
		["Content file %s/bad.json line 3: Expected value, got ''}''" % FOLDER]
	)


func test_an_empty_file_fails() -> void:
	_write("gone.json", "")
	assert_array(ContentFile.problems(FOLDER)).is_equal(["Content file %s/gone.json is empty" % FOLDER])


func test_problems_lists_every_problem_and_stops_nothing() -> void:
	_write("notes.txt", "not content")
	_write("bad.json", "{")
	assert_array(ContentFile.problems(FOLDER)).has_size(2)


func test_the_games_content_has_no_problems() -> void:
	assert_array(ContentFile.problems(ContentFile.FOLDER)).is_empty()


func test_a_problem_stops_the_load_and_names_every_problem() -> void:
	var bad: Dictionary = EMPTY.duplicate(true)
	bad["objects"] = GOOD["objects"]
	bad["new_game"] = [{"entry": "mystery", "map": 1, "offset": [0, 0]}]
	_write("bad.json", JSON.stringify(bad))
	await assert_error(func() -> void: ContentFile.load_folder(FOLDER)).is_runtime_error(
		"Assertion failed: Content data has problems:\n"
		+ "Object blob lists unknown tag Blob\n"
		+ "A placement names unknown object mystery"
	)
