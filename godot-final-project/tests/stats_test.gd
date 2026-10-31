extends GdUnitTestSuite
# Checks that attribute totals are calculated from what tags give, never stored
# Covers: Requirements/Stats#Attributes
# Covers: Requirements/Stats#Stat Tags


# Returns a tag that gives an attribute
func _start(attribute: StringName, level: int) -> ObjectTag:
	return ObjectTag.new(TagDefinition.from_data({
		"name": "Start %s" % attribute,
		"description": "A tag for tests.",
		"requires": [],
		"exclusive_group": "",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": ["everywhere"],
		"properties": {"attr.%s" % attribute: level},
		"reacts_to": [],
	}))


# Returns an object with its Attributes tag
func _object(changes: Dictionary[StringName, int] = {}) -> GameObject:
	var object: GameObject = GameObject.new()
	object.add_tag(AttributesTag.new(changes))
	return object


func test_a_level_is_what_tags_give_plus_its_own_change() -> void:
	var object: GameObject = _object({AttributesTag.DEX: 2})
	object.add_tag(_start(AttributesTag.DEX, 8))
	assert_int(Stats.attribute(object, AttributesTag.DEX)).is_equal(10)


func test_a_level_can_fall_below_its_start() -> void:
	var object: GameObject = _object({AttributesTag.DEX: -3})
	object.add_tag(_start(AttributesTag.DEX, 8))
	assert_int(Stats.attribute(object, AttributesTag.DEX)).is_equal(5)


func test_a_level_never_falls_below_0() -> void:
	var object: GameObject = _object({AttributesTag.DEX: -9})
	object.add_tag(_start(AttributesTag.DEX, 8))
	assert_int(Stats.attribute(object, AttributesTag.DEX)).is_equal(0)


func test_spd_never_falls_below_10() -> void:
	var object: GameObject = _object({AttributesTag.SPD: -500})
	object.add_tag(_start(AttributesTag.SPD, 100))
	assert_int(Stats.attribute(object, AttributesTag.SPD)).is_equal(10)


func test_an_object_with_every_attribute_at_0_has_spd_10() -> void:
	assert_int(Stats.attribute(_object(), AttributesTag.SPD)).is_equal(10)


func test_an_unknown_attribute_fails() -> void:
	var object: GameObject = _object()
	await assert_error(func() -> void: Stats.attribute(object, &"BEAUTY")) \
		.is_runtime_error("Assertion failed: There is no attribute BEAUTY")
