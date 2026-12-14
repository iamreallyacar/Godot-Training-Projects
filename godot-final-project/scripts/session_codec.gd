class_name SessionCodec
extends RefCounted

const SNAPSHOT_STRIDE: int = 3
const RESOLUTION_STRIDE: int = 6


static func pack_actor_tiles(actor_tiles: Dictionary[int, Vector2i]) -> PackedInt32Array:
	var packed: PackedInt32Array = PackedInt32Array()
	for actor_id: int in actor_tiles.keys():
		var tile: Vector2i = actor_tiles[actor_id]
		packed.append(actor_id)
		packed.append(tile.x)
		packed.append(tile.y)
	return packed


static func unpack_actor_tiles(packed: PackedInt32Array) -> Dictionary[int, Vector2i]:
	var result: Dictionary[int, Vector2i] = {}
	var count: int = packed.size()
	var idx: int = 0
	while idx + SNAPSHOT_STRIDE <= count:
		var actor_id: int = packed[idx]
		var tile: Vector2i = Vector2i(packed[idx + 1], packed[idx + 2])
		result[actor_id] = tile
		idx += SNAPSHOT_STRIDE
	return result


static func pack_resolutions(events: Array[TurnResolution]) -> PackedInt32Array:
	var packed: PackedInt32Array = PackedInt32Array()
	for resolution: TurnResolution in events:
		packed.append(resolution.actor_id)
		packed.append(int(resolution.action_type))
		packed.append(resolution.from_tile.x)
		packed.append(resolution.from_tile.y)
		packed.append(resolution.to_tile.x)
		packed.append(resolution.to_tile.y)
	return packed


static func unpack_resolutions(packed: PackedInt32Array) -> Array[TurnResolution]:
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


static func _action_type_from_int(value: int) -> TurnResolution.ActionType:
	if value == int(TurnResolution.ActionType.MOVED):
		return TurnResolution.ActionType.MOVED
	if value == int(TurnResolution.ActionType.BLOCKED_STOPPED):
		return TurnResolution.ActionType.BLOCKED_STOPPED
	return TurnResolution.ActionType.WAITED
