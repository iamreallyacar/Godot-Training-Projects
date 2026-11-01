class_name GameEvent
extends RefCounted
# One thing happening to an object. Everyone who hears it reads the same copy, so a rule can stop it
# in before_event, and it holds who caused it (see Documentation/Architecture.md, Events)

var object: GameObject
var name: StringName
var data: Dictionary

# Who caused this, or null when nothing did, such as a rule hurting its own object
var source: GameObject

var cancelled: bool = false

var _took_effect: bool = false


# Makes an event on an object; every raise says its source, so one cannot be forgotten
func _init(new_object: GameObject, new_name: StringName, new_data: Dictionary, new_source: GameObject) -> void:
	object = new_object
	name = new_name
	data = new_data
	source = new_source


# Stops this event, so no one reacts to it; react is too late, as others have reacted by then
func cancel() -> void:
	assert(not _took_effect, "%s has taken effect, so it can only be stopped in before_event" % name)
	cancelled = true


# Ends the stage in which this event can be stopped
func take_effect() -> void:
	_took_effect = true
