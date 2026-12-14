class_name TurnSimulation
extends RefCounted

var _pathfinder: GridPathfinder = GridPathfinder.new()
var _turn_order: Array[int] = [
	GridConfig.PLAYER_1_ID,
	GridConfig.PLAYER_2_ID,
	GridConfig.NPC_ID,
]
var _actors: Dictionary[int, ActorState] = {}
var _round_active: bool = false
var _turn_index: int = 0


func _init() -> void:
	_actors[GridConfig.PLAYER_1_ID] = ActorState.new(
		GridConfig.PLAYER_1_ID,
		ActorState.Kind.PLAYER,
		GridConfig.PLAYER_1_SPAWN
	)
	_actors[GridConfig.PLAYER_2_ID] = ActorState.new(
		GridConfig.PLAYER_2_ID,
		ActorState.Kind.PLAYER,
		GridConfig.PLAYER_2_SPAWN
	)
	_actors[GridConfig.NPC_ID] = ActorState.new(
		GridConfig.NPC_ID,
		ActorState.Kind.NPC,
		GridConfig.NPC_SPAWN,
		GridConfig.NPC_INITIAL_DIRECTION
	)


func get_actor_tile(actor_id: int) -> Vector2i:
	return _actors[actor_id].current_tile


func get_all_actor_tiles() -> Dictionary[int, Vector2i]:
	var tiles: Dictionary[int, Vector2i] = {}
	for actor_id: int in _turn_order:
		tiles[actor_id] = _actors[actor_id].current_tile
	return tiles


func get_actor_queue(actor_id: int) -> Array[Vector2i]:
	return _actors[actor_id].move_queue.duplicate()


func clear_actor_queue(actor_id: int) -> void:
	if not _actors.has(actor_id):
		return
	_actors[actor_id].move_queue.clear()


func has_queued_moves(actor_id: int) -> bool:
	return not _actors[actor_id].move_queue.is_empty()


func has_any_player_queued_moves() -> bool:
	for actor_id: int in _turn_order:
		var actor: ActorState = _actors[actor_id]
		if actor.kind == ActorState.Kind.PLAYER and not actor.move_queue.is_empty():
			return true
	return false


func is_tile_occupied(tile: Vector2i, ignore_actor_id: int = -1) -> bool:
	for actor_id: int in _turn_order:
		if actor_id == ignore_actor_id:
			continue
		if _actors[actor_id].current_tile == tile:
			return true
	return false


func submit_move_command(actor_id: int, target_tile: Vector2i) -> bool:
	if not _actors.has(actor_id):
		return false
	var actor: ActorState = _actors[actor_id]
	if actor.kind != ActorState.Kind.PLAYER:
		return false
	if not GridConfig.is_in_bounds(target_tile):
		return false
	if target_tile == actor.current_tile:
		if actor.move_queue.is_empty():
			return false
		actor.move_queue.clear()
		return true
	if is_tile_occupied(target_tile, actor_id):
		return false
	var blocked_tiles: Array[Vector2i] = _get_other_actor_tiles(actor_id)
	var path: Array[Vector2i] = _pathfinder.find_path(actor.current_tile, target_tile, blocked_tiles)
	if path.is_empty():
		return false
	actor.move_queue = path
	return true


func advance_until_player_move_or_idle() -> Array[TurnResolution]:
	var events: Array[TurnResolution] = []
	while true:
		if not _round_active:
			if not has_any_player_queued_moves():
				return events
			_round_active = true
			_turn_index = 0
		var actor_id: int = _turn_order[_turn_index]
		var actor: ActorState = _actors[actor_id]
		if actor.kind == ActorState.Kind.PLAYER:
			if actor.move_queue.is_empty():
				events.append(
					TurnResolution.new(
						actor_id,
						TurnResolution.ActionType.WAITED,
						actor.current_tile,
						actor.current_tile
					)
				)
				_advance_turn_index()
				continue
			var next_tile: Vector2i = actor.move_queue[0]
			if is_tile_occupied(next_tile, actor_id):
				actor.move_queue.clear()
				events.append(
					TurnResolution.new(
						actor_id,
						TurnResolution.ActionType.BLOCKED_STOPPED,
						actor.current_tile,
						actor.current_tile
					)
				)
				_advance_turn_index()
				continue
			var from_tile: Vector2i = actor.current_tile
			actor.move_queue.pop_front()
			actor.current_tile = next_tile
			events.append(
				TurnResolution.new(
					actor_id,
					TurnResolution.ActionType.MOVED,
					from_tile,
					next_tile
				)
			)
			_advance_turn_index()
			return events
		events.append(_resolve_npc_turn(actor))
		_advance_turn_index()
	return events


func _resolve_npc_turn(actor: ActorState) -> TurnResolution:
	var direction: int = actor.patrol_direction
	var next_x: int = actor.current_tile.x + direction
	if next_x < GridConfig.NPC_PATROL_MIN_X:
		direction = 1
		next_x = actor.current_tile.x + 1
	elif next_x > GridConfig.NPC_PATROL_MAX_X:
		direction = -1
		next_x = actor.current_tile.x - 1
	actor.patrol_direction = direction
	var target_tile: Vector2i = Vector2i(next_x, GridConfig.NPC_PATROL_Y)
	if is_tile_occupied(target_tile, actor.actor_id):
		return TurnResolution.new(
			actor.actor_id,
			TurnResolution.ActionType.WAITED,
			actor.current_tile,
			actor.current_tile
		)
	var from_tile: Vector2i = actor.current_tile
	actor.current_tile = target_tile
	if target_tile.x <= GridConfig.NPC_PATROL_MIN_X:
		actor.patrol_direction = 1
	elif target_tile.x >= GridConfig.NPC_PATROL_MAX_X:
		actor.patrol_direction = -1
	return TurnResolution.new(
		actor.actor_id,
		TurnResolution.ActionType.MOVED,
		from_tile,
		target_tile
	)


func _advance_turn_index() -> void:
	_turn_index += 1
	if _turn_index >= _turn_order.size():
		_turn_index = 0
		_round_active = false


func _get_other_actor_tiles(actor_id: int) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for other_id: int in _turn_order:
		if other_id != actor_id:
			tiles.append(_actors[other_id].current_tile)
	return tiles
