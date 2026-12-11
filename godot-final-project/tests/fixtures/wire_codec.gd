class_name WireCodec
extends RefCounted


static func intent(action: String, target: Vector2i) -> PackedByteArray:
	var message: Dictionary = {
		"type": "intent",
		"action": action,
		"target": [target.x, target.y],
	}
	return JSON.stringify(message).to_utf8_buffer()
