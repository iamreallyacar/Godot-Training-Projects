class_name PlainMap
extends Node2D

const LIGHT_GREEN: Color = Color(0.36, 0.64, 0.30, 1.0)
const DARK_GREEN: Color = Color(0.28, 0.54, 0.24, 1.0)


func _draw() -> void:
	var tile_extent: Vector2 = Vector2(float(GridConfig.TILE_SIZE), float(GridConfig.TILE_SIZE))
	for y: int in range(GridConfig.GRID_HEIGHT):
		for x: int in range(GridConfig.GRID_WIDTH):
			var tile_color: Color = LIGHT_GREEN if (x + y) % 2 == 0 else DARK_GREEN
			var top_left: Vector2 = Vector2(float(x * GridConfig.TILE_SIZE), float(y * GridConfig.TILE_SIZE))
			draw_rect(Rect2(top_left, tile_extent), tile_color, true)
