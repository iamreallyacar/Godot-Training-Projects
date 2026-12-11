class_name FakeTransport
extends SessionTransport

class SentPacket:
	var peer_id: int = 0
	var payload: PackedByteArray = PackedByteArray()

var open_host_error: Error = OK
var open_client_error: Error = OK
var host_open_count: int = 0
var open_client_count: int = 0
var close_count: int = 0
var last_open_address: String = ""
var last_open_port: int = 0
var max_remote_connections: int = 0
var is_host: bool = false
var connected: bool = false
var closed: bool = false
var self_peer_id: int = 0
var host_peer_id: int = 0
var host_transport_ref: WeakRef = null
var client_transport_refs: Array[WeakRef] = []
var events: Array[TransportEvent] = []
var sent_packets: Array[SentPacket] = []
var _next_client_peer_id: int = 100

var host_transport: FakeTransport:
	get:
		if host_transport_ref == null:
			return null
		var reference: Object = host_transport_ref.get_ref()
		if reference is FakeTransport:
			return reference as FakeTransport
		return null
	set(value):
		host_transport_ref = weakref(value) if value != null else null


func _init(p_host_transport: FakeTransport = null) -> void:
	host_transport = p_host_transport


func open_host(port: int, p_max_remote_connections: int) -> Error:
	host_open_count += 1
	last_open_port = port
	max_remote_connections = p_max_remote_connections
	if open_host_error != OK:
		return open_host_error
	is_host = true
	connected = true
	self_peer_id = 1
	return OK


func open_client(address: String, port: int) -> Error:
	open_client_count += 1
	last_open_address = address
	last_open_port = port
	if open_client_error != OK:
		return open_client_error
	var host := host_transport
	if host == null or not host.connected:
		return OK
	if connected:
		return OK
	connected = true
	self_peer_id = host._allocate_client_peer_id()
	host_peer_id = host.self_peer_id
	host.client_transport_refs.append(weakref(self))
	_queue_event(TransportEvent.Kind.PEER_CONNECTED, host_peer_id)
	host._queue_event(TransportEvent.Kind.PEER_CONNECTED, self_peer_id)
	return OK


func close() -> void:
	if closed:
		return
	closed = true
	close_count += 1
	connected = false
	if is_host:
		for client: FakeTransport in _connected_clients():
			client.connected = false
			client._queue_event(TransportEvent.Kind.PEER_DISCONNECTED, self_peer_id)
		client_transport_refs.clear()
	else:
		var host := host_transport
		if host != null and host.connected:
			host._remove_client(self)
			host._queue_event(TransportEvent.Kind.PEER_DISCONNECTED, self_peer_id)


func poll() -> void:
	pass


func take_events() -> Array[TransportEvent]:
	var taken: Array[TransportEvent] = events.duplicate()
	events.clear()
	return taken


func send(peer_id: int, payload: PackedByteArray) -> void:
	var packet := SentPacket.new()
	packet.peer_id = peer_id
	packet.payload = payload
	sent_packets.append(packet)
	if is_host:
		for client: FakeTransport in _connected_clients():
			if client.self_peer_id == peer_id:
				client._queue_event(TransportEvent.Kind.PACKET_RECEIVED, self_peer_id, payload)
				return
	else:
		var host := host_transport
		if host != null and host.connected:
			host._queue_event(TransportEvent.Kind.PACKET_RECEIVED, self_peer_id, payload)


func broadcast(payload: PackedByteArray) -> void:
	var packet := SentPacket.new()
	packet.peer_id = 0
	packet.payload = payload
	sent_packets.append(packet)
	if is_host:
		for client: FakeTransport in _connected_clients():
			client._queue_event(TransportEvent.Kind.PACKET_RECEIVED, self_peer_id, payload)
	else:
		var host := host_transport
		if host != null and host.connected:
			host._queue_event(TransportEvent.Kind.PACKET_RECEIVED, self_peer_id, payload)


func _allocate_client_peer_id() -> int:
	var allocated := _next_client_peer_id
	_next_client_peer_id += 1
	return allocated


func _connected_clients() -> Array[FakeTransport]:
	var clients: Array[FakeTransport] = []
	var kept: Array[WeakRef] = []
	for reference: WeakRef in client_transport_refs:
		var object: Object = reference.get_ref()
		if object is FakeTransport:
			var client := object as FakeTransport
			clients.append(client)
			kept.append(reference)
	client_transport_refs = kept
	return clients


func _remove_client(client: FakeTransport) -> void:
	var kept: Array[WeakRef] = []
	for reference: WeakRef in client_transport_refs:
		var object: Object = reference.get_ref()
		if object is FakeTransport:
			var existing := object as FakeTransport
			if existing != client:
				kept.append(reference)
	client_transport_refs = kept


func _queue_event(
	kind: TransportEvent.Kind,
	peer_id: int,
	payload: PackedByteArray = PackedByteArray()
) -> void:
	var event := TransportEvent.new()
	event.kind = kind
	event.peer_id = peer_id
	event.payload = payload
	events.append(event)
