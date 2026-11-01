class_name EventListener
extends RefCounted
# Something that hears events: a tag on the event's object, or a subscriber on the world, which hears
# an event by name from any object (see Documentation/Architecture.md, Events)


# Hears an event before it takes effect, and may stop it with GameEvent.cancel; most hearers do not
func before_event(_event: GameEvent, _context: ActionContext) -> void:
	pass


# Reacts to an event that has taken effect; every hearer says how
func react(event: GameEvent, _context: ActionContext) -> void:
	assert(false, "A listener hears %s but does not react to it" % event.name)
