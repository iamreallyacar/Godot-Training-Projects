extends GdUnitTestSuite
# Checks that what several tags give is merged by each property's rule
# Covers: Requirements/Objects#Combining Tags
# Covers: Requirements/Objects#Location

const ADD: PropertyCatalog.MergeRule = PropertyCatalog.MergeRule.ADD
const HIGHEST: PropertyCatalog.MergeRule = PropertyCatalog.MergeRule.HIGHEST
const LOWEST: PropertyCatalog.MergeRule = PropertyCatalog.MergeRule.LOWEST
const COMBINE: PropertyCatalog.MergeRule = PropertyCatalog.MergeRule.COMBINE
const EXCLUSIVE: PropertyCatalog.MergeRule = PropertyCatalog.MergeRule.EXCLUSIVE


# Returns a tag with the given properties
func _tag(tag_name: String, properties: Dictionary, works_in: Array = ["everywhere"]) -> ObjectTag:
	return ObjectTag.new(TagDefinition.from_data({
		"name": tag_name,
		"description": "A tag for tests.",
		"requires": [],
		"exclusive_group": "",
		"lifetime": "permanent",
		"added_again": "nothing",
		"works_in": works_in,
		"properties": properties,
		"reacts_to": [],
	}))


func test_add_sums_every_value() -> void:
	assert_int(Properties.merge(ADD, &"x", [2, 3, 4])).is_equal(9)


func test_add_of_nothing_is_0() -> void:
	assert_int(Properties.merge(ADD, &"x", [])).is_equal(0)


func test_highest_wins() -> void:
	assert_int(Properties.merge(HIGHEST, &"x", [2, 9, 4])).is_equal(9)


func test_lowest_wins() -> void:
	assert_int(Properties.merge(LOWEST, &"x", [5, 2, 4])).is_equal(2)


func test_combine_joins_lists_and_keeps_each_entry_once() -> void:
	var lists: Array = [[&"Attack", &"Talk"], [&"Talk", &"Pick"]]
	assert_array(Properties.merge(COMBINE, &"x", lists)).contains_exactly([&"Attack", &"Talk", &"Pick"])


func test_combine_of_nothing_is_an_empty_list() -> void:
	assert_array(Properties.merge(COMBINE, &"x", [])).is_empty()


func test_exclusive_keeps_its_one_value() -> void:
	assert_str(Properties.merge(EXCLUSIVE, &"x", ["only"])).is_equal("only")


func test_highest_of_nothing_fails() -> void:
	await assert_error(func() -> void: Properties.merge(HIGHEST, &"x", [])) \
		.is_runtime_error("Assertion failed: No working tag gives property x")


func test_lowest_of_nothing_fails() -> void:
	await assert_error(func() -> void: Properties.merge(LOWEST, &"x", [])) \
		.is_runtime_error("Assertion failed: No working tag gives property x")


func test_exclusive_of_nothing_fails() -> void:
	await assert_error(func() -> void: Properties.merge(EXCLUSIVE, &"x", [])) \
		.is_runtime_error("Assertion failed: No working tag gives property x")


func test_two_tags_giving_an_exclusive_property_fail() -> void:
	await assert_error(func() -> void: Properties.merge(EXCLUSIVE, &"x", ["one", "one"])) \
		.is_runtime_error("Assertion failed: Two tags give exclusive property x")


func test_an_object_merges_what_its_tags_give() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("One", {"attr.STR": 2}))
	object.add_tag(_tag("Two", {"attr.STR": 5}))
	assert_int(Properties.int_value(object, &"attr.STR")).is_equal(7)


func test_the_name_and_the_sprite_are_exclusive() -> void:
	assert_int(PropertyCatalog.rule(PropertyCatalog.NAME)).is_equal(EXCLUSIVE)
	assert_int(PropertyCatalog.rule(PropertyCatalog.SPRITE)).is_equal(EXCLUSIVE)


func test_an_object_reads_its_name() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("One", {"name": "Ada"}))
	assert_str(Properties.string_value(object, PropertyCatalog.NAME)).is_equal("Ada")


func test_interactions_combine_lists_on_an_object() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("One", {"interactions": ["Attack"]}))
	object.add_tag(_tag("Two", {"interactions": ["Talk"]}))
	assert_array(Properties.list_value(object, &"interactions")).contains_exactly([&"Attack", &"Talk"])


func test_a_tag_that_does_not_work_here_gives_nothing() -> void:
	var object: GameObject = GameObject.new()
	object.add_tag(_tag("Worn Only", {"attr.STR": 2}, ["equipped"]))
	object.add_tag(_tag("Anywhere", {"attr.STR": 5}))
	object.place = Place.on_map(1, Vector2i.ZERO, Location.Kind.STANDING)
	assert_int(Properties.int_value(object, &"attr.STR")).is_equal(5)
	object.place = Place.in_container(1, 0, Location.Kind.EQUIPPED)
	assert_int(Properties.int_value(object, &"attr.STR")).is_equal(7)


# Returns a world holding a wearer and an object in its reach, each with the given tags
func _wearing(wearer_tags: Array[ObjectTag], worn_tags: Array[ObjectTag]) -> Array[GameObject]:
	var world: GameWorld = GameWorld.new()
	world.add_map("Field")
	var wearer: GameObject = GameObject.new()
	var worn: GameObject = GameObject.new()
	for tag: ObjectTag in wearer_tags:
		wearer.add_tag(tag)
	for tag: ObjectTag in worn_tags:
		worn.add_tag(tag)
	world.place(wearer, 1, Vector2i.ZERO)
	world.place(worn, 1, Vector2i.ZERO)
	world.move(worn, Place.in_container(wearer.id, 0, Location.Kind.EQUIPPED))
	return [wearer, worn]


func test_an_equipped_object_gives_its_wearer_protection_and_dodge() -> void:
	var armor: ObjectTag = _tag("Armor", {"protection": 3, "dodge": 2}, ["equipped"])
	var wearer: GameObject = _wearing([], [armor])[0]
	assert_int(Properties.int_value(wearer, PropertyCatalog.PROTECTION)).is_equal(3)
	assert_int(Properties.int_value(wearer, PropertyCatalog.DODGE)).is_equal(2)


func test_what_is_worn_adds_up() -> void:
	var own: ObjectTag = _tag("Skin", {"protection": 1})
	var armor: ObjectTag = _tag("Armor", {"protection": 3}, ["equipped"])
	assert_int(Properties.int_value(_wearing([own], [armor])[0], PropertyCatalog.PROTECTION)).is_equal(4)


func test_a_tag_that_does_not_work_when_worn_gives_the_wearer_nothing() -> void:
	var on_a_shelf: ObjectTag = _tag("Shelf Armor", {"protection": 3}, ["furniture"])
	assert_int(Properties.int_value(_wearing([], [on_a_shelf])[0], PropertyCatalog.PROTECTION)).is_equal(0)


func test_what_is_only_carried_gives_the_wearer_nothing() -> void:
	var armor: ObjectTag = _tag("Armor", {"protection": 3}, ["everywhere"])
	var pair: Array[GameObject] = _wearing([], [armor])
	pair[1].place = Place.in_container(pair[0].id, 0, Location.Kind.INVENTORY)
	assert_int(Properties.int_value(pair[0], PropertyCatalog.PROTECTION)).is_equal(0)


func test_a_worn_objects_name_stays_its_own() -> void:
	var person: ObjectTag = _tag("Person", {"name": "Ada"})
	var armor: ObjectTag = _tag("Armor", {"name": "Plate", "attr.STR": 5}, ["equipped"])
	var wearer: GameObject = _wearing([person], [armor])[0]
	assert_str(Properties.string_value(wearer, PropertyCatalog.NAME)).is_equal("Ada")
	assert_int(Properties.int_value(wearer, &"attr.STR")).is_equal(0)
