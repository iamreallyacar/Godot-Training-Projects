extends GdUnitTestSuite
# Checks that a content entry becomes an object, whatever order it lists its tags in
# Covers: Requirements/Objects#Content Entries
# Covers: Requirements/Stats#Stat Tags

const CONTENT: Dictionary = {
	"tags": [{
		"name": "Sturdy",
		"description": "A tag for tests.",
		"requires": ["Health"],
		"exclusive_group": "",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["everywhere"],
		"properties": {"max_hp_flat": 9.0, "attr.END": 2.0},
		"reacts_to": [],
	}],
	"objects": {
		"crate": {"tags": [
			{"tag": "Health", "properties": {}, "values": {}},
			{"tag": "Sturdy", "properties": {}, "values": {}},
		]},
	},
}


func test_a_tag_added_after_health_still_counts_towards_full_hp() -> void:
	var builder: ObjectBuilder = ObjectBuilder.new(TagCatalog.new(), CONTENT)
	var object: GameObject = builder.build("crate")
	var health: HealthTag = object.tag(HealthTag.NAME)
	assert_int(health.hp).is_equal(15)


func test_health_brings_attributes_with_it() -> void:
	var builder: ObjectBuilder = ObjectBuilder.new(TagCatalog.new(), CONTENT)
	assert_bool(builder.build("crate").has_tag(AttributesTag.NAME)).is_true()


func test_an_unknown_entry_fails() -> void:
	var builder: ObjectBuilder = ObjectBuilder.new(TagCatalog.new(), CONTENT)
	await assert_error(func() -> void: builder.build("mystery")) \
		.is_runtime_error("Assertion failed: No content entry is called mystery")


func test_a_saved_hp_is_kept() -> void:
	var tag: HealthTag = HealthTag.from_values({"hp": 3.0})
	assert_int(tag.hp).is_equal(3)
	assert_dict(tag.to_values()).is_equal({"hp": 3})
