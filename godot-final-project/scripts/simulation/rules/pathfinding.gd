class_name Pathfinding
extends RefCounted
# Finds the tiles a character walks through (see Requirements/Controls.md, Pathfinding)

# Straight steps come first so that, of paths equally short, one with fewer diagonals wins
const STEPS: Array[Vector2i] = [
	Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP,
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1),
]


# Returns the tiles from beside the actor to the destination, or to the nearest reachable tile to it. Every
# step costs one turn, diagonal or not, so a breadth-first search finds the fewest turns. Empty means the
# actor is already as near as it can get
static func path_towards(world: GameWorld, actor: GameObject, destination: Vector2i) -> Array[Vector2i]:
	var came_from: Dictionary[Vector2i, Vector2i] = {actor.tile: actor.tile}
	var frontier: Array[Vector2i] = [actor.tile]
	var nearest: Vector2i = actor.tile
	var next_to_read: int = 0
	while next_to_read < frontier.size() and nearest != destination:
		var tile: Vector2i = frontier[next_to_read]
		next_to_read += 1
		if tiles_apart(tile, destination) < tiles_apart(nearest, destination):
			nearest = tile
		for offset: Vector2i in STEPS:
			var neighbour: Vector2i = tile + offset
			if not came_from.has(neighbour) and can_walk_onto(world, actor, neighbour, destination):
				came_from[neighbour] = tile
				frontier.append(neighbour)
	return _tiles_back_from(nearest, actor.tile, came_from)


# Returns whether a walk can step onto a tile. An exit ends a walk on another map, so only the walk sent to
# that exit may use it
static func can_walk_onto(world: GameWorld, actor: GameObject, tile: Vector2i, destination: Vector2i) -> bool:
	if not MoveAction.can_enter(world, actor, tile):
		return false
	return tile == destination or MapExits.exit_at(world.map_of(actor), tile) == null


# Returns how far apart two tiles are in steps, on an open map
static func tiles_apart(first: Vector2i, second: Vector2i) -> int:
	var apart: Vector2i = (first - second).abs()
	return maxi(apart.x, apart.y)


static func _tiles_back_from(last: Vector2i, first: Vector2i, came_from: Dictionary[Vector2i, Vector2i]) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var tile: Vector2i = last
	while tile != first:
		path.push_front(tile)
		tile = came_from[tile]
	return path
