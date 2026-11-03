extends GdUnitTestSuite
# Checks that content data with a wrong shape, id or reference is reported by its load checks
# Covers: Requirements/Objects#Content Entries
# Covers: Requirements/Objects#Tags

const PATH: String = "res://test.json"
const OTHER_PATH: String = "res://other.json"
const SPRITE: String = "res://icon.svg"


# Returns a tag declaration, with the given keys changed
func _tag(tag_name: String, changes: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"name": tag_name,
		"description": "A tag for tests.",
		"requires": ["Attributes"],
		"exclusive_group": "",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["everywhere"],
		"properties": {},
		"reacts_to": [],
	}
	data.merge(changes, true)
	return data


# Returns a content file that passes every check
func _file() -> Dictionary:
	return {
		"tags": [_tag("Blob", {"properties": {"name": "Blob", "sprite": SPRITE}})],
		"objects": [{"id": "blob", "tags": [{"tag": "Blob", "properties": {}, "values": {}}]}],
		"new_game": [{"entry": "blob", "map": 1.0, "offset": [1.0, 2.0]}],
		"retired_ids": [],
	}


# Returns an empty content file
func _empty_file() -> Dictionary:
	return {"tags": [], "objects": [], "new_game": [], "retired_ids": []}


# Returns what the checks find in one file
func _problems(file: Variant) -> Array[String]:
	return ContentChecks.problems({PATH: file})


func test_good_content_has_no_problems() -> void:
	assert_array(_problems(_file())).is_empty()


func test_a_file_that_is_not_a_json_object_is_a_problem() -> void:
	assert_array(_problems(null)).contains_exactly(["res://test.json: is not a JSON object"])


func test_a_file_may_hold_only_the_sections_it_needs() -> void:
	assert_array(_problems({"retired_ids": []})).is_empty()
	assert_array(_problems({})).is_empty()


func test_every_section_is_in_the_registry() -> void:
	assert_array(ContentSections.keys()).contains_exactly(["tags", "objects", "new_game", "retired_ids"])


func test_an_unknown_key_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["extra"] = 1
	assert_array(_problems(file)).contains_exactly(["res://test.json: has unknown key extra"])


func test_a_value_of_the_wrong_type_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["objects"] = {}
	assert_array(_problems(file)).contains_exactly(["res://test.json: objects has the wrong type"])


func test_an_object_is_checked_to_its_tag_entries() -> void:
	var file: Dictionary = _file()
	var tag_entry: Dictionary = file["objects"][0]["tags"][0]
	tag_entry.erase("values")
	assert_array(_problems(file)).contains_exactly(["res://test.json, object 0, tag 0: is missing values"])


func test_a_tag_declaration_missing_a_key_is_a_problem() -> void:
	var file: Dictionary = _file()
	var tag: Dictionary = file["tags"][0]
	tag.erase("works_in")
	assert_array(_problems(file)).contains_exactly(["res://test.json, tag 0: is missing works_in"])


func test_a_placement_is_checked() -> void:
	var file: Dictionary = _file()
	var placement: Dictionary = file["new_game"][0]
	placement.erase("entry")
	assert_array(_problems(file)).contains_exactly(["res://test.json, placement 0: is missing entry"])


func test_an_offset_must_be_two_whole_numbers() -> void:
	var file: Dictionary = _file()
	file["new_game"][0]["offset"] = [1.5]
	assert_array(_problems(file)).contains_exactly(
		["res://test.json, placement 0: offset must be two whole numbers"]
	)


func test_a_retired_id_must_be_text() -> void:
	var file: Dictionary = _file()
	file["retired_ids"] = [1]
	assert_array(_problems(file)).contains_exactly(["res://test.json, retired id 0: is not text"])


func test_an_empty_id_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["objects"][0]["id"] = ""
	assert_array(_problems(file)).contains_exactly(["res://test.json, object 0: has an empty id"])


func test_an_object_id_used_twice_in_a_file_is_a_problem() -> void:
	var file: Dictionary = _file()
	var objects: Array = file["objects"]
	objects.append(objects[0])
	assert_array(_problems(file)).contains_exactly(["Object id blob is used twice"])


func test_an_id_used_in_two_files_is_a_problem() -> void:
	var other: Dictionary = _empty_file()
	other["objects"] = _file()["objects"]
	var problems: Array[String] = ContentChecks.problems({PATH: _file(), OTHER_PATH: other})
	assert_array(problems).contains_exactly(["Object id blob is used twice"])


func test_a_tag_name_used_twice_is_a_problem() -> void:
	var file: Dictionary = _file()
	var tags: Array = file["tags"]
	tags.append(_tag("Blob"))
	assert_array(_problems(file)).contains_exactly(["Tag name Blob is used twice"])


func test_a_content_tag_cannot_take_a_mechanic_tags_name() -> void:
	var file: Dictionary = _file()
	var tags: Array = file["tags"]
	tags.append(_tag("Actor"))
	assert_array(_problems(file)).contains_exactly(["Tag name Actor is already a mechanic tag"])


func test_a_retired_object_id_cannot_be_used_again() -> void:
	var other: Dictionary = _empty_file()
	other["retired_ids"] = ["blob"]
	var problems: Array[String] = ContentChecks.problems({PATH: _file(), OTHER_PATH: other})
	assert_array(problems).contains_exactly(["Id blob is retired and is never used again"])


func test_a_retired_tag_name_cannot_be_used_again() -> void:
	var file: Dictionary = _file()
	file["retired_ids"] = ["Blob"]
	assert_array(_problems(file)).contains_exactly(["Id Blob is retired and is never used again"])


func test_an_unknown_property_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["properties"]["weight"] = 1.0
	assert_array(_problems(file)).contains_exactly(["Tag Blob: property weight states no merge rule"])


func test_a_number_property_must_be_whole() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["properties"]["attr.STR"] = 1.5
	assert_array(_problems(file)).contains_exactly(["Tag Blob: property attr.STR must be a whole number"])


func test_a_text_property_must_be_text() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["properties"]["name"] = 3.0
	assert_array(_problems(file)).contains_exactly(["Tag Blob: property name must be text"])


func test_a_list_property_must_be_a_list_of_text() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["properties"]["interactions"] = [3.0]
	assert_array(_problems(file)).contains_exactly(["Tag Blob: property interactions must be a list of text"])


func test_a_missing_sprite_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["properties"]["sprite"] = "res://missing.png"
	assert_array(_problems(file)).contains_exactly(["Tag Blob: sprite res://missing.png does not exist"])


func test_an_unknown_interaction_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["properties"]["interactions"] = ["Dance"]
	assert_array(_problems(file)).contains_exactly(["Tag Blob: there is no interaction Dance"])


func test_a_declaration_the_tag_engine_refuses_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["lifetime"] = "temporary"
	assert_array(_problems(file)).contains_exactly(["Tag Blob is temporary, which nothing needs yet"])


func test_an_unknown_location_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["works_in"] = ["moon"]
	assert_array(_problems(file)).contains_exactly(["There is no location moon"])


func test_a_declaration_list_must_hold_names() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["requires"] = [1.0]
	assert_array(_problems(file)).contains_exactly(["Tag Blob: requires must be a list of text"])


func test_an_unknown_required_tag_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["requires"] = ["Mystery"]
	assert_array(_problems(file)).contains_exactly(["Tag Blob requires unknown tag Mystery"])


func test_a_tag_requiring_itself_is_a_problem() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["requires"] = ["Glob"]
	var tags: Array = file["tags"]
	tags.append(_tag("Glob", {"requires": ["Blob"]}))
	assert_array(_problems(file)).contains_exactly(
		["Tag Blob requires itself through Glob", "Tag Glob requires itself through Blob"]
	)


func test_a_content_tag_cannot_react_to_events() -> void:
	var file: Dictionary = _file()
	file["tags"][0]["reacts_to"] = ["damaged"]
	assert_array(_problems(file)).contains_exactly(
		["Tag Blob reacts to damaged, but only a mechanic tag can react"]
	)
