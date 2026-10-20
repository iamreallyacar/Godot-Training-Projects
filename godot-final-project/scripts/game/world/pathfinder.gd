extends RefCounted
class_name Pathfinder

# Finds paths across one map's tiles. Owned by World, which says which characters are in the way

# Pathfinding grid matching the tile map
var astar: AStarGrid2D = AStarGrid2D.new()


# Builds the grid from the tiles used in the tile map
func _init(tile_map: TileMapLayer) -> void:
	astar.region = tile_map.get_used_rect()

	# Restrict movement to 4 orthogonal directions (can be expanded to 8 in the future)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()


# Returns the path from start towards the destination, ending as close as it can get.
# The path starts with the start tile. Blocked tiles are never walked through
func find_path(start: Vector2i, destination: Vector2i, blocked_tiles: Array[Vector2i]) -> Array[Vector2i]:
	# Reset all points on the grid to passable, then mark the blocked ones solid
	astar.fill_solid_region(astar.region, false)
	for tile in blocked_tiles:
		if astar.is_in_boundsv(tile):
			astar.set_point_solid(tile, true)

	# true = if the destination can't be reached, path to the closest reachable tile instead
	return astar.get_id_path(start, clamp_to_map(destination), true)


# Returns the tile inside the map that is closest to the given tile
func clamp_to_map(tile: Vector2i) -> Vector2i:
	return tile.clamp(astar.region.position, astar.region.end - Vector2i.ONE)
