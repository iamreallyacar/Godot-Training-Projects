class_name Pathfinding
extends RefCounted
# Finds the tiles a character walks through (see [[Requirements/Controls#Pathfinding]])

# Straight steps come first so that, of paths equally short, one with fewer diagonals wins
const STEPS: Array[Vector2i] = [
	Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP,
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1),
]


# [Provisional] How many tiles an NPC's search looks at on one turn, so one that cannot get there stays cheap. A
# character boxed in beside its Enemy is the common case, so the limit grows with the distance
const SEARCH_BASE_TILES: int = 12
const SEARCH_TILES_PER_STEP: int = 6


# Returns the tiles from beside the actor to the destination, or to the nearest reachable tile to it. Every
# step costs one turn, diagonal or not, so a breadth-first search finds the fewest turns. Empty means the
# actor is already as near as it can get. A player's walk uses this; its worst case, a click that searches the
# whole map, is about 30 ms on a generated Forest in a debug build, once per click or block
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


# Returns the step an NPC takes towards a tile, stopping once it is within some tiles of it, or its own tile if
# it cannot get nearer. This runs on every NPC's turn, so unlike path_towards it heads for the destination first
# (A*, with the steps left on an open map as its estimate) and gives up after a limit. Its open list
# is one list per estimate: the estimate never falls along a path, so the lists can be read in order
static func step_towards(world: GameWorld, actor: GameObject, destination: Vector2i, stop_within: int) -> Vector2i:
	var start: Vector2i = actor.tile
	var came_from: Dictionary[Vector2i, Vector2i] = {start: start}
	var steps_to: Dictionary[Vector2i, int] = {start: 0}
	var searched: Dictionary[Vector2i, bool] = {}
	var nearest_estimate: int = tiles_apart(start, destination)
	var open_by_total: Dictionary[int, Array] = {nearest_estimate: [start]}
	var total: int = nearest_estimate
	var nearest: Vector2i = start
	var search_limit: int = SEARCH_BASE_TILES + SEARCH_TILES_PER_STEP * nearest_estimate
	while not open_by_total.is_empty() and searched.size() < search_limit:
		if not open_by_total.has(total):
			total += 1
			continue
		var open: Array = open_by_total[total]
		var tile: Vector2i = open.pop_back()
		if open.is_empty():
			open_by_total.erase(total)
		if searched.has(tile):
			continue
		searched[tile] = true
		var left: int = tiles_apart(tile, destination)
		if left < nearest_estimate:
			nearest_estimate = left
			nearest = tile
		if left <= stop_within:
			break
		var steps: int = steps_to[tile] + 1

		# Read backwards, so a straight step ends up last in its list and is searched first
		for index: int in range(STEPS.size() - 1, -1, -1):
			var neighbour: Vector2i = tile + STEPS[index]
			if steps_to.has(neighbour) and steps_to[neighbour] <= steps:
				continue
			if not _can_chase_onto(world, actor, neighbour):
				continue
			steps_to[neighbour] = steps
			came_from[neighbour] = tile
			var neighbour_total: int = steps + tiles_apart(neighbour, destination)
			if not open_by_total.has(neighbour_total):
				open_by_total[neighbour_total] = []
			open_by_total[neighbour_total].append(neighbour)
	return _first_step(nearest, start, came_from)


# Returns whether a chase can step onto a tile. [Provisional] It never takes an exit
static func _can_chase_onto(world: GameWorld, actor: GameObject, tile: Vector2i) -> bool:
	return MoveAction.can_enter(world, actor, tile) and MapExits.exit_at(world.map_of(actor), tile) == null


# Returns the tile after the first on the way to the last, or the first if they are the same
static func _first_step(last: Vector2i, first: Vector2i, came_from: Dictionary[Vector2i, Vector2i]) -> Vector2i:
	var tile: Vector2i = last
	while tile != first and came_from[tile] != first:
		tile = came_from[tile]
	return tile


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
