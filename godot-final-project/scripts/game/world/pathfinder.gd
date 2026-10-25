extends RefCounted
class_name Pathfinder

# Finds paths across one map's tiles using AStar2D. Owned by World.
# Supports tile-based blocking (characters, obstacles) and edge-based directional barriers (walls, doors) (BLP-1, BLP-5).

# Orthogonal step offsets for 4-directional pathfinding
const NEIGHBOUR_OFFSETS: Array[Vector2i] = [
	Vector2i(0, -1),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
]

# Pathfinding graph matching the tile map
var astar: AStar2D = AStar2D.new()
# Usable rectangular boundary of the map
var region: Rect2i = Rect2i()
# Dictionary of active edge barriers keyed by canonical edge key (BLP-4, BLP-5)
var blocked_edge_barriers: Dictionary[String, bool] = {}


# Builds the grid points and orthogonal connections from the tile map used rect
func _init(tile_map: TileMapLayer) -> void:
	region = tile_map.get_used_rect()

	# Populate points and orthogonal connections across the map region
	for y in region.size.y:
		for x in region.size.x:
			var tile: Vector2i = Vector2i(region.position.x + x, region.position.y + y)
			var id: int = _tile_to_id(tile)
			astar.add_point(id, Vector2(tile.x, tile.y))

			# Connect west neighbour
			if x > 0:
				astar.connect_points(id, id - 1)
			# Connect north neighbour
			if y > 0:
				astar.connect_points(id, id - region.size.x)


# Converts a 2D tile coordinate to its unique 1D point ID
func _tile_to_id(tile: Vector2i) -> int:
	return (tile.y - region.position.y) * region.size.x + (tile.x - region.position.x)


# Converts a 1D point ID back to its 2D tile coordinate
func _id_to_tile(id: int) -> Vector2i:
	@warning_ignore("integer_division")
	var y: int = region.position.y + id / region.size.x
	var x: int = region.position.x + id % region.size.x
	return Vector2i(x, y)


# Returns true if the tile is within the map's usable region
func is_in_bounds(tile: Vector2i) -> bool:
	return region.has_point(tile)


# Returns the canonical edge key representing the boundary between two adjacent tiles (BLP-4, BLP-5)
static func get_edge_key(tile_a: Vector2i, tile_b: Vector2i) -> String:
	var first: Vector2i = tile_a if (tile_a.x < tile_b.x or (tile_a.x == tile_b.x and tile_a.y < tile_b.y)) else tile_b
	var second: Vector2i = tile_b if first == tile_a else tile_a
	var prefix: String = "h" if first.x == second.x else "v"
	return "%s:%d,%d" % [prefix, first.x, first.y]


# Disconnects the directional edge connection between two adjacent tiles (BLP-1, BLP-5)
func add_edge_barrier(tile_a: Vector2i, tile_b: Vector2i) -> void:
	if not (is_in_bounds(tile_a) and is_in_bounds(tile_b)):
		return

	# Disconnect points in the AStar graph
	var id_a: int = _tile_to_id(tile_a)
	var id_b: int = _tile_to_id(tile_b)
	if astar.are_points_connected(id_a, id_b):
		astar.disconnect_points(id_a, id_b)

	# Record canonical edge barrier key
	var key: String = get_edge_key(tile_a, tile_b)
	blocked_edge_barriers[key] = true


# Reconnects the directional edge connection between two adjacent tiles
func remove_edge_barrier(tile_a: Vector2i, tile_b: Vector2i) -> void:
	if not (is_in_bounds(tile_a) and is_in_bounds(tile_b)):
		return

	# Reconnect points in the AStar graph
	var id_a: int = _tile_to_id(tile_a)
	var id_b: int = _tile_to_id(tile_b)
	if not astar.are_points_connected(id_a, id_b):
		astar.connect_points(id_a, id_b)

	# Remove canonical edge barrier key
	var key: String = get_edge_key(tile_a, tile_b)
	blocked_edge_barriers.erase(key)


# Returns true if an edge barrier currently disconnects the boundary between two tiles
func has_edge_barrier(tile_a: Vector2i, tile_b: Vector2i) -> bool:
	var key: String = get_edge_key(tile_a, tile_b)
	return blocked_edge_barriers.get(key, false)


# Returns the path from start towards destination, avoiding blocked tiles and edge barriers.
# If destination is blocked, finds the closest reachable adjacent tile (BLP-1, MOV-16)
func find_path(start: Vector2i, destination: Vector2i, blocked_tiles: Array[Vector2i]) -> Array[Vector2i]:
	var clamped_start: Vector2i = clamp_to_map(start)
	var clamped_dest: Vector2i = clamp_to_map(destination)

	# Trivial path if start matches destination
	if clamped_start == clamped_dest:
		return [clamped_start]

	# Temporarily disable points corresponding to blocked tiles
	var disabled_ids: Array[int] = []
	for tile in blocked_tiles:
		if is_in_bounds(tile) and tile != clamped_start:
			var id: int = _tile_to_id(tile)
			if not astar.is_point_disabled(id):
				astar.set_point_disabled(id, true)
				disabled_ids.append(id)

	var start_id: int = _tile_to_id(clamped_start)
	var dest_id: int = _tile_to_id(clamped_dest)
	var raw_path: PackedInt64Array = PackedInt64Array()

	# Attempt direct path if destination is not disabled
	if not astar.is_point_disabled(dest_id):
		raw_path = astar.get_id_path(start_id, dest_id)

	# If direct path not found or destination is disabled, find path to closest reachable neighbour
	if raw_path.is_empty():
		raw_path = _find_closest_reachable_path(clamped_start, clamped_dest)

	# Restore disabled points
	for id in disabled_ids:
		astar.set_point_disabled(id, false)

	# Convert 1D point IDs to 2D tile coordinates
	var path: Array[Vector2i] = []
	for point_id in raw_path:
		path.append(_id_to_tile(int(point_id)))
	return path


# Finds the shortest path to an in-bounds reachable neighbour closest to destination
func _find_closest_reachable_path(start: Vector2i, destination: Vector2i) -> PackedInt64Array:
	var start_id: int = _tile_to_id(start)
	var best_path: PackedInt64Array = PackedInt64Array()

	# Check the 4 orthogonal neighbours of destination first
	for offset in NEIGHBOUR_OFFSETS:
		var neighbour: Vector2i = destination + offset
		if not is_in_bounds(neighbour):
			continue
		var neighbour_id: int = _tile_to_id(neighbour)
		if astar.is_point_disabled(neighbour_id):
			continue

		var candidate_path: PackedInt64Array = astar.get_id_path(start_id, neighbour_id)
		if not candidate_path.is_empty():
			if best_path.is_empty() or candidate_path.size() < best_path.size():
				best_path = candidate_path

	# If adjacent neighbours are unreachable, BFS to find closest reachable node
	if best_path.is_empty():
		var closest_tile: Vector2i = _find_closest_reachable_tile(start, destination)
		if closest_tile != start:
			best_path = astar.get_id_path(start_id, _tile_to_id(closest_tile))

	return best_path


# Breadth-first search from start to locate the reachable tile closest to destination
func _find_closest_reachable_tile(start: Vector2i, destination: Vector2i) -> Vector2i:
	var queue: Array[Vector2i] = [start]
	var visited: Dictionary[Vector2i, bool] = {start: true}
	var closest_tile: Vector2i = start
	var min_distance: float = start.distance_squared_to(destination)

	# Traverse reachable component
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		var current_id: int = _tile_to_id(current)

		var dist: float = current.distance_squared_to(destination)
		if dist < min_distance:
			min_distance = dist
			closest_tile = current

		# Explore orthogonal neighbours
		for offset in NEIGHBOUR_OFFSETS:
			var next: Vector2i = current + offset
			if not is_in_bounds(next) or visited.has(next):
				continue
			var next_id: int = _tile_to_id(next)
			if astar.is_point_disabled(next_id):
				continue
			if not astar.are_points_connected(current_id, next_id):
				continue

			visited[next] = true
			queue.append(next)

	return closest_tile


# Returns the tile inside the map that is closest to the given tile
func clamp_to_map(tile: Vector2i) -> Vector2i:
	return tile.clamp(region.position, region.end - Vector2i.ONE)
