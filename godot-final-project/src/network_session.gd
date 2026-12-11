class_name NetworkSession
extends RefCounted

enum SessionRole {
	NONE,
	HOST,
	CLIENT,
}

enum ConnectionStatus {
	IDLE,
	CONNECTING,
	CONNECTED,
}

const PORT := 7777
const MAX_PLAYERS := 4
const MAX_REMOTE_CONNECTIONS := 4
const CONNECT_TIMEOUT_MSEC := 5000
const DROP_TIMEOUT_MSEC := 2000
const HEARTBEAT_INTERVAL_MSEC := 500

var _role: SessionRole = SessionRole.NONE
var _local_slot: int = 0
var _connection_status: ConnectionStatus = ConnectionStatus.IDLE
var _pending_outcomes: Array[ActionOutcome] = []
var _rules_engine: RulesEngine
var _transport: SessionTransport
var _clock: SessionClock


func _init(
	p_rules_engine: RulesEngine,
	transport: SessionTransport = null,
	clock: SessionClock = null
) -> void:
	_rules_engine = p_rules_engine
	_transport = transport if transport != null else EnetTransport.new()
	_clock = clock if clock != null else SessionClock.new()


func host_session() -> SessionActionResult:
	if _role == SessionRole.HOST:
		return _session_result(true, "")
	_role = SessionRole.HOST
	_local_slot = 1
	_pending_outcomes.append(_rules_engine.admit_player(_local_slot))
	return _session_result(true, "")


func join_session(address: String) -> SessionActionResult:
	assert(false, "NetworkSession.join_session is not implemented yet")
	return _session_result(false, "")


func leave_session() -> SessionActionResult:
	assert(false, "NetworkSession.leave_session is not implemented yet")
	return _session_result(false, "")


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


func send_toggle_hold() -> bool:
	assert(false, "NetworkSession.send_toggle_hold is not implemented yet")
	return false


func poll_updates() -> Array[ActionOutcome]:
	var updates: Array[ActionOutcome] = _pending_outcomes.duplicate()
	_pending_outcomes.clear()
	return updates


func poll_notices() -> Array[SessionNotice]:
	assert(false, "NetworkSession.poll_notices is not implemented yet")
	var notices: Array[SessionNotice] = []
	return notices


func get_role() -> SessionRole:
	return _role


func get_local_slot() -> int:
	return _local_slot


func get_connection_status() -> ConnectionStatus:
	assert(false, "NetworkSession.get_connection_status is not implemented yet")
	return _connection_status


func _session_result(ok: bool, message: String) -> SessionActionResult:
	var result := SessionActionResult.new()
	result.ok = ok
	result.message = message
	return result
