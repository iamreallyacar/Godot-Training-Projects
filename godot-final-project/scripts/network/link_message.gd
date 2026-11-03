class_name LinkMessage
extends RefCounted
# What host and client say to each other over a real connection: plain Dictionaries with a "kind"
# (see Documentation/Architecture.md, Host and Client)

# [Provisional] The UDP port a game session uses; nothing in the requirements fixes one
const PORT: int = 7777

# Host to client: which object is this player's, a map snapshot, a result, a reply to a request, and why
# the connection is ending
const PLAYER: String = "player"
const MAP: String = "map"
const RESULT: String = "result"
const REPLY: String = "reply"
const CLOSED: String = "closed"

# Client to host: its identity to join with, an action, or a request. Each holds what it carries under a key
# of the same name
const HELLO: String = "hello"
const ACTION: String = "action"
const REQUEST: String = "request"


# Returns what is wrong with a message a peer sent, or nothing. A peer can send anything
static func problem(value: Variant) -> String:
	if not value is Dictionary:
		return "It is not a Dictionary"
	var message: Dictionary = value
	if message.size() != 2 or not message.has("kind"):
		return "It must have only a kind and what that kind carries"
	var kind: Variant = message["kind"]
	if not kind is String or not [HELLO, ACTION, REQUEST].has(kind):
		return "It has no kind a peer can send"
	if not message.has(kind) or not message[kind] is Dictionary:
		return "A message of kind %s must carry a Dictionary" % kind
	return ""
