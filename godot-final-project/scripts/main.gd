class_name Main
extends Node2D

const SLIDE_TIME_EPSILON: float = 0.000001

@onready var _player_1_view: ActorView = $Player1
@onready var _player_2_view: ActorView = $Player2
@onready var _npc_view: ActorView = $NPC
@onready var _camera: Camera2D = $Camera2D
@onready var _session: MultiplayerSession = $MultiplayerSession
@onready var _status_label: Label = $StatusLayer/StatusLabel

var _actor_views: Dictionary[int, ActorView] = {}
var _assigned_player_id: int = MultiplayerSession.UNASSIGNED_PLAYER_ID
var _sliding_actor_id: int = -1
var _slide_from_pos: Vector2 = Vector2.ZERO
var _slide_to_pos: Vector2 = Vector2.ZERO
var _slide_elapsed: float = 0.0


func _ready() -> void:
	_actor_views[GridConfig.PLAYER_1_ID] = _player_1_view
	_actor_views[GridConfig.PLAYER_2_ID] = _player_2_view
	_actor_views[GridConfig.NPC_ID] = _npc_view
	_camera.zoom = Vector2.ONE
	_camera.position_smoothing_enabled = false
	_camera.limit_smoothed = false
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = GridConfig.MAP_PIXEL_WIDTH
	_camera.limit_bottom = GridConfig.MAP_PIXEL_HEIGHT
	_player_1_view.set_tile(GridConfig.PLAYER_1_SPAWN)
	_player_2_view.set_tile(GridConfig.PLAYER_2_SPAWN)
	_npc_view.set_tile(GridConfig.NPC_SPAWN)
	_session.session_state_changed.connect(_on_session_state_changed)
	_session.snapshot_received.connect(_on_snapshot_received)
	_session.resolutions_received.connect(_on_resolutions_received)
	if _session.auto_start:
		_session.start_session()
	else:
		_assigned_player_id = _session.get_assigned_player_id()
		_sync_selection()
		_sync_status_ui(_session.get_session_state())
		_sync_camera()


func _process(delta: float) -> void:
	var dt: float = maxf(delta, 0.0)
	var remaining_dt: float = 0.0
	var finished_slide_this_frame: bool = false
	if _sliding_actor_id != -1:
		_slide_elapsed += dt
		if _slide_elapsed + SLIDE_TIME_EPSILON >= GridConfig.STEP_INTERVAL:
			remaining_dt = maxf(0.0, _slide_elapsed - GridConfig.STEP_INTERVAL)
			if remaining_dt <= SLIDE_TIME_EPSILON:
				remaining_dt = 0.0
			_finish_active_slide()
			finished_slide_this_frame = true
	else:
		_slide_elapsed = 0.0
	_session.tick(dt)
	if _sliding_actor_id != -1:
		if finished_slide_this_frame:
			while remaining_dt + SLIDE_TIME_EPSILON >= GridConfig.STEP_INTERVAL:
				remaining_dt = maxf(0.0, remaining_dt - GridConfig.STEP_INTERVAL)
				if remaining_dt <= SLIDE_TIME_EPSILON:
					remaining_dt = 0.0
			_slide_elapsed = remaining_dt
		var progress: float = clampf(_slide_elapsed / GridConfig.STEP_INTERVAL, 0.0, 1.0)
		var sliding_view: ActorView = _actor_views[_sliding_actor_id]
		sliding_view.set_world_position(_slide_from_pos.lerp(_slide_to_pos, progress))
	else:
		_slide_elapsed = 0.0
	_sync_camera()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
		return
	if _assigned_player_id == MultiplayerSession.UNASSIGNED_PLAYER_ID:
		return
	var world_pos: Vector2 = get_canvas_transform().affine_inverse() * mouse_event.position
	var target_tile: Vector2i = GridConfig.world_to_tile(world_pos)
	_session.request_move(target_tile)
	get_viewport().set_input_as_handled()


func _on_session_state_changed(state: MultiplayerSession.SessionState, assigned_player_id: int) -> void:
	_assigned_player_id = assigned_player_id
	if state == MultiplayerSession.SessionState.DISCONNECTED or state == MultiplayerSession.SessionState.SERVER_FULL:
		_finish_active_slide()
	_sync_selection()
	_sync_status_ui(state)
	_sync_camera()


func _on_snapshot_received(actor_tiles: Dictionary[int, Vector2i]) -> void:
	_sliding_actor_id = -1
	_slide_elapsed = 0.0
	for actor_id: int in _actor_views.keys():
		if actor_tiles.has(actor_id):
			_actor_views[actor_id].set_tile(actor_tiles[actor_id])
	_sync_camera()


func _on_resolutions_received(events: Array[TurnResolution]) -> void:
	if events.is_empty():
		return
	var visual_changed: bool = false
	if _sliding_actor_id != -1:
		_finish_active_slide()
		visual_changed = true
	for resolution: TurnResolution in events:
		if resolution.action_type != TurnResolution.ActionType.MOVED:
			continue
		if not _actor_views.has(resolution.actor_id):
			continue
		if resolution.actor_id == GridConfig.NPC_ID:
			_actor_views[resolution.actor_id].set_tile(resolution.to_tile)
			visual_changed = true
		else:
			_start_slide(resolution.actor_id, resolution.from_tile, resolution.to_tile)
			visual_changed = true
	if visual_changed:
		_sync_camera()


func _start_slide(actor_id: int, from_tile: Vector2i, to_tile: Vector2i) -> void:
	if _sliding_actor_id != -1:
		_finish_active_slide()
	_sliding_actor_id = actor_id
	_slide_from_pos = GridConfig.tile_to_world_center(from_tile)
	_slide_to_pos = GridConfig.tile_to_world_center(to_tile)
	_slide_elapsed = 0.0
	var view: ActorView = _actor_views[actor_id]
	view.set_world_position(_slide_from_pos)


func _finish_active_slide() -> void:
	if _sliding_actor_id == -1:
		return
	var sliding_view: ActorView = _actor_views[_sliding_actor_id]
	sliding_view.set_world_position(_slide_to_pos)
	_sliding_actor_id = -1
	_slide_elapsed = 0.0


func _sync_selection() -> void:
	_player_1_view.set_selected(_assigned_player_id == GridConfig.PLAYER_1_ID)
	_player_2_view.set_selected(_assigned_player_id == GridConfig.PLAYER_2_ID)
	_npc_view.set_selected(false)


func _sync_status_ui(state: MultiplayerSession.SessionState) -> void:
	var status_text: String = ""
	match state:
		MultiplayerSession.SessionState.HOSTING:
			status_text = "Player %d (Host)" % _assigned_player_id
		MultiplayerSession.SessionState.CONNECTING:
			status_text = "Player 2 (Connecting...)"
		MultiplayerSession.SessionState.CONNECTED:
			status_text = "Player %d (Client)" % _assigned_player_id
		MultiplayerSession.SessionState.DISCONNECTED:
			status_text = "Player 2 (Disconnected)"
		MultiplayerSession.SessionState.SERVER_FULL:
			status_text = "Server Full"
		_:
			status_text = ""
	_status_label.text = status_text
	var title: String = "Applied Insanity" if status_text.is_empty() else "Applied Insanity - %s" % status_text
	var viewport: Viewport = get_viewport()
	if viewport is Window:
		(viewport as Window).title = title


func _sync_camera() -> void:
	if _actor_views.has(_assigned_player_id):
		var tracked_view: ActorView = _actor_views[_assigned_player_id]
		_camera.position = tracked_view.position
	else:
		_camera.position = _player_2_view.position
	_camera.force_update_scroll()
