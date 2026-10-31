class_name GameClient
extends RefCounted
# Holds only what the host has told this player (see Documentation/Architecture.md)

signal map_received
signal object_moved(id: int)
signal action_sent(action: Dictionary)

var map_size: int = 0
var player_id: int = 0
var player_ready: bool = false
var objects: Array[Dictionary] = []


# Returns whether the host has sent a map yet
func has_map() -> bool:
	return map_size > 0


# Sends an action to the host; what it changes comes back as a result
func send_action(action: Dictionary) -> void:
	player_ready = false
	action_sent.emit(action)


# Remembers which object is this player's
func receive_player(id: int) -> void:
	player_id = id


# Replaces what this client knows with a map snapshot from the host
func receive_map(snapshot: Dictionary) -> void:
	map_size = snapshot["size"]
	var received: Array = snapshot["objects"]
	objects.assign(received)
	map_received.emit()


# Updates what this client knows from a result the host sent
func receive_result(result: Dictionary) -> void:
	var result_type: String = result["type"]
	var id: int = result["id"]
	match result_type:
		"moved":
			_entry(id)["tile"] = result["tile"]
			object_moved.emit(id)
		"ready":
			if id == player_id:
				player_ready = true
		_:
			assert(false, "Unknown result type %s" % result_type)


# Returns the tile this player's character is on
func player_tile() -> Vector2i:
	var tile: Vector2i = _entry(player_id)["tile"]
	return tile


# Returns what this client knows about an object
func _entry(id: int) -> Dictionary:
	for entry: Dictionary in objects:
		if entry["id"] == id:
			return entry
	assert(false, "The host never told this client about object %d" % id)
	return {}
