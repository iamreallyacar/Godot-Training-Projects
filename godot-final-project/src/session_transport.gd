class_name SessionTransport
extends RefCounted


func open_host(port: int, max_remote_connections: int) -> Error:
	assert(false, "SessionTransport.open_host is not implemented yet")
	return ERR_UNAVAILABLE


func open_client(address: String, port: int) -> Error:
	assert(false, "SessionTransport.open_client is not implemented yet")
	return ERR_UNAVAILABLE


func close() -> void:
	assert(false, "SessionTransport.close is not implemented yet")


func poll() -> void:
	assert(false, "SessionTransport.poll is not implemented yet")


func take_events() -> Array[TransportEvent]:
	assert(false, "SessionTransport.take_events is not implemented yet")
	var events: Array[TransportEvent] = []
	return events


func send(peer_id: int, payload: PackedByteArray) -> void:
	assert(false, "SessionTransport.send is not implemented yet")


func broadcast(payload: PackedByteArray) -> void:
	assert(false, "SessionTransport.broadcast is not implemented yet")
