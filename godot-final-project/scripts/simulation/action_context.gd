class_name ActionContext
extends RefCounted
# Lives for one action: it gathers what clients are told and runs the events the action raises. Events
# wait in a queue, so nothing is removed from the game while anyone is still hearing an earlier event

var world: GameWorld
var results: Array[Dictionary] = []

var _events: Array[GameEvent] = []

# What runs once no event is left, in the order it was asked for
var _last_steps: Array[Callable] = []

# The events raised once that have not been stopped
var _raised_once: Array[GameEvent] = []


# Makes the context of one action in a world
func _init(new_world: GameWorld) -> void:
	world = new_world


# Does one step of an action and runs the events it raised. Returns whether the action continues
func perform(action: Action, actor: GameObject) -> bool:
	var continues: bool = action.step(self, actor)
	run()
	return continues


# Adds something clients are told, and who hears it
func tell(result: Dictionary, audience: Audience) -> void:
	result["audience"] = audience
	results.append(result)


# Tells each player on an object's map the fields it tells clients as they stand now, as that player sees it.
# It sends all of them, not a difference: nothing keeps what each client was last told, and a rule cannot miss
# a value it changed by way of another, as Max HP changes with END
func tell_changed(object: GameObject) -> void:
	for viewer: GameObject in world.players_on(object.map_id):
		var fields: Dictionary = world.told_fields(viewer, object)
		tell({"type": "object_changed", "id": object.id, "fields": fields}, Audience.player(viewer))


# Changes a relation and tells players how they see both groups now
func change_relation(first: StringName, second: StringName, relation: Relations.Relation) -> void:
	world.relations.change(first, second, relation)
	for object: GameObject in world.objects():
		if object.has_tag(ActorTag.NAME):
			var actor: ActorTag = object.tag(ActorTag.NAME)
			if actor.group == first or actor.group == second:
				tell_changed(object)


# Tells each other player on an object's map that it is new there, as that player sees it. The object may be
# gone by the time clients hear this, so what they are told is built now
func tell_added(object: GameObject) -> void:
	for viewer: GameObject in world.players_on(object.map_id):
		if viewer != object:
			var told: Dictionary = world.object_snapshot(viewer, object)
			tell({"type": "added", "id": object.id, "object": told}, Audience.player(viewer))


# Queues an event on an object; source is who caused it, or null when nothing did
func raise(object: GameObject, event_name: StringName, data: Dictionary, source: GameObject) -> void:
	_events.append(GameEvent.new(object, event_name, data, source))


# Queues an event on an object unless this context already raised it there and no one stopped it
func raise_once(object: GameObject, event_name: StringName, data: Dictionary, source: GameObject) -> void:
	for raised: GameEvent in _raised_once:
		if raised.object == object and raised.name == event_name:
			return
	var event: GameEvent = GameEvent.new(object, event_name, data, source)
	_raised_once.append(event)
	_events.append(event)


# Has a step run once no event is left, so what it undoes stays true for everyone who hears them
func run_last(step: Callable) -> void:
	_last_steps.append(step)


# Runs events in the order they were raised, then a last step, until neither is left
func run() -> void:
	while not (_events.is_empty() and _last_steps.is_empty()):
		if _events.is_empty():
			var step: Callable = _last_steps.pop_front()
			step.call()
		else:
			var event: GameEvent = _events.pop_front()
			_dispatch(event)


# Asks everyone who hears an event whether it stops it, then tells them all that it took effect
func _dispatch(event: GameEvent) -> void:
	var hearers: Array[EventListener] = _hearers(event)
	for hearer: EventListener in hearers:
		hearer.before_event(event, self)
		if event.cancelled:
			_raised_once.erase(event)
			return

	# No one can stop it from here on
	event.take_effect()
	for hearer: EventListener in hearers:
		hearer.react(event, self)


# Returns who hears an event: the object's working tags that list it, in the order they were added,
# then those subscribed to it on the world, in the order they subscribed
func _hearers(event: GameEvent) -> Array[EventListener]:
	var hearers: Array[EventListener] = []
	for tag: ObjectTag in event.object.working_tags():
		if tag.definition.reacts_to.has(event.name):
			hearers.append(tag)
	hearers.append_array(world.listeners_of(event.name))
	return hearers
