class_name MoveAction
extends RefCounted
# One step in one of 8 directions (see Requirements/Controls.md)

const KEYS: Array[String] = ["direction", "type"]


# Returns what is wrong with an action's shape. Actions come from clients, who are not trusted
static func problems(action: Dictionary) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("A move", action, KEYS)
	if not found.is_empty():
		return found
	if not action["direction"] is Vector2i:
		return ["A move's direction must be a Vector2i"]
	var direction: Vector2i = action["direction"]
	if not _is_one_step(direction):
		return ["A move is one tile in one of 8 directions"]
	return []


# Returns whether the step would do anything
static func can_apply(world: GameWorld, actor: GameObject, action: Dictionary) -> bool:
	var map: GameMap = world.map_of(actor)
	var tile: Vector2i = actor.tile + _direction(action)
	if not map.is_inside(tile) or _has_enemy_character(map, actor, tile):
		return false

	# An exit's far side counts as where the step ends
	var exit: MapExitTag = MapExits.exit_at(map, tile)
	return exit == null or not _has_enemy_character(world.map_with_id(exit.map_id), actor, exit.tile)


# Takes the step; a step onto an exit ends on its far side, so this map only sees the actor leave
static func apply(context: ActionContext, actor: GameObject, action: Dictionary) -> void:
	var tile: Vector2i = actor.tile + _direction(action)
	var exit: MapExitTag = MapExits.exit_at(context.world.map_of(actor), tile)
	if exit != null:
		MapExits.take(context, actor, exit)
		return
	actor.tile = tile
	context.tell({"type": "moved", "id": actor.id, "tile": actor.tile})


# Returns whether a character on a tile is an enemy of the actor (see Requirements/Teams.md, Tiles)
static func _has_enemy_character(map: GameMap, actor: GameObject, tile: Vector2i) -> bool:
	for object: GameObject in map.objects_at(tile):
		if object.has_tag(CharacterTag.NAME) and Relations.is_enemy(actor, object):
			return true
	return false


# Returns the direction of a move action
static func _direction(action: Dictionary) -> Vector2i:
	var direction: Vector2i = action["direction"]
	assert(_is_one_step(direction), "A move is one tile in one of 8 directions, got %s" % direction)
	return direction


# Returns whether a direction is one tile in one of 8 directions
static func _is_one_step(direction: Vector2i) -> bool:
	return direction != Vector2i.ZERO and absi(direction.x) <= 1 and absi(direction.y) <= 1
