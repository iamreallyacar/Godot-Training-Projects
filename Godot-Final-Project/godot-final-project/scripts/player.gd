extends Node2D

@export var tile_map: TileMapLayer

var grid_pos: Vector2i = Vector2i(0, 0)
# Array of 2D vectors
var path: PackedVector2Array = []
# Flag to prevent starting new movement whilst one is under way
var is_moving: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	snap_to_tile(grid_pos)


func snap_to_tile(new_pos: Vector2i) -> void:
	grid_pos = new_pos
	position = tile_map.map_to_local(grid_pos)


# Receives path from Game Scene
func set_path(new_path: PackedVector2Array) -> void:
	path = new_path
	# Remove first point because it is always current position
	if path.size() > 0:
		path.remove_at(0)
	_continue_path()

func _continue_path() -> void:
	# If an animation is in progress, simply return
	if path.is_empty() or is_moving:
		return
	# Mark the player as moving
	is_moving = true
	# Marks the next tile on the player's path
	var next_tile = Vector2i(path[0])
	# Remove the next tile from the path
	path.remove_at(0)
	
	# Moves the player to the next tile
	var tween = create_tween()
	tween.tween_property(self, "position", tile_map.map_to_local(next_tile), 0.1)
	tween.tween_callback(func():
		grid_pos = next_tile
		is_moving = false
		_continue_path()
	)
