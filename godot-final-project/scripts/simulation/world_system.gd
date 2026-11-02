class_name WorldSystem
extends EventListener
# State of the world that belongs to no object, saved and checked by the system that owns it. GameWorld
# subscribes each system to its events, so a loaded world's systems hear them like a new world's. To add a
# system see Documentation/Architecture.md, Where Things Go


# Returns the key this system's data is under in a save, which names the system
func save_key() -> String:
	assert(false, "This world system does not say what it saves under")
	return ""


func heard_events() -> Array[StringName]:
	return []


func to_data() -> Dictionary:
	return {}


# Returns every problem, as save checks do, for data that may be anything: it comes from a file. Runs on a
# system that has loaded nothing, so it can look only at the data
func data_problems(_data: Variant) -> Array[String]:
	return []


# Takes on state from data that passed data_problems
func load_data(_data: Dictionary) -> void:
	pass
