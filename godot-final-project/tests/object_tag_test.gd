extends GdUnitTestSuite
# Checks that objects get what they are from tags
# Covers: Requirements/Objects#Tags


func test_an_object_starts_with_no_tags() -> void:
	var object: GameObject = GameObject.new("x")
	assert_bool(object.has_tag(ActorTag.NAME)).is_false()


func test_an_added_tag_can_be_read_back() -> void:
	var object: GameObject = GameObject.new("x")
	object.add_tag(AttributesTag.new(120))
	var attributes: AttributesTag = object.tag(AttributesTag.NAME)
	assert_bool(object.has_tag(AttributesTag.NAME)).is_true()
	assert_int(attributes.spd).is_equal(120)


func test_a_new_actor_starts_with_next_turn_zero() -> void:
	var object: GameObject = GameObject.new("x")
	object.add_tag(AttributesTag.new(100))
	object.add_tag(ActorTag.new())
	var actor: ActorTag = object.tag(ActorTag.NAME)
	assert_float(actor.next_turn).is_equal(0.0)


func test_the_actor_tag_requires_attributes() -> void:
	var tag: ActorTag = ActorTag.new()
	assert_array(tag.required_tags).contains([AttributesTag.NAME])
