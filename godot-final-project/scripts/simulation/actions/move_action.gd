class_name MoveAction
extends RefCounted
# One step in one of 8 directions (see Requirements/Controls.md)


# Returns whether the step would do anything
static func can_apply(world: GameWorld, actor: GameObject, action: Dictionary) -> bool:
	var tile: Vector2i = actor.tile + _direction(action)
	return world.map.is_inside(tile) and not _has_enemy_character(world, actor, tile)


# Takes the step
static func apply(context: ActionContext, actor: GameObject, action: Dictionary) -> void:
	actor.tile += _direction(action)
	context.tell({"type": "moved", "id": actor.id, "tile": actor.tile})


# Returns whether a character on a tile is an enemy of the actor (see Requirements/Teams.md, Tiles)
static func _has_enemy_character(world: GameWorld, actor: GameObject, tile: Vector2i) -> bool:
	for object: GameObject in world.map.objects_at(tile):
		if object.has_tag(CharacterTag.NAME) and Relations.is_enemy(actor, object):
			return true
	return false


# Returns the direction of a move action
static func _direction(action: Dictionary) -> Vector2i:
	var direction: Vector2i = action["direction"]
	var is_one_step: bool = direction != Vector2i.ZERO and absi(direction.x) <= 1 and absi(direction.y) <= 1
	assert(is_one_step, "A move is one tile in one of 8 directions, got %s" % direction)
	return direction
