extends Node

const DEFAULT_ADDRESS: String = "127.0.0.1"
const DEFAULT_PORT: int = 7777
const MAX_CLIENTS: int = 3

# Player names are trimmed to this many characters
const MAX_NAME_LENGTH: int = 16
# Used when the name box is left empty
const DEFAULT_PLAYER_NAME: String = "Player"
# Where this computer's profile (the player name) is kept between sessions
const PROFILE_PATH: String = "user://profile.cfg"

# The name the person at this computer plays under. It is also their player ID
var player_name: String = DEFAULT_PLAYER_NAME:
	set(value):
		player_name = clean_player_name(value)
		_save_profile()

# The player ID of the person at this computer
var local_player_id: String:
	get:
		return player_name

# Which player each connected peer is playing as (host only, plus the host itself)
var _peer_player_ids: Dictionary[int, String] = {}


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_load_profile()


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
	_peer_player_ids.clear()


# ==============================================================================
# Player IDs
# ==============================================================================

# Host: records which player a peer is playing as
func register_player(peer_id: int, player_id: String) -> void:
	_peer_player_ids[peer_id] = player_id


# Host: forgets a peer that left
func unregister_player(peer_id: int) -> void:
	_peer_player_ids.erase(peer_id)


# Turns a network peer ID into a player ID, or "" if that peer hasn't joined
func get_player_id(peer_id: int) -> String:
	return _peer_player_ids.get(peer_id, "")


# Turns a player ID back into a network peer ID, or 0 if it isn't a connected player
func get_peer_id(player_id: String) -> int:
	var peer_id = _peer_player_ids.find_key(player_id)
	return peer_id if peer_id != null else 0


# Trims a name and shortens it to the length limit. Returns the default name if nothing is left
func clean_player_name(raw_name: String) -> String:
	var cleaned: String = raw_name.strip_edges().left(MAX_NAME_LENGTH).strip_edges()
	return cleaned if not cleaned.is_empty() else DEFAULT_PLAYER_NAME


# ==============================================================================
# Profile
# ==============================================================================

# Reads the player name saved last session, if there is one
func _load_profile() -> void:
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) != OK:
		return
	player_name = str(config.get_value("profile", "name", DEFAULT_PLAYER_NAME))


# Writes the player name so it's remembered next session
func _save_profile() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "name", player_name)
	config.save(PROFILE_PATH)
