class_name GameClient
extends RefCounted
# Holds only what the host has told this player (see Documentation/Architecture.md)

signal map_received

var map_size: int = 0
var objects: Array[Dictionary] = []


# Returns whether the host has sent a map yet
func has_map() -> bool:
	return map_size > 0


# Replaces what this client knows with a map snapshot from the host
func receive_map(snapshot: Dictionary) -> void:
	map_size = snapshot["size"]
	var received: Array = snapshot["objects"]
	objects.assign(received)
	map_received.emit()
