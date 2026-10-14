extends Node2D

@onready var tile_map: TileMapLayer = $TileMapLayer
@onready var player = $Player

var astar: AStarGrid2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_astar()


func _setup_astar() -> void:
	# Creates a new pathfinding grid in memory
	astar = AStarGrid2D.new()
	# Tells the pathfinder the problem size
	astar.region = Rect2i(0, 0, 10, 10)
	# Restricts the movement to 4 directions (to be changed in the future)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	# Finalizes the grid
	astar.update()


func _unhandled_input(event: InputEvent) -> void:
	# If input event is a mouse button
	# If input events is left mouse button
	# If input event is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# get_global_mouse_position() gets mouse position
		# tile_map.to_local() converts mouse position to local coordinates
		# tile_map.local_to_map converts pixel position to tile grid coordinate
		var tile_coord = tile_map.local_to_map(tile_map.to_local(get_global_mouse_position()))
		# Prevents pathfinding to outside map
		if Rect2i(0, 0, 10, 10).has_point(tile_coord):
			# Calculates path
			var path = astar.get_id_path(player.grid_pos, tile_coord)
			# Gives path to player
			player.set_path(path)
