class_name LinkMessage
extends RefCounted
# What host and client say to each other over a real connection: plain Dictionaries with a "kind"
# (see Documentation/Architecture.md, Host and Client)

# [Provisional] The UDP port a game session uses; nothing in the requirements fixes one
const PORT: int = 7777

# Host to client: which object is this player's, a map snapshot, a result, and why the connection is ending
const PLAYER: String = "player"
const MAP: String = "map"
const RESULT: String = "result"
const CLOSED: String = "closed"
