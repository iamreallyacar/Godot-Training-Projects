class_name HostLink
extends RefCounted
# The host's end of the real connection: turns ENet peers into clients of a GameHost. It decides no rules,
# and it reads nothing from a peer except its hello, actions and requests (see ARCHITECTURE.md, Host and Client).
# It reads packets directly with put_var and get_var, not @rpc: actions and results are already Dictionaries,
# no node paths need to match in both windows, and two links can run in one process, as the tests do

const SESSION_FULL: String = "This game session is full."
const HOST_LOADED: String = "The host loaded a save."

var _host: GameHost

# What a client must match to join (see JoinCheck)
var _identity: Dictionary
var _peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()

# The clients connected here, by peer id
var _clients: Dictionary[int, RemoteClient] = {}


# Makes the link of a host that lets in only clients with the identity given
func _init(host: GameHost, identity: Dictionary) -> void:
	_host = host
	_identity = identity
	_host.client_dropped.connect(_on_client_dropped)


# Opens the port for clients. ENet leaves a connection beyond its limit waiting with no reply, so the
# limit is one above the 3 clients a session can have: a fourth client hears why it cannot join
func open(port: int) -> Error:
	var error: Error = _peer.create_server(port, GameWorld.MAX_PLAYERS)
	if error == OK:
		_peer.peer_disconnected.connect(_on_peer_disconnected)
	return error


# Takes in what arrived since the last call; a game calls this every frame
func poll() -> void:
	_peer.poll()
	while _peer.get_available_packet_count() > 0:
		var sender: int = _peer.get_packet_peer()
		_read_message(sender, _peer.get_var())


# Closes the port, which every client sees as the host leaving
func close() -> void:
	_peer.close()


# Gives a peer's action or request to its client. A peer can send anything, and objects are never decoded.
# A peer with no client yet is waiting for its hello. What is bad is dropped with push_error, and the peer stays
# connected
func _read_message(sender: int, value: Variant) -> void:
	var problem: String = LinkMessage.problem(value)
	if not problem.is_empty():
		push_error("Peer %d sent a bad message: %s" % [sender, problem])
		return
	var message: Dictionary = value
	var kind: String = message["kind"]
	if _clients.has(sender) == (kind == LinkMessage.HELLO):
		push_error("Peer %d sent a message of kind %s at the wrong time" % [sender, kind])
	elif kind == LinkMessage.HELLO:
		_admit(sender, message[kind])
	elif kind == LinkMessage.ACTION:
		var action: Dictionary = message[kind]
		_clients[sender].send_action(action)
	else:
		var request: Dictionary = message[kind]
		_clients[sender].send_request(request)


# Joins a peer that said hello to the host, or tells it why not
func _admit(id: int, sent: Variant) -> void:
	var refusal: String = JoinCheck.refusal(sent, _identity)
	if not refusal.is_empty():
		_send_away(id, refusal)
	elif not _host.has_free_slot():
		_send_away(id, SESSION_FULL)
	else:
		var client: RemoteClient = RemoteClient.new(id, _send)
		_clients[id] = client
		_host.join(client)


# Takes a peer's character out of the game. One already sent away is not in the list
func _on_peer_disconnected(id: int) -> void:
	if _clients.has(id):
		_host.leave(_clients[id])
		_clients.erase(id)


# Sends away a client the host dropped; the host's own client has no peer. GameHost.client_dropped is how a
# load reaches this, as GameHost knows nothing of peers
func _on_client_dropped(client: GameClient) -> void:
	var remote: RemoteClient = client as RemoteClient
	if remote != null:
		_clients.erase(remote.peer_id)
		_send_away(remote.peer_id, HOST_LOADED)


# Tells a peer why it is being disconnected. A disconnect waits for the message to arrive, because a client
# drops whatever it has not read when the disconnect reaches it
func _send_away(id: int, message: String) -> void:
	_send(id, {"kind": LinkMessage.CLOSED, "message": message})
	_peer.get_peer(id).peer_disconnect_later()


# Sends a message to one peer
func _send(id: int, message: Dictionary) -> void:
	_peer.set_target_peer(id)
	var error: Error = _peer.put_var(message)
	if error != OK:
		push_error("Could not send to peer %d: %s" % [id, error_string(error)])
