class_name SessionNotice
extends RefCounted

enum Kind {
	JOINED,
	JOIN_REFUSED,
	SESSION_ENDED,
}

var kind: Kind = Kind.JOINED
var message: String = ""
var slot: int = 0
