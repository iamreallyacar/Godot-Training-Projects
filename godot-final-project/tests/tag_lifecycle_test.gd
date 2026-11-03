extends GdUnitTestSuite
# Checks adding and removing tags in play: hooks, the Actor list, clamped current values and per-copy properties
# Covers: Requirements/Objects#Tags
# Covers: Requirements/Objects#Lifetime

var _world: GameWorld
var _object: GameObject


# A tag that writes down its hooks, and gives a flat Max HP of its own amount
class Noting:
	extends ObjectTag

	var notes: Array[String]

	func _init(new_name: String, new_notes: Array[String], max_hp_flat: int = 0, requires: Array = []) -> void:
		super(TagDefinition.from_data({
			"name": new_name,
			"description": "A tag for tests.",
			"requires": requires,
			"exclusive_group": "",
			"lifetime": "removable",
			"added_again": "nothing",
			"works_in": [Location.EVERYWHERE],
			"properties": {PropertyCatalog.MAX_HP_FLAT: max_hp_flat} if max_hp_flat > 0 else {},
			"reacts_to": [],
		}))
		notes = new_notes

	func on_added(_object: GameObject) -> void:
		notes.append("added " + tag_name)

	func on_removed(_object: GameObject) -> void:
		notes.append("removed " + tag_name)


# Starts every test with an object on a map that has Attributes and Health, at full HP
func before_test() -> void:
	_world = GameWorld.new()
	_world.add_map("Field")
	_object = GameObject.new()
	_object.add_tag(AttributesTag.new())
	_object.add_tag(HealthTag.new())
	_world.place(_object, 1, Vector2i(3, 3))
	_world.gain_tag(_object, Noting.new("Tough", [], 20))
	_hp_tag().on_created(_object)


func _hp_tag() -> HealthTag:
	var health: HealthTag = _object.tag(HealthTag.NAME)
	return health


func test_gaining_a_tag_gives_the_object_the_tag_and_runs_on_added() -> void:
	var notes: Array[String] = []
	_world.gain_tag(_object, Noting.new("Marked", notes))
	assert_bool(_object.has_tag(&"Marked")).is_true()
	assert_array(notes).is_equal(["added Marked"])


func test_gaining_a_tag_the_object_has_does_nothing() -> void:
	var notes: Array[String] = []
	_world.gain_tag(_object, Noting.new("Marked", notes))
	_world.gain_tag(_object, Noting.new("Marked", notes))
	assert_array(notes).is_equal(["added Marked"])


func test_losing_a_tag_removes_it_and_runs_on_removed() -> void:
	var notes: Array[String] = []
	_world.gain_tag(_object, Noting.new("Marked", notes))
	_world.lose_tag(_object, &"Marked")
	assert_bool(_object.has_tag(&"Marked")).is_false()
	assert_array(notes).is_equal(["added Marked", "removed Marked"])


func test_losing_a_tag_the_object_lacks_fails() -> void:
	await assert_error(func() -> void: _object.remove_tag(&"Marked")) \
		.is_runtime_error("Assertion failed: Object has no tag Marked")


func test_losing_a_tag_another_tag_requires_fails() -> void:
	await assert_error(func() -> void: _object.remove_tag(AttributesTag.NAME)) \
		.is_runtime_error("Assertion failed: Tag Health requires tag Attributes, so Attributes cannot be lost")


func test_losing_a_tag_that_a_later_tag_requires_fails() -> void:
	var notes: Array[String] = []
	var first: Noting = Noting.new("First", notes)
	_world.gain_tag(_object, first)
	_world.gain_tag(_object, Noting.new("Second", notes, 0, [&"First"]))
	await assert_error(func() -> void: _object.remove_tag(&"First")) \
		.is_runtime_error("Assertion failed: Tag Second requires tag First, so First cannot be lost")


func test_losing_what_raised_max_hp_clamps_current_hp() -> void:
	var before: int = _hp_tag().hp
	_world.lose_tag(_object, &"Tough")
	assert_int(_hp_tag().hp).is_equal(Stats.max_hp(_object))
	assert_int(_hp_tag().hp).is_less(before)


func test_gaining_what_raises_max_hp_leaves_current_hp() -> void:
	var before: int = _hp_tag().hp
	_world.gain_tag(_object, Noting.new("Tougher", [], 50))
	assert_int(_hp_tag().hp).is_equal(before)


func test_gaining_the_actor_tag_puts_the_object_on_the_maps_actor_list() -> void:
	assert_bool(_world.map_with_id(1).actors().has(_object)).is_false()
	_world.gain_tag(_object, ActorTag.new(Relations.DEFAULT_HOSTILE))
	assert_bool(_world.map_with_id(1).actors().has(_object)).is_true()


func test_losing_the_actor_tag_takes_the_object_off_the_list() -> void:
	_world.gain_tag(_object, ActorTag.new(Relations.DEFAULT_HOSTILE))
	_world.lose_tag(_object, ActorTag.NAME)
	assert_bool(_world.map_with_id(1).actors().has(_object)).is_false()


func test_a_late_actor_keeps_the_list_in_id_order() -> void:
	var later: GameObject = GameObject.new()
	later.add_tag(AttributesTag.new())
	_world.place(later, 1, Vector2i(4, 4))
	_world.gain_tag(later, ActorTag.new(Relations.DEFAULT_HOSTILE))
	_world.gain_tag(_object, ActorTag.new(Relations.DEFAULT_HOSTILE))
	assert_array(_world.map_with_id(1).actors()).is_equal([_object, later])


func test_a_gained_tag_on_an_object_on_no_map_changes_no_list() -> void:
	var nowhere: GameObject = GameObject.new()
	nowhere.add_tag(AttributesTag.new())
	_world.add(nowhere)
	_world.gain_tag(nowhere, ActorTag.new(Relations.DEFAULT_HOSTILE))
	assert_bool(nowhere.has_tag(ActorTag.NAME)).is_true()


func test_a_tag_gives_a_property_through_its_own_copy() -> void:
	var tag: ObjectTag = _object.tag(&"Tough")
	assert_bool(tag.gives(PropertyCatalog.MAX_HP_FLAT)).is_true()
	assert_int(tag.property_value(PropertyCatalog.MAX_HP_FLAT)).is_equal(20)
	assert_bool(tag.gives(PropertyCatalog.NAME)).is_false()
