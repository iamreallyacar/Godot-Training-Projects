extends Node
class_name PlayerController

# Signal to request an action for this controller's player
signal action_requested(action: Dictionary)

@export var tile_map: TileMapLayer


# Turns mouse clicks into action requests
func _unhandled_input(event: InputEvent) -> void:
	if not tile_map:
		return

	# If the left mouse button is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# Get the tile map location clicked, even if it's outside the map
		var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
		# Request a move towards the clicked tile
		action_requested.emit(Actions.move(tile_coord))
