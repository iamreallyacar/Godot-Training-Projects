class_name ClientLink
extends RefCounted
# A joining client's end of the real connection: carries its actions to the host and what the host says
# back to its GameClient, which works as it does in the host's own window

# Says the first map has arrived, so the game can be shown
signal joined

# Says the connection is over, and why
signal closed(message: String)

const HOST_LEFT: String = "The host left the game."
const LOCALHOST: String = "127.0.0.1"

var client: GameClient = GameClient.new()

var _peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
var _address: String = ""
var _is_open: bool = false

# What this client tells the host to join; sent once the connection is up
var _identity: Dictionary = {}
var _has_said_hello: bool = false


# Starts connecting to a host; a blank address means this machine. An address that cannot be used
# returns its error, and an unanswered one ends in closed after about 30 seconds, when ENet gives up. The host
# refuses a client whose identity (see JoinCheck) differs from its own, which ends in closed with the reason
func open(address: String, port: int, identity: Dictionary) -> Error:
	_identity = identity
	_address = LOCALHOST if address.strip_edges().is_empty() else address.strip_edges()
	var error: Error = _peer.create_client(_address, port)
	if error != OK:
		return error
	_is_open = true
	_peer.set_target_peer(MultiplayerPeer.TARGET_PEER_SERVER)
	client.action_sent.connect(_send.bind(LinkMessage.ACTION))
	client.request_sent.connect(_send.bind(LinkMessage.REQUEST))
	client.map_received.connect(func() -> void: joined.emit(), CONNECT_ONE_SHOT)
	return OK


# Takes in what arrived since the last call; a game calls this every frame
func poll() -> void:
	if not _is_open:
		return
	_peer.poll()
	_say_hello_once()
	while _is_open and _peer.get_available_packet_count() > 0:
		var message: Dictionary = _peer.get_var()
		_read(message)
	if _is_open and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		_end(HOST_LEFT if client.has_map() else "Could not reach %s." % _address)


# Leaves the game, which the host sees as a disconnect
func close() -> void:
	_is_open = false
	_peer.close()


# Tells the host who this client is, as soon as there is a connection to tell it through
func _say_hello_once() -> void:
	if _has_said_hello or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	_has_said_hello = true
	_send(_identity, LinkMessage.HELLO)


# Passes on what the host said
func _read(message: Dictionary) -> void:
	var kind: String = message["kind"]
	match kind:
		LinkMessage.PLAYER:
			var id: int = message["id"]
			client.receive_player(id)
		LinkMessage.MAP:
			var snapshot: Dictionary = message["snapshot"]
			client.receive_map(snapshot)
		LinkMessage.RESULT:
			var result: Dictionary = message["result"]
			client.receive_result(result)
		LinkMessage.REPLY:
			var reply: Dictionary = message["reply"]
			client.receive_reply(reply)
		LinkMessage.CLOSED:
			var reason: String = message["message"]
			_end(reason)
		_:
			assert(false, "Unknown message kind %s" % kind)


# Ends the connection and says why
func _end(message: String) -> void:
	close()
	closed.emit(message)


# Sends the host an action or a request
func _send(carried: Dictionary, kind: String) -> void:
	var error: Error = _peer.put_var({"kind": kind, kind: carried})
	if error != OK:
		push_error("Could not send a message of kind %s: %s" % [kind, error_string(error)])
