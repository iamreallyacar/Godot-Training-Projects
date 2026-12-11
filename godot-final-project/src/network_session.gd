class_name NetworkSession
extends RefCounted

enum SessionRole {
	NONE,
	HOST,
}

var _role: SessionRole = SessionRole.NONE
var _local_slot: int = 0
var _pending_outcomes: Array[ActionOutcome] = []
var _rules_engine: RulesEngine


func _init(rules_engine: RulesEngine) -> void:
	_rules_engine = rules_engine


func host_session() -> SessionActionResult:
	_not_implemented("NetworkSession.host_session")
	return SessionActionResult.new()


func send_move(_target: Vector2i) -> bool:
	_not_implemented("NetworkSession.send_move")
	return false


func send_wait() -> bool:
	_not_implemented("NetworkSession.send_wait")
	return false


func poll_updates() -> Array[ActionOutcome]:
	_not_implemented("NetworkSession.poll_updates")
	return []


func get_role() -> SessionRole:
	return _role


func get_local_slot() -> int:
	return _local_slot


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
