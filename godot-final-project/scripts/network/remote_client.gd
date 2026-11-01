class_name RemoteClient
extends GameClient
# Stands in at the host for a client on another machine: what the host tells it goes down the connection,
# so GameHost treats every client alike (see Documentation/Architecture.md, Host and Client)

var peer_id: int

# Sends a message to this client: takes the peer id and the message
var _send: Callable


# Makes the stand-in for a connected peer
func _init(new_peer_id: int, send: Callable) -> void:
	peer_id = new_peer_id
	_send = send


# Passes on which object is this player's
func receive_player(id: int) -> void:
	_send.call(peer_id, {"kind": LinkMessage.PLAYER, "id": id})


# Passes on a map snapshot
func receive_map(snapshot: Dictionary) -> void:
	_send.call(peer_id, {"kind": LinkMessage.MAP, "snapshot": snapshot})


# Passes on a result
func receive_result(result: Dictionary) -> void:
	_send.call(peer_id, {"kind": LinkMessage.RESULT, "result": result})


# Passes on a reply to a request
func receive_reply(reply: Dictionary) -> void:
	_send.call(peer_id, {"kind": LinkMessage.REPLY, "reply": reply})
