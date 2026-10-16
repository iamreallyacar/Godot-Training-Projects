extends Node
class_name PlayerController

# Signal to request movement
signal move_requested(destination: Vector2i)

@export var tile_map: TileMapLayer

func _unhandled_input(event: InputEvent) -> void:
	if not tile_map:
		return
	
	# If the left mouse button is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# Get the tile map location clicked
		var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
		# If the coordinates exists within the playing field
		if tile_map.get_used_rect().has_point(tile_coord):
			# Emit a move request with the coordinates attached
			move_requested.emit(tile_coord)
