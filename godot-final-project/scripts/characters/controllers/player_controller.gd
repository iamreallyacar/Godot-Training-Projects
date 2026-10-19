extends Node
class_name PlayerController

# Signal to request an action for this controller's player
signal action_requested(action: Dictionary)

@onready var character: Character = get_parent()

@export var tile_map: TileMapLayer

# Turns mouse clicks into action requests
func _unhandled_input(event: InputEvent) -> void:
	if not tile_map:
		return

	# If the left mouse button is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# Get the tile map location clicked, even if it's outside the map
		var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
		# Your own tile picks up (or waits); anywhere else is a move
		if tile_coord == character.grid_pos:
			action_requested.emit(Actions.pick_up())
		else:
			action_requested.emit(Actions.move(tile_coord))
