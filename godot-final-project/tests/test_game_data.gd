extends GdUnitTestSuite

# Resources are found by id and choices are validated


# Every resource in data/ is found by its id
func test_lookups_by_id() -> void:
	# Species and classes load correctly
	assert_object(GameData.get_species("placeholder")).is_not_null()
	assert_object(GameData.get_class_resource("placeholder")).is_not_null()
	assert_str(GameData.get_item("wood").display_name).is_equal("Wood")
	assert_object(GameData.get_item("nothing")).is_null()


# Character Creation's choices must name a real species and class, and have a name
func test_choice_validation() -> void:
	# Valid choice is accepted
	assert_bool(GameData.is_valid_choice({"name": "Mei", "species": "placeholder", "class": "placeholder"})).is_true()

	# Empty name is rejected
	assert_bool(GameData.is_valid_choice({"name": "  ", "species": "placeholder", "class": "placeholder"})).is_false()

	# Invalid path string is rejected
	assert_bool(GameData.is_valid_choice({"name": "Mei", "species": "res://data/species/placeholder_species.tres", "class": "placeholder"})).is_false()

	# Non-string species is rejected
	assert_bool(GameData.is_valid_choice({"name": "Mei", "species": 5, "class": "placeholder"})).is_false()
