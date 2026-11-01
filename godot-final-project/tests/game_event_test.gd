extends GdUnitTestSuite
# Checks events across objects: their source, world subscribers, the stage that can stop an event, and
# the steps that run after every event
# Covers: Requirements/Objects#Tags

var _world: GameWorld
var _object: GameObject
var _context: ActionContext
var _heard: Array[String]


# Starts every test with a standing object and nothing heard
func before_test() -> void:
	_world = GameWorld.new()
	_object = GameObject.new()
	_object.id = 1
	_object.place = Place.on_map(1, Vector2i.ZERO, Location.Kind.STANDING)
	_context = ActionContext.new(_world)
	_heard = []


# Puts a hearing tag on the object
func _tag(tag_name: String, events: Array) -> TestEvents.Hearing:
	var tag: TestEvents.Hearing = TestEvents.Hearing.new(tag_name, events, _heard)
	_object.add_tag(tag)
	return tag


# Subscribes a new subscriber to an event
func _subscribe(label: String, event_name: StringName) -> TestEvents.Subscriber:
	var subscriber: TestEvents.Subscriber = TestEvents.Subscriber.new(label, _heard)
	_world.subscribe(event_name, subscriber)
	return subscriber


func test_an_event_names_who_caused_it() -> void:
	var attacker: GameObject = GameObject.new()
	attacker.id = 7
	_tag("First", ["hit"])
	_context.raise(_object, &"hit", {}, attacker)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit<7", "First:hit<7"])


func test_an_event_nothing_caused_has_no_source() -> void:
	_tag("First", ["hit"])
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit", "First:hit"])


func test_a_subscriber_hears_an_event_by_name_on_an_object_with_no_tag_for_it() -> void:
	_subscribe("World", &"hit")
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before World:hit", "World:hit"])


func test_a_subscriber_hears_the_same_event_from_any_object() -> void:
	var other: GameObject = GameObject.new()
	other.place = Place.on_map(1, Vector2i.ONE, Location.Kind.STANDING)
	var objects: Array[GameObject] = []
	_subscribe("World", &"hit").on_event = func(event: GameEvent, _context_: ActionContext) -> void: objects.append(event.object)
	_context.raise(_object, &"hit", {}, null)
	_context.raise(other, &"hit", {}, null)
	_context.run()
	assert_bool(objects[0] == _object and objects[1] == other).is_true()


func test_a_subscriber_does_not_hear_other_events() -> void:
	_subscribe("World", &"other")
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_empty()


func test_subscribers_hear_after_the_tags_in_the_order_they_subscribed() -> void:
	_subscribe("Early", &"hit")
	_subscribe("Late", &"hit")
	_tag("First", ["hit"])
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal([
		"before First:hit", "before Early:hit", "before Late:hit", "First:hit", "Early:hit", "Late:hit",
	])


func test_subscribing_twice_to_an_event_fails() -> void:
	var subscriber: TestEvents.Subscriber = _subscribe("World", &"hit")
	await assert_error(func() -> void: _world.subscribe(&"hit", subscriber)) \
		.is_runtime_error("Assertion failed: A listener is already subscribed to hit")


func test_a_listener_that_does_not_say_how_it_reacts_fails() -> void:
	var event: GameEvent = GameEvent.new(_object, &"hit", {}, null)
	await assert_error(func() -> void: EventListener.new().react(event, _context)) \
		.is_runtime_error("Assertion failed: A listener hears hit but does not react to it")


func test_a_tag_can_stop_an_event_before_any_tag_or_subscriber_reacts() -> void:
	_tag("First", ["hit"])
	_tag("Second", ["hit"]).stops = true
	_tag("Third", ["hit"])
	_subscribe("World", &"hit")
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit", "before Second:hit"])


func test_a_subscriber_can_stop_an_event_before_any_tag_reacts() -> void:
	_tag("First", ["hit"])
	_subscribe("World", &"hit").stops = true
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit", "before World:hit"])


func test_an_event_cannot_be_stopped_once_it_has_taken_effect() -> void:
	var event: GameEvent = GameEvent.new(_object, &"hit", {}, null)
	event.take_effect()
	await assert_error(func() -> void: event.cancel()) \
		.is_runtime_error("Assertion failed: hit has taken effect, so it can only be stopped in before_event")


func test_a_last_step_waits_for_every_event_even_those_raised_after_it() -> void:
	var tag: TestEvents.Hearing = _tag("First", ["hit", "fell"])
	tag.on_event = func(event: GameEvent, context: ActionContext) -> void:
		if event.name == &"hit":
			context.run_last(func() -> void: _heard.append("last"))
			context.raise(_object, &"fell", {}, null)
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit", "First:hit", "before First:fell", "First:fell", "last"])


func test_an_event_a_last_step_raises_runs_before_the_next_last_step() -> void:
	_tag("First", ["fell"])
	_context.run_last(func() -> void: _context.raise(_object, &"fell", {}, null))
	_context.run_last(func() -> void: _heard.append("last"))
	_context.run()
	assert_array(_heard).is_equal(["before First:fell", "First:fell", "last"])


func test_an_event_raised_once_happens_once_in_a_context() -> void:
	_tag("First", ["hit"])
	_context.raise_once(_object, &"hit", {}, null)
	_context.raise_once(_object, &"hit", {}, null)
	_context.run()
	_context.raise_once(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit", "First:hit"])


func test_raising_once_is_for_each_object() -> void:
	var other: GameObject = GameObject.new()
	other.place = Place.on_map(1, Vector2i.ONE, Location.Kind.STANDING)
	_subscribe("World", &"hit")
	_context.raise_once(_object, &"hit", {}, null)
	_context.raise_once(other, &"hit", {}, null)
	_context.run()
	assert_int(_heard.count("World:hit")).is_equal(2)


func test_an_event_raised_once_and_stopped_can_be_raised_again() -> void:
	var tag: TestEvents.Hearing = _tag("First", ["hit"])
	tag.stops = true
	_context.raise_once(_object, &"hit", {}, null)
	_context.run()
	tag.stops = false
	_context.raise_once(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["before First:hit", "before First:hit", "First:hit"])
