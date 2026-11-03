extends GdUnitTestSuite
# Checks that a content entry that could not become a working object is reported by the load checks
# Covers: Requirements/Objects#Content Entries
# Covers: Requirements/Objects#Combining Tags
# Covers: Requirements/Objects#Sprite
# Covers: Requirements/Teams#Groups

const PATH: String = "res://test.json"
const NAMED: Dictionary = {"name": "Blob", "sprite": "res://icon.svg"}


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


# Returns what an entry lists for one tag
func _entry(tag_name: String, properties: Dictionary = {}, values: Dictionary = {}) -> Dictionary:
	return {"tag": tag_name, "properties": properties, "values": values}


# Returns what the checks find in an object made of tag entries, with tags declared for it
func _problems(tag_entries: Array, tags: Array = [_tag("Blob", {"properties": NAMED})]) -> Array[String]:
	var file: Dictionary = {
		"tags": tags,
		"objects": [{"id": "blob", "tags": tag_entries}],
		"new_game": [],
		"retired_ids": [],
	}
	return ContentChecks.problems({PATH: file})


func test_an_object_with_no_tags_is_a_problem() -> void:
	assert_array(_problems([])).contains_exactly(["Object blob lists no tags"])


func test_an_unknown_tag_is_a_problem() -> void:
	assert_array(_problems([_entry("Mystery")])).contains_exactly(["Object blob lists unknown tag Mystery"])


func test_a_tag_listed_twice_is_a_problem() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Blob")])).contains_exactly(
		["Object blob lists tag Blob twice"]
	)


func test_an_entrys_own_property_is_checked() -> void:
	assert_array(_problems([_entry("Blob", {"weight": 1.0})])).contains_exactly(
		["Object blob: property weight states no merge rule"]
	)


func test_an_entrys_own_sprite_is_checked() -> void:
	assert_array(_problems([_entry("Attributes", {"sprite": "res://missing.png"}), _entry("Blob")])) \
		.contains(["Object blob: sprite res://missing.png does not exist"])


func test_a_content_tag_cannot_have_values() -> void:
	assert_array(_problems([_entry("Blob", {}, {"x": 1.0})])).contains_exactly(
		["Object blob: Content tag Blob keeps no values"]
	)


func test_an_actor_needs_a_group() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Actor")])).contains_exactly(
		["Object blob: Actor needs the value group"]
	)


func test_a_required_actor_needs_a_group_too() -> void:
	var tags: Array = [_tag("Blob", {"properties": NAMED, "requires": ["Actor"]})]
	assert_array(_problems([_entry("Blob")], tags)).contains_exactly(
		["Object blob: Actor needs the value group"]
	)


func test_an_actor_group_must_exist() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Actor", {}, {"group": "Pirates"})])).contains_exactly(
		["Object blob: Actor's group must be the name of a group"]
	)


func test_an_actor_group_must_be_text() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Actor", {}, {"group": 1.0})])).contains_exactly(
		["Object blob: Actor's group must be the name of a group"]
	)


func test_a_new_object_cannot_be_given_hp() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Health", {}, {"hp": 3.0})])).contains_exactly(
		["Object blob: Health keeps hp in a save only"]
	)


func test_an_attribute_change_must_name_an_attribute() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Attributes", {}, {"changes": {"XYZ": 1.0}})])) \
		.contains_exactly(["Object blob: Attributes's changes has no entry XYZ"])


func test_an_attribute_change_must_be_whole() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Attributes", {}, {"changes": {"STR": 1.5}})])) \
		.contains_exactly(["Object blob: Attributes's changes entry STR must be a whole number"])


func test_attribute_values_hold_only_changes() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Attributes", {}, {"level": 1.0})])).contains_exactly(
		["Object blob: Attributes has no value level"]
	)


func test_two_tags_in_one_exclusive_group_are_a_problem() -> void:
	var tags: Array = [
		_tag("Blob", {"properties": NAMED, "exclusive_group": "species"}),
		_tag("Glob", {"exclusive_group": "species"}),
	]
	assert_array(_problems([_entry("Blob"), _entry("Glob")], tags)).contains_exactly(
		["Object blob: Blob and Glob are both in exclusive group species"]
	)


func test_two_tags_giving_an_exclusive_property_are_a_problem() -> void:
	var tags: Array = [_tag("Blob", {"properties": NAMED}), _tag("Glob", {"properties": {"name": "Glob"}})]
	assert_array(_problems([_entry("Blob"), _entry("Glob")], tags)).contains_exactly(
		["Object blob: Blob and Glob both give exclusive property name"]
	)


func test_a_required_tag_counts_towards_an_exclusive_property() -> void:
	var tags: Array = [
		_tag("Blob", {"properties": NAMED, "requires": ["Glob"]}),
		_tag("Glob", {"properties": {"name": "Glob"}}),
	]
	assert_array(_problems([_entry("Blob")], tags)).contains_exactly(
		["Object blob: Glob and Blob both give exclusive property name"]
	)


func test_an_entrys_own_property_counts_towards_an_exclusive_property() -> void:
	assert_array(_problems([_entry("Blob"), _entry("Attributes", {"name": "Glob"})])).contains_exactly(
		["Object blob: Attributes and Blob both give exclusive property name"]
	)


func test_exclusive_properties_in_different_locations_are_no_problem() -> void:
	var tags: Array = [
		_tag("Blob", {"properties": NAMED, "works_in": ["standing"]}),
		_tag("Glob", {"properties": NAMED, "works_in": [
			"item", "furniture", "fixed", "inventory", "equipped", "held", "container",
		]}),
	]
	assert_array(_problems([_entry("Blob"), _entry("Glob")], tags)).is_empty()


func test_an_object_with_no_name_is_a_problem() -> void:
	var tags: Array = [_tag("Blob", {"properties": {"sprite": "res://icon.svg"}})]
	assert_array(_problems([_entry("Blob")], tags)).contains(["Object blob has no name when STANDING"])


func test_an_object_with_no_sprite_somewhere_it_can_be_is_a_problem() -> void:
	var tags: Array = [_tag("Blob", {"properties": NAMED, "works_in": ["standing"]})]
	assert_array(_problems([_entry("Blob")], tags)).contains(["Object blob has no sprite when ITEM"])


func test_a_placement_must_name_an_object() -> void:
	var file: Dictionary = {
		"tags": [],
		"objects": [],
		"new_game": [{"entry": "mystery", "map": 1.0, "offset": [0.0, 0.0]}],
		"retired_ids": [],
	}
	assert_array(ContentChecks.problems({PATH: file})).contains_exactly(
		["A placement names unknown object mystery"]
	)
