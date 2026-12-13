class_name Main
extends Node2D

const SLIDE_TIME_EPSILON: float = 0.000001

@onready var _player_1_view: ActorView = $Player1
@onready var _player_2_view: ActorView = $Player2
@onready var _npc_view: ActorView = $NPC
@onready var _camera: Camera2D = $Camera2D

var _simulation: TurnSimulation = TurnSimulation.new()
var _actor_views: Dictionary[int, ActorView] = {}
var _selected_player_id: int = GridConfig.PLAYER_1_ID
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
	_sync_all_views()
	_sync_selection()
	_sync_camera()


func _process(delta: float) -> void:
	if _sliding_actor_id == -1:
		_slide_elapsed = 0.0
		return
	var dt: float = maxf(delta, 0.0)
	_slide_elapsed += dt
	while _sliding_actor_id != -1 and _slide_elapsed + SLIDE_TIME_EPSILON >= GridConfig.STEP_INTERVAL:
		_slide_elapsed = maxf(0.0, _slide_elapsed - GridConfig.STEP_INTERVAL)
		_finish_active_slide()
		_advance_simulation()
	if _sliding_actor_id != -1:
		var progress: float = clampf(_slide_elapsed / GridConfig.STEP_INTERVAL, 0.0, 1.0)
		var sliding_view: ActorView = _actor_views[_sliding_actor_id]
		sliding_view.set_world_position(_slide_from_pos.lerp(_slide_to_pos, progress))
	else:
		_slide_elapsed = 0.0
	_sync_camera()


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
	if not _simulation.submit_move_command(_selected_player_id, target_tile):
		return
	if _sliding_actor_id == -1:
		_slide_elapsed = 0.0
		_advance_simulation()
	get_viewport().set_input_as_handled()


func _advance_simulation() -> void:
	var events: Array[TurnResolution] = _simulation.advance_until_player_move_or_idle()
	_apply_resolutions(events)


func _apply_resolutions(events: Array[TurnResolution]) -> void:
	if events.is_empty():
		return
	var visual_changed: bool = false
	for resolution: TurnResolution in events:
		if resolution.action_type != TurnResolution.ActionType.MOVED:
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
	_sliding_actor_id = actor_id
	_slide_from_pos = GridConfig.tile_to_world_center(from_tile)
	_slide_to_pos = GridConfig.tile_to_world_center(to_tile)
	var view: ActorView = _actor_views[actor_id]
	view.set_world_position(_slide_from_pos)


func _finish_active_slide() -> void:
	if _sliding_actor_id == -1:
		return
	var sliding_view: ActorView = _actor_views[_sliding_actor_id]
	sliding_view.set_world_position(_slide_to_pos)
	_sliding_actor_id = -1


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
