class_name EnetTransport
extends SessionTransport

const CLIENT_HOST_PEER_ID := 1
const MAX_CHANNELS := 1

var _connection: ENetConnection = null
var _server_peer: ENetPacketPeer = null
var _is_host: bool = false
var _next_peer_id: int = 2
var _peers_by_id: Dictionary[int, ENetPacketPeer] = {}
var _ids_by_instance: Dictionary[int, int] = {}
var _events: Array[TransportEvent] = []


func open_host(port: int, max_remote_connections: int) -> Error:
	_connection = ENetConnection.new()
	var error := _connection.create_host_bound(
		"*", port, max_remote_connections, MAX_CHANNELS
	)
	if error != OK:
		_connection = null
		return error
	_is_host = true
	return OK


func open_client(address: String, port: int) -> Error:
	_connection = ENetConnection.new()
	var host_error := _connection.create_host(1, MAX_CHANNELS)
	if host_error != OK:
		_connection.destroy()
		_connection = null
		return host_error
	var peer := _connection.connect_to_host(address, port, MAX_CHANNELS)
	if peer == null:
		_connection.destroy()
		_connection = null
		return ERR_CANT_CONNECT
	_server_peer = peer
	_is_host = false
	return OK


func close() -> void:
	if _connection == null:
		return
	_connection.flush()
	_connection.destroy()
	_connection = null
	_server_peer = null
	_is_host = false
	_peers_by_id.clear()
	_ids_by_instance.clear()


func poll() -> void:
	if _connection == null:
		return
	var events: Array = _connection.service(0)
	var index := 0
	while index + 3 < events.size():
		var type_value: Variant = events[index]
		var peer_value: Variant = events[index + 1]
		if type_value is int and peer_value is ENetPacketPeer:
			var event_type: int = type_value
			var peer: ENetPacketPeer = peer_value
			_handle_event(event_type, peer)
		index += 4


func take_events() -> Array[TransportEvent]:
	var taken: Array[TransportEvent] = _events.duplicate()
	_events.clear()
	return taken


func send(peer_id: int, payload: PackedByteArray) -> void:
	if _connection == null:
		return
	if _is_host:
		if not _peers_by_id.has(peer_id):
			return
		_peers_by_id[peer_id].send(0, payload, ENetPacketPeer.FLAG_RELIABLE)
	else:
		if _server_peer == null:
			return
		_server_peer.send(0, payload, ENetPacketPeer.FLAG_RELIABLE)
	_connection.flush()


func broadcast(payload: PackedByteArray) -> void:
	if _connection == null:
		return
	if _is_host:
		_connection.broadcast(0, payload, ENetPacketPeer.FLAG_RELIABLE)
	elif _server_peer != null:
		_server_peer.send(0, payload, ENetPacketPeer.FLAG_RELIABLE)
	_connection.flush()


func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	var connection := _connection
	_connection = null
	if connection != null:
		connection.destroy()


func _handle_event(event_type: int, peer: ENetPacketPeer) -> void:
	match event_type:
		ENetConnection.EVENT_CONNECT:
			_handle_connect(peer)
		ENetConnection.EVENT_DISCONNECT:
			_handle_disconnect(peer)
		ENetConnection.EVENT_RECEIVE:
			_handle_receive(peer)
		_:
			_queue_event(TransportEvent.Kind.TRANSPORT_ERROR, 0)


func _handle_connect(peer: ENetPacketPeer) -> void:
	if _is_host:
		var peer_id := _next_peer_id
		_next_peer_id += 1
		_peers_by_id[peer_id] = peer
		_ids_by_instance[peer.get_instance_id()] = peer_id
		_queue_event(TransportEvent.Kind.PEER_CONNECTED, peer_id)
	else:
		_server_peer = peer
		_queue_event(TransportEvent.Kind.PEER_CONNECTED, CLIENT_HOST_PEER_ID)


func _handle_disconnect(peer: ENetPacketPeer) -> void:
	if _is_host:
		var instance_id := peer.get_instance_id()
		if not _ids_by_instance.has(instance_id):
			return
		var peer_id: int = _ids_by_instance[instance_id]
		_ids_by_instance.erase(instance_id)
		_peers_by_id.erase(peer_id)
		_queue_event(TransportEvent.Kind.PEER_DISCONNECTED, peer_id)
	else:
		_queue_event(TransportEvent.Kind.PEER_DISCONNECTED, CLIENT_HOST_PEER_ID)


func _handle_receive(peer: ENetPacketPeer) -> void:
	var payload := peer.get_packet()
	var peer_id := CLIENT_HOST_PEER_ID
	if _is_host:
		var instance_id := peer.get_instance_id()
		if not _ids_by_instance.has(instance_id):
			return
		peer_id = _ids_by_instance[instance_id]
	_queue_event(TransportEvent.Kind.PACKET_RECEIVED, peer_id, payload)


func _queue_event(
	kind: TransportEvent.Kind,
	peer_id: int,
	payload: PackedByteArray = PackedByteArray()
) -> void:
	var event := TransportEvent.new()
	event.kind = kind
	event.peer_id = peer_id
	event.payload = payload
	_events.append(event)
