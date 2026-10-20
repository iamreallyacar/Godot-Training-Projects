extends CharacterController
class_name PlayerController

# Signal to request an action for this controller's player
signal action_requested(action: Action)

@export var tile_map: TileMapLayer
# True when the character is on the world map, where clicking your own tile enters its map
var on_world_map: bool = false

# Turns mouse clicks into action requests
func _unhandled_input(event: InputEvent) -> void:
	if not tile_map:
		return

	# If the left mouse button is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# Get the tile map location clicked, even if it's outside the map
		var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
		# Your own tile enters its map on the world map, and picks up (or waits) anywhere else; any other tile is a move
		if tile_coord == character.grid_pos and on_world_map:
			action_requested.emit(EnterAction.new())
		elif tile_coord == character.grid_pos:
			action_requested.emit(PickUpAction.new())
		else:
			action_requested.emit(MoveAction.new(tile_coord))
