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
	if _role == SessionRole.HOST:
		return _session_result(true, "")
	_role = SessionRole.HOST
	_local_slot = 1
	_pending_outcomes.append(_rules_engine.admit_player(_local_slot))
	return _session_result(true, "")


func send_move(target: Vector2i) -> bool:
	if _role != SessionRole.HOST:
		return false
	_pending_outcomes.append(_rules_engine.request_move(_local_slot, target))
	return true


func send_wait() -> bool:
	if _role != SessionRole.HOST:
		return false
	_pending_outcomes.append(_rules_engine.request_wait(_local_slot))
	return true


func poll_updates() -> Array[ActionOutcome]:
	var updates: Array[ActionOutcome] = _pending_outcomes.duplicate()
	_pending_outcomes.clear()
	return updates


func get_role() -> SessionRole:
	return _role


func get_local_slot() -> int:
	return _local_slot


func _session_result(ok: bool, message: String) -> SessionActionResult:
	var result := SessionActionResult.new()
	result.ok = ok
	result.message = message
	return result
