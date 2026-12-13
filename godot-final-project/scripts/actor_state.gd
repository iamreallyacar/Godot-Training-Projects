class_name ActorState
extends RefCounted

enum Kind {
	PLAYER,
	NPC,
}

var actor_id: int
var kind: Kind
var current_tile: Vector2i
var move_queue: Array[Vector2i] = []
var patrol_direction: int = 0


func _init(
	initial_id: int,
	initial_kind: Kind,
	spawn_tile: Vector2i,
	initial_patrol_direction: int = 0
) -> void:
	actor_id = initial_id
	kind = initial_kind
	current_tile = spawn_tile
	patrol_direction = initial_patrol_direction
