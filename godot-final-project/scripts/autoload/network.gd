extends Node

const DEFAULT_ADDRESS: String = "127.0.0.1"
const DEFAULT_PORT: int = 7777
const MAX_CLIENTS: int = 3

# The player ID of whoever is hosting (or playing alone)
const HOST_PLAYER_ID: String = "host"

# The player ID of the person at this computer
var local_player_id: String:
	get:
		return get_player_id(multiplayer.get_unique_id())


# Starts hosting on this computer. Returns OK on success
func host_game(port: int = DEFAULT_PORT) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(port, MAX_CLIENTS)
	if error != OK:
		return error

	multiplayer.multiplayer_peer = peer
	return OK


# Starts connecting to a host. Returns OK if the attempt started
func join_game(address: String, port: int = DEFAULT_PORT) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(address, port)
	if error != OK:
		return error

	multiplayer.multiplayer_peer = peer
	return OK


# Closes any connection and goes back to playing alone
func leave_game() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


# Turns a network peer ID into a player ID. The host is always peer 1
func get_player_id(peer_id: int) -> String:
	if peer_id == 1:
		return HOST_PLAYER_ID
	return "peer_%d" % peer_id


# Turns a player ID back into a network peer ID, or 0 if it isn't a connected player
func get_peer_id(player_id: String) -> int:
	if player_id == HOST_PLAYER_ID:
		return 1
	if player_id.begins_with("peer_"):
		return int(player_id.trim_prefix("peer_"))
	return 0
