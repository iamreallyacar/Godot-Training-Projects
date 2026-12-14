class_name MultiplayerSession
extends Node

const STEP_TIME_EPSILON: float = 0.000001
const HOST_PEER_ID: int = 1
const UNASSIGNED_PLAYER_ID: int = -1
const SNAPSHOT_STRIDE: int = 3
const RESOLUTION_STRIDE: int = 6

enum SessionState {
	IDLE,
	HOSTING,
	CONNECTING,
	CONNECTED,
	DISCONNECTED,
	SERVER_FULL,
}

signal session_state_changed(state: SessionState, assigned_player_id: int)
signal snapshot_received(actor_tiles: Dictionary[int, Vector2i])
signal resolutions_received(resolutions: Array[TurnResolution])

@export var bind_address: String = GridConfig.DEFAULT_BIND_ADDRESS
@export var port: int = GridConfig.DEFAULT_PORT
@export var auto_start: bool = true

var _state: SessionState = SessionState.IDLE
var _assigned_player_id: int = UNASSIGNED_PLAYER_ID
var _peer: ENetMultiplayerPeer = null
var _simulation: TurnSimulation = null
var _peer_to_player: Dictionary[int, int] = {}
var _step_in_progress: bool = false
var _step_elapsed: float = 0.0
var _signals_connected: bool = false


func _exit_tree() -> void:
	stop_session()


func get_session_state() -> SessionState:
	return _state


func get_assigned_player_id() -> int:
	return _assigned_player_id


func start_session() -> void:
	if _state != SessionState.IDLE:
		return
	_connect_multiplayer_signals()
	if _is_port_available(bind_address, port):
		if _try_start_host():
			return
	_start_client()


func stop_session() -> void:
	_teardown_transport(true)
	_simulation = null
	_peer_to_player.clear()
	_step_in_progress = false
	_step_elapsed = 0.0
	_state = SessionState.IDLE
	_assigned_player_id = UNASSIGNED_PLAYER_ID


func request_move(target_tile: Vector2i) -> void:
	if _assigned_player_id == UNASSIGNED_PLAYER_ID:
		return
	if _state == SessionState.HOSTING:
		_handle_move_request(HOST_PEER_ID, target_tile)
	elif _state == SessionState.CONNECTED:
		_rpc_request_move.rpc_id(HOST_PEER_ID, target_tile)


func tick(delta: float) -> void:
	if _state != SessionState.HOSTING or _simulation == null:
		return
	if not _step_in_progress:
		_step_elapsed = 0.0
		return
	var dt: float = maxf(delta, 0.0)
	_step_elapsed += dt
	while _step_in_progress and _step_elapsed + STEP_TIME_EPSILON >= GridConfig.STEP_INTERVAL:
		_step_elapsed = maxf(0.0, _step_elapsed - GridConfig.STEP_INTERVAL)
		if _step_elapsed <= STEP_TIME_EPSILON:
			_step_elapsed = 0.0
		_step_in_progress = false
		_advance_authority_simulation()


func _is_port_available(address: String, target_port: int) -> bool:
	var probe: PacketPeerUDP = PacketPeerUDP.new()
	var err: Error = probe.bind(target_port, address)
	probe.close()
	return err == OK


func _try_start_host() -> bool:
	var server_peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	server_peer.set_bind_ip(bind_address)
	var err: Error = server_peer.create_server(port, GridConfig.MAX_TRANSPORT_PEERS)
	if err != OK:
		server_peer.close()
		return false
	_peer = server_peer
	if multiplayer is SceneMultiplayer:
		(multiplayer as SceneMultiplayer).server_relay = false
	multiplayer.multiplayer_peer = _peer
	_simulation = TurnSimulation.new()
	_peer_to_player.clear()
	_peer_to_player[HOST_PEER_ID] = GridConfig.PLAYER_1_ID
	_step_in_progress = false
	_step_elapsed = 0.0
	var initial_tiles: Dictionary[int, Vector2i] = _simulation.get_all_actor_tiles()
	snapshot_received.emit(initial_tiles)
	_set_session_state(SessionState.HOSTING, GridConfig.PLAYER_1_ID)
	return true


func _start_client() -> void:
	var client_peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = client_peer.create_client(bind_address, port)
	if err != OK:
		client_peer.close()
		_disconnect_multiplayer_signals()
		_set_session_state(SessionState.DISCONNECTED, UNASSIGNED_PLAYER_ID)
		return
	_peer = client_peer
	multiplayer.multiplayer_peer = _peer
	_simulation = null
	_peer_to_player.clear()
	_step_in_progress = false
	_step_elapsed = 0.0
	_set_session_state(SessionState.CONNECTING, UNASSIGNED_PLAYER_ID)


func _teardown_transport(notify_peers: bool) -> void:
	_disconnect_multiplayer_signals()
	if _peer == null:
		return
	if notify_peers and _peer.host != null:
		if _state == SessionState.HOSTING:
			var peer_ids: PackedInt32Array = PackedInt32Array()
			if is_inside_tree() and multiplayer.multiplayer_peer == _peer:
				peer_ids = multiplayer.get_peers()
			else:
				for known_peer_id: int in _peer_to_player.keys():
					if known_peer_id != HOST_PEER_ID:
						peer_ids.append(known_peer_id)
			for remote_peer_id: int in peer_ids:
				var enet_peer: ENetPacketPeer = _peer.get_peer(remote_peer_id)
				if enet_peer != null:
					enet_peer.peer_disconnect_now()
			_peer.host.flush()
		elif _state == SessionState.CONNECTED or _state == SessionState.CONNECTING:
			if _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
				var host_enet_peer: ENetPacketPeer = _peer.get_peer(HOST_PEER_ID)
				if host_enet_peer != null:
					host_enet_peer.peer_disconnect_now()
				_peer.host.flush()
	_peer.close()
	if is_inside_tree() and multiplayer.multiplayer_peer == _peer:
		multiplayer.multiplayer_peer = null
	_peer = null


func _connect_multiplayer_signals() -> void:
	if _signals_connected:
		return
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	_signals_connected = true


func _disconnect_multiplayer_signals() -> void:
	if not _signals_connected:
		return
	if is_inside_tree():
		if multiplayer.peer_connected.is_connected(_on_peer_connected):
			multiplayer.peer_connected.disconnect(_on_peer_connected)
		if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
			multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)
		if multiplayer.server_disconnected.is_connected(_on_server_disconnected):
			multiplayer.server_disconnected.disconnect(_on_server_disconnected)
		if multiplayer.connection_failed.is_connected(_on_connection_failed):
			multiplayer.connection_failed.disconnect(_on_connection_failed)
	_signals_connected = false


func _on_peer_connected(peer_id: int) -> void:
	if _state != SessionState.HOSTING or _simulation == null:
		return
	var remote_clients: int = _count_assigned_remote_clients()
	var slot: int = _find_available_player_slot()
	if remote_clients >= GridConfig.MAX_CLIENTS or slot == UNASSIGNED_PLAYER_ID:
		_rpc_reject_server_full.rpc_id(peer_id)
		if _peer != null:
			var rejected_peer: ENetPacketPeer = _peer.get_peer(peer_id)
			if rejected_peer != null:
				rejected_peer.peer_disconnect_later()
		return
	_peer_to_player[peer_id] = slot
	var packed_tiles: PackedInt32Array = _pack_actor_tiles(_simulation.get_all_actor_tiles())
	_rpc_receive_snapshot.rpc_id(peer_id, slot, packed_tiles)


func _on_peer_disconnected(peer_id: int) -> void:
	if _state != SessionState.HOSTING or _simulation == null:
		return
	if not _peer_to_player.has(peer_id):
		return
	var actor_id: int = _peer_to_player[peer_id]
	_peer_to_player.erase(peer_id)
	_simulation.clear_actor_queue(actor_id)


func _on_server_disconnected() -> void:
	if _state != SessionState.CONNECTED and _state != SessionState.CONNECTING:
		return
	_teardown_transport(false)
	_set_session_state(SessionState.DISCONNECTED, UNASSIGNED_PLAYER_ID)


func _on_connection_failed() -> void:
	if _state != SessionState.CONNECTING:
		return
	_teardown_transport(false)
	_set_session_state(SessionState.DISCONNECTED, UNASSIGNED_PLAYER_ID)


func _count_assigned_remote_clients() -> int:
	var count: int = 0
	for peer_id: int in _peer_to_player.keys():
		if peer_id != HOST_PEER_ID:
			count += 1
	return count


func _find_available_player_slot() -> int:
	var slots: Array[int] = [GridConfig.PLAYER_1_ID, GridConfig.PLAYER_2_ID]
	for candidate: int in slots:
		var assigned: bool = false
		for existing_slot: int in _peer_to_player.values():
			if existing_slot == candidate:
				assigned = true
				break
		if not assigned:
			return candidate
	return UNASSIGNED_PLAYER_ID


func _handle_move_request(peer_id: int, target_tile: Vector2i) -> void:
	if _state != SessionState.HOSTING or _simulation == null:
		return
	if not _peer_to_player.has(peer_id):
		return
	var actor_id: int = _peer_to_player[peer_id]
	if not _simulation.submit_move_command(actor_id, target_tile):
		return
	if not _step_in_progress:
		_step_elapsed = 0.0
		_advance_authority_simulation()


func _advance_authority_simulation() -> void:
	if _simulation == null:
		return
	var events: Array[TurnResolution] = _simulation.advance_until_player_move_or_idle()
	if events.is_empty():
		return
	for resolution: TurnResolution in events:
		if resolution.action_type == TurnResolution.ActionType.MOVED and resolution.actor_id != GridConfig.NPC_ID:
			_step_in_progress = true
			break
	_broadcast_resolutions(events)


func _broadcast_resolutions(events: Array[TurnResolution]) -> void:
	resolutions_received.emit(events)
	var packed: PackedInt32Array = _pack_resolutions(events)
	for peer_id: int in _peer_to_player.keys():
		if peer_id == HOST_PEER_ID:
			continue
		_rpc_apply_resolutions.rpc_id(peer_id, packed)


func _set_session_state(new_state: SessionState, assigned_player_id: int) -> void:
	_state = new_state
	_assigned_player_id = assigned_player_id
	session_state_changed.emit(_state, _assigned_player_id)


func _pack_actor_tiles(actor_tiles: Dictionary[int, Vector2i]) -> PackedInt32Array:
	var packed: PackedInt32Array = PackedInt32Array()
	for actor_id: int in actor_tiles.keys():
		var tile: Vector2i = actor_tiles[actor_id]
		packed.append(actor_id)
		packed.append(tile.x)
		packed.append(tile.y)
	return packed


func _unpack_actor_tiles(packed: PackedInt32Array) -> Dictionary[int, Vector2i]:
	var result: Dictionary[int, Vector2i] = {}
	var count: int = packed.size()
	var idx: int = 0
	while idx + SNAPSHOT_STRIDE <= count:
		var actor_id: int = packed[idx]
		var tile: Vector2i = Vector2i(packed[idx + 1], packed[idx + 2])
		result[actor_id] = tile
		idx += SNAPSHOT_STRIDE
	return result


func _pack_resolutions(events: Array[TurnResolution]) -> PackedInt32Array:
	var packed: PackedInt32Array = PackedInt32Array()
	for resolution: TurnResolution in events:
		packed.append(resolution.actor_id)
		packed.append(int(resolution.action_type))
		packed.append(resolution.from_tile.x)
		packed.append(resolution.from_tile.y)
		packed.append(resolution.to_tile.x)
		packed.append(resolution.to_tile.y)
	return packed


func _unpack_resolutions(packed: PackedInt32Array) -> Array[TurnResolution]:
	var result: Array[TurnResolution] = []
	var count: int = packed.size()
	var idx: int = 0
	while idx + RESOLUTION_STRIDE <= count:
		var actor_id: int = packed[idx]
		var action_type: TurnResolution.ActionType = _action_type_from_int(packed[idx + 1])
		var from_tile: Vector2i = Vector2i(packed[idx + 2], packed[idx + 3])
		var to_tile: Vector2i = Vector2i(packed[idx + 4], packed[idx + 5])
		result.append(TurnResolution.new(actor_id, action_type, from_tile, to_tile))
		idx += RESOLUTION_STRIDE
	return result


func _action_type_from_int(value: int) -> TurnResolution.ActionType:
	if value == int(TurnResolution.ActionType.MOVED):
		return TurnResolution.ActionType.MOVED
	if value == int(TurnResolution.ActionType.BLOCKED_STOPPED):
		return TurnResolution.ActionType.BLOCKED_STOPPED
	return TurnResolution.ActionType.WAITED


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_move(target_tile: Vector2i) -> void:
	if _state != SessionState.HOSTING:
		return
	var sender_peer_id: int = multiplayer.get_remote_sender_id()
	_handle_move_request(sender_peer_id, target_tile)


@rpc("authority", "call_remote", "reliable")
func _rpc_receive_snapshot(assigned_player_id: int, packed_tiles: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_PEER_ID:
		return
	if _state != SessionState.CONNECTING and _state != SessionState.CONNECTED:
		return
	var actor_tiles: Dictionary[int, Vector2i] = _unpack_actor_tiles(packed_tiles)
	snapshot_received.emit(actor_tiles)
	_set_session_state(SessionState.CONNECTED, assigned_player_id)


@rpc("authority", "call_remote", "reliable")
func _rpc_apply_resolutions(packed_events: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_PEER_ID:
		return
	if _state != SessionState.CONNECTED:
		return
	var events: Array[TurnResolution] = _unpack_resolutions(packed_events)
	if events.is_empty():
		return
	resolutions_received.emit(events)


@rpc("authority", "call_remote", "reliable")
func _rpc_reject_server_full() -> void:
	if multiplayer.get_remote_sender_id() != HOST_PEER_ID:
		return
	if _state != SessionState.CONNECTING:
		return
	_teardown_transport(true)
	_set_session_state(SessionState.SERVER_FULL, UNASSIGNED_PLAYER_ID)
