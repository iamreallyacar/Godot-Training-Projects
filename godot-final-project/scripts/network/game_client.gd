class_name GameClient
extends RefCounted
# Holds only what the host has told this player (see ARCHITECTURE.md)

signal map_received
signal object_added(id: int)
signal object_moved(id: int)
signal object_changed(id: int)
signal object_attacked(target_id: int, hit: bool, damage: int)
signal object_removed(id: int)
signal action_sent(action: Dictionary)
signal request_sent(request: Dictionary)

var map_id: int = 0
var map_size: int = 0
var map_biome: String = ""
var map_terrain: PackedByteArray = PackedByteArray()
var player_id: int = 0
var player_ready: bool = false
var objects: Array[Dictionary] = []

# The number of the last request this client made
var _last_request: int = 0

# What runs when each request is answered, by its number
var _waiting: Dictionary[int, Callable] = {}


# Returns whether the host has sent a map yet
func has_map() -> bool:
	return map_size > 0


# Returns the ground of a tile of this map
func ground_at(tile: Vector2i) -> int:
	return map_terrain[tile.y * map_size + tile.x]


# Sends an action to the host through the action_sent signal, so the client holds no reference to the host;
# what it changes comes back as a result
func send_action(action: Dictionary) -> void:
	player_ready = false
	action_sent.emit(action)


# Asks the host something; this spends no time, and on_reply gets the answer when it comes
func ask(request: Dictionary, on_reply: Callable) -> void:
	_last_request += 1
	_waiting[_last_request] = on_reply
	send_request(request.merged({"number": _last_request}))


# Sends a numbered request to the host
func send_request(request: Dictionary) -> void:
	request_sent.emit(request)


# Hands the host's answer to whoever asked
func receive_reply(reply: Dictionary) -> void:
	var number: int = reply["number"]
	assert(_waiting.has(number), "The host answered request %d, which this client never made" % number)
	var on_reply: Callable = _waiting[number]
	_waiting.erase(number)
	on_reply.call(reply)


# Remembers which object is this player's; a ready result says when it can act
func receive_player(id: int) -> void:
	player_id = id
	player_ready = false


# Replaces what this client knows with a map snapshot from the host
func receive_map(snapshot: Dictionary) -> void:
	map_id = snapshot["map_id"]
	map_size = snapshot["size"]
	map_biome = snapshot["biome"]
	map_terrain = snapshot["terrain"]
	var received: Array = snapshot["objects"]
	objects.assign(received)
	map_received.emit()


# Updates what this client knows from a result the host sent
func receive_result(result: Dictionary) -> void:
	var result_type: String = result["type"]
	var id: int = result["id"]
	match result_type:
		"added":
			var entry: Dictionary = result["object"]
			objects.append(entry)
			object_added.emit(id)
		"moved":
			_entry(id)["tile"] = result["tile"]
			object_moved.emit(id)
		"attacked":
			var target_id: int = result["target"]
			var hit: bool = result["hit"]
			var damage: int = result["damage"]
			object_attacked.emit(target_id, hit, damage)
		"object_changed":
			var fields: Dictionary = result["fields"]
			_entry(id).merge(fields, true)
			object_changed.emit(id)
		"changed_map":
			var snapshot: Dictionary = result["snapshot"]
			receive_map(snapshot)
		"removed":
			objects.erase(_entry(id))
			object_removed.emit(id)
		"ready":
			if id == player_id:
				player_ready = true
		_:
			assert(false, "Unknown result type %s" % result_type)


# Returns what this client knows about its player's character
func player_entry() -> Dictionary:
	return _entry(player_id)


# Returns the tile this player's character is on
func player_tile() -> Vector2i:
	return tile_of(player_id)


# Returns the tile an object is on
func tile_of(id: int) -> Vector2i:
	var tile: Vector2i = _entry(id)["tile"]
	return tile


# Returns what this client knows about the object in focus on a tile, or nothing for an empty tile.
# The player's own character is never in focus (see Requirements/Controls.md, Focus)
func object_at(tile: Vector2i) -> Dictionary:
	for entry: Dictionary in _in_focus_order():
		if entry["tile"] == tile and entry["id"] != player_id:
			return entry
	return {}


# Returns the objects in the order they are drawn; the first of a tile in focus order goes on top
func objects_in_draw_order() -> Array[Dictionary]:
	var order: Array[Dictionary] = _in_focus_order()
	order.reverse()
	return order


# Returns the objects ordered as Focus orders those on a tile: by how this player sees them, then by
# id so the order never changes between calls. It reads what the host said (seen_as), so the view never asks
# the simulation
func _in_focus_order() -> Array[Dictionary]:
	var order: Array[Dictionary] = objects.duplicate()
	order.sort_custom(_comes_first)
	return order


# Returns whether one object comes before another in focus order
func _comes_first(first: Dictionary, second: Dictionary) -> bool:
	var first_seen: int = first["seen_as"]
	var second_seen: int = second["seen_as"]
	if first_seen != second_seen:
		return first_seen < second_seen
	var first_id: int = first["id"]
	var second_id: int = second["id"]
	return first_id < second_id


# Returns what this client knows about an object
func _entry(id: int) -> Dictionary:
	for entry: Dictionary in objects:
		if entry["id"] == id:
			return entry
	assert(false, "The host never told this client about object %d" % id)
	return {}
