class_name TurnResolution
extends RefCounted

enum ActionType {
	MOVED,
	WAITED,
	BLOCKED_STOPPED,
}

var actor_id: int
var action_type: ActionType
var from_tile: Vector2i
var to_tile: Vector2i


func _init(
	resolved_actor_id: int,
	resolved_action: ActionType,
	start_tile: Vector2i,
	end_tile: Vector2i
) -> void:
	actor_id = resolved_actor_id
	action_type = resolved_action
	from_tile = start_tile
	to_tile = end_tile
