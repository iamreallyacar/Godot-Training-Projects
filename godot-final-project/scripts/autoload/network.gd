extends Node

const DEFAULT_ADDRESS: String = "127.0.0.1"
const DEFAULT_PORT: int = 7777
const MAX_CLIENTS: int = 3

# Character slots in every save: slot 1 is the host's, the rest are for joining players
const HOST_SLOT: int = 1
const SLOT_COUNT: int = MAX_CLIENTS + 1

# The character slot the person at this computer plays. 0 until a slot is picked
var local_slot: int = 0

# Which slot each joined peer is playing (host only, plus the host itself)
var _peer_slots: Dictionary[int, int] = {}
# Peers the host has started disconnecting. They stay connected for a moment, so nothing more is sent to them (BUG-1)
var _leaving_peers: Dictionary[int, bool] = {}

# Why this client was sent back to the title screen, shown there once. "" when it left by choice
var disconnect_message: String = ""


# Forgets leaving peers once their connection has fully closed
func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)


# A peer's connection has fully closed
func _on_peer_disconnected(peer_id: int) -> void:
	_leaving_peers.erase(peer_id)


# Starts hosting on this computer. Returns OK on success
func host_game(port: int = DEFAULT_PORT) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(port, MAX_CLIENTS)
	if error != OK:
		return error

	# Only switch over once the peer has started, so a failure leaves the old connection in place
	multiplayer.multiplayer_peer = peer
	return OK


# Starts connecting to a host. Returns OK if the attempt started
func join_game(address: String, port: int = DEFAULT_PORT) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(address, port)
	if error != OK:
		return error

	# Only switch over once the peer has started, so a failure leaves the old connection in place
	multiplayer.multiplayer_peer = peer
	return OK


# Closes any connection and goes back to playing alone
func leave_game() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_peer_slots.clear()
	_leaving_peers.clear()
	local_slot = 0


# Host: disconnects every client, which sends them back to their title screens. The host keeps hosting
func disconnect_all_clients() -> void:
	for peer_id in multiplayer.get_peers():
		unregister_player(peer_id)
		_leaving_peers[peer_id] = true
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)


# ==============================================================================
# Slots
# ==============================================================================

# Host: records which slot a peer is playing
func register_player(peer_id: int, slot: int) -> void:
	_peer_slots[peer_id] = slot


# Host: forgets a peer that left
func unregister_player(peer_id: int) -> void:
	_peer_slots.erase(peer_id)


# Turns a network peer ID into the slot it plays, or 0 if that peer hasn't picked one
func get_slot(peer_id: int) -> int:
	return _peer_slots.get(peer_id, 0)


# Turns a slot back into the peer playing it, or 0 if nobody is playing it
func get_peer_id(slot: int) -> int:
	var peer_id: Variant = _peer_slots.find_key(slot)
	return peer_id if peer_id != null else 0


# Returns every slot someone is playing right now
func get_joined_slots() -> Array[int]:
	var slots: Array[int] = []
	slots.assign(_peer_slots.values())
	return slots


# Returns true if the host has started disconnecting the peer, so nothing should be sent to it
func is_leaving(peer_id: int) -> bool:
	return _leaving_peers.has(peer_id)


# Returns true if the peer has picked a slot and is in the world
func has_joined(peer_id: int) -> bool:
	return _peer_slots.has(peer_id)
