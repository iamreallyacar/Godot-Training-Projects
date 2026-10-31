extends GdUnitTestSuite
# Checks that a tag declaration states everything and that a bad one fails loudly
# Covers: Requirements/Objects#Tags
# Covers: Requirements/Objects#Lifetime
# Covers: Requirements/Objects#Adding a Tag Again
# Covers: Requirements/Objects#Combining Tags


# Returns a complete declaration, with the given keys changed
func _data(changes: Dictionary = {}) -> Dictionary:
	var data: Dictionary = {
		"name": "Test",
		"description": "A tag for tests.",
		"requires": ["Attributes"],
		"exclusive_group": "species",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["standing", "item"],
		"properties": {"name": "Tester", "attr.STR": 3.0},
		"reacts_to": ["damaged"],
	}
	data.merge(changes, true)
	return data


func test_a_declaration_keeps_what_it_states() -> void:
	var definition: TagDefinition = TagDefinition.from_data(_data())
	assert_str(definition.name).is_equal("Test")
	assert_str(definition.description).is_equal("A tag for tests.")
	assert_array(definition.requires).contains_exactly([&"Attributes"])
	assert_str(definition.exclusive_group).is_equal("species")
	assert_int(definition.lifetime).is_equal(TagDefinition.Lifetime.PERMANENT)
	assert_int(definition.added_again).is_equal(TagDefinition.AddedAgain.NOTHING)
	assert_array(definition.works_in).contains_exactly([Location.Kind.STANDING, Location.Kind.ITEM])
	assert_array(definition.reacts_to).contains_exactly([&"damaged"])


func test_a_declared_property_is_read_as_its_rule_needs() -> void:
	var definition: TagDefinition = TagDefinition.from_data(_data())
	assert_int(typeof(definition.properties[&"attr.STR"])).is_equal(TYPE_INT)
	assert_str(definition.properties[&"name"]).is_equal("Tester")


func test_everywhere_covers_every_location() -> void:
	var definition: TagDefinition = TagDefinition.from_data(_data({"works_in": ["everywhere"]}))
	assert_array(definition.works_in).contains(Location.Kind.values())


func test_a_removable_tag_can_be_declared() -> void:
	var definition: TagDefinition = TagDefinition.from_data(_data({"lifetime": "removable"}))
	assert_int(definition.lifetime).is_equal(TagDefinition.Lifetime.REMOVABLE)


func test_an_unknown_lifetime_fails() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"lifetime": "forever"}))) \
		.is_runtime_error("Assertion failed: Tag Test has no lifetime called forever")


func test_an_unknown_added_again_rule_fails() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"added_again": "explode"}))) \
		.is_runtime_error("Assertion failed: Tag Test has no added again rule called explode")


func test_a_declaration_missing_a_key_fails() -> void:
	var data: Dictionary = _data()
	data.erase("lifetime")
	await assert_error(func() -> void: TagDefinition.from_data(data)) \
		.is_runtime_error("Assertion failed: Tag declaration is missing lifetime")


func test_a_declaration_with_an_unknown_key_fails() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"lifetim": "permanent"}))) \
		.is_runtime_error("Assertion failed: Tag declaration has unknown key lifetim")


func test_a_tag_with_no_description_fails() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"description": ""}))) \
		.is_runtime_error("Assertion failed: Tag Test needs a description")


func test_a_tag_that_works_nowhere_fails() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"works_in": []}))) \
		.is_runtime_error("Assertion failed: Tag Test works in no location")


func test_an_unknown_property_fails() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"properties": {"mystery": 1}}))) \
		.is_runtime_error("Assertion failed: Property mystery states no merge rule")


func test_a_temporary_tag_is_not_built_yet() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"lifetime": "temporary"}))) \
		.is_runtime_error("Assertion failed: Tag Test is temporary, which nothing needs yet")


func test_a_tag_that_resets_its_duration_is_not_built_yet() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"added_again": "reset_duration"}))) \
		.is_runtime_error("Assertion failed: Tag Test resets or stacks when added again, which nothing needs yet")


func test_a_stacking_tag_is_not_built_yet() -> void:
	await assert_error(func() -> void: TagDefinition.from_data(_data({"added_again": "add_stack"}))) \
		.is_runtime_error("Assertion failed: Tag Test resets or stacks when added again, which nothing needs yet")
