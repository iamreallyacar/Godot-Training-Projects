class_name Main
extends Node2D

@onready var _player_1_view: ActorView = $Player1
@onready var _player_2_view: ActorView = $Player2
@onready var _npc_view: ActorView = $NPC
@onready var _camera: Camera2D = $Camera2D

var _simulation: TurnSimulation = TurnSimulation.new()
var _actor_views: Dictionary[int, ActorView] = {}
var _selected_player_id: int = GridConfig.PLAYER_1_ID
var _turn_timer: float = 0.0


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
	_sync_all_views()
	_sync_selection()
	_sync_camera()


func _process(delta: float) -> void:
	if not _simulation.has_pending_player_move():
		_turn_timer = 0.0
		if _simulation.has_any_player_queued_moves():
			var idle_events: Array[TurnResolution] = _simulation.step_until_player_move_or_idle()
			_apply_resolutions(idle_events)
		return
	_turn_timer += delta
	var all_events: Array[TurnResolution] = []
	while _simulation.has_pending_player_move() and _turn_timer >= GridConfig.STEP_INTERVAL:
		_turn_timer -= GridConfig.STEP_INTERVAL
		all_events.append_array(_simulation.commit_pending_player_move())
	if not _simulation.has_pending_player_move():
		_turn_timer = 0.0
	_apply_resolutions(all_events)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		if key_event.keycode == KEY_1 or key_event.physical_keycode == KEY_1:
			_select_player(GridConfig.PLAYER_1_ID)
			get_viewport().set_input_as_handled()
		elif key_event.keycode == KEY_2 or key_event.physical_keycode == KEY_2:
			_select_player(GridConfig.PLAYER_2_ID)
			get_viewport().set_input_as_handled()
		return
	if not (event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
		return
	var world_pos: Vector2 = get_canvas_transform().affine_inverse() * mouse_event.position
	var target_tile: Vector2i = GridConfig.world_to_tile(world_pos)
	var previous_pending_id: int = _simulation.get_pending_player_id()
	if not _simulation.submit_move_command(_selected_player_id, target_tile):
		return
	var events: Array[TurnResolution] = _simulation.step_until_player_move_or_idle()
	if _simulation.get_pending_player_id() != previous_pending_id:
		_turn_timer = 0.0
	_apply_resolutions(events)
	get_viewport().set_input_as_handled()


func _apply_resolutions(events: Array[TurnResolution]) -> void:
	if events.is_empty():
		return
	var moved: bool = false
	for resolution: TurnResolution in events:
		if resolution.action_type == TurnResolution.ActionType.MOVED:
			var view: ActorView = _actor_views[resolution.actor_id]
			view.set_tile(resolution.to_tile)
			moved = true
	if moved:
		_sync_camera()


func _select_player(player_id: int) -> void:
	if _selected_player_id == player_id:
		return
	_selected_player_id = player_id
	_sync_selection()
	_sync_camera()


func _sync_all_views() -> void:
	for actor_id: int in _actor_views.keys():
		var view: ActorView = _actor_views[actor_id]
		view.set_tile(_simulation.get_actor_tile(actor_id))


func _sync_selection() -> void:
	_player_1_view.set_selected(_selected_player_id == GridConfig.PLAYER_1_ID)
	_player_2_view.set_selected(_selected_player_id == GridConfig.PLAYER_2_ID)
	_npc_view.set_selected(false)


func _sync_camera() -> void:
	var selected_view: ActorView = _actor_views[_selected_player_id]
	_camera.position = selected_view.position
	_camera.force_update_scroll()
