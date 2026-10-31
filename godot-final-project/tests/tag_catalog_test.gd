extends GdUnitTestSuite
# Checks that objects get their tags through the catalog, with what those tags require
# Covers: Requirements/Objects#Tags
# Covers: Requirements/Objects#Adding a Tag Again

var _catalog: TagCatalog
var _object: GameObject


# Returns a content tag's declaration
func _content_tag(tag_name: String, requires: Array, group: String = "") -> TagDefinition:
	return TagDefinition.from_data({
		"name": tag_name,
		"description": "A tag for tests.",
		"requires": requires,
		"exclusive_group": group,
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["everywhere"],
		"properties": {},
		"reacts_to": [],
	})


# Returns what a catalog needs to give one tag
func _entry(tag_name: String, properties: Dictionary = {}, values: Dictionary = {}) -> Dictionary:
	return {"tag": tag_name, "properties": properties, "values": values}


# Starts every test with an empty object and a catalog that has a content tag requiring Health
func before_test() -> void:
	_catalog = TagCatalog.new()
	_catalog.add_content_tag(_content_tag("Needs Health", ["Health"]))
	_object = GameObject.new()


func test_a_given_tag_brings_every_tag_it_requires() -> void:
	_catalog.give(_object, [_entry("Needs Health")])
	assert_bool(_object.has_tag(&"Needs Health")).is_true()
	assert_bool(_object.has_tag(HealthTag.NAME)).is_true()
	assert_bool(_object.has_tag(AttributesTag.NAME)).is_true()


func test_an_auto_added_attributes_tag_has_every_attribute_at_0() -> void:
	_catalog.give(_object, [_entry("Needs Health")])
	assert_int(Stats.attribute(_object, AttributesTag.STR)).is_equal(0)


func test_required_tags_given_in_the_same_batch_keep_their_values() -> void:
	_catalog.give(_object, [_entry("Needs Health"), _entry("Attributes", {}, {"changes": {"SPD": 150}})])
	assert_int(Stats.attribute(_object, AttributesTag.SPD)).is_equal(150)


func test_a_tag_the_object_already_has_is_not_added_for_a_requirement() -> void:
	_catalog.give(_object, [_entry("Attributes", {}, {"changes": {"SPD": 150}})])
	_catalog.give(_object, [_entry("Health")])
	assert_int(Stats.attribute(_object, AttributesTag.SPD)).is_equal(150)


func test_giving_a_tag_again_changes_nothing_when_its_rule_is_nothing() -> void:
	_catalog.give(_object, [_entry("Attributes", {}, {"changes": {"SPD": 150}})])
	_catalog.give(_object, [_entry("Attributes", {}, {"changes": {"SPD": 200}})])
	assert_int(Stats.attribute(_object, AttributesTag.SPD)).is_equal(150)


func test_an_entry_can_give_a_tag_property_values() -> void:
	_catalog.give(_object, [_entry("Attributes", {"attr.STR": 4.0})])
	assert_int(Stats.attribute(_object, AttributesTag.STR)).is_equal(4)


func test_an_unknown_tag_fails() -> void:
	await assert_error(func() -> void: _catalog.give(_object, [_entry("Mystery")])) \
		.is_runtime_error("Assertion failed: No tag is called Mystery")


func test_a_content_tag_cannot_have_values() -> void:
	await assert_error(func() -> void: _catalog.give(_object, [_entry("Needs Health", {}, {"x": 1})])) \
		.is_runtime_error("Assertion failed: Content tag Needs Health keeps no values")


func test_a_tag_cannot_be_declared_twice() -> void:
	await assert_error(func() -> void: _catalog.add_content_tag(_content_tag("Actor", []))) \
		.is_runtime_error("Assertion failed: Tag Actor is declared twice")


func test_an_actor_given_no_group_fails() -> void:
	await assert_error(func() -> void: ActorTag.from_values({})) \
		.is_runtime_error("Assertion failed: Every Actor belongs to a group")
