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
var _pending_notices: Array[SessionNotice] = []
var _peer_slots: Dictionary[int, int] = {}
var _slot_peers: Dictionary[int, int] = {}
var _peer_last_seen_msec: Dictionary[int, int] = {}
var _host_peer_id: int = 0
var _connect_started_msec: int = 0
var _last_heartbeat_msec: int = 0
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
	if _role != SessionRole.NONE or _connection_status != ConnectionStatus.IDLE:
		return _session_result(true, "")
	var error := _transport.open_host(PORT, MAX_REMOTE_CONNECTIONS)
	if error != OK:
		return _session_result(false, "Could not start session.")
	_role = SessionRole.HOST
	_local_slot = 1
	_connection_status = ConnectionStatus.CONNECTED
	_rules_engine.reset_session()
	_pending_outcomes.append(_rules_engine.admit_player(_local_slot))
	return _session_result(true, "")


func join_session(address: String) -> SessionActionResult:
	if _role != SessionRole.NONE or _connection_status != ConnectionStatus.IDLE:
		return _session_result(true, "")
	var target := address if not address.is_empty() else "127.0.0.1"
	if not _is_valid_ipv4(target):
		return _session_result(false, "Enter a valid address.")
	var error := _transport.open_client(target, PORT)
	if error != OK:
		return _session_result(false, "Could not start session.")
	_connection_status = ConnectionStatus.CONNECTING
	_connect_started_msec = _clock.now_msec()
	return _session_result(true, "")


func leave_session() -> SessionActionResult:
	if _role == SessionRole.NONE and _connection_status == ConnectionStatus.IDLE:
		return _session_result(true, "")
	if _role == SessionRole.HOST:
		_transport.broadcast(SessionCodec.encode_message({"type": "host_ended"}))
		_rules_engine.reset_session()
	elif _role == SessionRole.CLIENT:
		_transport.send(_host_peer_id, SessionCodec.encode_message({"type": "leave"}))
	_reset_session()
	return _session_result(true, "")


func send_move(target: Vector2i) -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_move(_local_slot, target))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id,
			SessionCodec.encode_message({
				"type": "intent",
				"action": "move",
				"target": [target.x, target.y],
			})
		)
		return true
	return false


func send_wait() -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_wait(_local_slot))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id, SessionCodec.encode_message({"type": "intent", "action": "wait"})
		)
		return true
	return false


func send_toggle_hold() -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_toggle_hold(_local_slot))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id, SessionCodec.encode_message({"type": "intent", "action": "hold"})
		)
		return true
	return false


func send_attack(target: Vector2i) -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_attack(_local_slot, target))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id,
			SessionCodec.encode_message({
				"type": "intent",
				"action": "attack",
				"target": [target.x, target.y],
			})
		)
		return true
	return false


func send_pick_up(object_id: StringName) -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_pick_up(_local_slot, object_id))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id,
			SessionCodec.encode_message({
				"type": "intent",
				"action": "pick_up",
				"object": String(object_id),
			})
		)
		return true
	return false


func send_drop(object_id: StringName) -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_drop(_local_slot, object_id))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id,
			SessionCodec.encode_message({
				"type": "intent",
				"action": "drop",
				"object": String(object_id),
			})
		)
		return true
	return false


func send_throw(object_id: StringName, target: Vector2i) -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_throw(_local_slot, object_id, target))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id,
			SessionCodec.encode_message({
				"type": "intent",
				"action": "throw",
				"object": String(object_id),
				"target": [target.x, target.y],
			})
		)
		return true
	return false


func send_eat(object_id: StringName) -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_eat(_local_slot, object_id))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id,
			SessionCodec.encode_message({
				"type": "intent",
				"action": "eat",
				"object": String(object_id),
			})
		)
		return true
	return false


func send_reset() -> bool:
	if _role == SessionRole.HOST:
		_resolve_and_broadcast(_rules_engine.request_reset(_local_slot, true))
		return true
	if _can_send_intent():
		_transport.send(
			_host_peer_id, SessionCodec.encode_message({"type": "intent", "action": "reset"})
		)
		return true
	return false


func poll_updates() -> Array[ActionOutcome]:
	_service()
	var updates: Array[ActionOutcome] = _pending_outcomes.duplicate()
	_pending_outcomes.clear()
	return updates


func poll_notices() -> Array[SessionNotice]:
	_service()
	var notices: Array[SessionNotice] = _pending_notices.duplicate()
	_pending_notices.clear()
	return notices


func get_role() -> SessionRole:
	return _role


func get_local_slot() -> int:
	return _local_slot


func get_connection_status() -> ConnectionStatus:
	return _connection_status


func _service() -> void:
	if _role == SessionRole.NONE and _connection_status == ConnectionStatus.IDLE:
		return
	_transport.poll()
	for event: TransportEvent in _transport.take_events():
		_handle_transport_event(event)
	_send_heartbeat_if_due()
	_check_deadlines()


func _handle_transport_event(event: TransportEvent) -> void:
	match event.kind:
		TransportEvent.Kind.PEER_CONNECTED:
			_handle_peer_connected(event.peer_id)
		TransportEvent.Kind.PEER_DISCONNECTED:
			_handle_peer_disconnected(event.peer_id)
		TransportEvent.Kind.PACKET_RECEIVED:
			_handle_packet(event.peer_id, event.payload)
		TransportEvent.Kind.TRANSPORT_ERROR:
			push_warning("Session transport error; closing the local session.")
			_reset_session()


func _handle_peer_connected(peer_id: int) -> void:
	if _role == SessionRole.NONE and _connection_status == ConnectionStatus.CONNECTING:
		_host_peer_id = peer_id
		_transport.send(_host_peer_id, SessionCodec.encode_message({"type": "join"}))


func _handle_packet(peer_id: int, payload: PackedByteArray) -> void:
	var message := SessionCodec.decode_message(payload)
	if message.is_empty():
		push_warning("Dropped malformed session packet.")
		return
	var message_type := str(message.get("type", ""))
	if _role == SessionRole.HOST:
		_handle_host_packet(peer_id, message_type, message)
	elif _role == SessionRole.CLIENT:
		_handle_client_packet(message_type, message, payload)
	elif _connection_status == ConnectionStatus.CONNECTING:
		_handle_connecting_packet(message_type, message)
	else:
		push_warning("Ignored session packet with no active role.")


func _handle_host_packet(peer_id: int, message_type: String, message: Dictionary) -> void:
	match message_type:
		"join":
			_handle_join(peer_id)
		"intent":
			_handle_intent(peer_id, message)
		"leave":
			_handle_leave(peer_id)
		"heartbeat":
			_handle_heartbeat(peer_id)
		_:
			push_warning("Ignored unexpected host packet: %s." % message_type)


func _handle_client_packet(
	message_type: String, message: Dictionary, payload: PackedByteArray
) -> void:
	match message_type:
		"welcome":
			_handle_welcome(message)
		"reject":
			_handle_reject(message)
		"outcome":
			_handle_outcome(payload)
		"host_ended":
			_handle_host_ended()
		_:
			push_warning("Ignored unexpected client packet: %s." % message_type)


func _handle_connecting_packet(message_type: String, message: Dictionary) -> void:
	match message_type:
		"welcome":
			_handle_welcome(message)
		"reject":
			_handle_reject(message)
		"host_ended":
			_handle_host_ended()
		_:
			push_warning("Ignored unexpected connecting packet: %s." % message_type)


func _handle_join(peer_id: int) -> void:
	if _peer_slots.has(peer_id):
		return
	if _peer_slots.size() >= MAX_PLAYERS - 1:
		_transport.send(
			peer_id,
			SessionCodec.encode_message({
				"type": "reject",
				"message": "Session is full (4/4 players).",
			})
		)
		return
	var slot := _next_free_slot()
	_peer_slots[peer_id] = slot
	_slot_peers[slot] = peer_id
	_peer_last_seen_msec[peer_id] = _clock.now_msec()
	_transport.send(peer_id, SessionCodec.encode_message({"type": "welcome", "slot": slot}))
	_resolve_and_broadcast(_rules_engine.admit_player(slot))


func _handle_welcome(message: Dictionary) -> void:
	var slot_value: Variant = message.get("slot", 0)
	var slot := 0
	if slot_value is int:
		slot = slot_value
	elif slot_value is float:
		var number: float = slot_value
		slot = int(number)
	else:
		return
	_local_slot = slot
	_role = SessionRole.CLIENT
	_connection_status = ConnectionStatus.CONNECTED
	_last_heartbeat_msec = _clock.now_msec()
	_pending_notices.append(_notice(SessionNotice.Kind.JOINED, "", _local_slot))


func _handle_peer_disconnected(peer_id: int) -> void:
	if _role == SessionRole.HOST:
		if _peer_slots.has(peer_id):
			_remove_peer(peer_id)
	elif _role == SessionRole.CLIENT or _connection_status == ConnectionStatus.CONNECTING:
		_handle_host_ended()


func _handle_leave(peer_id: int) -> void:
	if _role == SessionRole.HOST and _peer_slots.has(peer_id):
		_remove_peer(peer_id)


func _handle_heartbeat(peer_id: int) -> void:
	if _role == SessionRole.HOST and _peer_slots.has(peer_id):
		_peer_last_seen_msec[peer_id] = _clock.now_msec()


func _handle_host_ended() -> void:
	if _role == SessionRole.NONE and _connection_status == ConnectionStatus.IDLE:
		return
	_reset_session()
	_pending_notices.append(
		_notice(SessionNotice.Kind.SESSION_ENDED, "Session ended by host.", 0)
	)


func _remove_peer(peer_id: int) -> void:
	var slot: int = _peer_slots[peer_id]
	_peer_slots.erase(peer_id)
	_slot_peers.erase(slot)
	_peer_last_seen_msec.erase(peer_id)
	_resolve_and_broadcast(_rules_engine.remove_player(slot))


func _send_heartbeat_if_due() -> void:
	if _role != SessionRole.CLIENT or _connection_status != ConnectionStatus.CONNECTED:
		return
	var now := _clock.now_msec()
	if now - _last_heartbeat_msec >= HEARTBEAT_INTERVAL_MSEC:
		_transport.send(_host_peer_id, SessionCodec.encode_message({"type": "heartbeat"}))
		_last_heartbeat_msec = now


func _handle_intent(peer_id: int, message: Dictionary) -> void:
	if _role != SessionRole.HOST or not _peer_slots.has(peer_id):
		return
	var slot: int = _peer_slots[peer_id]
	_peer_last_seen_msec[peer_id] = _clock.now_msec()
	var action := str(message.get("action", ""))
	var outcome: ActionOutcome
	match action:
		"move":
			outcome = _rules_engine.request_move(slot, _target_from(message))
		"wait":
			outcome = _rules_engine.request_wait(slot)
		"hold":
			outcome = _rules_engine.request_toggle_hold(slot)
		"attack":
			outcome = _rules_engine.request_attack(slot, _target_from(message))
		"pick_up":
			outcome = _rules_engine.request_pick_up(slot, _object_from(message))
		"drop":
			outcome = _rules_engine.request_drop(slot, _object_from(message))
		"throw":
			outcome = _rules_engine.request_throw(slot, _object_from(message), _target_from(message))
		"eat":
			outcome = _rules_engine.request_eat(slot, _object_from(message))
		"reset":
			outcome = _rules_engine.request_reset(slot, false)
		_:
			return
	_resolve_and_broadcast(outcome)


func _resolve_and_broadcast(outcome: ActionOutcome) -> void:
	_pending_outcomes.append(_localized_copy(outcome))
	_transport.broadcast(SessionCodec.encode_outcome(outcome))


func _can_send_intent() -> bool:
	return (
		_role == SessionRole.CLIENT
		and _connection_status == ConnectionStatus.CONNECTED
		and _local_slot != 0
	)


func _target_from(message: Dictionary) -> Vector2i:
	var value: Variant = message.get("target", [])
	if not (value is Array):
		return Vector2i.ZERO
	var coords: Array = value
	if coords.size() < 2:
		return Vector2i.ZERO
	return Vector2i(_message_int(coords[0]), _message_int(coords[1]))


func _object_from(message: Dictionary) -> StringName:
	return StringName(str(message.get("object", "")))


func _message_int(value: Variant) -> int:
	if value is int:
		var integer: int = value
		return integer
	if value is float:
		var number: float = value
		return int(number)
	return 0


func _handle_outcome(payload: PackedByteArray) -> void:
	var outcome := SessionCodec.decode_outcome(payload)
	if outcome == null:
		push_warning("Dropped malformed session outcome.")
		return
	_pending_outcomes.append(_localized_copy(outcome))


func _handle_reject(message: Dictionary) -> void:
	_reset_session()
	_pending_notices.append(
		_notice(SessionNotice.Kind.JOIN_REFUSED, str(message.get("message", "")), 0)
	)


func _check_deadlines() -> void:
	if _role == SessionRole.NONE and _connection_status == ConnectionStatus.CONNECTING:
		if _clock.now_msec() - _connect_started_msec >= CONNECT_TIMEOUT_MSEC:
			_reset_session()
			_pending_notices.append(
				_notice(SessionNotice.Kind.JOIN_REFUSED, "Could not reach host.", 0)
			)
	elif _role == SessionRole.HOST:
		_drop_silent_peers()


func _drop_silent_peers() -> void:
	var now := _clock.now_msec()
	var expired: Array[int] = []
	for peer_id: int in _peer_slots:
		var last_seen: int = _peer_last_seen_msec.get(peer_id, now)
		if now - last_seen >= DROP_TIMEOUT_MSEC:
			expired.append(peer_id)
	for peer_id: int in expired:
		_remove_peer(peer_id)


func _next_free_slot() -> int:
	for slot: int in range(2, MAX_PLAYERS + 1):
		if not _slot_peers.has(slot):
			return slot
	return 0


func _localized_copy(outcome: ActionOutcome) -> ActionOutcome:
	var copy := ActionOutcome.new()
	copy.accepted = outcome.accepted
	copy.message = outcome.message
	copy.message_slot = outcome.message_slot
	copy.turn_ended = outcome.turn_ended
	copy.snapshot = outcome.snapshot
	if copy.message != "" and copy.message_slot != -1 and copy.message_slot != _local_slot:
		copy.message = ""
	return copy


func _notice(kind: SessionNotice.Kind, message: String, slot: int) -> SessionNotice:
	var notice := SessionNotice.new()
	notice.kind = kind
	notice.message = message
	notice.slot = slot
	return notice


func _reset_session() -> void:
	_transport.close()
	_role = SessionRole.NONE
	_local_slot = 0
	_connection_status = ConnectionStatus.IDLE
	_pending_outcomes.clear()
	_pending_notices.clear()
	_peer_slots.clear()
	_slot_peers.clear()
	_peer_last_seen_msec.clear()
	_host_peer_id = 0
	_connect_started_msec = 0
	_last_heartbeat_msec = 0


func _session_result(ok: bool, message: String) -> SessionActionResult:
	var result := SessionActionResult.new()
	result.ok = ok
	result.message = message
	return result

func _is_valid_ipv4(address: String) -> bool:
	var parts := address.split(".", true, false)
	if parts.size() != 4:
		return false
	for part: String in parts:
		if part.is_empty():
			return false
		for index: int in part.length():
			var code := part.unicode_at(index)
			if code < 48 or code > 57:
				return false
		if int(part) > 255:
			return false
	return true
