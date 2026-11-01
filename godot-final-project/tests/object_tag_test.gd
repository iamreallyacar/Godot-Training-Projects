extends GdUnitTestSuite
# Checks that objects get what they are from tags
# Covers: Requirements/Objects#Tags
# Covers: Requirements/Objects#Location


# Returns a tag that belongs to an exclusive group, or works only in some locations
func _tag(tag_name: String, group: String, works_in: Array = ["everywhere"]) -> ObjectTag:
	return ObjectTag.new(TagDefinition.from_data({
		"name": tag_name,
		"description": "A tag for tests.",
		"requires": [],
		"exclusive_group": group,
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": works_in,
		"properties": {},
		"reacts_to": [],
	}))


# Returns the saved form of a tag after a trip through JSON text
func _through_json(tag: ObjectTag) -> Dictionary:
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(tag.to_values(), "", true, true))
	return parsed


func test_an_object_starts_with_no_tags() -> void:
	var object: GameObject = GameObject.new()
	assert_bool(object.has_tag(ActorTag.NAME)).is_false()


func test_an_added_tag_can_be_read_back() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(AttributesTag.new({AttributesTag.SPD: 120}))
	assert_bool(object.has_tag(AttributesTag.NAME)).is_true()
	assert_int(Stats.attribute(object, AttributesTag.SPD)).is_equal(120)


func test_a_new_actor_starts_with_next_turn_zero() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(AttributesTag.new({AttributesTag.SPD: 100}))
	object.add_tag(ActorTag.new(Relations.DEFAULT_HOSTILE))
	var actor: ActorTag = object.tag(ActorTag.NAME)
	assert_float(actor.next_turn).is_equal(0.0)


func test_asking_for_a_tag_the_object_lacks_fails() -> void:
	var object: GameObject = GameObject.new()
	await assert_error(func() -> void: object.tag(AttributesTag.NAME)) \
		.is_runtime_error("Assertion failed: Object has no tag Attributes")


func test_the_actor_tag_requires_attributes() -> void:
	var tag: ActorTag = ActorTag.new(Relations.DEFAULT_HOSTILE)
	assert_array(tag.required_tags).contains([AttributesTag.NAME])


func test_adding_a_tag_without_what_it_requires_fails() -> void:
	var object: GameObject = GameObject.new()
	await assert_error(func() -> void: object.add_tag(ActorTag.new(Relations.DEFAULT_HOSTILE))) \
		.is_runtime_error("Assertion failed: Tag Actor requires tag Attributes")


func test_a_second_tag_in_an_exclusive_group_fails() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("Human", "species"))
	await assert_error(func() -> void: object.add_tag(_tag("Elf", "species"))) \
		.is_runtime_error("Assertion failed: Tag Elf is in exclusive group species, where the object has Human")


func test_tags_in_different_exclusive_groups_can_share_an_object() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("Human", "species"))
	object.add_tag(_tag("Warrior", "class"))
	assert_bool(object.has_tag(&"Warrior")).is_true()


func test_a_tag_works_only_where_it_applies() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("Armor", "", ["equipped"]))
	object.place = Place.on_map(1, Vector2i.ZERO, Location.Kind.STANDING)
	assert_bool(object.has_tag(&"Armor")).is_true()
	assert_bool(object.works(&"Armor")).is_false()
	object.place = Place.in_container(1, 0, Location.Kind.EQUIPPED)
	assert_bool(object.works(&"Armor")).is_true()


func test_a_missing_tag_does_not_work() -> void:
	assert_bool(GameObject.new().works(ActorTag.NAME)).is_false()


func test_an_actor_takes_turns_standing_or_fixed_only() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(AttributesTag.new())
	object.add_tag(ActorTag.new(Relations.DEFAULT_HOSTILE))
	for location: Location.Kind in Location.ON_A_TILE + Location.IN_A_CONTAINER:
		object.place = Place.on_map(1, Vector2i.ZERO, location) if Location.ON_A_TILE.has(location) else Place.in_container(1, 0, location)
		var takes_turns: bool = location == Location.Kind.STANDING or location == Location.Kind.FIXED
		assert_bool(object.works(ActorTag.NAME)).is_equal(takes_turns)


func test_attributes_survive_a_trip_through_json() -> void:
	var tag: AttributesTag = AttributesTag.new({AttributesTag.DEX: -2, AttributesTag.SPD: 15})
	var restored: AttributesTag = AttributesTag.from_values(_through_json(tag))
	assert_dict(restored.changes).is_equal(tag.changes)
	assert_int(typeof(restored.changes[AttributesTag.DEX])).is_equal(TYPE_INT)


func test_next_turn_survives_a_trip_through_json_within_the_ready_snap() -> void:
	var tag: ActorTag = ActorTag.new(Relations.DEFAULT_HOSTILE)
	tag.next_turn = 10000.0 / 7.0
	var restored: ActorTag = ActorTag.from_values(_through_json(tag))
	assert_float(restored.next_turn).is_equal_approx(tag.next_turn, TurnCycle.READY_SNAP_TICKS)
