extends GdUnitTestSuite
# Checks that events reach the tags that react to them, one at a time and in order
# Covers: Requirements/Objects#Tags


# A tag that writes down what it hears, and can raise another event in reply
class ListeningTag:
	extends ObjectTag

	var heard: Array[String]
	var reply: StringName

	# Makes a tag that reacts to the given events, in the given locations
	func _init(tag_name: String, events: Array, locations: Array, new_heard: Array[String]) -> void:
		super(TagDefinition.from_data({
			"name": tag_name,
			"description": "A tag for tests.",
			"requires": [],
			"exclusive_group": "",
			"lifetime": "permanent",
			"added_again": "nothing",
			"works_in": locations,
			"properties": {},
			"reacts_to": events,
		}))
		heard = new_heard

	# Writes down the event, then raises the reply on the same object
	func react(event: GameEvent, context: ActionContext) -> void:
		var note: String = event.data.get("note", "")
		heard.append("%s:%s%s" % [tag_name, event.name, note])
		if not reply.is_empty() and event.name != reply:
			context.raise(event.object, reply, {}, null)


var _object: GameObject
var _context: ActionContext
var _heard: Array[String]


# Starts every test with a standing object and nothing heard
func before_test() -> void:
	_object = GameObject.new()
	_object.place = Place.on_map(1, Vector2i.ZERO, Location.Kind.STANDING)
	_context = ActionContext.new(GameWorld.new())
	_heard = []


# Puts a listening tag on the object
func _listen(tag_name: String, events: Array, locations: Array = ["everywhere"]) -> ListeningTag:
	var tag: ListeningTag = ListeningTag.new(tag_name, events, locations, _heard)
	_object.add_tag(tag)
	return tag


func test_nothing_happens_until_the_context_runs() -> void:
	_listen("First", ["hit"])
	_context.raise(_object, &"hit", {}, null)
	assert_array(_heard).is_empty()


func test_an_event_reaches_its_tags_in_the_order_they_were_added() -> void:
	_listen("First", ["hit"])
	_listen("Second", ["hit"])
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["First:hit", "Second:hit"])


func test_a_tag_that_does_not_declare_an_event_never_hears_it() -> void:
	_listen("First", ["other"])
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_empty()


func test_a_tag_that_does_not_work_here_never_hears_an_event() -> void:
	_listen("First", ["hit"], ["inventory"])
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_empty()


func test_an_event_carries_its_data() -> void:
	_listen("First", ["hit"])
	_context.raise(_object, &"hit", {"note": "!"}, null)
	_context.run()
	assert_array(_heard).is_equal(["First:hit!"])


func test_an_event_raised_during_another_waits_for_every_tag_to_hear_the_first() -> void:
	_listen("First", ["hit", "fell"]).reply = &"fell"
	_listen("Second", ["hit", "fell"])
	_context.raise(_object, &"hit", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["First:hit", "Second:hit", "First:fell", "Second:fell"])


func test_events_run_first_in_first_out() -> void:
	_listen("First", ["a", "b", "reply"]).reply = &"reply"
	_context.raise(_object, &"a", {}, null)
	_context.raise(_object, &"b", {}, null)
	_context.run()
	assert_array(_heard).is_equal(["First:a", "First:b", "First:reply", "First:reply"])


func test_a_tag_that_declares_an_event_must_say_how_it_reacts() -> void:
	var tag: ObjectTag = ObjectTag.new(ListeningTag.new("Silent", ["hit"], ["everywhere"], _heard).definition)
	await assert_error(func() -> void: tag.react(GameEvent.new(_object, &"hit", {}, null), _context)) \
		.is_runtime_error("Assertion failed: Tag Silent declares event hit but does not react to it")
