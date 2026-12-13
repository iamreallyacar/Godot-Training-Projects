class_name ActorView
extends Node2D

const OUTLINE_COLOR: Color = Color(0.14, 0.11, 0.08, 1.0)
const SELECTION_RING_COLOR: Color = Color(1.0, 1.0, 1.0, 0.95)
const OUTER_RADIUS: float = 22.0
const INNER_RADIUS: float = 18.0
const SELECTION_RING_RADIUS: float = 27.0
const SELECTION_RING_WIDTH: float = 3.0

@export var fill_color: Color = Color(0.95, 0.78, 0.22, 1.0)

var is_selected: bool = false


func set_tile(tile: Vector2i) -> void:
	position = GridConfig.tile_to_world_center(tile)


func set_world_position(world_pos: Vector2) -> void:
	position = world_pos


func set_selected(selected: bool) -> void:
	if is_selected == selected:
		return
	is_selected = selected
	queue_redraw()


func _draw() -> void:
	if is_selected:
		draw_arc(
			Vector2.ZERO,
			SELECTION_RING_RADIUS,
			0.0,
			TAU,
			32,
			SELECTION_RING_COLOR,
			SELECTION_RING_WIDTH
		)
	draw_circle(Vector2.ZERO, OUTER_RADIUS, OUTLINE_COLOR)
	draw_circle(Vector2.ZERO, INNER_RADIUS, fill_color)
