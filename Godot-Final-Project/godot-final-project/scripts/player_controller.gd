extends Node
class_name PlayerController

signal move_requested(destination: Vector2i)

@export var tile_map: TileMapLayer

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
		if Rect2i(0, 0, 10, 10).has_point(tile_coord):
			move_requested.emit(tile_coord)
