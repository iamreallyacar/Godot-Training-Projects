class_name TransportEvent
extends RefCounted

enum Kind {
	PEER_CONNECTED,
	PEER_DISCONNECTED,
	PACKET_RECEIVED,
	TRANSPORT_ERROR,
}

var kind: Kind = Kind.TRANSPORT_ERROR
var peer_id: int = 0
var payload: PackedByteArray = PackedByteArray()
