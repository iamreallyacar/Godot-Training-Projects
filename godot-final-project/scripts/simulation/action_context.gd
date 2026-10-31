class_name ActionContext
extends RefCounted
# Lives for one action: it gathers what clients are told and runs the events the action raises. Events
# wait in a queue, so nothing is removed from the game while tags are still hearing an earlier event

var world: GameWorld
var results: Array[Dictionary] = []

var _events: Array[Dictionary] = []


# Makes the context of one action in a world
func _init(new_world: GameWorld) -> void:
	world = new_world


# Adds something clients are told
func tell(result: Dictionary) -> void:
	results.append(result)


# Queues an event on an object
func raise(object: GameObject, event_name: StringName, data: Dictionary) -> void:
	_events.append({"object": object, "name": event_name, "data": data})


# Runs events in the order they were raised, until none are left
func run() -> void:
	while not _events.is_empty():
		var event: Dictionary = _events.pop_front()
		_dispatch(event)


# Tells each working tag that declares an event, in the order the tags were added
func _dispatch(event: Dictionary) -> void:
	var object: GameObject = event["object"]
	var event_name: StringName = event["name"]
	var data: Dictionary = event["data"]
	for tag: ObjectTag in object.working_tags():
		if tag.definition.reacts_to.has(event_name):
			tag.react(event_name, object, data, self)
