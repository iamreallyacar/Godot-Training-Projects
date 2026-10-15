extends Node2D
class_name Character

@export var tile_map: TileMapLayer
@export var species: SpeciesResource
@export var character_class: ClassResource

var grid_pos: Vector2i = Vector2i(0, 0)
var current_stats: Dictionary = {}

# Array of 2D vectors
var path: PackedVector2Array = []
# Flag to prevent starting new movement whilst one is under way
var is_moving: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_calculate_stats()
	snap_to_tile(grid_pos)

func _calculate_stats() -> void:
	if species:
		current_stats = species.base_stats.duplicate()
	if character_class:
		# For each stat in character class, add to current stats
		for stat in character_class.stat_modifiers:
			current_stats[stat] = current_stats.get(stat, 0) + character_class.stat_modifiers[stat]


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

func save() -> Dictionary:
	return {
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
	}

func load_data(data: Dictionary) -> void:
	snap_to_tile(
		Vector2i(
			int(data.get("grid_x", 0)),
			int(data.get("grid_y", 0))
		)
	)
