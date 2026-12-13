class_name GridPathfinder
extends RefCounted

var _astar: AStarGrid2D


func _init() -> void:
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, GridConfig.GRID_WIDTH, GridConfig.GRID_HEIGHT)
	_astar.cell_size = Vector2(float(GridConfig.TILE_SIZE), float(GridConfig.TILE_SIZE))
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	_astar.update()


func find_path(
	from_tile: Vector2i,
	to_tile: Vector2i,
	blocked_tiles: Array[Vector2i] = []
) -> Array[Vector2i]:
	var steps: Array[Vector2i] = []
	if not GridConfig.is_in_bounds(from_tile) or not GridConfig.is_in_bounds(to_tile):
		return steps
	if from_tile == to_tile or blocked_tiles.has(to_tile):
		return steps
	var marked_solid: Array[Vector2i] = []
	for tile: Vector2i in blocked_tiles:
		if GridConfig.is_in_bounds(tile) and tile != from_tile:
			_astar.set_point_solid(tile, true)
			marked_solid.append(tile)
	var full_path: Array[Vector2i] = _astar.get_id_path(from_tile, to_tile, false)
	for tile: Vector2i in marked_solid:
		_astar.set_point_solid(tile, false)
	if full_path.size() < 2 or full_path[full_path.size() - 1] != to_tile:
		return steps
	for index: int in range(1, full_path.size()):
		steps.append(full_path[index])
	return steps
