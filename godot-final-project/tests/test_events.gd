class_name TestEvents
extends RefCounted
# What several test suites need of events: a tag and a subscriber that write down what they hear, stop
# what they are set to stop, and run a test's check while the event is happening


# Returns the note of an event heard by a hearer, with the source's id when it has one
static func note(hearer: String, event: GameEvent) -> String:
	var source: String = "" if event.source == null else "<%d" % event.source.id
	return "%s:%s%s" % [hearer, event.name, source]


# A tag that hears some events
class Hearing:
	extends ObjectTag

	var heard: Array[String]
	var stops: bool = false
	var on_event: Callable = func(_event: GameEvent, _context: ActionContext) -> void: pass

	# Makes a tag that reacts to the given events everywhere and writes down what it hears
	func _init(new_name: String, events: Array, new_heard: Array[String]) -> void:
		super(TagDefinition.from_data({
			"name": new_name,
			"description": "A tag for tests.",
			"requires": [],
			"exclusive_group": "",
			"lifetime": "permanent",
			"added_again": "nothing",
			"works_in": [Location.EVERYWHERE],
			"properties": {},
			"reacts_to": events,
		}))
		heard = new_heard

	# Writes down that it was asked, and stops the event if it is set to
	func before_event(event: GameEvent, _context: ActionContext) -> void:
		heard.append("before " + TestEvents.note(tag_name, event))
		if stops:
			event.cancel()

	# Writes down the event and runs the test's check
	func react(event: GameEvent, context: ActionContext) -> void:
		heard.append(TestEvents.note(tag_name, event))
		on_event.call(event, context)


# A subscriber on the world
class Subscriber:
	extends EventListener

	var label: String
	var heard: Array[String]
	var stops: bool = false
	var on_event: Callable = func(_event: GameEvent, _context: ActionContext) -> void: pass

	# Makes a subscriber that writes down what it hears
	func _init(new_label: String, new_heard: Array[String]) -> void:
		label = new_label
		heard = new_heard

	# Writes down that it was asked, and stops the event if it is set to
	func before_event(event: GameEvent, _context: ActionContext) -> void:
		heard.append("before " + TestEvents.note(label, event))
		if stops:
			event.cancel()

	# Writes down the event and runs the test's check
	func react(event: GameEvent, context: ActionContext) -> void:
		heard.append(TestEvents.note(label, event))
		on_event.call(event, context)
