class_name WalkAction
extends Action
# Walking to a tile, one step per turn (see Requirements/Controls.md, Pathfinding)

var _destination: Vector2i

# The tiles still to walk; a path is kept until its next tile is blocked, as searching is far dearer than
# the check TurnCycle makes every frame
var _path: Array[Vector2i] = []


func _init(destination: Vector2i) -> void:
	_destination = destination


func can_apply(world: GameWorld, actor: GameObject) -> bool:
	if _path.is_empty() or not Pathfinding.can_walk_onto(world, actor, _path[0], _destination):
		_path = Pathfinding.path_towards(world, actor, _destination)
	return not _path.is_empty()


func step(context: ActionContext, actor: GameObject) -> bool:
	var next_tile: Vector2i = _path.pop_front()
	MoveAction.new(next_tile - actor.tile).step(context, actor)
	return not _path.is_empty()
